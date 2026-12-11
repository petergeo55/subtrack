import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/insights.dart';
import 'package:subtrack/src/domain/logic/fx.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription _s({
  int id = 1,
  int priceMinor = 1000,
  SubCategory category = SubCategory.other,
  SubStatus status = SubStatus.active,
  BillingCycle cycle = const BillingCycle.monthly(),
  DateTime? firstBilling,
}) => Subscription(
  id: id,
  name: 'S$id',
  category: category,
  priceMinor: priceMinor,
  currencyCode: 'USD',
  cycle: cycle,
  firstBillingDate: firstBilling ?? DateTime(2026, 1, 1),
  status: status,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  final fx = FxConverter(displayCurrency: 'USD', rates: const {});
  final now = DateTime(2026, 7, 7);

  group('byCategory', () {
    test('groups by category and category sum equals the monthly total', () {
      final subs = [
        _s(id: 1, priceMinor: 1000, category: SubCategory.entertainment),
        _s(id: 2, priceMinor: 2000, category: SubCategory.entertainment),
        _s(id: 3, priceMinor: 500, category: SubCategory.music),
      ];
      final cats = SpendingInsights.byCategory(subs, fx, now: now);
      final total = SpendingInsights.monthlyTotal(subs, fx, now: now).minor;

      expect(cats.length, 2);
      expect(cats.first.category, SubCategory.entertainment); // sorted desc
      expect(cats.first.minor, 3000);
      expect(cats.map((c) => c.minor).fold(0.0, (a, b) => a + b), total);
      expect(
        cats.map((c) => c.share).fold(0.0, (a, b) => a + b),
        closeTo(1.0, 1e-9),
      );
    });

    test('empty when nothing active', () {
      expect(SpendingInsights.byCategory(const [], fx, now: now), isEmpty);
    });
  });

  group('upcoming', () {
    test('sorted soonest-first and only active', () {
      final subs = [
        _s(id: 1, firstBilling: DateTime(2026, 1, 20)), // renews 20th
        _s(id: 2, firstBilling: DateTime(2026, 1, 5)), // renews 5th
        _s(id: 3, status: SubStatus.archived),
      ];
      final up = SpendingInsights.upcoming(subs, now: now);
      expect(up.length, 2); // archived excluded
      expect(up[0].renewalDate.isBefore(up[1].renewalDate), isTrue);
      // now = Jul 7: the 5th already passed → Aug 5, while the 20th → Jul 20,
      // so the 20th sub is the sooner one.
      expect(up[0].renewalDate, DateTime(2026, 7, 20));
      expect(up[1].renewalDate, DateTime(2026, 8, 5));
    });
  });

  group('savingsOpportunity', () {
    test('flags 2+ active in entertainment, suggests the cheapest monthly', () {
      final subs = [
        _s(id: 1, priceMinor: 1599, category: SubCategory.entertainment),
        _s(id: 2, priceMinor: 999, category: SubCategory.entertainment),
      ];
      final hint = SpendingInsights.savingsOpportunity(subs, fx);
      expect(hint, isNotNull);
      expect(hint!.category, SubCategory.entertainment);
      expect(hint.overlapCount, 2);
      expect(hint.potentialMonthlySavingMinor, 999); // cheapest
    });

    test('null when no category has an overlap', () {
      final subs = [
        _s(id: 1, category: SubCategory.entertainment),
        _s(id: 2, category: SubCategory.music),
      ];
      expect(SpendingInsights.savingsOpportunity(subs, fx), isNull);
    });
  });

  group('monthlyTrend', () {
    test('returns exactly N months and bills a monthly sub each month', () {
      final subs = [
        _s(id: 1, priceMinor: 1000, firstBilling: DateTime(2026, 1, 10)),
      ];
      final trend = SpendingInsights.monthlyTrend(
        subs,
        fx,
        now: now,
        months: 6,
      );
      expect(trend.length, 6);
      // Every month in the window has one $10 charge.
      expect(trend.every((m) => m.minor == 1000), isTrue);
      expect(trend.last.month, 7); // current month is July
    });
  });
}
