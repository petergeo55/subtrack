import '../models/subscription.dart';
import 'cycle_math.dart';
import 'fx.dart';
import 'renewal_calc.dart';

/// Aggregations for the Dashboard and Insights screens.
/// All money values are in display-currency minor units.
class SpendingInsights {
  const SpendingInsights._();

  /// Total normalized monthly spend of [subs] (active only; free trials that
  /// haven't started billing cost nothing).
  static SpendTotal monthlyTotal(
    List<Subscription> subs,
    FxConverter fx, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    var total = 0.0;
    var approx = false;
    for (final s in subs.where(
      (s) => s.status == SubStatus.active && !s.inTrial(ref),
    )) {
      final converted = fx.toDisplayMinor(
        CycleMath.monthlyCost(s.priceMinor, s.cycle),
        s.currencyCode,
      );
      total += converted.minor;
      approx |= converted.usedFallback;
    }
    return SpendTotal(minor: total, isApproximate: approx);
  }

  static SpendTotal yearlyTotal(
    List<Subscription> subs,
    FxConverter fx, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    var total = 0.0;
    var approx = false;
    for (final s in subs.where(
      (s) => s.status == SubStatus.active && !s.inTrial(ref),
    )) {
      final converted = fx.toDisplayMinor(
        CycleMath.yearlyCost(s.priceMinor, s.cycle),
        s.currencyCode,
      );
      total += converted.minor;
      approx |= converted.usedFallback;
    }
    return SpendTotal(minor: total, isApproximate: approx);
  }

  /// Monthly spend per category, sorted descending.
  static List<CategorySpend> byCategory(
    List<Subscription> subs,
    FxConverter fx, {
    DateTime? now,
  }) {
    // Consistent with monthlyTotal: running free trials cost nothing.
    final ref = now ?? DateTime.now();
    final map = <SubCategory, double>{};
    for (final s in subs.where(
      (s) => s.status == SubStatus.active && !s.inTrial(ref),
    )) {
      final v = fx
          .toDisplayMinor(
            CycleMath.monthlyCost(s.priceMinor, s.cycle),
            s.currencyCode,
          )
          .minor;
      map[s.category] = (map[s.category] ?? 0) + v;
    }
    final total = map.values.fold(0.0, (a, b) => a + b);
    final out =
        map.entries
            .map(
              (e) => CategorySpend(
                category: e.key,
                minor: e.value,
                share: total == 0 ? 0 : e.value / total,
              ),
            )
            .toList()
          ..sort((a, b) => b.minor.compareTo(a.minor));
    return out;
  }

  /// Estimated scheduled spend per calendar month for the trailing [months] months
  /// (including the current one), derived from renewal dates.
  static List<MonthSpend> monthlyTrend(
    List<Subscription> subs,
    FxConverter fx, {
    required DateTime now,
    int months = 12,
    List<PriceChange> changes = const [],
  }) {
    final buckets = <_YearMonth, double>{};
    final start = DateTime(now.year, now.month - (months - 1), 1);
    final end = DateTime(now.year, now.month + 1, 0); // last day of this month

    final history = <int, List<PriceChange>>{};
    for (final change in changes) {
      (history[change.subscriptionId] ??= []).add(change);
    }
    for (final s in subs) {
      final stopped = s.status == SubStatus.active ? null : s.statusChangedAt;
      if (s.status != SubStatus.active && stopped == null) continue;
      // Repository supplies changes oldest first, including same-day edits.
      final prices = history[s.id] ?? const <PriceChange>[];
      var index = 0;
      var price = prices.isEmpty ? s.priceMinor : prices.first.oldPriceMinor;
      for (final due in RenewalCalculator.renewalsThrough(
        s.firstBillingDate,
        s.cycle,
        from: start,
        until: end,
      )) {
        final ym = _YearMonth(due.year, due.month);
        if (stopped != null && RenewalCalculator.daysUntil(due, stopped) >= 0) {
          break;
        }
        while (index < prices.length &&
            RenewalCalculator.daysUntil(prices[index].changedAt, due) <= 0) {
          price = prices[index++].newPriceMinor;
        }
        final v = fx.toDisplayMinor(price, s.currencyCode).minor;
        buckets[ym] = (buckets[ym] ?? 0) + v;
      }
    }

    return List.generate(months, (i) {
      final d = DateTime(now.year, now.month - (months - 1) + i, 1);
      final ym = _YearMonth(d.year, d.month);
      return MonthSpend(year: d.year, month: d.month, minor: buckets[ym] ?? 0);
    });
  }

