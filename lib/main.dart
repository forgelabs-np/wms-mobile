import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore any stored session (auto-login) before the first frame so the
  // router's redirect rules can send the user straight to home.
  final container = ProviderContainer();
  await container.read(authStateProvider.notifier).initialize();

  runApp(
    UncontrolledProviderScope(container: container, child: const WMSApp()),
  );
}
