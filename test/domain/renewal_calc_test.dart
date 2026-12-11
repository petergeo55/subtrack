import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/renewal_calc.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';

void main() {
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

    test('custom N-day cycle', () {
      final next = RenewalCalculator.nextRenewal(
        DateTime(2026, 7, 1),
        const BillingCycle.custom(10),
        after: DateTime(2026, 7, 7),
      );
      expect(next, DateTime(2026, 7, 11));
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
