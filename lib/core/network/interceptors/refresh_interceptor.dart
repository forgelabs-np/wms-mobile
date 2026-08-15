import 'package:dio/dio.dart';

import '../../../app/config/app_constants.dart';
import '../../services/secure_storage_service.dart';

/// Handles 401 responses. The current backend has no refresh-token endpoint
/// (docs/auth-endpoints), so an expired/invalid token simply clears the stored
/// session — the auth guard then redirects the user back to login. The
/// underlying [DioException] is propagated for typed error mapping upstream.
class RefreshInterceptor extends Interceptor {
  RefreshInterceptor(this._secureStorage);

  final SecureStorageService _secureStorage;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _secureStorage.delete(AppConstants.storageAccessToken);
      await _secureStorage.delete(AppConstants.storageRefreshToken);
      await _secureStorage.delete(AppConstants.storageSession);
    }
    handler.next(err);
  }
}
