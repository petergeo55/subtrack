import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Money formatting helpers. Amounts flow through the app in **minor units**;
/// formatting converts to major units using intl so symbols/precision follow
/// ISO 4217 (e.g. JPY has 0 decimal digits).
class Money {
  const Money._();

  static String format(num minor, String currencyCode, {String? locale}) {
    final fmt = NumberFormat.simpleCurrency(name: currencyCode, locale: locale);
    final major = minor / 100;
    return fmt.format(major);
  }

  /// Compact form for chart axes: `$1.2K`.
  static String compact(num minor, String currencyCode, {String? locale}) {
    final fmt = NumberFormat.compactSimpleCurrency(
      name: currencyCode,
      locale: locale,
    );
    return fmt.format(minor / 100);
  }

  /// Text style addition that keeps digits monospaced so price columns align
  /// (DESIGN.md: tabular figures for numeric data).
  static const tabular = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
