import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:wms_mobile/app/app.dart';
import 'package:wms_mobile/core/services/permission_service.dart';
import 'package:wms_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:wms_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:wms_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wms_mobile/features/permissions/presentation/screens/permission_request_screen.dart';

/// Fake [PermissionService] so widget tests never touch platform channels.
class _FakePermissionService extends PermissionService {
  bool camera = false;
  bool location = false;

  @override
  Future<bool> isCameraGranted() async => camera;

  @override
  Future<bool> isLocationGranted() async => location;

  @override
  Future<bool> requestCamera() async {
    camera = true;
    return true;
  }

  @override
  Future<bool> requestLocation() async {
    location = true;
    return true;
  }
}

void main() {
  testWidgets('app boots to the onboarding screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WMSApp()));

    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('WMS Software'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Login is disabled until phone and password are valid',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    ElevatedButton loginButton() => tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Login'));

    expect(loginButton().onPressed, isNull);

    // Valid phone, no password → still disabled.
    await tester.enterText(find.byType(TextFormField).at(0), '9814312349');
    await tester.pump();
    expect(loginButton().onPressed, isNull);

    // Password too short → still disabled.
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.pump();
    expect(loginButton().onPressed, isNull);

    // Valid phone + password → enabled.
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.pump();
    expect(loginButton().onPressed, isNotNull);
  });

  testWidgets('register screen renders all auth fields', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: RegisterScreen())),
    );

    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Municipality'), findsOneWidget);
    expect(find.text('Ward Number'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('onboarding: consistent dots, Next on content slides, CTA on last',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('login page')),
        ),
        GoRoute(
          path: '/register',
          builder: (_, _) => const Scaffold(body: Text('register page')),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();

    // First slide: title, Next button, Skip, no back control.
    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    // Next advances through the content slides.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    // Last slide: CTA buttons replace Next.
    expect(find.text('Smart. Simple. Sustainable.'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);

    // Back returns to the previous slide.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('All Services In'), findsOneWidget);

    // CTA navigates to the register screen.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('register page'), findsOneWidget);
  });

  testWidgets('permission screen: Continue stays disabled until both granted',
      (tester) async {
    final service = _FakePermissionService();
    await tester.pumpWidget(
      MaterialApp(home: PermissionRequestScreen(service: service)),
    );
    await tester.pump();

    ElevatedButton continueButton() => tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Continue'));

    expect(find.text('Enable Permissions'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(continueButton().onPressed, isNull);

    // Grant camera only → still disabled.
    await tester.tap(find.widgetWithText(TextButton, 'Allow').first);
    await tester.pumpAndSettle();
    expect(continueButton().onPressed, isNull);

    // Grant location → enabled.
    await tester.tap(find.widgetWithText(TextButton, 'Allow').last);
    await tester.pumpAndSettle();
    expect(continueButton().onPressed, isNotNull);
  });
}
