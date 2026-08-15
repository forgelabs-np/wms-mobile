import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wms_mobile/app/app.dart';
import 'package:wms_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:wms_mobile/features/auth/presentation/screens/register_screen.dart';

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
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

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
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Municipality'), findsOneWidget);
    expect(find.text('Ward Number'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
