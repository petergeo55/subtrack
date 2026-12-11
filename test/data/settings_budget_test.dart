import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/src/data/repositories/settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AppSettings base() => const AppSettings(
    themeMode: ThemeMode.system,
    displayCurrency: 'USD',
    defaultReminderDays: [3],
    defaultRemindSameDay: true,
    firstDayOfMonth: 1,
    localeOverride: null,
    onboardingDone: true,
  );

  Future<SettingsRepository> repo() async {
    SharedPreferences.setMockInitialValues({});
    return SettingsRepository(await SharedPreferences.getInstance());
  }

  test('budget + monthly-summary round-trip through the backup map', () async {
    final r = await repo();
    final restored = r.applyBackup(base(), {
      'monthlyBudgetMinor': 50000,
      'monthlySummaryEnabled': false,
    });
    expect(restored.monthlyBudgetMinor, 50000);
    expect(restored.monthlySummaryEnabled, isFalse);
  });

  test(
    'hostile budget values are rejected and keep the current value',
    () async {
      final r = await repo();
      final start = base().copyWith(monthlyBudgetMinor: 1000);
      for (final bad in <Object>[-1, 9999999999, 'lots', 1.5, true]) {
        final restored = r.applyBackup(start, {'monthlyBudgetMinor': bad});
        expect(restored.monthlyBudgetMinor, 1000, reason: 'rejected: $bad');
      }
    },
  );

  test('budget survives a save/load prefs cycle', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final r = SettingsRepository(prefs);
    await r.save(base().copyWith(monthlyBudgetMinor: 12345));
    expect(r.load(deviceCurrency: 'USD').monthlyBudgetMinor, 12345);
  });
}
