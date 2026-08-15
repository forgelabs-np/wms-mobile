import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Single entry point for all secure storage reads/writes (auth tokens,
/// cached session). Backed by [FlutterSecureStorage] (Keychain on iOS,
/// EncryptedSharedPreferences on Android).
///
/// Kept behind a thin class so tests can substitute an in-memory fake.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> clearAll() => _storage.deleteAll();
}
