import { NativeModules, Platform } from 'react-native';

const LINKING_ERROR =
  `The package 'react-native-ts-accountprotection' doesn't seem to be linked. Make sure: \n\n` +
  Platform.select({ ios: "- You have run 'pod install'\n", default: '' }) +
  '- You rebuilt the app after installing the package\n' +
  '- You are not using Expo Go\n';

const TsAccountprotection = NativeModules.TsAccountprotection
  ? NativeModules.TsAccountprotection
  : new Proxy(
      {},
      {
        get() {
          throw new Error(LINKING_ERROR);
        },
      }
    );

// Type definitions
export interface TSPayer {
  name?: string;
  branchIdentifier?: string;
  accountNumber?: string;
}

export interface TSPayee {
  name?: string;
  bankIdentifier?: string;
  branchIdentifier?: string;
  accountNumber?: string;
}

export interface TSTransactionData {
  amount: number;
  currency: string;
  reason?: string;
  transactionDate?: number;
  payer?: TSPayer;
  payee?: TSPayee;
}

export interface TSActionEventOptions {
  correlationId?: string;
  /** @deprecated Use claimedUserId instead */
  claimUserId?: string;
  claimedUserId?: string;
  claimedUserIdType?: TSClaimedUserIdType;
  referenceUserId?: string;
  transactionData?: TSTransactionData;
}

export interface TSSetActionResponse {
  success: boolean;
  actionToken: string;
  error: string;
}

export enum TSAction {
  login = 'login',
  register = 'register',
  transaction = 'transaction',
  checkout = 'checkout',
  password_reset = 'password_reset',
  logout = 'logout',
  account_details_change = 'account_details_change',
  account_auth_change = 'account_auth_change',
  withdraw = 'withdraw',
  credits_change = 'credits_change',
}

export enum TSClaimedUserIdType {
  email = 'email',
  username = 'username',
  phoneNumber = 'phone_number',
  accountId = 'account_id',
  ssn = 'ssn',
  nationalId = 'national_id',
  passportNumber = 'passport_number',
  driversLicenseNumber = 'drivers_license_number',
  other = 'other',
}

export interface TSLocationConfig {
  mode:
    | 'disabled'
    | 'default'
    | 'forceCurrent'
    | 'forceLastKnown'
    | 'lastKnown';
  validFor?: number | null | undefined; // return last-known only if it is not older than `validFor` minutes.
}

export interface TSNetworkSettings {
  /** Custom User-Agent header for SDK network requests. */
  userAgent?: string;
}

export interface TSInitSDKConfiguration {
  enableTrackingBehavioralData?: boolean;
  enableLocationEvents?: boolean;
  /** iOS only. */
  networkSettings?: TSNetworkSettings;
}

export enum TSActionResult {
  success = 'success',
  failure = 'failure',
  incomplete = 'incomplete',
}

export enum TSChallengeType {
  smsOtp = 'sms_otp',
  emailOtp = 'email_otp',
  totp = 'totp',
  pushOtp = 'push_otp',
  voiceOtp = 'voice_otp',
  idv = 'idv',
  captcha = 'captcha',
  password = 'password',
  passkey = 'passkey',
}

export interface TSActionResultOptions {
  challengeType?: TSChallengeType;
  userId?: string;
  privateUserIdentifier?: string;
}

export interface TSAuthenticatedUserOptions {
  [key: string]: any;
}

// SDK Functions - Direct exports of the native module methods
export function initializeSDKIOS(): Promise<boolean> {
  return TsAccountprotection.initializeSDKIOS();
}

export function initializeIOS(
  clientId: string,
  baseUrl: string,
  configuration?: TSInitSDKConfiguration | null,
  userId?: string | null
): Promise<boolean> {
  return TsAccountprotection.initializeIOS(
    clientId,
    baseUrl,
    configuration,
    userId
  );
}

export function setAuthenticatedUser(
  userId: string,
  options?: TSAuthenticatedUserOptions
): Promise<boolean> {
  return TsAccountprotection.setAuthenticatedUser(userId, options);
}

export function triggerAction(
  action: string,
  options?: TSActionEventOptions,
  locationConfig?: TSLocationConfig,
  customAttributes?: { [key: string]: any }
): Promise<TSSetActionResponse> {
  return TsAccountprotection.triggerAction(
    action,
    options,
    locationConfig,
    customAttributes
  );
}

/**
 * Reports the outcome of an action previously sent with `triggerAction`.
 * @param actionToken The `actionToken` returned by `triggerAction`.
 */
export function reportActionResult(
  actionToken: string,
  result: TSActionResult,
  options?: TSActionResultOptions
): Promise<boolean> {
  return TsAccountprotection.reportActionResult(actionToken, result, options);
}

export function clearUser(): Promise<boolean> {
  return TsAccountprotection.clearUser();
}

export function getSessionToken(): Promise<string> {
  return TsAccountprotection.getSessionToken();
}

/**
 * Returns the session token as a device-signed JWT.
 * @param actionType Optional action type to bind the token to.
 */
export function getSecuredSessionToken(actionType?: string): Promise<string> {
  return TsAccountprotection.getSecuredSessionToken(actionType ?? null);
}

export function setLogLevel(isLogEnabled: boolean): Promise<boolean> {
  return TsAccountprotection.setLogLevel(isLogEnabled);
}

export function logPageLoad(pageName: string): Promise<boolean> {
  return TsAccountprotection.logPageLoad(pageName);
}
