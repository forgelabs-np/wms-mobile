import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_source.dart';
import '../datasources/auth_remote_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteSource,
    required this._localSource,
  });

  final AuthRemoteSource _remoteSource;
  final AuthLocalSource _localSource;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required int municipalityId,
    required int wardId,
  }) {
    return _remoteSource.register(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      municipalityId: municipalityId,
      wardId: wardId,
    );
  }

  @override
  Future<AuthSession> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final session = await _remoteSource.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
    );
    await _localSource.saveSession(session);
    return session;
  }

  @override
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    final session = await _remoteSource.login(
      phoneNumber: phoneNumber,
      password: password,
    );
    await _localSource.saveSession(session);
    return session;
  }

  @override
  Future<AuthSession?> getCachedSession() async {
    final session = await _localSource.readSession();
    if (session == null) return null;
    if (session.isExpired) {
      await _localSource.clear();
      return null;
    }
    return session;
  }

  @override
  Future<void> logout() => _localSource.clear();
}
