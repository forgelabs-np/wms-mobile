import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// An authenticated session: tokens + expiry + the user profile.
///
/// Mirrors the `data` object returned by `/api/v1/auth/otp/verify` and
/// `/api/v1/auth/login/phone` (docs/auth-endpoints).
class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.userType,
    required this.issuedAt,
    required this.expiresAt,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;

  /// e.g. `Bearer`.
  final String tokenType;

  /// Server-declared validity of the access token (e.g. 900000 ms = 15 min).
  final Duration expiresIn;

  /// e.g. `CITIZEN`.
  final String userType;

  final DateTime issuedAt;
  final DateTime expiresAt;
  final AuthUser user;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Parses the `data` object of the OTP-verify / login responses.
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final accessToken = json['accessToken'] as String? ?? '';
    final expiresInMs = (json['expiresIn'] as num?)?.toInt() ?? 0;
    final now = DateTime.now();
    return AuthSession(
      accessToken: accessToken,
      refreshToken: json['refreshToken'] as String? ?? '',
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: Duration(milliseconds: expiresInMs),
      userType: json['userType'] as String? ?? '',
      issuedAt: now,
      expiresAt: now.add(Duration(milliseconds: expiresInMs)),
      user: AuthUser.fromJwt(accessToken),
    );
  }

  /// Serializes to the shape persisted in secure storage.
  Map<String, dynamic> toStorageJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'tokenType': tokenType,
        'expiresInMs': expiresIn.inMilliseconds,
        'userType': userType,
        'issuedAt': issuedAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
      };

  /// Restores a session previously persisted via [toStorageJson].
  factory AuthSession.fromStorageJson(Map<String, dynamic> json) {
    final accessToken = json['accessToken'] as String? ?? '';
    return AuthSession(
      accessToken: accessToken,
      refreshToken: json['refreshToken'] as String? ?? '',
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: Duration(
        milliseconds: (json['expiresInMs'] as num?)?.toInt() ?? 0,
      ),
      userType: json['userType'] as String? ?? '',
      issuedAt:
          DateTime.tryParse(json['issuedAt'] as String? ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.now(),
      user: AuthUser.fromJwt(accessToken),
    );
  }

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt];
}
