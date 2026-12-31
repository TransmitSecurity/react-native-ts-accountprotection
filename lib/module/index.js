import { NativeModules, Platform } from 'react-native';
const LINKING_ERROR = `The package 'react-native-ts-accountprotection' doesn't seem to be linked. Make sure: \n\n` + Platform.select({
  ios: "- You have run 'pod install'\n",
  default: ''
}) + '- You rebuilt the app after installing the package\n' + '- You are not using Expo Go\n';
const TsAccountprotection = NativeModules.TsAccountprotection ? NativeModules.TsAccountprotection : new Proxy({}, {
  get() {
    throw new Error(LINKING_ERROR);
  }
});

// Type definitions

export let TSAction = /*#__PURE__*/function (TSAction) {
  TSAction["login"] = "login";
  TSAction["register"] = "register";
  TSAction["transaction"] = "transaction";
  TSAction["checkout"] = "checkout";
  TSAction["password_reset"] = "password_reset";
  TSAction["logout"] = "logout";
  TSAction["account_details_change"] = "account_details_change";
  TSAction["account_auth_change"] = "account_auth_change";
  TSAction["withdraw"] = "withdraw";
  TSAction["credits_change"] = "credits_change";
  return TSAction;
}({});
export let TSClaimedUserIdType = /*#__PURE__*/function (TSClaimedUserIdType) {
  TSClaimedUserIdType["email"] = "email";
  TSClaimedUserIdType["username"] = "username";
  TSClaimedUserIdType["phoneNumber"] = "phone_number";
  TSClaimedUserIdType["accountId"] = "account_id";
  TSClaimedUserIdType["ssn"] = "ssn";
  TSClaimedUserIdType["nationalId"] = "national_id";
  TSClaimedUserIdType["passportNumber"] = "passport_number";
  TSClaimedUserIdType["driversLicenseNumber"] = "drivers_license_number";
  TSClaimedUserIdType["other"] = "other";
  return TSClaimedUserIdType;
}({});
export let TSActionResult = /*#__PURE__*/function (TSActionResult) {
  TSActionResult["success"] = "success";
  TSActionResult["failure"] = "failure";
  TSActionResult["incomplete"] = "incomplete";
  return TSActionResult;
}({});
export let TSChallengeType = /*#__PURE__*/function (TSChallengeType) {
  TSChallengeType["smsOtp"] = "sms_otp";
  TSChallengeType["emailOtp"] = "email_otp";
  TSChallengeType["totp"] = "totp";
  TSChallengeType["pushOtp"] = "push_otp";
  TSChallengeType["voiceOtp"] = "voice_otp";
  TSChallengeType["idv"] = "idv";
  TSChallengeType["captcha"] = "captcha";
  TSChallengeType["password"] = "password";
  TSChallengeType["passkey"] = "passkey";
  return TSChallengeType;
}({});
// SDK Functions - Direct exports of the native module methods
export function initializeSDKIOS() {
  return TsAccountprotection.initializeSDKIOS();
}
export function initializeIOS(clientId, baseUrl, configuration, userId) {
  return TsAccountprotection.initializeIOS(clientId, baseUrl, configuration, userId);
}
export function setAuthenticatedUser(userId, options) {
  return TsAccountprotection.setAuthenticatedUser(userId, options);
}
export function triggerAction(action, options, locationConfig, customAttributes) {
  return TsAccountprotection.triggerAction(action, options, locationConfig, customAttributes);
}

/**
 * Reports the outcome of an action previously sent with `triggerAction`.
 * @param actionToken The `actionToken` returned by `triggerAction`.
 */
export function reportActionResult(actionToken, result, options) {
  return TsAccountprotection.reportActionResult(actionToken, result, options);
}
export function clearUser() {
  return TsAccountprotection.clearUser();
}
export function getSessionToken() {
  return TsAccountprotection.getSessionToken();
}

/**
 * Returns the session token as a device-signed JWT.
 * @param actionType Optional action type to bind the token to.
 */
export function getSecuredSessionToken(actionType) {
  return TsAccountprotection.getSecuredSessionToken(actionType ?? null);
}
export function setLogLevel(isLogEnabled) {
  return TsAccountprotection.setLogLevel(isLogEnabled);
}
export function logPageLoad(pageName) {
  return TsAccountprotection.logPageLoad(pageName);
}
//# sourceMappingURL=index.js.map