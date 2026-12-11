import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/fx.dart';
import 'package:subtrack/src/domain/logic/insights.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription _sub({
  int id = 1,
  int priceMinor = 1000,
  SubStatus status = SubStatus.active,
  bool isTrial = false,
  DateTime? firstBilling,
  DateTime? statusChangedAt,
}) {
  return Subscription(
    id: id,
    name: 'Sub$id',
    category: SubCategory.other,
    priceMinor: priceMinor,
    currencyCode: 'USD',
    cycle: const BillingCycle.monthly(),
    firstBillingDate: firstBilling ?? DateTime(2026, 1, 1),
    status: status,
    isTrial: isTrial,
    statusChangedAt: statusChangedAt,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  final fx = FxConverter(displayCurrency: 'USD', rates: const {});
  final now = DateTime(2026, 7, 7);

  group('free trials', () {
    test('running trial contributes nothing to totals', () {
      final subs = [
        _sub(id: 1, priceMinor: 1000),
        _sub(
          id: 2,
          priceMinor: 99900,
          isTrial: true,
          firstBilling: DateTime(2026, 8, 1), // still in trial
        ),
      ];
      expect(SpendingInsights.monthlyTotal(subs, fx, now: now).minor, 1000);
      expect(SpendingInsights.yearlyTotal(subs, fx, now: now).minor, 12000);
      // Category breakdown must agree with the totals.
      final categories = SpendingInsights.byCategory(subs, fx, now: now);
      final categorySum = categories.fold(0.0, (a, c) => a + c.minor);
      expect(categorySum, 1000);
    });

    test('expired trial starts counting like a normal subscription', () {
      final sub = _sub(
        priceMinor: 500,
        isTrial: true,
        firstBilling: DateTime(2026, 6, 1), // trial ended, billing began
      );
      expect(sub.inTrial(now), isFalse);
      expect(SpendingInsights.monthlyTotal([sub], fx, now: now).minor, 500);
    });

    test('trial end shows up as the next upcoming renewal', () {
      final sub = _sub(isTrial: true, firstBilling: DateTime(2026, 7, 20));
      final upcoming = SpendingInsights.upcoming([sub], now: now);
      expect(upcoming.single.renewalDate, DateTime(2026, 7, 20));
      expect(sub.inTrial(now), isTrue);
    });
  });

  group('cancel savings', () {
    test('counts monthly cost times elapsed months for stopped subs', () {
      final subs = [
        _sub(id: 1, priceMinor: 1000), // active — not counted
        _sub(
          id: 2,
          priceMinor: 3000,
          status: SubStatus.archived,
          statusChangedAt: DateTime(2026, 4, 7), // ~3 months before `now`
        ),
      ];
      final savings = SpendingInsights.cancelSavings(subs, fx, now: now);
      expect(savings.items.length, 1);
      // 91 days / 30.44 ≈ 2.99 months × $30 ≈ $89.7
      expect(savings.totalMinor / 100, closeTo(89.7, 1.5));
    });

    test('re-activated subscriptions stop counting (null statusChangedAt)', () {
      final savings = SpendingInsights.cancelSavings(
        [_sub(status: SubStatus.paused, statusChangedAt: null)],
        fx,
        now: now,
      );
      expect(savings.items, isEmpty);
      expect(savings.totalMinor, 0);
    });

    test('items sorted by biggest saving first', () {
      final subs = [
        _sub(
          id: 1,
          priceMinor: 500,
          status: SubStatus.paused,
          statusChangedAt: DateTime(2026, 6, 7),
        ),
        _sub(
          id: 2,
          priceMinor: 9000,
          status: SubStatus.archived,
          statusChangedAt: DateTime(2026, 6, 7),
        ),
      ];
      final savings = SpendingInsights.cancelSavings(subs, fx, now: now);
      expect(savings.items.first.subscription.id, 2);
    });
  });
}
