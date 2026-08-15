import 'package:dio/dio.dart';

import '../../app/config/env_config.dart';
import '../errors/exceptions.dart';
import '../services/secure_storage_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/refresh_interceptor.dart';

/// Builds the shared [Dio] instance used for all API calls and maps
/// [DioException]s into typed [AppException]s.
class DioClient {
  DioClient._();

  static Dio create(SecureStorageService secureStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: const {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(AuthInterceptor(secureStorage));
    dio.interceptors.add(RefreshInterceptor(secureStorage));

    return dio;
  }

  /// Converts a raw [DioException] into a typed [AppException] that the UI
  /// can present directly.
  static AppException toAppException(DioException error) {
    final response = error.response;
    final body = response?.data;
    final status = response?.statusCode;

    String? message;
    String? code;
    if (body is Map<String, dynamic>) {
      final msg = body['message'];
      if (msg is String && msg.isNotEmpty) message = msg;
      final err = body['error'];
      if (err is String) {
        code = err;
      } else if (err is Map<String, dynamic>) {
        final innerMsg = err['message'];
        if (innerMsg is String && innerMsg.isNotEmpty) message = innerMsg;
        final innerCode = err['code'];
        if (innerCode is String) code = innerCode;
      }
    }

    final isNetworkFailure =
        error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout ||
            error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.badCertificate ||
            (error.type == DioExceptionType.unknown && status == null);

    if (isNetworkFailure) {
      return NetworkException(
        message ?? 'Unable to reach the server. Check your connection.',
        cause: error,
      );
    }

    return ApiException(
      message ?? 'Something went wrong. Please try again.',
      code: code,
      statusCode: status,
    );
  }
}
