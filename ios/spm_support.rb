# React Native's spm_dependency links the SPM frameworks into this module's pod
# target but never embeds them in the app bundle, so the app crashes at launch.
# This adds the embed phase automatically by hooking CocoaPods, so nothing is
# needed in the consumer's Podfile.

TS_ACCOUNTPROTECTION_POD_NAME = 'react-native-ts-accountprotection'.freeze
TS_ACCOUNTPROTECTION_EMBED_PHASE = '[TS Account Protection] Embed SPM frameworks'.freeze
TS_ACCOUNTPROTECTION_SIGNATURE_PHASE = '[TS Account Protection] Remove duplicate SPM signatures'.freeze

def ts_accountprotection_embed_script
  <<~'SCRIPT'
    set -euo pipefail

    app_frameworks_dir="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}"
    mkdir -p "${app_frameworks_dir}"

    embed_frameworks_from() {
      local source_dir="$1"
      [ -d "${source_dir}" ] || return 0

      find "${source_dir}" -maxdepth 1 -type d -name "*.framework" -print0 | while IFS= read -r -d '' framework; do
        framework_name="$(basename "${framework}")"
        destination="${app_frameworks_dir}/${framework_name}"
        [ -e "${destination}" ] && continue

        # Only dynamic frameworks may be embedded; static ones fail App Store validation.
        binary_name="${framework_name%.framework}"
        if [ ! -f "${framework}/${binary_name}" ] || \
           ! file -b "${framework}/${binary_name}" | grep -q 'dynamically linked'; then
          continue
        fi

        echo "Embedding ${framework_name}"
        rsync -av --delete \
          --filter "- Headers" \
          --filter "- PrivateHeaders" \
          --filter "- Modules" \
          "${framework}" \
          "${app_frameworks_dir}"

        # Vendor xcframeworks ship read-only and rsync preserves that, which
        # stops codesign from replacing an existing signature.
        chmod -R u+w "${destination}"

        if [ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" ] && [ "${CODE_SIGNING_REQUIRED:-}" != "NO" ] && [ "${CODE_SIGNING_ALLOWED:-}" != "NO" ]; then
          /usr/bin/codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY}" ${OTHER_CODE_SIGN_FLAGS:-} --preserve-metadata=identifier,entitlements "${destination}"
        fi
      done
    }

    # Binary xcframework targets are staged straight into the products root.
    embed_frameworks_from "${BUILT_PRODUCTS_DIR}"
    embed_frameworks_from "${BUILT_PRODUCTS_DIR}/PackageFrameworks"
    embed_frameworks_from "${OBJROOT}/UninstalledProducts/${PLATFORM_NAME}"
  SCRIPT
end

def ts_accountprotection_signature_script
  <<~'SCRIPT'
    rm -rf "${CONFIGURATION_BUILD_DIR}/AccountProtection.xcframework-ios.signature"
    rm -rf "${CONFIGURATION_BUILD_DIR}/TSCoreSDK.xcframework-ios.signature"
  SCRIPT
end

def ts_accountprotection_upsert_phase!(target, name, script, input_paths: nil, output_paths: nil)
  existing = target.shell_script_build_phases.find { |phase| phase.name == name }
  phase = existing || target.new_shell_script_build_phase(name)

  changed = existing.nil? || phase.shell_script != script

  phase.shell_script = script
  phase.shell_path = '/bin/bash'
  phase.always_out_of_date = '1'
  phase.input_paths = input_paths if input_paths
  phase.output_paths = output_paths if output_paths

  changed
end

def ts_accountprotection_add_spm_phases(installer)
  return unless $ts_accountprotection_spm_active

  installer.aggregate_targets.each do |aggregate_target|
    project = aggregate_target.user_project
    next if project.nil?

    changed = false

    project.native_targets.each do |target|
      next unless target.shell_script_build_phases.any? { |phase| phase.name == '[CP] Embed Pods Frameworks' }

      changed = ts_accountprotection_upsert_phase!(
        target,
        TS_ACCOUNTPROTECTION_EMBED_PHASE,
        ts_accountprotection_embed_script,
        input_paths: ['${BUILT_PRODUCTS_DIR}/PackageFrameworks'],
        output_paths: ['${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}']
      ) || changed

      changed = ts_accountprotection_upsert_phase!(
        target,
        TS_ACCOUNTPROTECTION_SIGNATURE_PHASE,
        ts_accountprotection_signature_script
      ) || changed
    end

    project.save if changed
  end
end

# React Native flattens a static pod's CONFIGURATION_BUILD_DIR when it uses
# spm_dependency, then rewrites the aggregate xcconfigs with the pod name for
# both path components. The modulemap is named after the module, so the rewrite
# misses and the stale path breaks the build.
def ts_accountprotection_flattened_module_name(installer)
  target = installer.pods_project.targets.find { |t| t.name == TS_ACCOUNTPROTECTION_POD_NAME }
  return nil if target.nil?

  flattened = target.build_configurations.all? do |config|
    target.build_settings(config.name)['CONFIGURATION_BUILD_DIR'] == '${PODS_CONFIGURATION_BUILD_DIR}'
  end
  return nil unless flattened

  pod_target = if installer.respond_to?(:pod_targets)
                 installer.pod_targets.find { |t| t.pod_name == TS_ACCOUNTPROTECTION_POD_NAME }
               end

  if pod_target.respond_to?(:product_module_name)
    pod_target.product_module_name
  else
    TS_ACCOUNTPROTECTION_POD_NAME.tr('-', '_')
  end
end

def ts_accountprotection_fix_modulemap_paths(installer)
  return unless $ts_accountprotection_spm_active

  module_name = ts_accountprotection_flattened_module_name(installer)
  return if module_name.nil?

  stale = "${PODS_CONFIGURATION_BUILD_DIR}/#{TS_ACCOUNTPROTECTION_POD_NAME}/#{module_name}.modulemap"
  flattened = "${PODS_CONFIGURATION_BUILD_DIR}/#{module_name}.modulemap"

  installer.aggregate_targets.each do |aggregate_target|
    aggregate_target.xcconfigs.each_key do |config_name|
      path = aggregate_target.xcconfig_path(config_name)
      next unless File.file?(path)

      contents = File.read(path)
      updated = contents.gsub(stale, flattened)
      File.write(path, updated) if updated != contents
    end
  end
end

def ts_accountprotection_hook_cocoapods!
  return unless defined?(Pod::Installer)

  hook = :run_podfile_post_integrate_hooks
  original = :ts_accountprotection_original_post_integrate

  was_private = Pod::Installer.private_method_defined?(hook)
  return unless was_private || Pod::Installer.method_defined?(hook)
  return if Pod::Installer.private_method_defined?(original) || Pod::Installer.method_defined?(original)

  Pod::Installer.class_eval do
    alias_method original, hook

    define_method(hook) do
      result = send(original)
      ts_accountprotection_add_spm_phases(self)
      ts_accountprotection_fix_modulemap_paths(self)
      result
    end
  end

  Pod::Installer.send(:private, hook) if was_private
end

ts_accountprotection_hook_cocoapods!
