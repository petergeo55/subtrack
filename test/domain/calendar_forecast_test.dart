import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/fx.dart';
import 'package:subtrack/src/domain/logic/insights.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription sub({
  required int id,
  required String name,
  required BillingCycle cycle,
  required DateTime first,
  int priceMinor = 1000,
  SubStatus status = SubStatus.active,
}) {
  return Subscription(
    id: id,
    name: name,
    priceMinor: priceMinor,
    currencyCode: 'USD',
    category: SubCategory.other,
    cycle: cycle,
    firstBillingDate: first,
    status: status,
    remindDaysBefore: const [],
    remindSameDay: false,
    createdAt: first,
  );
}

void main() {
  final fx = FxConverter(displayCurrency: 'USD', rates: const {});

  test('calendar skips decades of daily charges outside the month', () {
    final subs = List.generate(8, (i) => sub(
      id: i, name: 'Service', cycle: const BillingCycle.custom(1),
      first: DateTime(1970),
    ));
    final watch = Stopwatch()..start();
    final month = SpendingInsights.renewalsInMonth(subs, year: 2026, month: 7);
    watch.stop();
    expect(month, hasLength(31));
    expect(month.values, everyElement(hasLength(8)));
    // Generous guard against enumerating 165,000 past dates.
    expect(watch.elapsedMilliseconds, lessThan(500));
  });

  group('renewalsInMonth', () {
    test('monthly sub lands on its anchored day', () {
      final subs = [
        sub(
          id: 1,
          name: 'Netflix',
          cycle: const BillingCycle.monthly(),
          first: DateTime(2026, 1, 15),
        ),
      ];
      final map = SpendingInsights.renewalsInMonth(subs, year: 2026, month: 7);
      expect(map.keys, [15]);
      expect(map[15]!.single.name, 'Netflix');
    });

    test('weekly sub appears multiple times in one month', () {
      final subs = [
        sub(
          id: 2,
          name: 'Gym',
          cycle: const BillingCycle.weekly(),
          first: DateTime(2026, 7, 1),
        ),
      ];
      final map = SpendingInsights.renewalsInMonth(subs, year: 2026, month: 7);
      // Jul 2026: 1, 8, 15, 22, 29.
      expect(map.keys.toList()..sort(), [1, 8, 15, 22, 29]);
    });

    test('paused and archived subs are excluded', () {
      final subs = [
        sub(
          id: 3,
          name: 'Paused',
          cycle: const BillingCycle.monthly(),
          first: DateTime(2026, 1, 10),
          status: SubStatus.paused,
        ),
      ];
      expect(
        SpendingInsights.renewalsInMonth(subs, year: 2026, month: 7),
        isEmpty,
      );
    });

    test('Jan 31 monthly clamps to shorter months', () {
      final subs = [
        sub(
          id: 4,
          name: 'Clamp',
          cycle: const BillingCycle.monthly(),
          first: DateTime(2026, 1, 31),
        ),
      ];
      final feb = SpendingInsights.renewalsInMonth(subs, year: 2026, month: 2);
      expect(feb.keys, [28]); // 2026 not a leap year
    });
  });

  group('upcomingCharges forecast', () {
    test('sums exact renewals inside the window, tomorrow inclusive', () {
      final now = DateTime(2026, 7, 10);
      final subs = [
        // renews Jul 15 → inside 30d
        sub(
          id: 1,
          name: 'A',
          cycle: const BillingCycle.monthly(),
          first: DateTime(2026, 1, 15),
          priceMinor: 1500,
        ),
        // weekly from Jul 1 → 4 renewals in (Jul 10, Aug 9]
        sub(
          id: 2,
          name: 'B',
          cycle: const BillingCycle.weekly(),
          first: DateTime(2026, 7, 1),
          priceMinor: 500,
        ),
      ];
      final f = SpendingInsights.upcomingCharges(subs, fx, now: now);
      // A: Jul 15 (1500). B: Jul 15, 22, 29, Aug 5 (4 × 500).
      expect(f.renewalCount, 5);
      expect(f.totalMinor, 1500 + 4 * 500);
    });

    test('a renewal due today is excluded (already charged)', () {
      final now = DateTime(2026, 7, 10);
      final subs = [
        sub(
          id: 1,
          name: 'Today',
          cycle: const BillingCycle.monthly(),
          first: DateTime(2026, 6, 10),
        ),
      ];
      final f = SpendingInsights.upcomingCharges(subs, fx, now: now, days: 5);
      expect(f.renewalCount, 0);
    });
  });
}
