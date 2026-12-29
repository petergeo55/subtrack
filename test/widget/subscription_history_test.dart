import 'dart:ui' show Tristate;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/core/theme/app_theme.dart';
import 'package:subtrack/src/core/utils/money.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/presentation/subscriptions/add_edit_screen.dart';
import 'package:subtrack/src/presentation/subscriptions/details_screen.dart';
import 'package:subtrack/src/providers.dart';
import 'package:subtrack/src/services/premium_service.dart';

Future<SubscriptionRepository> _pump(
  WidgetTester tester, {
  bool edit = false,
  String currency = 'USD',
  DateTime? billing,
  List<PriceChange>? changes,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  final repo = SubscriptionRepository(db);
  final sub = Subscription(
    id: 1,
    name: 'Music',
    category: SubCategory.music,
    priceMinor: 500,
    currencyCode: currency,
    cycle: const BillingCycle.monthly(),
    firstBillingDate: billing ?? DateTime.now(),
    status: edit ? SubStatus.archived : SubStatus.active,
    statusChangedAt: edit ? DateTime(2026, 1, 15) : null,
    createdAt: DateTime(2026),
  );
  final id = await repo.add(sub);
  await tester.binding.setSurfaceSize(const Size(500, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (changes != null)
          priceChangesProvider(id).overrideWith((_) => Stream.value(changes)),
        sharedPrefsProvider.overrideWithValue(prefs),
        databaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        premiumServiceProvider.overrideWith((_) => PremiumService(prefs)),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: edit
            ? AddEditScreen(existing: sub.copyWith(id: id))
            : DetailsScreen(id: id),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('lower monthly cost after switching to yearly is no increase', (
    tester,
  ) async {
    final repo = await _pump(tester, edit: true);
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '12');
    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    final save = find.text('Save Subscription');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await repo.getAll()).single.cycle, const BillingCycle.yearly());
    expect(find.text('Price increase'), findsNothing);
  });

  for (final (name, amount, currency, message) in [
    ('a real yearly increase', '72', 'USD', findsOneWidget),
    ('an increase below one cent a month', '60.01', 'USD', findsNothing),
    ('a new currency', '72', 'EUR', findsNothing),
  ]) {
    testWidgets('price increase message for $name', (tester) async {
      final repo = await _pump(tester, edit: true);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'),
        amount,
      );
      if (currency != 'USD') {
        await tester.tap(find.text('USD'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(currency).last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();
      final save = find.text('Save Subscription');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect((await repo.getAll()).single.currencyCode, currency);
      expect(find.text('Price increase'), message);
    });
  }

  testWidgets('imported currency outside the picker stays editable', (
    tester,
  ) async {
    await _pump(tester, edit: true, currency: 'ZZZ');
    expect(find.text('ZZZ'), findsOneWidget);
  });

  testWidgets('older imported date opens in picker', (tester) async {
    await _pump(tester, edit: true, billing: DateTime(2000));
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
  testWidgets('emoji partner names respect the backup and DB limit', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Add partner'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Partner name'),
      '\u{1f600}' * 31,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Their share per cycle'),
      '1',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Use at most 60 characters.'), findsOneWidget);
  });

  testWidgets('partner amounts cannot round to zero', (tester) async {
    final repo = await _pump(tester);
    await tester.tap(find.text('Add partner'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Partner name'),
      'Name',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Their share per cycle'),
      '0.001',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(await repo.getAllPartners(), isEmpty);
    expect(find.text('Enter a valid amount'), findsOneWidget);
  });
  testWidgets('saving disables another submission', (tester) async {
    await _pump(tester, edit: true);
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '6');
    final save = find.text('Save Subscription');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save Subscription'),
          )
          .onPressed,
      isNull,
    );
    await tester.pumpAndSettle();
  });
  testWidgets('partner menu edits without losing payments and offers removal', (
    tester,
  ) async {
    final repo = await _pump(tester);
    final id = await repo.addPartner(
      Partner(
        id: 0,
        subscriptionId: 1,
        name: 'Old',
        shareMinor: 200,
        createdAt: DateTime.now(),
      ),
    );
    await repo.setPartnerPaid(id, DateTime.now(), true);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Remove partner'), findsOneWidget);
    await tester.tap(find.text('Edit partner'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Partner name'),
      'New',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect((await repo.getAllPartners()).single.name, 'New');
    expect((await repo.getAllPartnerPayments()).single.partnerId, id);
  });
  testWidgets('price chart includes a late change in its own month', (
    tester,
  ) async {
    final now = DateTime.now();
    await _pump(
      tester,
      changes: [
        PriceChange(
          subscriptionId: 1,
          oldPriceMinor: 400,
          newPriceMinor: 500,
          changedAt: DateTime(now.year, now.month - 1, 20),
        ),
      ],
    );
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final spots = chart.data.lineBarsData.single.spots;
    expect(spots[spots.length - 2].y, 5);
    expect(spots[spots.length - 3].y, 4);
  });

  testWidgets('rapid paid taps never double today, then switch and undo', (
    tester,
  ) async {
    final repo = await _pump(tester);
    final today = DateUtils.dateOnly(DateTime.now());
    final paid = find.text('Mark paid');
    final skipped = find.text('Mark skipped');
    await tester.tap(paid);
    await tester.tap(paid);
    await tester.pumpAndSettle();
    final records = await repo.getAllRenewals();
    expect(records.length, lessThanOrEqualTo(1));
    expect(find.text(Money.format(1000, 'USD')), findsNothing);
    if (records.isEmpty) {
      await tester.tap(paid);
      await tester.pumpAndSettle();
    }
    expect((await repo.getAllRenewals()).single.dueDate, today);
    expect(find.text(DateFormat.yMMMd('en').format(today)), findsNWidgets(2));
    expect(
      tester.getSemantics(paid).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tester.tap(paid);
    await tester.pumpAndSettle();
    expect(await repo.getAllRenewals(), isEmpty);
    await tester.tap(paid);
    await tester.pumpAndSettle();
    await tester.tap(skipped);
    await tester.pumpAndSettle();
    expect(
      (await repo.getAllRenewals()).single.outcome,
      RenewalOutcome.skipped,
    );
    expect(
      tester.getSemantics(skipped).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tester.tap(skipped);
    await tester.pumpAndSettle();
    expect(await repo.getAllRenewals(), isEmpty);
  });

  testWidgets('editing an archived subscription keeps the savings date', (
    tester,
  ) async {
    final repo = await _pump(tester, edit: true);
    await tester.enterText(find.byType(TextFormField).first, 'Changed');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.text('Save Subscription');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    final saved = (await repo.getAll()).single;
    expect(saved.name, 'Changed');
    expect(saved.statusChangedAt, DateTime(2026, 1, 15));
  });
}
