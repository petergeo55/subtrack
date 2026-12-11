import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/core/utils/money.dart';

void main() {
  group('Money.format', () {
    test('USD shows two decimals from minor units', () {
      expect(Money.format(1000, 'USD', locale: 'en_US'), contains('10.00'));
      expect(Money.format(1599, 'USD', locale: 'en_US'), contains('15.99'));
    });

    test('JPY (0-decimal currency) shows no decimals', () {
      final out = Money.format(100000, 'JPY', locale: 'en_US'); // ¥1,000
      expect(out, contains('1,000'));
      expect(out, isNot(contains('1,000.00')));
    });

    test('KWD (3-decimal currency) shows three decimals', () {
      final out = Money.format(1234, 'KWD', locale: 'en_US'); // 12.34 major
      expect(out, contains('12.340'));
    });

    test('zero formats cleanly', () {
      expect(Money.format(0, 'USD', locale: 'en_US'), contains('0.00'));
    });

    test('compact form shrinks large amounts', () {
      final out = Money.compact(1000000, 'USD', locale: 'en_US'); // $10,000
      expect(out, anyOf(contains('10K'), contains('10,000')));
    });
  });
}