  /// Exact total of every renewal falling in the next [days] days (real
  /// dates, not cycle averages) — "what will actually hit my card". Premium
  /// forecast card.
  static ForecastWindow upcomingCharges(
    List<Subscription> subs,
    FxConverter fx, {
    required DateTime now,
    int days = 30,
  }) {
    final end = DateTime(now.year, now.month, now.day + days);
    var total = 0.0;
    var count = 0;
    for (final s in subs) {
      if (s.status != SubStatus.active) continue;
      final dates = RenewalCalculator.renewalsThrough(
        s.firstBillingDate,
        s.cycle,
        from: DateTime(now.year, now.month, now.day + 1),
        until: end,
      );
      total +=
          fx.toDisplayMinor(s.priceMinor, s.currencyCode).minor * dates.length;
      count += dates.length;
    }
    return ForecastWindow(days: days, totalMinor: total, renewalCount: count);
  }

  /// Every renewal of every active subscription that falls inside
  /// [year]/[month], keyed by day-of-month. Weekly/short-custom cycles can
  /// appear several times. Used by the calendar screen.
  static Map<int, List<Subscription>> renewalsInMonth(
    List<Subscription> subs, {
    required int year,
    required int month,
  }) {
    final monthStart = DateTime(year, month, 1);
    final monthEnd = DateTime(year, month + 1, 0);
    final byDay = <int, List<Subscription>>{};
    for (final s in subs) {
      if (s.status != SubStatus.active) continue;
      final dates = RenewalCalculator.renewalsThrough(
        s.firstBillingDate,
        s.cycle,
        from: monthStart,
        until: monthEnd,
      );
      for (final d in dates) {
        (byDay[d.day] ??= []).add(s);
      }
    }
    return byDay;
  }

  /// Active subscriptions sorted by next renewal date (soonest first).
  static List<UpcomingRenewal> upcoming(
    List<Subscription> subs, {
    required DateTime now,
  }) {
    final list = subs.where((s) => s.status == SubStatus.active).map((s) {
      final next = RenewalCalculator.nextRenewal(
        s.firstBillingDate,
        s.cycle,
        after: now,
      );
      return UpcomingRenewal(
        subscription: s,
        renewalDate: next,
        daysLeft: RenewalCalculator.daysUntil(next, now),
      );
    }).toList()..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
    return list;
  }

  /// Money not spent since each paused/archived subscription stopped:
  /// monthly cost × months elapsed since [Subscription.statusChangedAt].
  /// The dopamine feature — proves the app pays for itself.
  static CancelSavings cancelSavings(
    List<Subscription> subs,
    FxConverter fx, {
    required DateTime now,
  }) {
    final items = <CancelSavingItem>[];
    var total = 0.0;
    for (final s in subs) {
      if (s.status == SubStatus.active || s.statusChangedAt == null) continue;
      final months =
          now.difference(s.statusChangedAt!).inDays / (365.2425 / 12);
      if (months <= 0) continue;
      final savedMinor =
          fx
              .toDisplayMinor(
                CycleMath.monthlyCost(s.priceMinor, s.cycle),
                s.currencyCode,
              )
              .minor *
          months;
      if (savedMinor < 1) continue;
      items.add(CancelSavingItem(subscription: s, savedMinor: savedMinor));
      total += savedMinor;
    }
    items.sort((a, b) => b.savedMinor.compareTo(a.savedMinor));
    return CancelSavings(totalMinor: total, items: items);
  }

