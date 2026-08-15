/// Central API path constants (docs/auth-endpoints).
abstract final class ApiEndpoints {
  static const String _authBase = '/api/v1/auth';

  /// Register a new user — sends an OTP to the phone. No auth required.
  static const String register = '$_authBase/register';

  /// Verify the OTP and activate the account. Returns tokens. No auth required.
  static const String otpVerify = '$_authBase/otp/verify';

  /// Login with phone number + password. Returns tokens. No auth required.
  static const String loginPhone = '$_authBase/login/phone';
}
