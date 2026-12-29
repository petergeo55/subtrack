import 'dart:convert';
import 'dart:io';
import 'package:subtrack/src/core/l10n_ext.dart';
import 'package:subtrack/src/presentation/calendar/calendar_screen.dart';
import 'package:subtrack/src/presentation/lock/lock_gate.dart';
import 'package:subtrack/src/presentation/subscriptions/add_edit_screen.dart';
import 'package:subtrack/src/presentation/subscriptions/details_screen.dart';
import 'package:subtrack/src/presentation/widgets/common.dart';
import 'package:subtrack/src/presentation/insights/insights_screen.dart';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/src/app.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/settings_repository.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/providers.dart';
import 'package:subtrack/src/services/export_service.dart';
import 'package:subtrack/src/services/notification_service.dart';
import 'package:subtrack/src/services/premium_service.dart';

class _TestExports extends ExportService {
  _TestExports(super.repo);
  BackupData? picked;
  @override
  Future<BackupData?> pickAndParseBackup() async => picked;

  bool attempted = false;
  Future<bool> fail() async {
    attempted = true;
    throw StateError('full disk');
  }

  @override
  Future<bool> exportJson(
    AppSettings settings, {
    required Future<bool> Function() beforeShare,
  }) => fail();
  @override
  Future<bool> exportCsv({required Future<bool> Function() beforeShare}) =>
      fail();
  @override
  Future<bool> savePdf(
    Uint8List bytes, {
    required Future<bool> Function() beforeShare,
  }) => fail();
}