  /// Naive overlap detection: ≥2 active subscriptions in the same category
  /// (entertainment or music) suggests consolidation savings equal to the
  /// cheapest one's monthly cost.
  static SavingsHint? savingsOpportunity(
    List<Subscription> subs,
    FxConverter fx,
  ) {
    for (final cat in [SubCategory.entertainment, SubCategory.music]) {
      final inCat = subs
          .where((s) => s.status == SubStatus.active && s.category == cat)
          .toList();
      if (inCat.length >= 2) {
        final monthlies =
            inCat
                .map(
                  (s) => fx
                      .toDisplayMinor(
                        CycleMath.monthlyCost(s.priceMinor, s.cycle),
                        s.currencyCode,
                      )
                      .minor,
                )
                .toList()
              ..sort();
        return SavingsHint(
          category: cat,
          overlapCount: inCat.length,
          potentialMonthlySavingMinor: monthlies.first,
        );
      }
    }
    return null;
  }

  static bool isPartnerPaid(
    Partner partner,
    List<PartnerPayment> payments,
    DateTime due,
  ) => payments.any(
    (pay) =>
        pay.partnerId == partner.id &&
        RenewalCalculator.daysUntil(pay.periodDue, due) == 0,
  );

  /// What partners still owe for the CURRENT billing period of each active
  /// subscription (the period whose renewal is next). A share counts as owed
  /// until a payment row exists for that exact period. Display-currency minor.
  static PartnerDebt partnerDebt(
    List<Subscription> subs,
    List<Partner> partners,
    List<PartnerPayment> payments,
    FxConverter fx, {
    required DateTime now,
  }) {
    var total = 0.0;
    var unpaidCount = 0;
    for (final s in subs.where((s) => s.status == SubStatus.active)) {
      final subPartners = partners.where((p) => p.subscriptionId == s.id);
      if (subPartners.isEmpty) continue;
      final due = RenewalCalculator.nextRenewal(
        s.firstBillingDate,
        s.cycle,
        after: now,
      );
      for (final p in subPartners) {
        final paid = isPartnerPaid(p, payments, due);
        if (!paid) {
          total += fx.toDisplayMinor(p.shareMinor, s.currencyCode).minor;
          unpaidCount++;
        }
      }
    }
    return PartnerDebt(totalMinor: total, unpaidCount: unpaidCount);
  }
}

class PartnerDebt {
  const PartnerDebt({required this.totalMinor, required this.unpaidCount});

  /// Unpaid shares for current periods, in display-currency minor units.
  final double totalMinor;

  /// How many partner-shares are still unpaid.
  final int unpaidCount;
}

class SpendTotal {
  const SpendTotal({required this.minor, required this.isApproximate});
  final double minor;
  final bool isApproximate;
}

class ForecastWindow {
  const ForecastWindow({
    required this.days,
    required this.totalMinor,
    required this.renewalCount,
  });
  final int days;
  final double totalMinor;
  final int renewalCount;
}

class CategorySpend {
  const CategorySpend({
    required this.category,
    required this.minor,
    required this.share,
  });
  final SubCategory category;
  final double minor;

  /// 0..1 share of total monthly spend.
  final double share;
}

class MonthSpend {
  const MonthSpend({
    required this.year,
    required this.month,
    required this.minor,
  });
  final int year;
  final int month;
  final double minor;
}

class UpcomingRenewal {
  const UpcomingRenewal({
    required this.subscription,
    required this.renewalDate,
    required this.daysLeft,
  });

  final Subscription subscription;
  final DateTime renewalDate;
  final int daysLeft;
}

class CancelSavings {
  const CancelSavings({required this.totalMinor, required this.items});

  final double totalMinor;
  final List<CancelSavingItem> items;
}

class CancelSavingItem {
  const CancelSavingItem({
    required this.subscription,
    required this.savedMinor,
  });

  final Subscription subscription;
  final double savedMinor;
}

class SavingsHint {
  const SavingsHint({
    required this.category,
    required this.overlapCount,
    required this.potentialMonthlySavingMinor,
  });

  final SubCategory category;
  final int overlapCount;
  final double potentialMonthlySavingMinor;
}

class _YearMonth {
  const _YearMonth(this.year, this.month);
  final int year;
  final int month;

  @override
  bool operator ==(Object other) =>
      other is _YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => year * 12 + month;
}
