import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _purchasesSub;
  bool _storeAvailable = false;
  ProductDetails? _product;
  String? lastError;
  bool purchasePending = false;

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
    _purchasesSub ??= _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) {
        lastError = '$e';
        purchasePending = false;
        notifyListeners();
      },
    );

    _storeAvailable = await _iap.isAvailable();
    if (!_storeAvailable) {
      notifyListeners();
      return;
    }

    final response = await _iap.queryProductDetails(const {productId});
    if (response.productDetails.isNotEmpty) {
      _product = response.productDetails.first;
    }
    notifyListeners();
  }

  Future<void> buy() async {
    final p = _product;
    if (p == null || purchasePending) return;
    purchasePending = true;
    lastError = null;
    notifyListeners();
    try {
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
    } catch (e) {
      purchasePending = false;
      lastError = '$e';
      notifyListeners();
    }
  }

  Future<void> restore() async {
    lastError = null;
    notifyListeners();
    await _iap.restorePurchases();
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != productId) continue;

      switch (purchase.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          await _setPremium(true);
          purchasePending = false;
        case PurchaseStatus.pending:
          // Slow payment methods (e.g. cash codes): keep the UI in a
          // "pending" state — Play will deliver the final status later.
          purchasePending = true;
        case PurchaseStatus.error:
          purchasePending = false;
          lastError = purchase.error?.message;
        case PurchaseStatus.canceled:
          purchasePending = false;
      }

      // Always complete delivered transactions or Play refunds them.
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
    notifyListeners();
  }

  Future<void> _setPremium(bool value) async {
    await _prefs.setBool(_kPremium, value);
  }

  @override
  void dispose() {
    _purchasesSub?.cancel();
    super.dispose();
  }
}
