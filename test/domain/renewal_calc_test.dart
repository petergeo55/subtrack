import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/renewal_calc.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';

void main() {
  test('a start date returns the same dates as filtering the full list', () {
    for (final cycle in const [
      BillingCycle.weekly(),
      BillingCycle.monthly(),
      BillingCycle.quarterly(),
      BillingCycle.yearly(),
      BillingCycle.custom(1),
      BillingCycle.custom(45),
    ]) {
      for (final first in [
        DateTime(2023, 1, 31),
        DateTime(2024, 2, 29),
        DateTime(2024, 11, 15),
      ]) {
        final all = RenewalCalculator.renewalsThrough(
          first,
          cycle,
          until: DateTime(2028),
        );
        // Every day, so due dates, gaps, leap days and clock changes count.
        for (var i = -40; i < 1100; i++) {
          final from = DateTime(first.year, first.month, first.day + i);
          final until = DateTime(from.year, from.month, from.day + 40);
          expect(
            RenewalCalculator.renewalsThrough(
              first,
              cycle,
              from: from,
              until: until,
            ),
            all.where((d) => !d.isBefore(from) && !d.isAfter(until)).toList(),
            reason: '${cycle.encode()} $first from $from',
          );
        }
      }
    }
  });

  group('RenewalCalculator.currentRenewal', () {
    for (final (today, expected) in [
      (DateTime(2026, 1, 2), DateTime(2026, 1, 31)),
      (DateTime(2026, 2, 28, 17), DateTime(2026, 2, 28)),
      (DateTime(2026, 3, 1), DateTime(2026, 2, 28)),
      (DateTime(2026, 3, 30), DateTime(2026, 2, 28)),
      (DateTime(2026, 3, 31), DateTime(2026, 3, 31)),
    ]) {
      test('Jan 31 monthly on $today', () {
        expect(
          RenewalCalculator.currentRenewal(
            DateTime(2026, 1, 31, 9),
            const BillingCycle.monthly(),
            today: today,
          ),
          expected,
        );
      });
    }

    test('counts calendar days across the Egyptian clock change', () {
      expect(
        RenewalCalculator.currentRenewal(
          DateTime(2026, 4, 18),
          const BillingCycle.weekly(),
          today: DateTime(2026, 4, 25),
        ),
        DateTime(2026, 4, 25),
      );
    });
  });

  group('RenewalCalculator.nextRenewal', () {
    test('future first billing date is returned as-is', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 8, 1),
        const BillingCycle.monthly(),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2026, 8, 1));
    });

    test('monthly advances to next month', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 1, 15),
        const BillingCycle.monthly(),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2026, 7, 15));
    });

    test('renewal due today counts as next occurrence tomorrow-safe', () {
      // "after" is exclusive: if today IS the renewal day, the next one is
      // a full cycle later.
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 6, 7),
        const BillingCycle.monthly(),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2026, 8, 7));
    });

    test('Jan 31 anchors: Feb clamps to 28, Mar returns to 31', () {
      final first = DateTime(2026, 1, 31);
      final feb = RenewalCalculator.nextRenewal(
        first,
        const BillingCycle.monthly(),
        after: DateTime(2026, 2, 1),
      );
      expect(feb, DateTime(2026, 2, 28)); // 2026 is not a leap year

      final mar = RenewalCalculator.nextRenewal(
        first,
        const BillingCycle.monthly(),
        after: DateTime(2026, 3, 1),
      );
      expect(mar, DateTime(2026, 3, 31)); // anchor preserved, no drift
    });

    test('leap year Feb 29 handling', () {
      final feb28 = RenewalCalculator.nextRenewal(
        DateTime(2028, 1, 31), // 2028 is a leap year
        const BillingCycle.monthly(),
        after: DateTime(2028, 2, 1),
      );
      expect(feb28, DateTime(2028, 2, 29));
    });

    test('weekly steps in 7-day increments from the anchor', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 6, 1), // Monday
        const BillingCycle.weekly(),
        after: DateTime(2026, 7, 7), // Tuesday
      );
      expect(next, DateTime(2026, 7, 13)); // next Monday on the 7-day grid
      expect(next.difference(DateTime(2026, 6, 1)).inDays % 7, 0);
    });

    test('weekly stays on Monday across the October clock change', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 10, 26),
        const BillingCycle.weekly(),
        after: DateTime(2026, 10, 27),
      );
      expect(next, DateTime(2026, 11, 2));
    });

    test('monthly keeps April 30 across the 2027 clock change', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2027, 1, 30),
        const BillingCycle.monthly(),
        after: DateTime(2027, 4, 1),
      );
      expect(next, DateTime(2027, 4, 30));
    });

    test('custom N-day cycle', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 7, 1),
        const BillingCycle.custom(10),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2026, 7, 11));
    });

    test('quarterly keeps the original months and day after a long gap', () {
      final first = DateTime(2000, 1, 31);
      const cycle = BillingCycle.quarterly();
      final april = RenewalCalculator.nextRenewal(
        first,
        cycle,
        after: DateTime(2026, 3, 15),
      );
      expect(april, DateTime(2026, 4, 30));
      expect(
        RenewalCalculator.nextRenewal(first, cycle, after: april),
        DateTime(2026, 7, 31),
      );
    });

    test('yearly advances by whole years', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2024, 3, 10),
        const BillingCycle.yearly(),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2027, 3, 10));
    });
  });

  group('RenewalCalculator.renewalsThrough', () {
    test('weekly stays at midnight across the April clock change', () {
      final dates = RenewalCalculator.renewalsThrough(
        DateTime(2026, 4, 20),
        const BillingCycle.weekly(),
        until: DateTime(2026, 5, 11),
      );
      expect(dates, [
        DateTime(2026, 4, 20),
        DateTime(2026, 4, 27),
        DateTime(2026, 5, 4),
        DateTime(2026, 5, 11),
      ]);
    });

    test('weekly stays at midnight across the October clock change', () {
      final dates = RenewalCalculator.renewalsThrough(
        DateTime(2026, 10, 26),
        const BillingCycle.weekly(),
        until: DateTime(2026, 11, 9),
      );
      expect(dates, [
        DateTime(2026, 10, 26),
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 9),
      ]);
    });

    test('lists every monthly due date from anchor through end', () {
      final dates = RenewalCalculator.renewalsThrough(
        DateTime(2026, 1, 15),
        const BillingCycle.monthly(),
        until: DateTime(2026, 4, 30),
      );
      expect(dates, [
        DateTime(2026, 1, 15),
        DateTime(2026, 2, 15),
        DateTime(2026, 3, 15),
        DateTime(2026, 4, 15),
      ]);
    });

    test('empty when the anchor is after the end', () {
      expect(
        RenewalCalculator.renewalsThrough(
          DateTime(2027, 1, 1),
          const BillingCycle.monthly(),
          until: DateTime(2026, 12, 31),
        ),
        isEmpty,
      );
    });
  });

  group('RenewalCalculator.daysUntil', () {
    test('counts calendar days across the April clock change', () {
      expect(
        RenewalCalculator.daysUntil(
          DateTime(2026, 4, 26),
          DateTime(2026, 4, 23),
        ),
        3,
      );
    });

    test('ignores time-of-day', () {
      expect(
        RenewalCalculator.daysUntil(
          DateTime(2026, 7, 10, 23, 59),
          DateTime(2026, 7, 7, 0, 1),
        ),
        3,
      );
    });
  });
}
