import 'dart:convert';

import '../../../../app/config/app_constants.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/auth_session.dart';

/// Persists the auth session in secure storage so the user stays logged in
/// across app restarts.
class AuthLocalSource {
  AuthLocalSource(this._secureStorage);

  final SecureStorageService _secureStorage;

  Future<void> saveSession(AuthSession session) async {
    await _secureStorage.write(
      AppConstants.storageAccessToken,
      session.accessToken,
    );
    await _secureStorage.write(
      AppConstants.storageRefreshToken,
      session.refreshToken,
    );
    await _secureStorage.write(
      AppConstants.storageSession,
      jsonEncode(session.toStorageJson()),
    );
  }

  /// Returns the persisted session, or null when none exists or it can't be
  /// parsed.
  Future<AuthSession?> readSession() async {
    final raw = await _secureStorage.read(AppConstants.storageSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return AuthSession.fromStorageJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    await _secureStorage.delete(AppConstants.storageAccessToken);
    await _secureStorage.delete(AppConstants.storageRefreshToken);
    await _secureStorage.delete(AppConstants.storageSession);
  }
}
