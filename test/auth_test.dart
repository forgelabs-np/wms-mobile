import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wms_mobile/core/services/secure_storage_service.dart';
import 'package:wms_mobile/features/auth/data/datasources/auth_local_source.dart';
import 'package:wms_mobile/features/auth/data/datasources/auth_remote_source.dart';
import 'package:wms_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:wms_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:wms_mobile/features/auth/domain/entities/auth_user.dart';

/// In-memory [SecureStorageService] so tests never touch platform channels.
class _MemoryStorage extends SecureStorageService {
  final Map<String, String> _store = {};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async => _store[key] = value;

  @override
  Future<void> delete(String key) async => _store.remove(key);

  @override
  Future<void> clearAll() async => _store.clear();
}

/// Remote source that returns canned sessions without real HTTP calls.
class _FakeRemoteSource extends AuthRemoteSource {
  _FakeRemoteSource() : super(Dio());

  AuthSession session =
      AuthSession.fromJson(_sampleLoginData(_sampleAccessToken));
  int registerCalls = 0;
  int verifyCalls = 0;
  int loginCalls = 0;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required int municipalityId,
    required int wardId,
  }) async {
    registerCalls++;
  }

  @override
  Future<AuthSession> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    verifyCalls++;
    return session;
  }

  @override
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    loginCalls++;
    return session;
  }
}

const _sampleAccessToken =
    'eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJ1c2VyQG1haWwuY29tIiwidXNlcklkIjo5LCJlbWFpbCI6InVzZXJAbWFpbC5jb20iLCJmdWxsTmFtZSI6IlJhYmluIFB5YWt1cmVsIiwicm9sZUNvZGUiOiJDSVRJWkVOIiwidXNlclR5cGUiOiJDSVRJWkVOIiwibXVuaWNpcGFsaXR5SWQiOjEsIndhcmRJZCI6MSwiaWF0IjoxLCJleHAiOjk5OTk5OTk5OTl9.fakesig';

Map<String, dynamic> _sampleLoginData(String accessToken) => {
      'status': 'SUCCESS',
      'accessToken': accessToken,
      'refreshToken': 'refresh-token-123',
      'tokenType': 'Bearer',
      'expiresIn': 900000,
      'userType': 'CITIZEN',
    };

void main() {
  group('AuthUser.fromJwt', () {
    test('decodes user profile from access-token claims', () {
      final user = AuthUser.fromJwt(_sampleAccessToken);

      expect(user.userId, 9);
      expect(user.email, 'user@mail.com');
      expect(user.fullName, 'Rabin Pyakurel');
      expect(user.roleCode, 'CITIZEN');
      expect(user.userType, 'CITIZEN');
      expect(user.municipalityId, 1);
      expect(user.wardId, 1);
    });

    test('returns empty user for an undecodable token', () {
      final user = AuthUser.fromJwt('not-a-jwt');
      expect(user.userId, isNull);
      expect(user.fullName, isNull);
    });
  });

  group('AuthSession', () {
    test('parses the login/OTP-verify response data (docs/auth-endpoints)', () {
      final session = AuthSession.fromJson(_sampleLoginData(_sampleAccessToken));

      expect(session.accessToken, _sampleAccessToken);
      expect(session.refreshToken, 'refresh-token-123');
      expect(session.tokenType, 'Bearer');
      expect(session.expiresIn, const Duration(milliseconds: 900000));
      expect(session.userType, 'CITIZEN');
      expect(session.isExpired, isFalse);
      expect(session.user.fullName, 'Rabin Pyakurel');
    });

    test('storage JSON round-trips all fields', () {
      final session = AuthSession.fromJson(_sampleLoginData(_sampleAccessToken));

      final restored = AuthSession.fromStorageJson(session.toStorageJson());

      expect(restored.accessToken, session.accessToken);
      expect(restored.refreshToken, session.refreshToken);
      expect(restored.tokenType, session.tokenType);
      expect(restored.expiresIn, session.expiresIn);
      expect(restored.userType, session.userType);
      expect(restored.expiresAt, session.expiresAt);
      expect(restored.user.fullName, session.user.fullName);
    });
  });

  group('AuthRepositoryImpl', () {
    late _MemoryStorage storage;
    late _FakeRemoteSource remote;
    late AuthRepositoryImpl repository;

    setUp(() {
      storage = _MemoryStorage();
      remote = _FakeRemoteSource();
      repository = AuthRepositoryImpl(
        remoteSource: remote,
        localSource: AuthLocalSource(storage),
      );
    });

    test('verifyOtp persists the session', () async {
      await repository.verifyOtp(phoneNumber: '9814312349', otp: '123456');

      final cached = await repository.getCachedSession();
      expect(cached, isNotNull);
      expect(cached!.accessToken, _sampleAccessToken);
      expect(remote.verifyCalls, 1);
    });

    test('login persists the session', () async {
      await repository.login(phoneNumber: '9814312349', password: 'secret');

      final cached = await repository.getCachedSession();
      expect(cached, isNotNull);
      expect(remote.loginCalls, 1);
    });

    test('register does not persist a session', () async {
      await repository.register(
        fullName: 'Rabin Pyakurel',
        email: 'user@mail.com',
        phoneNumber: '9814312349',
        password: 'secret123',
        municipalityId: 1,
        wardId: 1,
      );

      expect(remote.registerCalls, 1);
      expect(await repository.getCachedSession(), isNull);
    });

    test('logout clears the cached session', () async {
      await repository.login(phoneNumber: '9814312349', password: 'secret');
      expect(await repository.getCachedSession(), isNotNull);

      await repository.logout();

      expect(await repository.getCachedSession(), isNull);
    });

    test('getCachedSession returns null for an expired session', () async {
      // Save a session that already expired.
      final expired = AuthSession(
        accessToken: _sampleAccessToken,
        refreshToken: 'refresh-token-123',
        tokenType: 'Bearer',
        expiresIn: const Duration(seconds: 1),
        userType: 'CITIZEN',
        issuedAt: DateTime.now().subtract(const Duration(minutes: 2)),
        expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
        user: AuthUser.fromJwt(_sampleAccessToken),
      );
      await repository.login(phoneNumber: 'x', password: 'x');
      storage.write('wms.auth.session', jsonEncode(expired.toStorageJson()));

      expect(await repository.getCachedSession(), isNull);
    });
  });
}
