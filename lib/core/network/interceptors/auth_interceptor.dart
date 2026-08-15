import 'package:dio/dio.dart';

import '../../../app/config/app_constants.dart';
import '../../services/secure_storage_service.dart';

/// Attaches the stored access token to every request as
/// `Authorization: Bearer <token>` when a session exists.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secureStorage);

  final SecureStorageService _secureStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(AppConstants.storageAccessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
