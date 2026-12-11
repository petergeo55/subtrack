import 'package:flutter/services.dart';

/// Converts Eastern Arabic-Indic (٠-٩, U+0660–0669) and Extended/Persian
/// (۰-۹, U+06F0–06F9) digits, plus the Arabic decimal separator (٫), to ASCII.
///
/// Arabic keyboards frequently emit localized digits, and `int.parse` /
/// `double.parse` / `RegExp(r'\d')` only accept ASCII 0–9 — so without this an
/// Egyptian user literally cannot type a price. The mapping is 1:1 in length
/// (each rune maps to exactly one rune) so it is safe to run inside a
/// [TextInputFormatter] without corrupting the caret position.
String normalizeDigits(String input) {
  final buf = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buf.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buf.writeCharCode(0x30 + (rune - 0x06F0));
    } else if (rune == 0x066B) {
      buf.write('.'); // Arabic decimal separator
    } else {
      buf.writeCharCode(rune);
    }
  }
  return buf.toString();
}

/// Rewrites localized digits to ASCII as the user types, so number fields work
/// with Arabic keyboards. Length-preserving, so the caret stays put.
class EasternDigitFormatter extends TextInputFormatter {
  const EasternDigitFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeDigits(newValue.text);
    if (normalized == newValue.text) return newValue;
    return TextEditingValue(text: normalized, selection: newValue.selection);
  }
}
