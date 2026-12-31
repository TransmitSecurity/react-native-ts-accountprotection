"use strict";

Object.defineProperty(exports, "__esModule", {
  value: true
});
exports.TSClaimedUserIdType = exports.TSChallengeType = exports.TSActionResult = exports.TSAction = void 0;
exports.clearUser = clearUser;
exports.getSecuredSessionToken = getSecuredSessionToken;
exports.getSessionToken = getSessionToken;
exports.initializeIOS = initializeIOS;
exports.initializeSDKIOS = initializeSDKIOS;
exports.logPageLoad = logPageLoad;
exports.reportActionResult = reportActionResult;
exports.setAuthenticatedUser = setAuthenticatedUser;
exports.setLogLevel = setLogLevel;
exports.triggerAction = triggerAction;
var _reactNative = require("react-native");
const LINKING_ERROR = `The package 'react-native-ts-accountprotection' doesn't seem to be linked. Make sure: \n\n` + _reactNative.Platform.select({
  ios: "- You have run 'pod install'\n",
  default: ''
}) + '- You rebuilt the app after installing the package\n' + '- You are not using Expo Go\n';
const TsAccountprotection = _reactNative.NativeModules.TsAccountprotection ? _reactNative.NativeModules.TsAccountprotection : new Proxy({}, {
  get() {
    throw new Error(LINKING_ERROR);
  }
});

// Type definitions
let TSAction = exports.TSAction = /*#__PURE__*/function (TSAction) {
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
let TSClaimedUserIdType = exports.TSClaimedUserIdType = /*#__PURE__*/function (TSClaimedUserIdType) {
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
let TSActionResult = exports.TSActionResult = /*#__PURE__*/function (TSActionResult) {
  TSActionResult["success"] = "success";
  TSActionResult["failure"] = "failure";
  TSActionResult["incomplete"] = "incomplete";
  return TSActionResult;
}({});
let TSChallengeType = exports.TSChallengeType = /*#__PURE__*/function (TSChallengeType) {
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
function initializeSDKIOS() {
  return TsAccountprotection.initializeSDKIOS();
}
function initializeIOS(clientId, baseUrl, configuration, userId) {
  return TsAccountprotection.initializeIOS(clientId, baseUrl, configuration, userId);
}
function setAuthenticatedUser(userId, options) {
  return TsAccountprotection.setAuthenticatedUser(userId, options);
}
function triggerAction(action, options, locationConfig, customAttributes) {
  return TsAccountprotection.triggerAction(action, options, locationConfig, customAttributes);
}

/**
 * Reports the outcome of an action previously sent with `triggerAction`.
 * @param actionToken The `actionToken` returned by `triggerAction`.
 */
function reportActionResult(actionToken, result, options) {
  return TsAccountprotection.reportActionResult(actionToken, result, options);
}
function clearUser() {
  return TsAccountprotection.clearUser();
}
function getSessionToken() {
  return TsAccountprotection.getSessionToken();
}

/**
 * Returns the session token as a device-signed JWT.
 * @param actionType Optional action type to bind the token to.
 */
function getSecuredSessionToken(actionType) {
  return TsAccountprotection.getSecuredSessionToken(actionType ?? null);
}
function setLogLevel(isLogEnabled) {
  return TsAccountprotection.setLogLevel(isLogEnabled);
}
function logPageLoad(pageName) {
  return TsAccountprotection.logPageLoad(pageName);
}
//# sourceMappingURL=index.js.map