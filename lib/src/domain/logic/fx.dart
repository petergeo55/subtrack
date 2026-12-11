/// Manual exchange-rate conversion (no network — rates are user-entered).
///
/// Rates are stored as: 1 unit of [currencyCode] = [ratePerUnit] units of the
/// display currency. The display currency itself always has rate 1.0.
class FxConverter {
  FxConverter({
    required this.displayCurrency,
    required Map<String, double> rates,
  }) : _rates = {
         for (final e in rates.entries) e.key.toUpperCase(): e.value,
         displayCurrency.toUpperCase(): 1.0,
       };

  final String displayCurrency;
  final Map<String, double> _rates;

  bool hasRate(String currencyCode) =>
      _rates.containsKey(currencyCode.toUpperCase());

  /// Converts an amount in minor units of [currencyCode] to minor units of
  /// the display currency. Unknown currencies convert at 1:1 and are reported
  /// via [usedFallback] so the UI can show an approximation marker.
  ConversionResult toDisplayMinor(num amountMinor, String currencyCode) {
    final rate = _rates[currencyCode.toUpperCase()];
    return ConversionResult(
      minor: (amountMinor * (rate ?? 1.0)),
      usedFallback: rate == null,
    );
  }
}

class ConversionResult {
  const ConversionResult({required this.minor, required this.usedFallback});
  final double minor;
  final bool usedFallback;
}
