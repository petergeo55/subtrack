import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/fx.dart';

void main() {
  group('FxConverter', () {
    test(
      'display currency always converts 1:1 even without an explicit rate',
      () {
        final fx = FxConverter(displayCurrency: 'USD', rates: const {});
        final r = fx.toDisplayMinor(1000, 'USD');
        expect(r.minor, 1000);
        expect(r.usedFallback, isFalse);
        expect(fx.hasRate('USD'), isTrue);
      },
    );

    test('a real rate multiplies the minor amount', () {
      // 1 USD = 30 EGP; display is EGP.
      final fx = FxConverter(
        displayCurrency: 'EGP',
        rates: const {'USD': 30.0},
      );
      final r = fx.toDisplayMinor(1000, 'USD'); // $10.00
      expect(r.minor, 30000); // = 300.00 EGP
      expect(r.usedFallback, isFalse);
    });

    test('unknown currency falls back to 1:1 and flags it', () {
      final fx = FxConverter(displayCurrency: 'USD', rates: const {});
      final r = fx.toDisplayMinor(500, 'JPY');
      expect(r.minor, 500);
      expect(r.usedFallback, isTrue);
      expect(fx.hasRate('JPY'), isFalse);
    });

    test('rate lookups are case-insensitive', () {
      final fx = FxConverter(displayCurrency: 'usd', rates: const {'eur': 1.1});
      expect(fx.hasRate('EUR'), isTrue);
      expect(fx.hasRate('eur'), isTrue);
      expect(fx.toDisplayMinor(1000, 'EUR').minor, closeTo(1100, 0.001));
    });

    test('an explicit rate for the display currency cannot override 1.0', () {
      final fx = FxConverter(
        displayCurrency: 'USD',
        rates: const {'USD': 99.0},
      );
      // The constructor forces display=1.0 last, so a bogus self-rate is ignored.
      expect(fx.toDisplayMinor(1000, 'USD').minor, 1000);
    });
  });
}
