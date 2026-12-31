import AccountProtection

@objc(TsAccountprotection)
class TsAccountprotection: NSObject {

    private enum InitializationState {
        case notStarted
        case pending([TSAccountProtection.Completion])
        case finished(TSAccountProtection.CompletionResult)
    }

    // Static because the native SDK outlives this module, which is recreated on every JS reload.
    // Accessed only on the main queue.
    private static var initializationState: InitializationState = .notStarted

    @objc(initializeSDKIOS:withRejecter:)
    func initializeSDKIOS(
        _ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
            runBlockOnMain { [weak self] in
                do {
                    try self?.initializeOnce(resolve: resolve, reject: reject) { completion in
                        try TSAccountProtection.initializeSDK(completion: completion)
                    }
                } catch {
                    reject("initializationError", "Error when calling initializeSDKIOS", error)
                }
            }
        }
    
  @objc(initializeIOS:baseUrl:configuration:userId:withResolver:withRejecter:)
  func initializeIOS(
    _ clientId: String,
    baseUrl: String,
    configuration: [String: Any]?,
    userId: String?,
    resolve: @escaping RCTPromiseResolveBlock,
    reject: @escaping RCTPromiseRejectBlock) -> Void {
      runBlockOnMain { [weak self] in
        var nativeConfiguration: AccountProtection.TSInitSDKConfiguration?

        if let config = configuration {
          let enableTrackingBehavioralData = config["enableTrackingBehavioralData"] as? Bool
          let enableLocationEvents = config["enableLocationEvents"] as? Bool
          var networkSettings: AccountProtection.TSNetworkSettings?
          if let settings = config["networkSettings"] as? [String: Any] {
            networkSettings = TSNetworkSettings(userAgent: settings["userAgent"] as? String)
          }

          nativeConfiguration = TSInitSDKConfiguration(
            enableTrackingBehavioralData: enableTrackingBehavioralData ?? true,
            enableLocationEvents: enableLocationEvents ?? false,
            networkSettings: networkSettings
          )
        }

        self?.initializeOnce(resolve: resolve, reject: reject) { completion in
          TSAccountProtection.initialize(
            baseUrl: baseUrl,
            clientId: clientId,
            userId: userId,
            configuration: nativeConfiguration,
            completion: completion
          )
        }
      }
    }

  /// The native SDK ignores repeated initialize calls and never invokes their completion, which would
  /// leave the JS promise pending forever. Only the first call reaches the SDK; later ones get its result.
  /// Must be called on the main queue.
  private func initializeOnce(
    resolve: @escaping RCTPromiseResolveBlock,
    reject: @escaping RCTPromiseRejectBlock,
    start: (@escaping TSAccountProtection.Completion) throws -> Void) rethrows {
      let settle: TSAccountProtection.Completion = { result in
        switch result {
        case .success:
          resolve(true)
        case .failure(let error):
          reject("initializationError", "SDK initialization failed: \(Self.initializationFailureReason(error))", error)
        }
      }

      switch Self.initializationState {
      case .finished(let result):
        settle(result)
      case .pending(let waiting):
        Self.initializationState = .pending(waiting + [settle])
      case .notStarted:
        // Started outside this module, by the app's native code or another Transmit Security SDK.
        // The call still registers the app with the SDK, but its result can't be observed.
        if isSDKInitialized() {
          try start { _ in }
          Self.initializationState = .finished(.success(()))
          resolve(true)
          return
        }

        try start { result in
          DispatchQueue.main.async {
            guard case .pending(let waiting) = Self.initializationState else { return }
            Self.initializationState = .finished(result)
            waiting.forEach { $0(result) }
          }
        }
        Self.initializationState = .pending([settle])
      }
    }

  /// `getSessionToken` fails synchronously with `initializationError` only when the SDK was never initialized.
  private func isSDKInitialized() -> Bool {
    var isInitialized = true
    TSAccountProtection.getSessionToken { (result: Result<String, TransmitSecurityAccountProtectionError>) in
      if case .failure(.initializationError) = result {
        isInitialized = false
      }
    }
    return isInitialized
  }

  private static func initializationFailureReason(_ error: TSAccountProtectionError) -> String {
    guard case .internal(let underlying) = error,
          let reason = underlying as? TransmitSecurityAccountProtectionError else {
      return "unknown error"
    }

    switch reason {
    case .disabled: return "SDK is disabled"
    case .connectionError: return "connection error"
    default: return "internal error"
    }
  }

