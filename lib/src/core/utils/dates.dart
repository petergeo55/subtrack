import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Shared date formatting for renewal dates ("Oct 24").
String formatShortDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.MMMd(locale).format(date);
}
