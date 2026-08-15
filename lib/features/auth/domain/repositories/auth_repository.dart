import '../entities/auth_session.dart';

/// Contract for everything authentication-related. Implementations combine
/// the remote backend (Dio) with local secure storage.
abstract class AuthRepository {
  /// Registers a new user. The backend sends an OTP to the phone; the account
  /// is activated once [verifyOtp] succeeds. Throws [AppException] on failure.
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required int municipalityId,
    required int wardId,
  });

  /// Verifies the OTP sent during registration and activates the account.
  /// On success the returned session is persisted locally.
  Future<AuthSession> verifyOtp({
    required String phoneNumber,
    required String otp,
  });

  /// Logs in an existing user with phone number + password. On success the
  /// returned session is persisted locally.
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  });

  /// Returns the locally persisted session if it exists and is still valid,
  /// otherwise null. Used for auto-login on app start.
  Future<AuthSession?> getCachedSession();

  /// Clears the locally persisted session (logout).
  Future<void> logout();
}
