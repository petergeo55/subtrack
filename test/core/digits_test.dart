import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/core/utils/digits.dart';

void main() {
  group('normalizeDigits', () {
    test('Arabic-Indic digits become ASCII', () {
      expect(normalizeDigits('١٥٩٩'), '1599');
      expect(normalizeDigits('٠'), '0');
      expect(normalizeDigits('٩'), '9');
    });

    test('Extended/Persian digits become ASCII', () {
      expect(normalizeDigits('۱۵۹۹'), '1599');
    });

    test('Arabic decimal separator becomes a dot', () {
      expect(normalizeDigits('١٥٫٩٩'), '15.99');
    });

    test('ASCII passes through unchanged', () {
      expect(normalizeDigits('15.99'), '15.99');
      expect(normalizeDigits('45'), '45');
    });

    test('mixed content keeps non-digits, maps digits', () {
      expect(normalizeDigits('د.ك ١٢٣'), 'د.ك 123');
    });

    test('length is preserved (safe for caret in a formatter)', () {
      const eastern = '١٢٣٤٥';
      expect(normalizeDigits(eastern).length, eastern.length);
    });

    test('the real parse path now works for an Arabic-typed price', () {
      final normalized = normalizeDigits('١٥٫٩٩').replaceAll(',', '.');
      expect(double.parse(normalized), 15.99);
    });
  });
}
