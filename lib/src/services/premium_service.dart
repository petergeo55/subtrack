import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum BillingMessage { purchaseFailed, restoreNothing, restoreFailed }

/// Premium gating + Google Play Billing.
///
/// One non-consumable product: [productId]. The entitlement is cached in
/// SharedPreferences so the app works offline (Play still re-verifies through
/// its own cache when restore is called).
///
/// Free tier: up to [freeSubscriptionLimit] active subscriptions, reminders,
/// trial tracking, PIN lock, home-screen widget, JSON backup, basic totals.
/// Premium: unlimited subscriptions, CSV export, custom icons, and advanced
/// insights (spending trends, category analysis, savings finder).
class PremiumService extends ChangeNotifier {
  PremiumService(this._prefs);

  static const productId = 'premium_lifetime';
  static const freeSubscriptionLimit = 5;
  static const freeChartMonths = 3;
  static const _kPremium = 'isPremium';

  final SharedPreferences _prefs;
  late final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _purchasesSub;
  bool _storeAvailable = false;
  bool _lookingUp = false;
  ProductDetails? _product;
  BillingMessage? lastError;
  bool _buying = false;
  bool _manualRestore = false;

  /// Counts events that report an owned item.
  int _ownedEvents = 0;

  /// [_ownedEvents] when the running restore was requested, else null. Only
  /// one restore runs at a time, so the next answer belongs to it.
  int? _restoreRequest;

  /// Play has not yet reported the owned item as acknowledged.
  bool _acknowledgementUnproven = false;
  bool _disposed = false;
  bool paymentWaiting = false;
  bool get purchasePending => _buying || paymentWaiting;

  /// Compile-time premium unlock. DEMO_DATA covers demo/screenshot builds;
  /// OWNER_PREMIUM covers the owner's personal sideloaded build (real data,
  /// no Play Billing). Both default to false — never true in store builds.
  static const _demoPremium =
      bool.fromEnvironment('DEMO_DATA') ||
      bool.fromEnvironment('OWNER_PREMIUM');

  bool get isPremium => _demoPremium || (_prefs.getBool(_kPremium) ?? false);
  bool get storeAvailable => _storeAvailable;
  ProductDetails? get product => _product;

  // ------------------------------------------------------------- gating --

  bool canAddSubscription(int currentActiveCount) =>
      isPremium || currentActiveCount < freeSubscriptionLimit;

  int chartMonthsAllowed() => isPremium ? 12 : freeChartMonths;

  bool get canExportCsv => isPremium;
  bool get canExportPdf => isPremium;
  bool get canUseCustomIcons => isPremium;

  /// Any "days before" offset (1..30) plus a chosen notification hour. Free
  /// keeps the 1/3/7-day presets at 09:00.
  bool get canUseCustomReminders => isPremium;

  /// Spending trends, category analysis and the savings finder on the
  /// Insights tab. Basic totals (average monthly spend, savings-since-cancel)
  /// stay free.
  bool get canSeeAdvancedInsights => isPremium;

  // ------------------------------------------------------------ billing --