// setSurfaceSize would leave MediaQuery at 800 x 600.
void _screen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  late ProviderContainer container;
  late SubscriptionRepository repo;
  late _TestExports exports;
  late DateTime today;
  final alarms = <Map>[];
  final calls = <String>[];
  final widget = <String, Object?>{};

  bool allowed = true;
  Future<void> start(
    WidgetTester tester, {
    bool trial = false,
    String? launch,
    bool denied = false,
    bool onboarding = false,
    bool settle = true,
    Stream<List<Subscription>>? stream,
    bool failLegacyCleanup = false,
    double? rate,
    int firstBillingIn = 2,
  }) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    allowed = !denied;
    alarms.clear();
    calls.clear();
    widget.clear();
    void mock(String channel, Object? Function(MethodCall) reply) =>
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel(channel),
          (call) async => reply(call),
        );
    mock('home_widget', (call) {
      calls.add(call.method);
      if (call.method == 'saveWidgetData') {
        if (failLegacyCleanup && call.arguments['id'] == 'total') {
          throw PlatformException(code: 'legacy_cleanup_failed');
        }
        widget[call.arguments['id']] = call.arguments['data'];
      }
      return true;
    });
    mock('dexterous.com/flutter/local_notifications', (call) {
      calls.add(call.method);
      if (onboarding && call.method == 'requestNotificationsPermission') {
        throw PlatformException(code: 'unavailable');
      }
      if (call.method == 'getNotificationAppLaunchDetails') {
        return {
          'notificationLaunchedApp': launch != null,
          if (launch != null)
            'notificationResponse': {
              'notificationResponseType': 0,
              'payload': launch,
            },
        };
      }
      if (call.method == 'areNotificationsEnabled' ||
          call.method == 'requestNotificationsPermission') {
        return allowed;
      }
      if (call.method.startsWith('cancelAll')) alarms.clear();
      if (call.method == 'zonedSchedule') alarms.add(call.arguments as Map);
      return true;
    });
    mock('subtrack/secure_window', (call) {
      calls.add(call.method);
      return null;
    });
    mock(
      'dev.fluttercommunity.plus/package_info',
      (_) => {'version': '1', 'buildNumber': '1'},
    );
    SharedPreferences.setMockInitialValues({
      'onboardingDone': !onboarding,
      'displayCurrency': 'EGP',
      'isPremium': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    repo = SubscriptionRepository(db);
    exports = _TestExports(repo);
    today = DateUtils.dateOnly(DateTime.now());
    await repo.add(
      Subscription(
        id: 1,
        name: 'Private service',
        category: SubCategory.music,
        priceMinor: 12345,
        currencyCode: 'USD',
        cycle: const BillingCycle.monthly(),
        firstBillingDate: DateUtils.addDaysToDate(today, firstBillingIn),
        isTrial: trial,
        status: SubStatus.active,
        createdAt: today,
      ),
    );
    if (rate != null) await repo.upsertFxRate('USD', rate);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (stream != null) subscriptionsProvider.overrideWith((_) => stream),
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
          premiumServiceProvider.overrideWith((_) => PremiumService(prefs)),
          notificationServiceProvider.overrideWithValue(
            NotificationService.forTesting(),
          ),
          exportServiceProvider.overrideWithValue(exports),
          todayProvider.overrideWith((_) => today),
        ],
        child: const SubtrackApp(),
      ),
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(SubtrackApp)),
    );
    if (settle) await tester.pumpAndSettle();
    calls.clear();
  }

  Future<void> change(
    WidgetTester tester,
    AppSettings Function(AppSettings) update,
  ) async {
    await container.read(settingsProvider.notifier).update(update);
    await tester.pumpAndSettle();
  }

  Future<void> setting(WidgetTester tester, String name) async {
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(name),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('dashboard defers chart queries and pauses hidden loaders', (
    tester,
  ) async {
    await start(tester, stream: const Stream.empty(), settle: false);
    await tester.pump();
    expect(container.exists(trendPricesProvider), isFalse);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pump();
    expect(container.exists(trendPricesProvider), isTrue);
    final hidden = tester
        .elementList(find.byType(Skeleton, skipOffstage: false))
        .where((e) => !TickerMode.valuesOf(e).enabled);
    expect(hidden, hasLength(9));
  });

  testWidgets('dirty edit in real navigation stack survives system back', (
    tester,
  ) async {
    await start(tester);
    AddEditScreen.push(
      tester.element(find.byIcon(Icons.calendar_month_outlined)),
      existing: (await repo.getAll()).single,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '15');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('unpaid status is readable on a 320 dp phone', (tester) async {
    await start(tester);
    await repo.addPartner(
      Partner(
        id: 0,
        subscriptionId: 1,
        name: 'Alex',
        shareMinor: 500,
        createdAt: today,
      ),
    );
    _screen(tester, const Size(320, 1800));
    DetailsScreen.push(
      tester.element(find.byIcon(Icons.calendar_month_outlined)),
      1,
    );
    await tester.pumpAndSettle();
    final label = tester.renderObject<RenderBox>(find.text('Not paid yet'));
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('renewal action fits whole words on a small screen', (
    tester,
  ) async {
    await start(tester);
    _screen(tester, const Size(320, 1800));
    DetailsScreen.push(
      tester.element(find.byIcon(Icons.calendar_month_outlined)),
      1,
    );
    await tester.pumpAndSettle();
    final label = tester.renderObject<RenderBox>(find.text('Mark skipped'));
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMinIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('first insights after editing from list', (tester) async {
    await start(tester);
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await tester.pumpAndSettle();
    await repo.update((await repo.getAll()).single.copyWith(priceMinor: 100));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('closed details release database listeners', (tester) async {
    await start(tester);
    DetailsScreen.push(
      tester.element(find.byIcon(Icons.calendar_month_outlined)),
      1,
    );
    await tester.pumpAndSettle();
    expect(container.exists(subscriptionProvider(1)), isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump();
    expect(container.exists(subscriptionProvider(1)), isFalse);
  });

  testWidgets('monogram keeps a complete emoji', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ServiceAvatar(name: '\u{1f600} ABC')),
    );
    expect(find.text('\u{1f600}'), findsOneWidget);
  });

  testWidgets('delete from a calendar detail leaves the calendar open', (
    tester,
  ) async {
    await start(tester);
    _screen(tester, const Size(500, 1800));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    DetailsScreen.push(tester.element(find.byType(CalendarScreen)), 1);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Delete'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
    await tester.pumpAndSettle();
    expect(await repo.getAll(), isEmpty);
    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  Future<void> narrowArabic(WidgetTester tester) async {
    _screen(tester, const Size(320, 2400));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Billed since last year: the chart needs data on any day of the month.
    await start(tester, firstBillingIn: -400);
    await change(
      tester,
      (s) => s.copyWith(localeOverride: 'ar', monthlyBudgetMinor: 15000),
    );
  }

  testWidgets('large Arabic budget title has room for whole words', (
    tester,
  ) async {
    await narrowArabic(tester);
    final title = tester.renderObject<RenderBox>(
      find.text(
        '\u0627\u0644\u0645\u064a\u0632\u0627\u0646\u064a\u0629 \u0627\u0644\u0634\u0647\u0631\u064a\u0629',
      ),
    );
    expect(
      title.size.width,
      greaterThanOrEqualTo(
        title.getMinIntrinsicWidth(double.infinity).clamp(0, 200),
      ),
    );
  });

  testWidgets('large Arabic chart months do not overlap', (tester) async {
    await narrowArabic(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    final labels = find.descendant(
      of: find.byType(BarChart),
      matching: find.byType(Text),
    );
    expect(labels.evaluate().length, greaterThanOrEqualTo(2));
    for (var i = 1; i < labels.evaluate().length; i++) {
      expect(
        tester.getRect(labels.at(i - 1)).overlaps(tester.getRect(labels.at(i))),
        isFalse,
      );
    }
  });

  testWidgets('large type fits narrow onboarding', (tester) async {
    _screen(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester, onboarding: true);
    for (var page = 0; page < 2; page++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('exchange rates stay reachable with many currencies', (
    tester,
  ) async {
    await start(tester);
    for (final code in [
      'EUR',
      'GBP',
      'AUD',
      'CAD',
      'INR',
      'JPY',
      'SAR',
      'AED',
    ]) {
      await repo.upsertFxRate(code, 1);
    }
    await tester.pumpAndSettle();
    await setting(tester, 'Exchange Rates');
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField).last.hitTestable(), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('amounts sit at the row end on an ordinary phone, $locale', (
      tester,
    ) async {
      _screen(tester, const Size(390, 2400));
      await start(tester, firstBillingIn: -400);
      await change(
        tester,
        (s) => s.copyWith(localeOverride: locale, monthlyBudgetMinor: 15000),
      );
      // Page padding 16, plus the card padding where there is a card.
      void atEnd(Finder text, double inset) {
        final box = tester.getRect(text);
        expect(
          locale == 'ar' ? box.left : 390 - box.right,
          moreOrLessEquals(inset, epsilon: 1),
          reason: '$text',
        );
      }

      atEnd(find.text(r'$123.45'), 32);
      await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
      await tester.pumpAndSettle();
      atEnd(find.text(r'$123.45'), 32);
      final l10n = tester.element(find.text(r'$123.45')).l10n;
      atEnd(find.text(l10n.subscriptionCount(1)), 16);
      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      final amounts = find.textContaining('123.45');
      expect(amounts, findsNWidgets(3));
      atEnd(amounts.at(1), 36);
      atEnd(amounts.at(2), 36);
    });
  }

  testWidgets('budget amount sits at the row end when it fits', (tester) async {
    _screen(tester, const Size(700, 2400));
    await start(tester);
    await change(tester, (s) => s.copyWith(monthlyBudgetMinor: 15000));
    expect(tester.getRect(find.textContaining(' / ')).right, 700 - 36);
  });

  for (final (locale, scale) in [('en', 1.0), ('ar', 1.0), ('ar', 2.0)]) {
    testWidgets('price history labels stay apart, $locale x$scale', (
      tester,
    ) async {
      _screen(tester, const Size(360, 1800));
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(tester);
      await change(tester, (s) => s.copyWith(localeOverride: locale));
      DetailsScreen.push(
        tester.element(find.byIcon(Icons.calendar_month_outlined)),
        1,
      );
      await tester.pumpAndSettle();
      final chart = find.byType(LineChart);
      final area = tester.getRect(chart);
      final labels = find.descendant(of: chart, matching: find.byType(Text));
      final boxes = [
        for (var i = 0; i < labels.evaluate().length; i++)
          tester.getRect(labels.at(i)),
      ];
      // Doubled Arabic months are too wide for more than this month's.
      expect(boxes.length, greaterThanOrEqualTo(scale == 1 ? 5 : 4));
      for (final (i, box) in boxes.indexed) {
        expect(box.left, greaterThanOrEqualTo(area.left - 0.5));
        expect(box.right, lessThanOrEqualTo(area.right + 0.5));
        for (final other in boxes.skip(i + 1)) {
          expect(box.overlaps(other), isFalse, reason: '$box $other');
        }
      }
    });
  }

  testWidgets('saving an empty form scrolls to the missing name', (
    tester,
  ) async {
    _screen(tester, const Size(390, 800));
    await start(tester);
    AddEditScreen.push(
      tester.element(find.byIcon(Icons.calendar_month_outlined)),
    );
    await tester.pumpAndSettle();
    final save = find.text('Save Subscription');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    final top = tester.getRect(find.byType(TextFormField).first).top;
    expect(top, inInclusiveRange(0, 400));
  });

  testWidgets('a name ending in a sign keeps its order in Arabic', (
    tester,
  ) async {
    await start(tester);
    await repo.update((await repo.getAll()).first.copyWith(name: 'OSN+'));
    await change(tester, (s) => s.copyWith(localeOverride: 'ar'));
    final name = tester.widget<Text>(find.text('OSN+').first);
    expect(name.textDirection, TextDirection.ltr);
  });

  testWidgets('calendar arrows point outward in Arabic', (tester) async {
    await start(tester);
    await change(tester, (s) => s.copyWith(localeOverride: 'ar'));
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    // These icons mirror themselves, so back sits on the right as "left".
    expect(Icons.chevron_left.matchTextDirection, isTrue);
    expect(
      tester.getCenter(find.byIcon(Icons.chevron_left)).dx,
      greaterThan(tester.getCenter(find.byIcon(Icons.chevron_right)).dx),
    );
    final headers = find.descendant(
      of: find.byType(CalendarScreen),
      matching: find.text('السبت'),
    );
    final friday = find.text('الجمعة');
    expect(
      tester.getCenter(headers.first).dx,
      greaterThan(tester.getCenter(friday.first).dx),
    );
  });

  test('amounts and names keep their order inside Arabic sentences', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(
      ar.savingsBody(3, 'ترفيه', r'$4.99'),
      contains('\u2068\$4.99\u2069'),
    );
    expect(ar.deleteConfirmBody('OSN+'), contains('\u2068OSN+\u2069'));
  });

  testWidgets('tab names stay on one line with larger text', (tester) async {
    _screen(tester, const Size(360, 720));
    tester.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester);
    double height(String tab) => tester
        .getSize(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        )
        .height;
    expect(height('Subscriptions'), height('Insights'));
  });

  testWidgets('category names follow a theme change', (tester) async {
    await start(tester, firstBillingIn: -400);
    for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.light]) {
      await change(tester, (s) => s.copyWith(themeMode: mode));
      final label = find.text('Music').first;
      final scheme = Theme.of(tester.element(label)).colorScheme;
      expect(tester.widget<Text>(label).style?.color, scheme.onSurface);
    }
  });

  testWidgets('every tab has a centered title', (tester) async {
    _screen(tester, const Size(390, 800));
    await start(tester);
    for (final icon in [
      null,
      Icons.insights_outlined,
      Icons.receipt_long_outlined,
      Icons.settings_outlined,
    ]) {
      if (icon != null) await tester.tap(find.byIcon(icon).last);
      await tester.pumpAndSettle();
      final title = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(Text),
      );
      expect(tester.getCenter(title).dx, moreOrLessEquals(195, epsilon: 1));
    }
  });

  testWidgets('onboarding button sits at the row end', (tester) async {
    _screen(tester, const Size(390, 800));
    await start(tester, onboarding: true);
    expect(tester.getRect(find.byType(FilledButton)).right, 390 - 32);
  });

  for (final page in ['dashboard', 'list', 'details', 'insights']) {
    testWidgets('narrow large type on $page', (tester) async {
      await start(tester, rate: 50);
      if (page == 'list') {
        await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
      } else if (page == 'details') {
        DetailsScreen.push(
          tester.element(find.byIcon(Icons.calendar_month_outlined)),
          1,
        );
      } else if (page == 'insights') {
        await tester.tap(find.byIcon(Icons.insights_outlined));
      }
      await tester.pumpAndSettle();
      _screen(tester, const Size(320, 900));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -850));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('large type export sheet can reach PDF', (tester) async {
    await start(tester);
    _screen(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await setting(tester, 'Export Data');
    final pdf = find.text('Export PDF report');
    await tester.ensureVisible(pdf);
    await tester.pumpAndSettle();
    expect(pdf.hitTestable(), findsOneWidget);
  });

  testWidgets('Arabic headings have zero letter spacing', (tester) async {
    await start(tester);
    await change(tester, (s) => s.copyWith(localeOverride: 'ar'));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('المظهر')).style?.letterSpacing, 0);
  });

  testWidgets('permission failure does not block onboarding', (tester) async {
    await start(tester, onboarding: true);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).onboardingDone, isTrue);
  });

  testWidgets('price sorting uses the display currency', (tester) async {
    await start(tester, rate: 50);
    await repo.add(
      (await repo.getAll()).single.copyWith(
        name: 'Local',
        currencyCode: 'EGP',
        priceMinor: 20000,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('Price')));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Private service')).dy,
      lessThan(tester.getTopLeft(find.text('Local')).dy),
    );
  });

  testWidgets('about information has no actions', (tester) async {
    await start(tester);
    await setting(tester, 'Developer');
    for (final label in ['Developer', 'Version']) {
      final tile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, label),
      );
      expect(tile.onTap, isNull);
      expect(tile.trailing, isNull);
    }
  });

  testWidgets('paused filter changes header', (tester) async {
    await start(tester);
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('Paused')));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('private exception text stays hidden', (tester) async {
    await start(tester, stream: Stream.error(StateError('private')));
    expect(find.textContaining('private', skipOffstage: false), findsNothing);
  });

  testWidgets('tiny budget cannot silently turn off alerts', (tester) async {
    await start(tester);
    await setting(tester, 'Monthly budget');
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '0.001',
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid amount'), findsOneWidget);
  });

  testWidgets('invalid budget shows a localized message', (tester) async {
    await start(tester);
    await setting(tester, 'Monthly budget');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid amount'), findsOneWidget);
  });

  test('startup does not await notifications before runApp', () {
    expect(
      File('lib/main.dart').readAsStringSync().split('runApp(').first,
      isNot(contains('await NotificationService')),
    );
  });

  testWidgets('cold tap opens existing subscription', (tester) async {
    await start(tester, launch: '1');
    expect(find.byType(DetailsScreen), findsOneWidget);
  });

  testWidgets('live tap waits for unlock and ignores missing ids', (
    tester,
  ) async {
    await start(tester);
    await container.read(pinServiceProvider).setPin('1234');
    await change(tester, (s) => s.copyWith(appLockEnabled: true));
    container.read(unlockedProvider.notifier).lock();
    await tester.pumpAndSettle();
    Future<void> tap(String payload) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'dexterous.com/flutter/local_notifications',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('didReceiveNotificationResponse', {
            'notificationResponseType': 0,
            'payload': payload,
          }),
        ),
        (_) {},
      );
      await tester.pumpAndSettle();
    }

    await tap('1');
    expect(find.byType(DetailsScreen, skipOffstage: false), findsNothing);
    container.read(unlockedProvider.notifier).unlock();
    await tester.pumpAndSettle();
    expect(find.byType(DetailsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await repo.delete(1);
    await tester.pumpAndSettle();
    await tap('1');
    expect(find.byType(DetailsScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('denied reminders offer system settings and refresh on resume', (
    tester,
  ) async {
    await start(tester, denied: true);
    expect(find.text('Enable'), findsOneWidget);
    await setting(tester, 'Enable');
    expect(calls, contains('openNotificationSettings'));
    allowed = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Enable'), findsNothing);
  });

  testWidgets('avatar decodes at display size without a disk probe', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ServiceAvatar(name: 'Photo', imagePath: 'missing.jpg'),
      ),
    );
    expect(tester.widget<Image>(find.byType(Image)).image, isA<ResizeImage>());
  });

  testWidgets('insights waits for the first database row set', (tester) async {
    await start(tester, stream: const Stream.empty(), settle: false);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(InsightsScreen, skipOffstage: false),
        matching: find.byType(SkeletonCard, skipOffstage: false),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
  });

  testWidgets('insights reports stream failure', (tester) async {
    await start(tester, stream: Stream.error(StateError('private')));
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(InsightsScreen, skipOffstage: false),
        matching: find.text('Something went wrong', skipOffstage: false),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
  });

  testWidgets('trend keeps archived months and uses the price at billing', (
    tester,
  ) async {
    await start(tester);
    // The trend loads its price history when Insights is first opened.
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    final first = DateTime(today.year, today.month - 2, 1);
    await repo.replaceAll(
      subs: [
        (await repo.getAll()).single.copyWith(
          firstBillingDate: first,
          status: SubStatus.archived,
          statusChangedAt: today,
        ),
      ],
      changes: [
        PriceChange(
          subscriptionId: 1,
          oldPriceMinor: 500,
          newPriceMinor: 12345,
          changedAt: DateTime(first.year, first.month, 25),
        ),
      ],
      renewals: [],
    );
    await tester.pumpAndSettle();
    final trend = container.read(monthlyTrendProvider);
    expect(trend[trend.length - 3].minor, 500);
    expect(trend[trend.length - 2].minor, 12345);
  });

  testWidgets(
    'hour, override, currency and summary changes replace alarms and widget',
    (tester) async {
      await start(tester);
      await change(tester, (s) => s.copyWith(reminderHour: 20));
      expect(
        DateTime.parse(alarms.first['scheduledDateTimeISO8601']).toLocal().hour,
        20,
      );
      expect(calls, contains('updateWidget'));
      calls.clear();
      await change(tester, (s) => s.copyWith(localeOverride: 'ar'));
      expect(alarms.first['title'], contains('يتجدد'));
      expect(calls, contains('createNotificationChannel'));
      expect(calls, contains('updateWidget'));
      calls.clear();
      await change(tester, (s) => s.copyWith(displayCurrency: 'EUR'));
      expect(alarms.last['body'], contains('€'));
      expect(calls, contains('updateWidget'));
      await change(tester, (s) => s.copyWith(monthlySummaryEnabled: false));
      expect(alarms.any((a) => a['id'] == 1900000000), isFalse);
    },
  );

  testWidgets('legacy cleanup failure cannot prevent a locked redraw', (
    tester,
  ) async {
    await start(tester, failLegacyCleanup: true);
    expect(widget['snapshot'], contains('Private service'));
    await change(tester, (s) => s.copyWith(appLockEnabled: true));
    expect(widget['snapshot'], isNull);
    expect(calls, contains('updateWidget'));
  });

  testWidgets('locking removes visible details and redacts all surfaces', (
    tester,
  ) async {
    await start(tester);
    expect(widget.toString(), contains('Private service'));
    await change(tester, (s) => s.copyWith(appLockEnabled: true));
    expect(calls, contains('cancelAll'));
    expect(alarms, isNotEmpty);
    for (final a in alarms) {
      expect(
        a['platformSpecifics']['visibility'],
        NotificationVisibility.secret.index,
      );
      expect(a['title'], isNot(contains('Private service')));
      expect(a['body'], isNot(matches(RegExp(r'\d'))));
    }
    expect(widget.toString(), isNot(contains('Private service')));
    expect(widget.toString(), isNot(contains('123')));
    calls.clear();
    await change(tester, (s) => s.copyWith(reminderHour: 17));
    expect(calls, isNot(contains('cancelAll')));
    await change(tester, (s) => s.copyWith(appLockEnabled: false));
    expect(widget.toString(), contains('Private service'));
    expect(alarms.first['title'], contains('Private service'));
  });

  testWidgets(
    'system locale resolves unsupported languages and follows the language list',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      addTearDown(dispatcher.clearLocalesTestValue);
      dispatcher.localesTestValue = const [Locale('ku')];
      await start(tester);
      expect(alarms.first['title'], contains('renews'));
      dispatcher.localesTestValue = const [Locale('fr'), Locale('ar')];
      await tester.pumpAndSettle();
      expect(alarms.first['title'], contains('يتجدد'));
      expect(calls, contains('createNotificationChannel'));
      expect(calls, contains('updateWidget'));
    },
  );

  testWidgets('monthly estimate follows rate edits', (tester) async {
    await start(tester);
    expect(alarms.last['body'], contains('about'));
    await repo.upsertFxRate('USD', 2);
    await tester.pumpAndSettle();
    expect(alarms.last['body'], contains('246.90'));
  });

  testWidgets('widget has multiple ordered dates even with one subscription', (
    tester,
  ) async {
    await start(tester);
    expect(widget['snapshot'], isA<String>());
    final entries = jsonDecode(widget['snapshot'] as String)['renewals'] as Map;
    expect(entries.length, greaterThan(1));
    expect(entries.keys.toList(), orderedEquals(entries.keys.toList()..sort()));
    expect(
      entries.keys.first,
      DateUtils.addDaysToDate(today, 2).toIso8601String().split('T').first,
    );
  });

  testWidgets(
    'resume and foreground midnight refresh counts, trials, widget and reminders',
    (tester) async {
      await start(tester, trial: true);
      int days() => container.read(upcomingRenewalsProvider).single.daysLeft;
      expect(days(), 2);
      expect(container.read(monthlyTotalProvider).minor, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      today = DateUtils.addDaysToDate(today, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(days(), 1);
      expect(calls, containsAll(['updateWidget', 'zonedSchedule']));
      calls.clear();
      today = DateUtils.addDaysToDate(today, 1);
      await tester.pump(const Duration(hours: 25));
      await tester.pumpAndSettle();
      expect(container.read(monthlyTotalProvider).minor, 12345);
      expect(calls, containsAll(['updateWidget', 'zonedSchedule']));
    },
  );

  for (final clear in [false, true]) {
    testWidgets(
      clear ? 'blank removes a saved rate' : 'Arabic decimal rate is saved',
      (tester) async {
        await start(tester, rate: clear ? 50 : null);
        await setting(tester, 'Exchange Rates');
        await tester.enterText(find.byType(TextFormField), clear ? '' : '٥٠٫٥');
        await tester.pumpAndSettle();
        expect(
          container.read(fxRatesProvider).requireValue['USD'],
          clear ? null : 50.5,
        );
      },
    );
  }

  testWidgets('changing the display currency never reuses old rates', (
    tester,
  ) async {
    await start(tester, rate: 50);
    expect(container.read(fxConverterProvider).hasRate('USD'), isTrue);
    await change(tester, (s) => s.copyWith(displayCurrency: 'EUR'));
    expect(container.read(fxConverterProvider).hasRate('USD'), isFalse);
  });

  testWidgets(
    'restore writes the maximum price and clears rates for a new base',
    (tester) async {
      await start(tester, rate: 50);
      final original = (await repo.getAll()).single;
      exports.picked = BackupCodec.decodeJson(
        BackupCodec.encodeJson(
          subscriptions: [original.copyWith(priceMinor: 999999999)],
          priceChanges: const [],
          renewals: const [],
          settings: const {'displayCurrency': 'EUR'},
        ),
      );
      await setting(tester, 'Import Data');
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect((await repo.getAll()).single.priceMinor, 999999999);
      expect(container.read(settingsProvider).displayCurrency, 'EUR');
      expect(container.read(fxRatesProvider).requireValue, isEmpty);
    },
  );

  testWidgets('rollback preserves subscriptions if deleting old rates fails', (
    tester,
  ) async {
    await start(tester, rate: 50);
    await container.read(databaseProvider).customStatement('''
      CREATE TRIGGER reject_clear BEFORE DELETE ON fx_rates
      BEGIN SELECT RAISE(ABORT, 'cannot clear rates'); END
    ''');
    exports.picked = const BackupData(
      subscriptions: [],
      priceChanges: [],
      renewals: [],
      settings: {'displayCurrency': 'EUR'},
    );
    await setting(tester, 'Import Data');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect((await repo.getAll()).map((s) => s.name), ['Private service']);
    expect(container.read(settingsProvider).displayCurrency, 'EGP');
    expect(container.read(fxRatesProvider).requireValue['USD'], 50);
  });

  testWidgets('a rejected import rolls back rate deletion too', (tester) async {
    await start(tester, rate: 50);
    final original = (await repo.getAll()).single;
    final settings = container.read(settingsProvider.notifier);
    await expectLater(
      settings.restore(
        BackupData(
          subscriptions: [original, original],
          priceChanges: const [],
          renewals: const [],
          settings: const {'displayCurrency': 'EUR'},
        ),
      ),
      throwsFormatException,
    );
    expect((await repo.getAll()).single.id, original.id);
    expect(container.read(settingsProvider).displayCurrency, 'EGP');
    final db = container.read(databaseProvider);
    final rate = await db.select(db.fxRates).getSingle();
    expect(rate.currencyCode, 'USD');
    expect(rate.ratePerUnit, 50);
  });

  testWidgets('a currency change cannot undo a concurrent lock update', (
    tester,
  ) async {
    await start(tester, rate: 50);
    final settings = container.read(settingsProvider.notifier);
    await Future.wait([
      settings.update((s) => s.copyWith(displayCurrency: 'EUR')),
      settings.update((s) => s.copyWith(appLockEnabled: true)),
    ]);
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).appLockEnabled, isTrue);
    expect(container.read(settingsProvider).displayCurrency, 'EUR');
    expect(widget['snapshot'], isNull);
  });

  for (final name in [
    'Export JSON backup',
    'Export CSV',
    'Export PDF report',
  ]) {
    testWidgets('reports share failure for $name', (tester) async {
      await start(tester);
      await setting(tester, 'Export Data');
      final l10n = AppLocalizations.of(tester.element(find.text(name)))!;
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(exports.attempted, isTrue);
      expect(find.text(l10n.exportFailed), findsOneWidget);
    });
  }
}