  @objc(reportActionResult:result:options:withResolver:withRejecter:)
  func reportActionResult(
    _ actionToken: String,
    result: String,
    options: [String: Any]?,
    resolve: @escaping RCTPromiseResolveBlock,
    reject: @escaping RCTPromiseRejectBlock) -> Void {
      guard let actionResult = TSActionResult(rawValue: result) else {
        reject("invalidParams", "Invalid action result: \(result)", nil)
        return
      }

      var resultOptions: AccountProtection.TSActionResultOptions?
      if let options = options {
        resultOptions = TSActionResultOptions(
          challengeType: (options["challengeType"] as? String).flatMap { TSChallengeType(rawValue: $0) },
          userId: options["userId"] as? String,
          privateUserIdentifier: options["privateUserIdentifier"] as? String
        )
      }

      runBlockOnMain { [weak self] in
        TSAccountProtection.reportActionResult(
          actionToken: actionToken,
          result: actionResult,
          options: resultOptions
        ) { results in
          self?.runBlockOnMain {
            switch results {
            case .success:
              resolve(true)
            case .failure(let error):
              self?.rejectWithError(error, reject: reject)
            }
          }
        }
      }
    }

  @objc(getSecuredSessionToken:withResolver:withRejecter:)
  func getSecuredSessionToken(
    _ actionType: String?,
    resolve: @escaping RCTPromiseResolveBlock,
    reject: @escaping RCTPromiseRejectBlock) -> Void {
      runBlockOnMain { [weak self] in
        TSAccountProtection.getSecuredSessionToken(actionType: actionType) { results in
          self?.runBlockOnMain {
            switch results {
            case .success(let token):
              resolve(token)
            case .failure(let error):
              self?.rejectWithError(error, reject: reject)
            }
          }
        }
      }
    }

  private func rejectWithError(_ error: TransmitSecurityAccountProtectionError, reject: RCTPromiseRejectBlock) {
    switch error {
    case .disabled:
      reject("disabled", "SDK is disabled", nil)
    case .connectionError:
      reject("connectionError", "Connection error occurred", nil)
    case .internalError:
      reject("internalError", "Internal error occurred", nil)
    case .notSupportedActionError:
      reject("notSupportedActionError", "Action not supported", nil)
    case .initializationError:
      reject("initializationError", "SDK not initialized", nil)
    @unknown default:
      reject("unknown", "Unknown error occurred", nil)
    }
  }
    
  @objc(setAuthenticatedUser:options:withResolver:withRejecter:)
  func setAuthenticatedUser(userId: String, options: [String: Any]? = nil, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    guard !userId.isEmpty else {
      reject("Invalid params provided to setAuthenticatedUser", nil, nil)
      return
    }
    
    runBlockOnMain {
      TSAccountProtection.setAuthenticatedUser(userId, options: options)
      resolve(true)
    }
  }
    
  @objc(triggerAction:options:locationConfig:customAttributes:withResolver:withRejecter:)
  func triggerAction(
    action: String,
    options: [String: Any]? = nil,
    locationConfig: [String: Any]? = nil,
    customAttributes: [String: Any]? = nil,
    resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    
    runBlockOnMain { [weak self] in
      
      var transactionOptions: AccountProtection.TSActionEventOptions? = nil
      if let options = options {
        transactionOptions = self?.convertTransactionOptions(options)
        if transactionOptions == nil {
          reject("Invalid options provided to triggerAction", nil, nil)
          return
        }
      }
      
      var nativeLocationConfig: AccountProtection.TSLocationConfig?
      
      if let locationConfig = locationConfig,
         let mode = locationConfig["mode"] as? String {
        
        let validFor = locationConfig["validFor"] as? Int ?? 300
        
        switch mode {
        case "disabled": nativeLocationConfig = .init(mode: .disabled)
        case "default": nativeLocationConfig = .init(mode: .default)
        case "forceCurrent": nativeLocationConfig = .init(mode: .forceCurrent)
        case "forceLastKnown": nativeLocationConfig = .init(mode: .forceLastKnown)
        case "lastKnown": nativeLocationConfig = .init(mode: .lastKnown(validFor: validFor))
        default: nativeLocationConfig = .init(mode: .default)
        }
      }
      
      TSAccountProtection.triggerAction(
        action,
        customAttributes: customAttributes,
        options: transactionOptions,
        locationConfig: nativeLocationConfig
      ) { results in
          self?.runBlockOnMain {
            switch results {
            case .success(let response):
              let actionToken: String = response.actionToken
              resolve(["success": true, "actionToken": actionToken])
            case .failure(let error):
              switch error {
              case .disabled:
                reject("disabled", nil, nil)
              case .connectionError:
                reject("connectionError", nil, nil)
              case .internalError:
                reject("internalError", nil, nil)
              case .notSupportedActionError:
                reject("notSupportedActionError", nil, nil)
              case .initializationError:
                reject("initializationError", nil, nil)
              @unknown default:
                reject("unknown", nil, nil)
              }
            }
          }
        }
    }
  }
    
    @objc(clearUser:withRejecter:)
    func clearUser(
        _ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
            runBlockOnMain {
                TSAccountProtection.clearUser()
                resolve(true)
            }
        }
    
