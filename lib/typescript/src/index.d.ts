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
export declare enum TSAction {
    login = "login",
    register = "register",
    transaction = "transaction",
    checkout = "checkout",
    password_reset = "password_reset",
    logout = "logout",
    account_details_change = "account_details_change",
    account_auth_change = "account_auth_change",
    withdraw = "withdraw",
    credits_change = "credits_change"
}
export declare enum TSClaimedUserIdType {
    email = "email",
    username = "username",
    phoneNumber = "phone_number",
    accountId = "account_id",
    ssn = "ssn",
    nationalId = "national_id",
    passportNumber = "passport_number",
    driversLicenseNumber = "drivers_license_number",
    other = "other"
}
export interface TSLocationConfig {
    mode: 'disabled' | 'default' | 'forceCurrent' | 'forceLastKnown' | 'lastKnown';
    validFor?: number | null | undefined;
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
export declare enum TSActionResult {
    success = "success",
    failure = "failure",
    incomplete = "incomplete"
}
export declare enum TSChallengeType {
    smsOtp = "sms_otp",
    emailOtp = "email_otp",
    totp = "totp",
    pushOtp = "push_otp",
    voiceOtp = "voice_otp",
    idv = "idv",
    captcha = "captcha",
    password = "password",
    passkey = "passkey"
}
export interface TSActionResultOptions {
    challengeType?: TSChallengeType;
    userId?: string;
    privateUserIdentifier?: string;
}
export interface TSAuthenticatedUserOptions {
    [key: string]: any;
}
export declare function initializeSDKIOS(): Promise<boolean>;
export declare function initializeIOS(clientId: string, baseUrl: string, configuration?: TSInitSDKConfiguration | null, userId?: string | null): Promise<boolean>;
export declare function setAuthenticatedUser(userId: string, options?: TSAuthenticatedUserOptions): Promise<boolean>;
export declare function triggerAction(action: string, options?: TSActionEventOptions, locationConfig?: TSLocationConfig, customAttributes?: {
    [key: string]: any;
}): Promise<TSSetActionResponse>;
/**
 * Reports the outcome of an action previously sent with `triggerAction`.
 * @param actionToken The `actionToken` returned by `triggerAction`.
 */
export declare function reportActionResult(actionToken: string, result: TSActionResult, options?: TSActionResultOptions): Promise<boolean>;
export declare function clearUser(): Promise<boolean>;
export declare function getSessionToken(): Promise<string>;
/**
 * Returns the session token as a device-signed JWT.
 * @param actionType Optional action type to bind the token to.
 */
export declare function getSecuredSessionToken(actionType?: string): Promise<string>;
export declare function setLogLevel(isLogEnabled: boolean): Promise<boolean>;
export declare function logPageLoad(pageName: string): Promise<boolean>;
//# sourceMappingURL=index.d.ts.map