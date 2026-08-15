/// Base class for all app exceptions. Every exception carries a message that
/// is safe to show to the user.
class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;

  /// Optional machine-readable code from the backend (e.g. `INVALID_OTP`).
  final String? code;

  @override
  String toString() => 'AppException(${code ?? 'unknown'}): $message';
}

/// Raised when the backend rejects a request (4xx/5xx or a business error
/// returned in the response envelope).
class ApiException extends AppException {
  const ApiException(super.message, {super.code, this.statusCode});

  final int? statusCode;

  @override
  String toString() =>
      'ApiException(${statusCode ?? '-'}/${code ?? 'unknown'}): $message';
}

/// Raised when the request never reached the server or the connection failed
/// (timeout, no network, DNS failure).
class NetworkException extends AppException {
  const NetworkException(super.message, {this.cause});

  final Object? cause;

  @override
  String toString() => 'NetworkException: $message';
}
