import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/app.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/settings_repository.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/presentation/lock/pin_screen.dart';
import 'package:subtrack/src/presentation/root_shell.dart';
import 'package:subtrack/src/presentation/subscriptions/add_edit_screen.dart';
import 'package:subtrack/src/presentation/subscriptions/details_screen.dart';
import 'package:subtrack/src/providers.dart';
import 'package:subtrack/src/services/export_service.dart';
import 'package:subtrack/src/services/pin_service.dart';
import 'package:subtrack/src/services/premium_service.dart';

class _TestExports extends ExportService {
  _TestExports(super.repo);
  final picked = Completer<BackupData?>();
  final prepared = Completer<void>();
  final shared = Completer<bool>();
  bool sheetOpened = false;

  @override
  Future<BackupData?> pickAndParseBackup() => picked.future;

  @override
  Future<bool> exportJson(
    AppSettings settings, {
    required Future<bool> Function() beforeShare,
  }) async {
    await prepared.future;
    sheetOpened = await beforeShare();
    return shared.future;
  }
}

Future<_TestExports> _pumpApp(
  WidgetTester tester, {
  bool enabled = true,
  String? launch,
  bool hasPin = true,
  List<String> enrolled = const [],
  Future<bool> Function()? authenticate,
}) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  final messenger = tester.binding.defaultBinaryMessenger;
  void mock(String name, Future<Object?> Function(MethodCall) handle) {
    messenger.setMockMethodCallHandler(MethodChannel(name), handle);
  }

  mock(
    'dexterous.com/flutter/local_notifications',
    (call) async => call.method == 'getNotificationAppLaunchDetails'
        ? {
            'notificationLaunchedApp': launch != null,
            if (launch != null)
              'notificationResponse': {
                'notificationResponseType': 0,
                'payload': launch,
              },
          }
        : true,
  );
  mock(
    'dev.fluttercommunity.plus/package_info',
    (_) async => {'version': '1.0', 'buildNumber': '1'},
  );
  mock(
    'plugins.flutter.io/local_auth',
    (call) async => switch (call.method) {
      'isDeviceSupported' => true,
      'getAvailableBiometrics' => enrolled,
      'authenticate' => await authenticate?.call() ?? false,
      _ => false,
    },
  );
  mock('home_widget', (_) async => true);
  mock('subtrack/secure_window', (_) async => null);

  SharedPreferences.setMockInitialValues({
    'onboardingDone': true,
    'appLockEnabled': enabled,
    'biometricUnlockEnabled': authenticate != null,
  });
  final prefs = await SharedPreferences.getInstance();
  if (hasPin) await PinService(prefs).setPin('4821');
  final db = AppDatabase.forTesting(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  final repo = SubscriptionRepository(db);
  final exports = _TestExports(repo);
  await repo.add(
    Subscription(
      id: 1,
      name: 'Private service',
      category: SubCategory.other,
      priceMinor: 500,
      currencyCode: 'USD',
      cycle: const BillingCycle.monthly(),
      firstBillingDate: DateTime.now(),
      status: SubStatus.active,
      createdAt: DateTime.now(),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        databaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        exportServiceProvider.overrideWithValue(exports),
        premiumServiceProvider.overrideWith((_) => PremiumService(prefs)),
      ],
      child: const SubtrackApp(),
    ),
  );
  await tester.pumpAndSettle();
  return exports;
}

Future<void> _unlock(WidgetTester tester) async {
  expect(find.byType(PinScreen), findsOneWidget);
  await _enter(tester, '4821');
  expect(find.byType(PinScreen), findsNothing);
}

