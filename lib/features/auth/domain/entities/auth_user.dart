import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Authenticated user profile.
///
/// The login/OTP-verify responses only return tokens + `userType`; the rest of
/// the profile is decoded from the JWT access-token claims (the payload
/// contains `userId`, `email`, `fullName`, `roleCode`, `municipalityId`,
/// `wardId`, `permissions`).
class AuthUser extends Equatable {
  const AuthUser({
    this.userId,
    this.email,
    this.fullName,
    this.roleCode = '',
    this.userType = '',
    this.municipalityId,
    this.wardId,
    this.permissions = const <String>[],
  });

  final int? userId;
  final String? email;
  final String? fullName;
  final String roleCode;
  final String userType;
  final int? municipalityId;
  final int? wardId;
  final List<String> permissions;

  /// Builds a user from the access token's JWT payload. Returns an empty
  /// user (all fields null/default) when the token can't be decoded.
  factory AuthUser.fromJwt(String accessToken) {
    final payload = _decodeJwtPayload(accessToken);
    if (payload == null) return const AuthUser();
    return AuthUser(
      userId: (payload['userId'] as num?)?.toInt(),
      email: payload['email'] as String?,
      fullName: payload['fullName'] as String?,
      roleCode: payload['roleCode'] as String? ?? '',
      userType: payload['userType'] as String? ?? '',
      municipalityId: (payload['municipalityId'] as num?)?.toInt(),
      wardId: (payload['wardId'] as num?)?.toInt(),
      permissions:
          (payload['permissions'] as List?)?.whereType<String>().toList() ??
              const <String>[],
    );
  }

  /// Decodes the (unverified) claims section of a JWT — enough for display
  /// purposes; the backend remains the source of truth for authorization.
  static Map<String, dynamic>? _decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return null;
    try {
      final decoded = base64Url.decode(base64Url.normalize(parts[1]));
      final json = jsonDecode(utf8.decode(decoded));
      return json is Map<String, dynamic> ? json : null;
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props =>
      [userId, email, fullName, roleCode, userType, municipalityId, wardId, permissions];
}
