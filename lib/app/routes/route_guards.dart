import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_state.dart';

/// Redirect rules applied on every navigation.
///
/// | State          | Visiting /permissions, /home  | Visiting /login, /register, /otp |
/// |----------------|-------------------------------|----------------------------------|
/// | Authenticated  | allow                         | → /home                          |
/// | Not auth'd     | → /login                      | allow                            |
///
/// `/onboarding` is always public.
class AuthRouteGuard {
  const AuthRouteGuard._();

  static const _authRequired = {'/permissions', '/home'};
  static const _authFlow = {'/login', '/register', '/otp'};

  static String? redirect(
    BuildContext context,
    GoRouterState state,
    AuthState authState,
  ) {
    final location = state.matchedLocation;
    final authenticated = authState is AuthAuthenticated;

    if (authenticated) {
      if (_authFlow.contains(location)) return '/home';
      return null;
    }

    if (_authRequired.contains(location)) return '/login';
    return null;
  }
}
