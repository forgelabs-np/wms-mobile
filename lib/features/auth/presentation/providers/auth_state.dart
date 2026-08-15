import '../../domain/entities/auth_session.dart';

/// Current authentication status of the app.
sealed class AuthState {
  const AuthState();
}

/// Restoring the stored session (only during app startup).
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// No valid session — user must log in or register.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// A valid session exists.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);

  final AuthSession session;
}
