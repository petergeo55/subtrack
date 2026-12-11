import '../models/billing_cycle.dart';

/// Calendar-aware renewal date arithmetic.
class RenewalCalculator {
  const RenewalCalculator._();

  /// The next renewal strictly after [after] (date-only comparison),
  /// starting from [firstBillingDate].
  ///
  /// If the first billing date is still in the future, that date is returned.
  /// Month-based cycles clamp to the last day of shorter months
  /// (Jan 31 + 1 month → Feb 28/29) while anchoring to the original
  /// day-of-month so the date doesn't drift (Feb 28 → Mar 31? No — anchor 31).
  static DateTime nextRenewal(
    DateTime firstBillingDate,
    BillingCycle cycle, {
    required DateTime after,
  }) {
    final first = _dateOnly(firstBillingDate);
    final ref = _dateOnly(after);
    if (first.isAfter(ref)) return first;

    switch (cycle.type) {
      case BillingCycleType.weekly:
        return _nextByDays(first, 7, ref);
      case BillingCycleType.custom:
        return _nextByDays(first, cycle.customDays!, ref);
      case BillingCycleType.monthly:
        return _nextByMonths(first, 1, ref);
      case BillingCycleType.quarterly:
        return _nextByMonths(first, 3, ref);
      case BillingCycleType.yearly:
        return _nextByMonths(first, 12, ref);
    }
  }

  /// All renewal dates in [firstBillingDate, until] inclusive — used for
  /// history backfill and the 12-month spend chart.
  static List<DateTime> renewalsThrough(
    DateTime firstBillingDate,
    BillingCycle cycle, {
    required DateTime until,
  }) {
    final first = _dateOnly(firstBillingDate);
    final end = _dateOnly(until);
    final out = <DateTime>[];
    if (first.isAfter(end)) return out;

    switch (cycle.type) {
      case BillingCycleType.weekly || BillingCycleType.custom:
        final step = cycle.type == BillingCycleType.weekly
            ? 7
            : cycle.customDays!;
        var d = first;
        while (!d.isAfter(end)) {
          out.add(d);
          d = d.add(Duration(days: step));
        }
      case BillingCycleType.monthly ||
          BillingCycleType.quarterly ||
          BillingCycleType.yearly:
        final step = switch (cycle.type) {
          BillingCycleType.monthly => 1,
          BillingCycleType.quarterly => 3,
          _ => 12,
        };
        var i = 0;
        while (true) {
          final d = _addMonthsAnchored(first, step * i);
          if (d.isAfter(end)) break;
          out.add(d);
          i++;
        }
    }
    return out;
  }

  static int daysUntil(DateTime renewal, DateTime now) =>
      _dateOnly(renewal).difference(_dateOnly(now)).inDays;

  // -- internals ------------------------------------------------------------

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _nextByDays(DateTime first, int stepDays, DateTime ref) {
    final elapsed = ref.difference(first).inDays;
    final periods = (elapsed ~/ stepDays) + 1;
    return first.add(Duration(days: periods * stepDays));
  }

  static DateTime _nextByMonths(DateTime first, int stepMonths, DateTime ref) {
    var i = 1;
    while (true) {
      final d = _addMonthsAnchored(first, stepMonths * i);
      if (d.isAfter(ref)) return d;
      i++;
    }
  }

  /// Adds months anchoring to the original day-of-month, clamping to the
  /// target month's length: Jan 31 +1m → Feb 28 (29 in leap years),
  /// +2m → Mar 31 (anchor preserved, no drift).
  static DateTime _addMonthsAnchored(DateTime anchor, int months) {
    final totalMonths = anchor.year * 12 + (anchor.month - 1) + months;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final day = anchor.day.clamp(1, _daysInMonth(year, month));
    return DateTime(year, month, day);
  }

  static int _daysInMonth(int year, int month) {
    final firstOfNext = (month == 12)
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);
    return firstOfNext.subtract(const Duration(days: 1)).day;
  }
}
