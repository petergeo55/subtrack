import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/core/demo_data.dart';
import 'src/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // Device-locale currency is resolved lazily by deviceCurrencyProvider —
  // reading the locale this early returns garbage on some devices.
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  // Listen for purchases even while onboarding or the app lock is visible.
  container.read(premiumServiceProvider);

  if (demoDataEnabled) {
    await seedDemoData(container.read(subscriptionRepoProvider));
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const SubtrackApp()),
  );
}