Future<void> _enter(WidgetTester tester, String digits) async {
  for (final digit in digits.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void _pause(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> _relock(WidgetTester tester) async {
  _pause(tester);
  _resume(tester);
  await tester.pump(const Duration(milliseconds: 16));
}

BuildContext _home(WidgetTester tester) =>
    tester.element(find.byType(RootShell));

Future<void> _settings(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await tester.pumpAndSettle();
}

Future<void> _tapSetting(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

List<String> _platformPops(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemNavigator.pop') calls.add(call.method);
      return null;
    },
  );
  return calls;
}

Future<Object?> _gesture(WidgetTester tester, String method) async {
  const channel = SystemChannels.backGesture;
  final response = await tester.binding.defaultBinaryMessenger
      .handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(
          MethodCall(method, {
            'touchOffset': [1.0, 120.0],
            'progress': 0.0,
            'swipeEdge': 0,
          }),
        ),
        null,
      );
  await tester.pumpAndSettle();
  return channel.codec.decodeEnvelope(response!);
}

String _semantics(WidgetTester tester) {
  final labels = StringBuffer();
  bool visit(SemanticsNode node) {
    labels.writeln(node.label);
    labels.writeln(node.value);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels.toString();
}

class _TimedPins extends PinService {
  _TimedPins(super.prefs);
  DateTime time = DateTime.utc(2026);

  @override
  bool verify(String pin, {DateTime? now}) => super.verify(pin, now: time);

  @override
  Duration lockoutRemaining({DateTime? now}) =>
      super.lockoutRemaining(now: time);
}

Future<_TimedPins> _pumpPad(
  WidgetTester tester, {
  required bool flow,
  String language = 'en',
  bool waiting = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final pins = _TimedPins(await SharedPreferences.getInstance());
  await pins.setPin('4821');
  if (waiting) {
    for (var i = 0; i < 5; i++) {
      pins.verify('0000');
    }
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [pinServiceProvider.overrideWithValue(pins)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        home: flow
            ? const PinFlowScreen(mode: PinFlowMode.verify)
            : PinScreen(onUnlocked: () {}, onBiometric: () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pins;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  AndroidFlutterLocalNotificationsPlugin.registerWith();

  testWidgets('cold reminder tap waits for the actual PIN', (tester) async {
    await _pumpApp(tester, launch: '1');
    expect(find.byType(DetailsScreen, skipOffstage: false), findsNothing);
    await _unlock(tester);
    expect(find.byType(DetailsScreen), findsOneWidget);
  });

  testWidgets('lock hides and restores a pushed details route', (tester) async {
    await _pumpApp(tester);
    await _unlock(tester);
    DetailsScreen.push(_home(tester), 1);
    await tester.pumpAndSettle();
    final details = tester.element(find.byType(DetailsScreen));
    expect(find.text('Private service'), findsOneWidget);

    await _relock(tester);
    expect(find.text('Private service'), findsNothing);
    await _unlock(tester);
    expect(tester.element(find.byType(DetailsScreen)), same(details));
    expect(find.text('Private service'), findsOneWidget);
  });

  for (final dialog in [true, false]) {
    final kind = dialog ? 'dialog' : 'bottom sheet';
    testWidgets('lock hides and restores an open $kind', (tester) async {
      await _pumpApp(tester);
      await _unlock(tester);
      final context = _home(tester);
      final content = Text('Private $kind');
      if (dialog) {
        showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(content: content),
        );
      } else {
        showModalBottomSheet<void>(context: context, builder: (_) => content);
      }
      await tester.pumpAndSettle();
      expect(find.byWidget(content), findsOneWidget);

      await _relock(tester);
      expect(find.byWidget(content), findsNothing);
      await _unlock(tester);
      expect(find.byWidget(content), findsOneWidget);
    });
  }

  testWidgets('locking closes the keyboard and preserves the add form', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _unlock(tester);
    AddEditScreen.push(_home(tester));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service Name'),
      'Draft name',
    );
    expect(tester.testTextInput.isVisible, isTrue);
    await _relock(tester);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Draft name'), findsNothing);
    await _unlock(tester);
    expect(find.text('Draft name'), findsOneWidget);
  });

  testWidgets('the selected tab survives a lock', (tester) async {
    await _pumpApp(tester);
    await _unlock(tester);
    await _settings(tester);
    await _relock(tester);
    await _unlock(tester);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });

  testWidgets('back exits while locked and pops the route while unlocked', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _unlock(tester);
    DetailsScreen.push(_home(tester), 1);
    await tester.pumpAndSettle();
    final pops = _platformPops(tester);
    await _relock(tester);
    expect(await tester.binding.handlePopRoute(), isTrue);
    expect(pops, hasLength(1));
    await _unlock(tester);
    expect(find.byType(DetailsScreen), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(DetailsScreen), findsNothing);
    expect(pops, hasLength(1));
  });

  testWidgets(
    'predictive back respects lock, cancel and unlock before commit',
    (tester) async {
      await _pumpApp(tester);
      await _unlock(tester);
      DetailsScreen.push(_home(tester), 1);
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(find.byType(DetailsScreen)))!;
      expect(route.popGestureEnabled, isTrue);
      final pops = _platformPops(tester);
      await _relock(tester);
      expect(route.popGestureEnabled, isFalse);
      expect(await _gesture(tester, 'startBackGesture'), isTrue);
      await _gesture(tester, 'cancelBackGesture');
      expect(pops, isEmpty);
      expect(await _gesture(tester, 'startBackGesture'), isTrue);
      await _gesture(tester, 'commitBackGesture');
      expect(pops, hasLength(1));
      expect(await _gesture(tester, 'startBackGesture'), isTrue);
      await _unlock(tester);
      await _gesture(tester, 'commitBackGesture');
      expect(pops, hasLength(1));
      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(route.popGestureEnabled, isTrue);
      await _gesture(tester, 'startBackGesture');
      await _gesture(tester, 'cancelBackGesture');
      expect(find.byType(DetailsScreen), findsOneWidget);
      await _gesture(tester, 'startBackGesture');
      await _gesture(tester, 'commitBackGesture');
      expect(find.byType(DetailsScreen), findsNothing);
      expect(pops, hasLength(1));
    },
  );

  testWidgets('a visible snack bar disappears on the first locked frame', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _unlock(tester);
    ScaffoldMessenger.of(
      _home(tester),
    ).showSnackBar(const SnackBar(content: Text('Private payment')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Private payment'), findsWidgets);
    await _relock(tester);
    expect(find.byType(PinScreen), findsOneWidget);
    expect(find.text('Private payment'), findsNothing);
    expect(find.byType(Scaffold), findsNothing);
  });

  testWidgets('locked semantics hide the app and announce only the PIN count', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _unlock(tester);
    DetailsScreen.push(_home(tester), 1);
    await tester.pumpAndSettle();
    expect(_semantics(tester), contains('Private service'));
    await _relock(tester);
    await _enter(tester, '482');
    final labels = _semantics(tester);
    expect(labels, isNot(contains('Private service')));
    expect(labels, contains('3 of 4 digits entered'));
    expect(labels, isNot(contains('482')));
    expect(labels, contains('Delete last digit'));
  });

  testWidgets('lock off stays open until enabled with a new PIN', (
    tester,
  ) async {
    await _pumpApp(tester, enabled: false);
    expect(find.byType(RootShell), findsOneWidget);
    await _relock(tester);
    expect(find.byType(RootShell), findsOneWidget);
    await _settings(tester);
    await _tapSetting(tester, 'App lock');
    await _enter(tester, '48214821');
    expect(find.byType(RootShell), findsOneWidget);
    await _relock(tester);
    await _unlock(tester);
  });

  for (final change in [false, true]) {
    testWidgets(
      'without a PIN the user can ${change ? "create one" : "disable the lock"}',
      (tester) async {
        await _pumpApp(tester, hasPin: false);
        expect(find.byType(RootShell), findsOneWidget);
        await _relock(tester);
        await _settings(tester);
        await _tapSetting(tester, change ? 'Change PIN' : 'App lock');
        if (change) {
          expect(find.text('Create a PIN'), findsOneWidget);
          await _enter(tester, '48214821');
          expect(find.byType(RootShell), findsOneWidget);
          await _relock(tester);
          await _unlock(tester);
        } else {
          expect(find.byType(PinFlowScreen), findsNothing);
          expect(
            ProviderScope.containerOf(
              _home(tester),
              listen: false,
            ).read(settingsProvider).appLockEnabled,
            isFalse,
          );
        }
      },
    );
  }

  testWidgets('import waits for unlock before pushing the confirmation', (
    tester,
  ) async {
    final exports = await _pumpApp(tester);
    await _unlock(tester);
    await _settings(tester);
    await _tapSetting(tester, 'Import Data');
    await _relock(tester);
    exports.picked.complete(
      const BackupData(
        subscriptions: [],
        priceChanges: [],
        renewals: [],
        settings: {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PinScreen), findsOneWidget);
    expect(find.byType(AlertDialog, skipOffstage: false), findsNothing);
    expect(find.byType(SnackBar, skipOffstage: false), findsNothing);
    await _unlock(tester);
    expect(find.text('Replace all data?'), findsOneWidget);
  });

  testWidgets(
    'export waits before sharing and again before reporting success',
    (tester) async {
      final exports = await _pumpApp(tester);
      await _unlock(tester);
      await _settings(tester);
      await _tapSetting(tester, 'Export Data');
      await tester.tap(find.text('Export JSON backup'));
      await tester.pumpAndSettle();
      await _relock(tester);
      exports.prepared.complete();
      await tester.pumpAndSettle();
      expect(exports.sheetOpened, isFalse);
      await _unlock(tester);
      expect(exports.sheetOpened, isTrue);
      await _relock(tester);
      exports.shared.complete(true);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar, skipOffstage: false), findsNothing);
      await _unlock(tester);
      expect(find.text('Export shared'), findsWidgets);
    },
  );

  testWidgets('enabling fingerprint unlock picks up a new enrollment', (
    tester,
  ) async {
    final enrolled = <String>[];
    await _pumpApp(tester, enrolled: enrolled);
    await _unlock(tester);
    enrolled.add('fingerprint');
    await _settings(tester);
    await _tapSetting(tester, 'Fingerprint unlock');
    await _relock(tester);
    expect(find.byType(PinScreen), findsOneWidget);
    expect(find.byIcon(Icons.fingerprint), findsOneWidget);
  });

  testWidgets(
    'biometrics prompt once on resume and allow manual retry during a wait',
    (tester) async {
      var calls = 0;
      final cancel = Completer<bool>();
      await _pumpApp(
        tester,
        enrolled: ['fingerprint'],
        authenticate: () async {
          calls++;
          if (calls == 2) return cancel.future;
          return calls == 3;
        },
      );
      expect(calls, 1);
      await _unlock(tester);
      final route = ModalRoute.of(_home(tester))!;
      _pause(tester);
      await tester.pump();
      // Paused apps don't draw frames, but the route is already guarded.
      expect(route.popDisposition, RoutePopDisposition.doNotPop);
      expect(calls, 1);
      _resume(tester);
      await tester.pumpAndSettle();
      expect(calls, 2);
      _pause(tester);
      cancel.complete(false);
      await tester.pump();
      _resume(tester);
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(PinScreen), findsOneWidget);
      final pins = ProviderScope.containerOf(
        tester.element(find.byType(PinScreen)),
        listen: false,
      ).read(pinServiceProvider);
      for (var i = 0; i < 5; i++) {
        await _enter(tester, '0000');
      }
      expect(pins.lockoutRemaining(), greaterThan(Duration.zero));
      expect(_semantics(tester), contains('Unlock with biometrics'));
      await tester.tap(find.byIcon(Icons.fingerprint));
      await tester.pumpAndSettle();
      expect(calls, 3);
      expect(find.byType(RootShell), findsOneWidget);
      expect(pins.lockoutRemaining(), Duration.zero);
    },
  );

  for (final flow in [false, true]) {
    final screen = flow ? 'PinFlowScreen' : 'PinScreen';
    testWidgets('$screen ignores digits and recomputes the wait each second', (
      tester,
    ) async {
      final pins = await _pumpPad(tester, flow: flow, waiting: false);
      for (var i = 0; i < 5; i++) {
        await _enter(tester, '1111');
      }
      expect(
        find.text('Too many wrong attempts. Try again in 0:30.'),
        findsOneWidget,
      );
      await _enter(tester, '48');
      expect(_semantics(tester), contains('0 of 4 digits entered'));
      pins.time = pins.time.add(const Duration(milliseconds: 29800));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('0:01'), findsOneWidget);
      pins.time = pins.time.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Too many'), findsNothing);
      expect(find.text('Wrong PIN, try again'), findsNothing);
      expect(find.text('Enter your 4-digit PIN'), findsOneWidget);
      await _enter(tester, '4');
      expect(_semantics(tester), contains('1 of 4 digits entered'));
    });

    for (final language in ['en', 'ar']) {
      testWidgets(
        '$screen $language fits small screens with the countdown visible',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final l10n = lookupAppLocalizations(Locale(language));
          await _pumpPad(tester, flow: flow, language: language);
          for (final (size, scale) in const [
            (Size(320, 480), 1.0),
            (Size(640, 320), 1.0),
            (Size(320, 480), 2.0),
            (Size(360, 640), 2.0),
          ]) {
            tester.view.physicalSize = size;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$size at $scale');
            expect(find.text(l10n.pinTooManyAttempts('0:30')), findsOneWidget);
            await tester.ensureVisible(find.byIcon(Icons.backspace_outlined));
            await tester.pumpAndSettle();
            if (!flow) {
              expect(
                find.byIcon(Icons.fingerprint).hitTestable(),
                findsOneWidget,
              );
              expect(_semantics(tester), contains(l10n.pinUseBiometric));
            }
            expect(_semantics(tester), contains(l10n.pinDeleteDigit));
            await tester.ensureVisible(
              find.text(l10n.pinTooManyAttempts('0:30')),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }
}
