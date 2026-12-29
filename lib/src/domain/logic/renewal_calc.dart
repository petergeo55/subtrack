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
  }) => _renewal(firstBillingDate, cycle, after, next: true);

  /// Latest renewal on or before [today], or the first if none is due yet.
  static DateTime currentRenewal(
    DateTime firstBillingDate,
    BillingCycle cycle, {
    required DateTime today,
  }) => _renewal(firstBillingDate, cycle, today, next: false);

  static DateTime _renewal(
    DateTime firstBillingDate,
    BillingCycle cycle,
    DateTime date, {
    required bool next,
  }) {
    final first = _dateOnly(firstBillingDate);
    final ref = _dateOnly(date);
    if (first.isAfter(ref)) return first;

    if (cycle.type == BillingCycleType.weekly ||
        cycle.type == BillingCycleType.custom) {
      final step = cycle.type == BillingCycleType.weekly
          ? 7
          : cycle.customDays!;
      final periods = daysUntil(ref, first) ~/ step + (next ? 1 : 0);
      return DateTime(first.year, first.month, first.day + periods * step);
    }

    final step = switch (cycle.type) {
      BillingCycleType.monthly => 1,
      BillingCycleType.quarterly => 3,
      _ => 12,
    };
    final elapsed = (ref.year - first.year) * 12 + ref.month - first.month;
    final months = (elapsed ~/ step) * step;
    final candidate = _addMonthsAnchored(first, months);
    if (candidate.isAfter(ref) == next) return candidate;
    return _addMonthsAnchored(first, next ? months + step : months - step);
  }

  /// All renewal dates in [firstBillingDate, until] inclusive. With [from],
  /// earlier dates are skipped without generating them.
  static List<DateTime> renewalsThrough(
    DateTime firstBillingDate,
    BillingCycle cycle, {
    required DateTime until,
    DateTime? from,
  }) {
    final first = _dateOnly(firstBillingDate);
    final end = _dateOnly(until);
    final start = from == null || first.isAfter(from) ? first : _dateOnly(from);
    final out = <DateTime>[];
    if (first.isAfter(end)) return out;

    switch (cycle.type) {
      case BillingCycleType.weekly || BillingCycleType.custom:
        final step = cycle.type == BillingCycleType.weekly
            ? 7
            : cycle.customDays!;
        var i = (daysUntil(start, first) + step - 1) ~/ step;
        while (true) {
          final d = DateTime(first.year, first.month, first.day + step * i);
          if (d.isAfter(end)) break;
          out.add(d);
          i++;
        }
      case BillingCycleType.monthly ||
          BillingCycleType.quarterly ||
          BillingCycleType.yearly:
        final step = switch (cycle.type) {
          BillingCycleType.monthly => 1,
          BillingCycleType.quarterly => 3,
          _ => 12,
        };
        final elapsed =
            (start.year - first.year) * 12 + start.month - first.month;
        var i = elapsed ~/ step;
        while (true) {
          final d = _addMonthsAnchored(first, step * i);
          if (d.isAfter(end)) break;
          if (!d.isBefore(start)) out.add(d);
          i++;
        }
    }
    return out;
  }

  /// Count calendar days even when the local clock skips or repeats an hour.
  static int daysUntil(DateTime renewal, DateTime now) {
    final start = DateTime.utc(now.year, now.month, now.day);
    final end = DateTime.utc(renewal.year, renewal.month, renewal.day);
    return end.difference(start).inDays;
  }

  // -- internals ------------------------------------------------------------

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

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

  static int _daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;
}
