import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatform;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/app.dart';
import 'package:subtrack/src/core/theme/app_theme.dart';
import 'package:subtrack/src/presentation/widgets/premium_sheet.dart';
import 'package:subtrack/src/providers.dart';
import 'package:subtrack/src/services/notification_service.dart';
import 'package:subtrack/src/services/premium_service.dart';

class _Store extends InAppPurchasePlatform {
  final events = StreamController<List<PurchaseDetails>>.broadcast();
  List<PurchaseDetails> answer = [];
  final completed = <PurchaseDetails>[];
  int restores = 0;
  bool available = true;
  bool failAvailability = false;
  bool failRestore = false;
  bool failComplete = false;
  BillingResponse completeResponse = BillingResponse.ok;
  bool launch = true;
  bool? premiumAtCompletion;
  bool productFound = true;
  bool failLookup = false;
  int subscriptions = 0;
  int buys = 0;
  int lookups = 0;
  Completer<void>? lookupGate;
  Completer<void>? restoreGate;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream {
    subscriptions++;
    return events.stream;
  }

  @override
  Future<bool> isAvailable() async {
    lookups++;
    await lookupGate?.future;
    if (failAvailability) throw Exception('raw error');
    return available;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    if (failLookup) throw Exception('raw error');
    return ProductDetailsResponse(
      productDetails: [
        if (productFound)
          ProductDetails(
            id: PremiumService.productId,
            title: 'Premium',
            description: 'Premium',
            price: '5 USD',
            rawPrice: 5,
            currencyCode: 'USD',
          ),
      ],
      notFoundIDs: [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    buys++;
    return launch;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restores++;
    // Play answers with what it knew when it was asked.
    final result = answer;
    if (restoreGate case final gate?) await gate.future;
    if (failRestore) throw Exception('raw error');
    events.add(result);
  }

  @override
  Future<BillingResultWrapper> completePurchase(
    PurchaseDetails purchase,
  ) async {
    premiumAtCompletion = (await SharedPreferences.getInstance()).getBool(
      'isPremium',
    );
    completed.add(purchase);
    if (failComplete) throw Exception('raw error');
    // Like the Android plugin: a refusal is returned, not thrown.
    return BillingResultWrapper(responseCode: completeResponse);
  }
}

/// Stands in for the native side, below the real Android plugin.
class _PlayClient implements BillingClient {
  List<PurchaseWrapper> owned = [];
  Completer<void>? gate;
  int acknowledgements = 0;

  static const _ok = BillingResultWrapper(responseCode: BillingResponse.ok);

  @override
  Future<bool> isReady() async => true;

  @override
  Future<BillingResultWrapper> startConnection({
    required OnBillingServiceDisconnected onBillingServiceDisconnected,
    BillingChoiceMode billingChoiceMode = BillingChoiceMode.playBillingOnly,
    Object? pendingPurchasesParams,
  }) async => _ok;

  @override
  Future<ProductDetailsResponseWrapper> queryProductDetails({
    required List<ProductWrapper> productList,
  }) async => const ProductDetailsResponseWrapper(
    billingResult: _ok,
    productDetailsList: [],
  );

  @override
  Future<PurchasesResultWrapper> queryPurchases(ProductType type) async {
    final answer = type == ProductType.inapp ? owned : <PurchaseWrapper>[];
    if (gate case final gate?) await gate.future;
    return result(answer);
  }

  @override
  Future<BillingResultWrapper> acknowledgePurchase(String token) async {
    acknowledgements++;
    return const BillingResultWrapper(
      responseCode: BillingResponse.networkError,
    );
  }

  static PurchasesResultWrapper result(List<PurchaseWrapper> purchases) =>
      PurchasesResultWrapper(
        responseCode: BillingResponse.ok,
        billingResult: _ok,
        purchasesList: purchases,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseDetails _purchase(
  PurchaseStatus status, {
  String id = PremiumService.productId,
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
  bool acknowledged = false,
}) {
  final item = GooglePlayPurchaseDetails.fromPurchase(
    PurchaseWrapper(
      orderId: 'order',
      packageName: 'subtrack',
      purchaseTime: 1,
      purchaseToken: 'token',
      signature: '',
      products: [id],
      isAutoRenewing: false,
      originalJson: '{}',
      isAcknowledged: acknowledged,
      purchaseState: state,
    ),
  ).single..status = status;
  if (status == PurchaseStatus.error) {
    item.error = IAPError(source: 'play', code: 'error', message: 'raw error');
  }
  return item;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Store store;
  late SharedPreferences prefs;
  late PremiumService service;
  setUpAll(() {
    // Avoid registering a native billing client in the test process.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = _Store();
    InAppPurchasePlatform.instance = store;
    service = PremiumService(prefs);
  });
  tearDown(() async {
    service.dispose();
    await store.events.close();
  });

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  // Starts billing the way main() does, before any sheet is open.
  Future<void> startApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(),
        ),
      ),
    );
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    ).read(premiumServiceProvider);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, Type button) =>
      tester.widget<ButtonStyleButton>(find.byType(button)).enabled;

  for (final failure in [
    'missing price',
    'price error',
    'offline',
    'availability error',
  ]) {
    testWidgets('opening the sheet repeats the lookup after $failure', (
      tester,
    ) async {
      store.productFound = failure != 'missing price';
      store.failLookup = failure == 'price error';
      store.available = failure != 'offline';
      store.failAvailability = failure == 'availability error';
      await startApp(tester);
      final restores = store.restores;

      // Still failing: the buttons say so and nothing throws.
      showPremiumSheet(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(enabled(tester, FilledButton), isFalse);
      Navigator.pop(tester.element(find.byType(FilledButton)));
      await tester.pumpAndSettle();

      store
        ..productFound = true
        ..failLookup = false
        ..available = true
        ..failAvailability = false;
      showPremiumSheet(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(find.textContaining('5 USD'), findsOneWidget);
      expect(enabled(tester, FilledButton), isTrue);
      expect(enabled(tester, TextButton), isTrue);
      expect(store.subscriptions, 1);
      expect(store.restores, restores);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(store.buys, 1);
      store.events.add([_purchase(PurchaseStatus.canceled)]);
      await tester.pumpAndSettle();

      // Nothing is missing now, so opening again asks for nothing.
      final lookups = store.lookups;
      Navigator.pop(tester.element(find.byType(FilledButton)));
      await tester.pumpAndSettle();
      showPremiumSheet(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(store.lookups, lookups);
    });
  }

  testWidgets('a sheet opened during a lookup does not start another', (
    tester,
  ) async {
    store.lookupGate = Completer<void>();
    await startApp(tester);
    for (var i = 0; i < 2; i++) {
      showPremiumSheet(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(store.lookups, 1);
      expect(store.subscriptions, 1);
      if (i == 0) Navigator.pop(tester.element(find.byType(FilledButton)));
      await tester.pumpAndSettle();
    }
    store.lookupGate!.complete();
    await tester.pumpAndSettle();
    expect(enabled(tester, FilledButton), isTrue);
    expect(store.lookups, 1);
  });

  testWidgets('a repeated lookup without a store keeps cached Premium', (
    tester,
  ) async {
    await prefs.setBool('isPremium', true);
    store.available = false;
    await startApp(tester);
    showPremiumSheet(tester.element(find.byType(Scaffold)));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(prefs.getBool('isPremium'), isTrue);
    expect(store.restores, 0);
  });

  test(
    'a restore item carrying an error cannot grant or revoke Premium',
    () async {
      await prefs.setBool('isPremium', true);
      store.answer = [
        _purchase(PurchaseStatus.error)..status = PurchaseStatus.restored,
      ];
      await service.init();
      await flush();
      expect(service.isPremium, isTrue);
      expect(service.lastError, isNull);
      await prefs.setBool('isPremium', false);
      await service.restore();
      await flush();
      expect(service.isPremium, isFalse);
      expect(service.lastError, BillingMessage.restoreFailed);
      expect(store.completed, isEmpty);
    },
  );

  test(
    'an empty Play success event cannot leave the buy spinner running',
    () async {
      await service.init();
      await service.buy();
      store.events.add([_purchase(PurchaseStatus.purchased, id: '')]);
      await flush();
      expect(service.purchasePending, isFalse);
      expect(service.isPremium, isFalse);
      expect(store.completed, isEmpty);
    },
  );

  for (final status in [PurchaseStatus.canceled, PurchaseStatus.error]) {
    test('empty id $status clears the buy spinner', () async {
      await service.init();
      await service.buy();
      expect(service.purchasePending, isTrue);
      store.events.add([_purchase(status, id: '')]);
      await flush();
      expect(service.purchasePending, isFalse);
      expect(service.isPremium, isFalse);
      expect(store.completed, isEmpty);
    });
  }

  for (final result in ['ok', 'refused', 'thrown']) {
    test('acknowledgement ($result) is repeated on resume until Play confirms '
        'it', () async {
      store
        ..failComplete = result == 'thrown'
        ..completeResponse = result == 'refused'
            ? BillingResponse.networkError
            : BillingResponse.ok;
      await service.init();
      await flush();
      await service.checkAcknowledgement();
      expect(store.restores, 1, reason: 'nothing to confirm yet');

      store.events.add([_purchase(PurchaseStatus.purchased)]);
      await flush();
      expect(store.completed, hasLength(1));
      store.answer = [_purchase(PurchaseStatus.restored)];
      for (var i = 1; i <= 2; i++) {
        await service.checkAcknowledgement();
        await flush();
        expect(store.restores, 1 + i);
        expect(store.completed, hasLength(1 + i));
        expect(service.isPremium, isTrue);
        expect(service.lastError, isNull);
      }

      store.answer = [_purchase(PurchaseStatus.restored, acknowledged: true)];
      await service.checkAcknowledgement();
      await flush();
      expect(store.restores, 4);
      expect(store.completed, hasLength(3));
      await service.checkAcknowledgement();
      expect(store.restores, 4, reason: 'Play confirmed it');
      expect(service.isPremium, isTrue);
    });
  }

  test('an unacknowledged startup item is checked again on resume', () async {
    store.answer = [_purchase(PurchaseStatus.restored)];
    await service.init();
    await flush();
    await service.checkAcknowledgement();
    await flush();
    expect(store.restores, 2);
    expect(store.completed, hasLength(2));
  });

  test('a failed check stays silent and is tried on the next resume', () async {
    await service.init();
    store.events.add([_purchase(PurchaseStatus.purchased)]);
    await flush();
    store.failRestore = true;
    await service.checkAcknowledgement();
    await flush();
    expect(store.restores, 2);
    expect(service.isPremium, isTrue);
    expect(service.lastError, isNull);
    store.failRestore = false;
    // Play refunded the payment. That also ends the checks.
    await service.checkAcknowledgement();
    await flush();
    expect(store.restores, 3);
    expect(service.isPremium, isFalse);
    expect(service.lastError, isNull);
    await service.checkAcknowledgement();
    expect(store.restores, 3);
  });

  test('a check never overlaps a buy, a restore or another check', () async {
    await service.init();
    store.events.add([_purchase(PurchaseStatus.purchased)]);
    await flush();
    store.answer = [_purchase(PurchaseStatus.restored)];

    store.restoreGate = Completer<void>();
    final manual = service.restore();
    await service.checkAcknowledgement();
    expect(store.restores, 2);
    store.restoreGate!.complete();
    await manual;
    await flush();

    store.restoreGate = Completer<void>();
    final check = service.checkAcknowledgement();
    await service.checkAcknowledgement();
    expect(store.restores, 3);
    store.restoreGate!.complete();
    await check;
    await flush();

    // Premium blocks buying while a payment is unconfirmed, so force it off.
    await prefs.setBool('isPremium', false);
    await service.buy();
    expect(service.purchasePending, isTrue);
    await service.checkAcknowledgement();
    expect(store.restores, 3);
  });

  for (final failure in [false, true]) {
    test('a manual restore during a check gets a result '
        '(failure: $failure)', () async {
      await service.init();
      store.events.add([_purchase(PurchaseStatus.purchased)]);
      await flush();
      store
        ..failRestore = failure
        ..restoreGate = Completer<void>();
      final check = service.checkAcknowledgement();
      await service.restore();
      expect(store.restores, 2);
      store.restoreGate!.complete();
      await check;
      await flush();
      expect(
        service.lastError,
        failure ? BillingMessage.restoreFailed : BillingMessage.restoreNothing,
      );
      await service.restore();
      expect(store.restores, 3, reason: 'Restore is not blocked');
    });
  }

  test('the real Android plugin keeps, confirms and revokes Premium', () async {
    final play = _PlayClient();
    late PurchasesUpdatedListener updated;
    InAppPurchasePlatform.instance = InAppPurchaseAndroidPlatform(
      manager: BillingClientManager(
        billingClientFactory: (listener, _) {
          updated = listener;
          return play;
        },
      ),
    );
    PurchaseWrapper bought({bool acknowledged = false}) =>
        (_purchase(PurchaseStatus.purchased, acknowledged: acknowledged)
                as GooglePlayPurchaseDetails)
            .billingClientPurchase;
    await service.init();
    await flush();

    // Approved while an older, empty restore is still running.
    play.gate = Completer<void>();
    final restoring = service.restore();
    await flush();
    updated(_PlayClient.result([bought()]));
    await flush();
    play.gate!.complete();
    await restoring;
    await flush();
    expect(service.isPremium, isTrue);
    expect(play.acknowledgements, 1);

    // The refused acknowledgement did not throw, yet it is repeated.
    play.owned = [bought()];
    await service.checkAcknowledgement();
    await flush();
    expect(play.acknowledgements, 2);
    play.owned = [bought(acknowledged: true)];
    await service.checkAcknowledgement();
    await flush();
    expect(play.acknowledgements, 2);
    expect(service.isPremium, isTrue);
    expect(service.lastError, isNull);

    play.owned = [];
    await service.restore();
    await flush();
    expect(service.isPremium, isFalse);
    expect(service.lastError, BillingMessage.restoreNothing);
  });

  testWidgets('returning to the app checks an unconfirmed payment', (
    tester,
  ) async {
    void lifecycle(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    lifecycle(AppLifecycleState.resumed);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          subscriptionsProvider.overrideWith((_) => const Stream.empty()),
          fxRatesProvider.overrideWith((_) => const Stream.empty()),
          notificationServiceProvider.overrideWithValue(
            NotificationService.forTesting(),
          ),
        ],
        child: const SubtrackApp(),
      ),
    );
    final premium = ProviderScope.containerOf(
      tester.element(find.byType(SubtrackApp)),
    ).read(premiumServiceProvider);
    await tester.pumpAndSettle();
    Future<void> comeBack() async {
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    await comeBack();
    expect(store.restores, 1, reason: 'only the startup restore');
    store
      ..completeResponse = BillingResponse.networkError
      ..events.add([_purchase(PurchaseStatus.purchased)]);
    await tester.pumpAndSettle();
    store.answer = [_purchase(PurchaseStatus.restored, acknowledged: true)];
    await comeBack();
    expect(store.restores, 2);
    expect(premium.isPremium, isTrue);
    await comeBack();
    expect(store.restores, 2);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, stale) in [
    ('empty', <PurchaseDetails>[]),
    (
      'pending',
      [_purchase(PurchaseStatus.restored, state: PurchaseStateWrapper.pending)],
    ),
  ]) {
    test('$name restore answer older than a payment keeps Premium', () async {
      await service.init();
      await flush();
      store
        ..answer = stale
        ..restoreGate = Completer<void>();
      final restoring = service.restore();
      store.events.add([_purchase(PurchaseStatus.purchased)]);
      store.restoreGate!.complete();
      await restoring;
      await flush();
      expect(service.isPremium, isTrue);
      expect(service.lastError, isNull);
      expect(service.purchasePending, isFalse);

      // The restore ended. The next answer is newer than the payment, so an
      // empty one is a refund.
      store.answer = [];
      final restores = store.restores;
      await service.restore();
      await flush();
      expect(store.restores, restores + 1);
      expect(service.isPremium, isFalse);
      expect(service.lastError, BillingMessage.restoreNothing);
      await service.buy();
      expect(store.buys, 1);
    });
  }

  test('a restore that fails after a payment ends and keeps Premium', () async {
    await service.init();
    await flush();
    store
      ..failRestore = true
      ..restoreGate = Completer<void>();
    final restoring = service.restore();
    store.events.add([_purchase(PurchaseStatus.purchased)]);
    await flush();
    store.restoreGate!.complete();
    await restoring;
    expect(service.isPremium, isTrue);
    expect(service.lastError, BillingMessage.restoreFailed);
    store
      ..failRestore = false
      ..answer = [];
    await service.restore();
    await flush();
    expect(service.isPremium, isFalse);
  });

  test('pending restore does not grant or acknowledge', () async {
    await service.init();
    store.answer = [
      _purchase(PurchaseStatus.restored, state: PurchaseStateWrapper.pending),
    ];
    await service.restore();
    await flush();
    expect(service.isPremium, isFalse);
    expect(store.completed, isEmpty);
    expect(service.purchasePending, isTrue);
  });

  test(
    'startup restores once and grants before acknowledging only owned items',
    () async {
      final owned = _purchase(PurchaseStatus.restored);
      store.answer = [
        owned,
        _purchase(PurchaseStatus.restored, state: PurchaseStateWrapper.pending),
      ];
      store.failComplete = true;
      await service.init();
      await flush();
      expect(store.restores, 1);
      expect(service.isPremium, isTrue);
      expect(service.purchasePending, isFalse);
      expect(store.completed, [owned]);
      expect(store.premiumAtCompletion, isTrue);
      store.failComplete = false;
      service.dispose();
      service = PremiumService(prefs);
      await service.init();
      await flush();
      expect(store.completed, [owned, owned]);
    },
  );

  test('empty startup answer removes cached Premium silently', () async {
    await prefs.setBool('isPremium', true);
    await service.init();
    await flush();
    expect(
      service.isPremium,
      const bool.fromEnvironment('OWNER_PREMIUM') ||
          const bool.fromEnvironment('DEMO_DATA'),
    );
    expect(service.lastError, isNull);
  });

  test(
    'unrelated live events leave ownership alone, full restore recomputes',
    () async {
      await service.init();
      store.events.add([_purchase(PurchaseStatus.purchased)]);
      await flush();
      expect(service.isPremium, isTrue);
      store.events.add([_purchase(PurchaseStatus.purchased, id: 'other')]);
      await flush();
      expect(service.isPremium, isTrue);
      store.events.add([_purchase(PurchaseStatus.restored, id: 'other')]);
      await flush();
      expect(service.isPremium, isFalse);
    },
  );

  for (final failure in ['offline', 'availability error', 'restore error']) {
    test('startup $failure keeps cached Premium silently', () async {
      await prefs.setBool('isPremium', true);
      store.available = failure != 'offline';
      store.failAvailability = failure == 'availability error';
      store.failRestore = failure == 'restore error';
      await service.init();
      await flush();
      expect(service.isPremium, isTrue);
      expect(service.lastError, isNull);
      expect(store.restores, failure == 'restore error' ? 1 : 0);
    });
  }

  test(
    'empty, unrelated and unspecified purchases never grant or complete',
    () async {
      await service.init();
      store.events.add([
        _purchase(PurchaseStatus.purchased, id: ''),
        _purchase(PurchaseStatus.purchased, id: 'other'),
        _purchase(
          PurchaseStatus.purchased,
          state: PurchaseStateWrapper.unspecified_state,
        ),
      ]);
      await flush();
      expect(service.isPremium, isFalse);
      expect(store.completed, isEmpty);
    },
  );

  test('false launch clears pending and reports failure', () async {
    store.launch = false;
    await service.init();
    await service.buy();
    expect(service.purchasePending, isFalse);
    expect(service.lastError, isNotNull);
  });

  for (final (language, waiting, failed, nothing, unavailable) in [
    (
      'en',
      'Your payment is still pending. Premium unlocks once Google Play confirms it.',
      'The purchase did not go through. Try again.',
      'No previous purchase found on this Google account.',
      'Could not reach Google Play. Try again later.',
    ),
    (
      'ar',
      'الدفع لا يزال معلّقًا. سيتم تفعيل بريميوم عندما يؤكده Google Play.',
      'عملية الشراء لم تتم. حاول مرة أخرى.',
      'لا توجد مشتريات سابقة على حساب Google هذا.',
      'تعذّر الاتصال بـ Google Play. حاول لاحقًا.',
    ),
  ]) {
    testWidgets('Premium sheet in $language shows localized Play results', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(),
          ),
        ),
      );
      showPremiumSheet(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(find.text(nothing), findsNothing);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      store.events.add([
        _purchase(PurchaseStatus.pending, state: PurchaseStateWrapper.pending),
      ]);
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(waiting), findsOneWidget);
      store.events.add([_purchase(PurchaseStatus.error)]);
      await tester.pumpAndSettle();
      expect(find.text(failed), findsOneWidget);
      expect(find.textContaining('raw error'), findsNothing);
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(find.text(nothing), findsOneWidget);
      store.failRestore = true;
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(find.text(unavailable), findsOneWidget);
      expect(find.textContaining('raw error'), findsNothing);
    });
  }
}
