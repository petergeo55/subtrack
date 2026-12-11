import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/cycle_math.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';

void main() {
  group('CycleMath.monthlyCost', () {
    test('monthly price maps 1:1', () {
      expect(CycleMath.monthlyCost(999, const BillingCycle.monthly()), 999);
    });

    test('yearly price divides by 12', () {
      expect(
        CycleMath.monthlyCost(12000, const BillingCycle.yearly()),
        closeTo(1000, 0.001),
      );
    });

    test('quarterly price divides by 3', () {
      expect(
        CycleMath.monthlyCost(3000, const BillingCycle.quarterly()),
        closeTo(1000, 0.001),
      );
    });

    test('weekly price uses mean Gregorian year (52.1775 weeks)', () {
      final monthly = CycleMath.monthlyCost(700, const BillingCycle.weekly());
      // 7.00 weekly ≈ 30.44 monthly
      expect(monthly, closeTo(700 * 52.1775 / 12, 0.01));
      expect(monthly / 100, closeTo(30.44, 0.01));
    });

    test('custom 30-day cycle ≈ monthly-ish', () {
      final monthly = CycleMath.monthlyCost(
        1000,
        const BillingCycle.custom(30),
      );
      expect(monthly, closeTo(1000 * (365.2425 / 30) / 12, 0.01));
    });
  });

  group('CycleMath.yearlyCost', () {
    test('monthly ×12', () {
      expect(CycleMath.yearlyCost(999, const BillingCycle.monthly()), 999 * 12);
    });

    test('weekly ×52.1775', () {
      expect(
        CycleMath.yearlyCost(100, const BillingCycle.weekly()),
        closeTo(5217.75, 0.01),
      );
    });

    test('yearly stays as-is', () {
      expect(CycleMath.yearlyCost(9999, const BillingCycle.yearly()), 9999);
    });

    test('custom 365-day ≈ yearly', () {
      expect(
        CycleMath.yearlyCost(10000, const BillingCycle.custom(365)),
        closeTo(10006.6, 0.1),
      );
    });
  });

  group('BillingCycle encode/decode', () {
    test('roundtrips all standard cycles', () {
      for (final cycle in const [
        BillingCycle.weekly(),
        BillingCycle.monthly(),
        BillingCycle.quarterly(),
        BillingCycle.yearly(),
        BillingCycle.custom(45),
      ]) {
        expect(BillingCycle.decode(cycle.encode()), cycle);
      }
    });

    test('rejects invalid input', () {
      expect(() => BillingCycle.decode('daily'), throwsFormatException);
      expect(() => BillingCycle.decode('custom:0'), throwsFormatException);
      expect(() => BillingCycle.decode('custom:abc'), throwsFormatException);
      expect(() => BillingCycle.decode('custom'), throwsFormatException);
    });
  });
}
