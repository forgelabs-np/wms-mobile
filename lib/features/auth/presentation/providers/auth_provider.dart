import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../data/datasources/auth_local_source.dart';
import '../../data/datasources/auth_remote_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Secure storage (single entry point for tokens/session).
final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

/// Shared Dio instance for all API calls.
final dioProvider = Provider<Dio>(
  (ref) => DioClient.create(ref.watch(secureStorageServiceProvider)),
);

final authRemoteSourceProvider = Provider<AuthRemoteSource>(
  (ref) => AuthRemoteSource(ref.watch(dioProvider)),
);

final authLocalSourceProvider = Provider<AuthLocalSource>(
  (ref) => AuthLocalSource(ref.watch(secureStorageServiceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    remoteSource: ref.watch(authRemoteSourceProvider),
    localSource: ref.watch(authLocalSourceProvider),
  ),
);

/// Current authentication state, driven by [AuthNotifier].
final authStateProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Data captured at registration time, kept so the OTP screen can resend the
/// code (the backend has no dedicated resend endpoint — re-submitting the
/// registration triggers a new OTP).
typedef _PendingRegistration = ({
  String fullName,
  String email,
  String phoneNumber,
  String password,
  int municipalityId,
  int wardId,
});

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  _PendingRegistration? _pendingRegistration;

  @override
  AuthState build() => const AuthUnknown();

  /// Restores a stored session (auto-login). Called once at app startup.
  Future<void> initialize() async {
    try {
      final session = await _repository.getCachedSession();
      state = session != null
          ? AuthAuthenticated(session)
          : const AuthUnauthenticated();
    } catch (_) {
      state = const AuthUnauthenticated();
    }
  }

  /// Registers a new account. On success the backend sends an OTP — the
  /// caller navigates to the OTP screen.
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required int municipalityId,
    required int wardId,
  }) async {
    await _repository.register(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      municipalityId: municipalityId,
      wardId: wardId,
    );
    _pendingRegistration = (
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      municipalityId: municipalityId,
      wardId: wardId,
    );
  }

  /// Re-submits the pending registration to trigger a fresh OTP.
  Future<void> resendOtp() async {
    final pending = _pendingRegistration;
    if (pending == null) {
      throw const AppException('No pending registration. Please register again.');
    }
    await _repository.register(
      fullName: pending.fullName,
      email: pending.email,
      phoneNumber: pending.phoneNumber,
      password: pending.password,
      municipalityId: pending.municipalityId,
      wardId: pending.wardId,
    );
  }

  /// Verifies the OTP and activates the account → authenticated.
  Future<void> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final session = await _repository.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
    );
    _pendingRegistration = null;
    state = AuthAuthenticated(session);
  }

  /// Logs in with phone number + password → authenticated.
  Future<void> login({
    required String phoneNumber,
    required String password,
  }) async {
    final session = await _repository.login(
      phoneNumber: phoneNumber,
      password: password,
    );
    state = AuthAuthenticated(session);
  }

  /// Clears the local session → unauthenticated.
  Future<void> logout() async {
    await _repository.logout();
    state = const AuthUnauthenticated();
  }
}