    @objc(getSessionToken:withRejecter:)
    func getSessionToken(
        _ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
            runBlockOnMain {
                TSAccountProtection.getSessionToken { [weak self] results in
                  guard let self = self else {
                    reject("InternalError", "Self deallocated", nil)
                    return
                  }
                  
                  self.runBlockOnMain {
                        switch results {
                        case .success(let sessionToken):
                            resolve(sessionToken)
                        case .failure(let error):
                            switch error {
                            case .disabled:
                                reject("disabled", "SDK is disabled", nil)
                            case .connectionError:
                                reject("connectionError", "Connection error occurred", nil)
                            case .internalError:
                                reject("internalError", "Internal error occurred", nil)
                            case .notSupportedActionError:
                                reject("notSupportedActionError", "Action not supported", nil)
                            case .initializationError:
                                reject("initializationError", "SDK not initialized", nil)
                            @unknown default:
                                reject("unknown", "Unknown error occurred", nil)
                            }
                        }
                    }
                }
            }
        }
  
  @objc(setLogLevel:withResolver:withRejecter:)
  func setLogLevel(_ logIsEnabled: Bool,
                   resolve: @escaping RCTPromiseResolveBlock,
                   rejecter: @escaping RCTPromiseRejectBlock) -> Void {
    runBlockOnMain {
      TSAccountProtection.setLogLevel(logIsEnabled ? .debug : .off)
      resolve(true)
    }
  }
  
  @objc(logPageLoad:withResolver:withRejecter:)
  func logPageLoad(_ pageName: String,
                   resolve: @escaping RCTPromiseResolveBlock,
                   reject: @escaping RCTPromiseRejectBlock) -> Void {
    runBlockOnMain {
      do {
        try TSAccountProtection.logPageLoad(pageName)
        resolve(true)
      } catch {
        reject("logPageLoad Error", error.localizedDescription, nil)
      }
    }
  }
    
    // MARK: - Helpers
    
    private func convertTransactionOptions(_ options: [String: Any]) -> AccountProtection.TSActionEventOptions? {
        guard doMandatoryOptionsExist(options) else { return nil }
        
        let correlationId = options["correlationId"] as? String
        let claimUserId = options["claimUserId"] as? String
        let claimedUserId = options["claimedUserId"] as? String
        let claimedUserIdTypeString = options["claimedUserIdType"] as? String
        let referenceUserId = options["referenceUserId"] as? String
        let transactionData = convertTransactionDataFromOptions(options)
        
        var claimedUserIdType: AccountProtection.TSClaimedUserIdType?
        if let typeString = claimedUserIdTypeString {
            claimedUserIdType = convertStringToClaimedUserIdType(typeString)
        }
        
        // claimUserId is now deprecated, if the new `claimedUserId` is not provided, fallback to `claimUserId`
        let finalClaimedUserId = claimedUserId ?? claimUserId
        
        let options = TSActionEventOptions(
            correlationId: correlationId,
            claimedUserId: finalClaimedUserId,
            referenceUserId: referenceUserId,
            transactionData: transactionData,
            claimedUserIdType: claimedUserIdType
        )
        
        return options
    }
    
    private func convertStringToClaimedUserIdType(_ typeString: String) -> AccountProtection.TSClaimedUserIdType? {
        switch typeString {
        case "email": return .email
        case "username": return .username
        case "phone_number": return .phoneNumber
        case "account_id": return .accountId
        case "ssn": return .ssn
        case "national_id": return .nationalId
        case "passport_number": return .passportNumber
        case "drivers_license_number": return .driversLicenseNumber
        case "other": return .other
        default: return nil
        }
    }
    
    private func doMandatoryOptionsExist(_ options: [String: Any]) -> Bool {
        guard let data = options["transactionData"] as? [String: Any] else {
            return true // the entire object is really optional
        }
        
        let amount = data["amount"] as? Double
        let currency = data["currency"] as? String
        
        return amount != nil && currency != nil // the only two mandatory items
    }
    
    private func convertTransactionDataFromOptions(_ options: [String: Any]) -> TSTransactionData? {
        guard let data = options["transactionData"] as? [String: Any] else {
            return nil
        }
        
        guard let amount = data["amount"] as? Double,
              let currency = data["currency"] as? String else {
            return nil
        }
        
        let reason = data["reason"] as? String
        let transactionDate = data["transactionDate"] as? Int
        
        var payer: TSTransactionData.Payer?
        var payee: TSTransactionData.Payee?
        
        if let payerData = data["payer"] as? [String: String] {
            payer = TSTransactionData.Payer(
                name: payerData["name"],
                branchIdentifier: payerData["branchIdentifier"],
                accountNumber: payerData["accountNumber"]
            )
        }
        
        if let payeeData = data["payee"] as? [String: String] {
            payee = TSTransactionData.Payee(
                name: payeeData["name"],
                bankIdentifier: payeeData["bankIdentifier"],
                branchIdentifier: payeeData["branchIdentifier"],
                accountNumber: payeeData["accountNumber"]
            )
        }

        return TSTransactionData(
            amount: amount,
            currency: currency,
            reason: reason,
            transactionDate: (transactionDate != nil) ? Int64(transactionDate!) : nil,
            payer: payer,
            payee: payee
        )
    }
    
    // MARK: - Threading
    
    private func runBlockOnMain(_ block: @escaping () -> Void) {
        DispatchQueue.main.async {
            block()
        }
    }
}
