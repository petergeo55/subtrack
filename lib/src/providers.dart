import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/currencies.dart';

import 'data/backup/backup_codec.dart';
import 'data/db/database.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/subscription_repository.dart';
import 'domain/logic/fx.dart';
import 'domain/logic/insights.dart';
import 'domain/models/subscription.dart';
import 'services/export_service.dart';
import 'services/notification_service.dart';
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

final notificationServiceProvider = Provider(
  (_) => NotificationService.instance,
);

final notificationsEnabledProvider = FutureProvider(
  (ref) => ref.watch(notificationServiceProvider).areNotificationsEnabled(),
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(ref.watch(subscriptionRepoProvider)),
);

final premiumServiceProvider = ChangeNotifierProvider<PremiumService>((ref) {
  final service = PremiumService(ref.watch(sharedPrefsProvider));
  unawaited(service.init());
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
    final previous = state;
    final next = transform(previous);
    if (next.displayCurrency != previous.displayCurrency) {
      // Clear the old table before publishing the new base.
      await ref.read(subscriptionRepoProvider).clearFxRates();
    }
    // A PIN change may finish while the database is busy.
    await _save(identical(previous, state) ? next : transform(state));
  }

  Future<void> restore(BackupData data) async {
    final repo = ref.read(settingsRepoProvider);
    AppSettings restored() => repo.applyBackup(state, data.settings);

    // Change the rates and subscription rows in one database transaction.
    await ref
        .read(subscriptionRepoProvider)
        .replaceAll(
          subs: data.subscriptions,
          changes: data.priceChanges,
          renewals: data.renewals,
          partners: data.partners,
          partnerPayments: data.partnerPayments,
          clearRates: restored().displayCurrency != state.displayCurrency,
        );
    // Preserve local lock changes made while the import was running.
    await _save(restored());
  }

  Future<void> _save(AppSettings next) {
    state = next;
    return ref.read(settingsRepoProvider).save(next);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

// -------------------------------------------------------------------- data --

final subscriptionsProvider = StreamProvider<List<Subscription>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchAll(),
);

final subscriptionProvider = StreamProvider.autoDispose.family<Subscription?, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchById(id),
);

final priceChangesProvider = StreamProvider.autoDispose.family<List<PriceChange>, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchPriceChanges(id),
);

final renewalRecordsProvider = StreamProvider.autoDispose.family<List<RenewalRecord>, int>(
  (ref, id) => ref.watch(subscriptionRepoProvider).watchRenewals(id),
);

final partnersProvider = StreamProvider<List<Partner>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchPartners(),
);

final partnerPaymentsProvider = StreamProvider<List<PartnerPayment>>(
  (ref) => ref.watch(subscriptionRepoProvider).watchPartnerPayments(),
);

final fxRatesProvider = StreamProvider<Map<String, double>>((ref) {
  // Start a fresh query on a base change. Never expose the previous stream's
  // cached value while the new query is loading.
  ref.watch(settingsProvider.select((s) => s.displayCurrency));
  return ref.watch(subscriptionRepoProvider).watchFxRates();
});

final fxConverterProvider = Provider<FxConverter>((ref) {
  final display = ref.watch(settingsProvider.select((s) => s.displayCurrency));
  final rates = ref.watch(fxRatesProvider).asData?.value ?? const {};
  return FxConverter(displayCurrency: display, rates: rates);
});

// ---------------------------------------------------------------- insights --

final todayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// Watch the live stream directly. A shared derived provider can be paused
// with the hidden dashboard and invalidate its listeners during tab build.
List<Subscription> _subscriptions(Ref ref) =>
    ref.watch(subscriptionsProvider).value ?? const [];

final monthlyTotalProvider = Provider<SpendTotal>(
  (ref) => SpendingInsights.monthlyTotal(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);

final yearlyTotalProvider = Provider<SpendTotal>(
  (ref) => SpendingInsights.yearlyTotal(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);

final categorySpendProvider = Provider<List<CategorySpend>>(
  (ref) => SpendingInsights.byCategory(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);

final upcomingRenewalsProvider = Provider<List<UpcomingRenewal>>(
  (ref) => SpendingInsights.upcoming(
    _subscriptions(ref),
    now: ref.watch(todayProvider),
  ),
);

final trendPricesProvider = StreamProvider(
  (ref) => ref.watch(subscriptionRepoProvider).watchPriceChanges(),
);

final monthlyTrendProvider = Provider<List<MonthSpend>>((ref) {
  final months = ref.watch(premiumServiceProvider).chartMonthsAllowed();
  return SpendingInsights.monthlyTrend(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
    months: months,
    changes: ref.watch(trendPricesProvider).value ?? const [],
  );
});

final savingsHintProvider = Provider<SavingsHint?>(
  (ref) => SpendingInsights.savingsOpportunity(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
  ),
);

final cancelSavingsProvider = Provider<CancelSavings>(
  (ref) => SpendingInsights.cancelSavings(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);

final forecastProvider = Provider<ForecastWindow>(
  (ref) => SpendingInsights.upcomingCharges(
    _subscriptions(ref),
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);

final partnerDebtProvider = Provider<PartnerDebt>(
  (ref) => SpendingInsights.partnerDebt(
    _subscriptions(ref),
    ref.watch(partnersProvider).value ?? const [],
    ref.watch(partnerPaymentsProvider).value ?? const [],
    ref.watch(fxConverterProvider),
    now: ref.watch(todayProvider),
  ),
);
