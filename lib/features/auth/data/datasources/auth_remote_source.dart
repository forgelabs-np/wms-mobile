import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../domain/entities/auth_session.dart';

/// Backend calls for authentication. All requests are wrapped in a `data`
/// envelope and responses unwrapped from the `{success, status, message,
/// data, timestamp}` envelope described in docs/auth-endpoints.
class AuthRemoteSource {
  AuthRemoteSource(this._dio);

  final Dio _dio;

  /// POST /api/v1/auth/register — sends an OTP to the phone.
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required int municipalityId,
    required int wardId,
  }) async {
    await _post(ApiEndpoints.register, {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'password': password,
      'municipalityId': municipalityId,
      'wardId': wardId,
    });
  }

  /// POST /api/v1/auth/otp/verify — verifies the OTP and returns tokens.
  Future<AuthSession> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final data = await _post(ApiEndpoints.otpVerify, {
      'phoneNumber': phoneNumber,
      'otp': otp,
    });
    return AuthSession.fromJson(data);
  }

  /// POST /api/v1/auth/login/phone — logs in and returns tokens.
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    final data = await _post(ApiEndpoints.loginPhone, {
      'phoneNumber': phoneNumber,
      'password': password,
    });
    return AuthSession.fromJson(data);
  }

  /// POSTs `{'data': payload}` and returns the unwrapped `data` object from
  /// the response envelope. Throws [AppException] on failure.
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response =
          await _dio.post<Map<String, dynamic>>(path, data: {'data': payload});
      final body = response.data ?? const <String, dynamic>{};

      final status = body['status'];
      final statusCode = status is num ? status.toInt() : response.statusCode;
      if (body['success'] == false || (statusCode ?? 0) >= 400) {
        final message = body['message'];
        throw ApiException(
          message is String && message.isNotEmpty
              ? message
              : 'Request failed. Please try again.',
          statusCode: statusCode,
        );
      }

      final data = body['data'];
      if (data is Map<String, dynamic>) return data;
      return const <String, dynamic>{};
    } on DioException catch (error) {
      throw DioClient.toAppException(error);
    }
  }
}
