import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/currencies.dart';

import 'data/db/database.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/subscription_repository.dart';
import 'domain/logic/fx.dart';
import 'domain/logic/insights.dart';
import 'domain/models/subscription.dart';
import 'services/export_service.dart';
import 'services/pin_service.dart';
import 'services/premium_service.dart';

// ---------------------------------------------------------- infrastructure --

/// Overridden in main() with the real instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

/// Overridden in tests with AppDatabase.forTesting.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final subscriptionRepoProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository(ref.watch(databaseProvider)),
);

final settingsRepoProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPrefsProvider)),
);

final pinServiceProvider = Provider<PinService>(
  (ref) => PinService(ref.watch(sharedPrefsProvider)),
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(ref.watch(subscriptionRepoProvider)),
);

final premiumServiceProvider = ChangeNotifierProvider<PremiumService>((ref) {
  final service = PremiumService(ref.watch(sharedPrefsProvider));
  service.init();
  return service;
});

// ----------------------------------------------------------------- settings --

/// Currency inferred from the device locale, resolved lazily (reading the
/// locale in main() before the engine delivers it yields garbage — seen as
/// "BYN" on an en-US device). Only trusted when the locale has a country and
/// the result is a real ISO code; otherwise USD.
final deviceCurrencyProvider = Provider<String>((ref) {
  final locale = ui.PlatformDispatcher.instance.locale;
  if (locale.countryCode == null || locale.countryCode!.isEmpty) return 'USD';
  try {
    final name = NumberFormat.simpleCurrency(
      locale: locale.toString(),
    ).currencyName;
    if (name != null && kIsoCurrencies.contains(name)) return name;
  } catch (_) {}
  return 'USD';
});

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref
        .read(settingsRepoProvider)
        .load(deviceCurrency: ref.read(deviceCurrencyProvider));
  }

  Future<void> update(AppSettings Function(AppSettings) transform) async {
    state = transform(state);
    await ref.read(settingsRepoProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

// -------------------------------------------------------------------- data --

final subscriptionsProvider = StreamProvider<List<Subscription>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchAll(),
);

final subscriptionProvider = StreamProvider.family<Subscription?, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchById(id),
);

final priceChangesProvider = StreamProvider.family<List<PriceChange>, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchPriceChanges(id),
);

final renewalRecordsProvider = StreamProvider.family<List<RenewalRecord>, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchRenewals(id),
);

final partnersProvider = StreamProvider<List<Partner>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchPartners(),
);

final partnerPaymentsProvider = StreamProvider<List<PartnerPayment>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchPartnerPayments(),
);

final fxRatesProvider = StreamProvider<Map<String, double>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchFxRates(),
);

final fxConverterProvider = Provider<FxConverter>((ref) {
  final display = ref.watch(settingsProvider.select((s) => s.displayCurrency));
  final rates = ref.watch(fxRatesProvider).value ?? const {};
  return FxConverter(displayCurrency: display, rates: rates);
});

// ---------------------------------------------------------------- insights --

final _activeSubsProvider = Provider<List<Subscription>>(
  (ref) => ref.watch(subscriptionsProvider).value ?? const [],
);

final monthlyTotalProvider = Provider<SpendTotal>(
  (ref) => SpendingInsights.monthlyTotal(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
  ),
);

final yearlyTotalProvider = Provider<SpendTotal>(
  (ref) => SpendingInsights.yearlyTotal(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
  ),
);

final categorySpendProvider = Provider<List<CategorySpend>>(
  (ref) => SpendingInsights.byCategory(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
  ),
);

final upcomingRenewalsProvider = Provider<List<UpcomingRenewal>>(
  (ref) => SpendingInsights.upcoming(
    ref.watch(_activeSubsProvider),
    now: DateTime.now(),
  ),
);

final monthlyTrendProvider = Provider<List<MonthSpend>>((ref) {
  final months = ref.watch(premiumServiceProvider).chartMonthsAllowed();
  return SpendingInsights.monthlyTrend(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
    now: DateTime.now(),
    months: months,
  );
});

final savingsHintProvider = Provider<SavingsHint?>(
  (ref) => SpendingInsights.savingsOpportunity(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
  ),
);

final cancelSavingsProvider = Provider<CancelSavings>(
  (ref) => SpendingInsights.cancelSavings(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
    now: DateTime.now(),
  ),
);

final forecastProvider = Provider<ForecastWindow>(
  (ref) => SpendingInsights.upcomingCharges(
    ref.watch(_activeSubsProvider),
    ref.watch(fxConverterProvider),
    now: DateTime.now(),
  ),
);

final partnerDebtProvider = Provider<PartnerDebt>(
  (ref) => SpendingInsights.partnerDebt(
    ref.watch(_activeSubsProvider),
    ref.watch(partnersProvider).value ?? const [],
    ref.watch(partnerPaymentsProvider).value ?? const [],
    ref.watch(fxConverterProvider),
    now: DateTime.now(),
  ),
);