  Future<void> init() async {
    if (_purchasesSub != null || _disposed) return;
    try {
      _purchasesSub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object _) {
          _restoreRequest = null;
          if (_manualRestore) {
            _restoreFailed();
          } else if (purchasePending) {
            _finishPurchase(BillingMessage.purchaseFailed);
          }
        },
      );
    } catch (_) {
      return; // Without the stream, a payment could go unnoticed.
    }
    await _lookUp(restore: true);
  }

  /// Repeats the startup lookup if it did not find the store or the product.
  Future<void> retryLookup() async {
    if (_storeAvailable && _product != null) return;
    await _lookUp();
  }

  Future<void> _lookUp({bool restore = false}) async {
    if (_lookingUp || _disposed || _purchasesSub == null) return;
    _lookingUp = true;
    try {
      if (!await _iap.isAvailable() || _disposed) return;
      // Ownership is independent of whether the price lookup succeeds.
      if (restore) await _requestRestore();
      if (_disposed) return;
      _storeAvailable = true;
      final response = await _iap.queryProductDetails(const {productId});
      _product = response.productDetails
          .where((p) => p.id == productId)
          .firstOrNull;
    } catch (_) {
      // Best effort. Opening the Premium sheet tries again.
    } finally {
      _lookingUp = false;
    }
    _notify();
  }

  Future<void> buy() async {
    final p = _product;
    if (p == null || isPremium || purchasePending || _manualRestore) return;
    _buying = true;
    lastError = null;
    _notify();
    try {
      final launched = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
      if (!launched && _buying) _finishPurchase(BillingMessage.purchaseFailed);
    } catch (_) {
      if (_buying) _finishPurchase(BillingMessage.purchaseFailed);
    }
  }

  Future<void> restore() async {
    if (_manualRestore || _buying) return;
    _manualRestore = true;
    lastError = null;
    _notify();
    await _requestRestore();
  }

  /// A manual restore during a silent one shares its answer. The request stays
  /// open when this returns: the plugin has sent the answer by then, but
  /// [_onPurchases] receives it later and closes the request.
  Future<void> _requestRestore() async {
    if (_restoreRequest != null) return;
    _restoreRequest = _ownedEvents;
    try {
      await _iap.restorePurchases();
    } catch (_) {
      // No reliable answer. Keep the cached entitlement.
      _restoreRequest = null;
      if (_manualRestore) _restoreFailed();
    }
  }

  /// Call when the app resumes. Play refunds a payment that is not acknowledged
  /// within three days, so ask again until it reports the item as acknowledged.
  /// [_onPurchases] repeats the acknowledgement if the answer still lacks it.
  Future<void> checkAcknowledgement() async {
    if (!_acknowledgementUnproven || _buying || _manualRestore || _disposed) {
      return;
    }
    await _requestRestore();
  }

  void _restoreFailed() {
    _manualRestore = false;
    lastError = BillingMessage.restoreFailed;
    _notify();
  }

  void _finishPurchase(BillingMessage? message, {bool waiting = false}) {
    _buying = false;
    paymentWaiting = waiting;
    lastError = message;
    _notify();
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    // Play returns a full snapshot on restore, including an empty list.
    final snapshot = purchases.every(
      (p) => p.status == PurchaseStatus.restored,
    );
    final manual = snapshot && _manualRestore;
    final request = snapshot ? _restoreRequest : null;
    if (snapshot) {
      _manualRestore = false;
      _restoreRequest = null;
    }
    final owned = <PurchaseDetails>[];
    var waiting = false;
    var canceled = false;
    var failed = false;
    for (final purchase in purchases) {
      if (purchase.productID != productId && purchase.productID.isNotEmpty) {
        continue;
      }
      if (purchase.status == PurchaseStatus.canceled) {
        canceled = true;
      } else if (purchase.status == PurchaseStatus.error ||
          purchase.error != null ||
          (_buying && purchase.productID.isEmpty)) {
        failed = true;
      } else if (purchase.productID == productId) {
        // The Android plugin also labels pending payments as restored.
        final state = purchase is GooglePlayPurchaseDetails
            ? purchase.billingClientPurchase.purchaseState
            : null;
        if (purchase.status == PurchaseStatus.pending ||
            state == PurchaseStateWrapper.pending) {
          waiting = true;
        } else if ((purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored) &&
            (state == null || state == PurchaseStateWrapper.purchased)) {
          owned.add(purchase);
        }
      }
    }

    // Everything up to here runs before any await, in the order of the stream.
    if (owned.isNotEmpty) {
      _ownedEvents++;
      _acknowledgementUnproven = owned.any((p) => p.pendingCompletePurchase);
    } else if (request != null && request != _ownedEvents) {
      // Requested before the latest owned event, so it cannot revoke it.
      _notify();
      return;
    }
    if (snapshot && failed && owned.isEmpty) {
      if (manual) _restoreFailed();
      return;
    }
    if (owned.isEmpty && !snapshot && !waiting && !failed && !canceled) return;
    if (owned.isEmpty && snapshot) _acknowledgementUnproven = false;
    if (owned.isNotEmpty || snapshot) {
      await _setPremium(owned.isNotEmpty);
    }
    if (owned.isNotEmpty) {
      _finishPurchase(null);
      for (final item in owned) {
        if (!item.pendingCompletePurchase) continue;
        try {
          await _iap.completePurchase(item);
        } catch (_) {
          // Not proof either way: Android returns most failures instead of
          // throwing. Only a later restore answer settles it.
        }
      }
    } else if (waiting) {
      _finishPurchase(null, waiting: true);
    } else if (snapshot) {
      _finishPurchase(manual ? BillingMessage.restoreNothing : null);
    } else {
      _finishPurchase(failed ? BillingMessage.purchaseFailed : null);
    }
  }

  Future<void> _setPremium(bool value) async {
    try {
      await _prefs.setBool(_kPremium, value);
    } catch (_) {
      // SharedPreferences updates its in-memory cache before writing to disk.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _purchasesSub?.cancel();
    super.dispose();
  }
}
