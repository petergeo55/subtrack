import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/presentation/subscriptions/add_edit_screen.dart';
import 'package:subtrack/src/providers.dart';

/// The edit form used to render only the 1/3/7 preset chips. A subscription
/// carrying a Premium custom offset (or one restored from a backup) kept
/// firing that reminder with nothing on screen to explain or remove it.
Future<Widget> _harness(Subscription existing) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: AddEditScreen(existing: existing),
    ),
  );
}

Subscription subWithReminders(List<int> days) => Subscription(
  id: 1,
  name: 'Netflix',
  category: SubCategory.entertainment,
  priceMinor: 1599,
  currencyCode: 'USD',
  cycle: const BillingCycle.monthly(),
  firstBillingDate: DateTime(2026, 7, 20),
  status: SubStatus.active,
  remindDaysBefore: days,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  testWidgets('custom offset renders as its own chip', (tester) async {
    await tester.pumpWidget(await _harness(subWithReminders([1, 14])));
    await tester.pumpAndSettle();

    final chip = find.text('14 days before billing');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();

    expect(chip, findsOneWidget, reason: 'the 14-day offset must be visible');
    expect(find.text('1 day before billing'), findsOneWidget);
  });

  testWidgets('custom chip is deletable', (tester) async {
    await tester.pumpWidget(await _harness(subWithReminders([1, 14])));
    await tester.pumpAndSettle();

    final chip = find.widgetWithText(InputChip, '14 days before billing');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    expect(chip, findsOneWidget);

    // The delete affordance lives inside the InputChip.
    await tester.tap(
      find.descendant(of: chip, matching: find.byType(InkWell)).last,
    );
    await tester.pumpAndSettle();

    expect(find.text('14 days before billing'), findsNothing);
  });

  testWidgets('presets do not duplicate into custom chips', (tester) async {
    await tester.pumpWidget(await _harness(subWithReminders([1, 3, 7])));
    await tester.pumpAndSettle();

    for (final label in [
      '1 day before billing',
      '3 days before billing',
      '7 days before billing',
    ]) {
      expect(find.text(label), findsOneWidget, reason: '$label appears once');
    }
    expect(find.byType(InputChip), findsNothing);
  });
}
