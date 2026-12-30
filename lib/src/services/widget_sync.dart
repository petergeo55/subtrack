import 'dart:convert';

import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../core/utils/money.dart';
import '../domain/logic/renewal_calc.dart';
import '../domain/logic/insights.dart';
import '../domain/models/subscription.dart';

/// Pushes the monthly total + next renewal to the Android home-screen
/// widget. Called whenever subscription data changes; language follows the
/// app locale at sync time. Failures are swallowed — the widget is a bonus
/// surface, never worth crashing the app for.
class WidgetSync {
  const WidgetSync._();

  // Cache one line per upcoming date. Always calculate from the original
  // billing date so shorter months don't move a renewal off the 31st.
  static Map<String, String> _renewals(
    List<Subscription> subs,
    DateTime today,
    AppLocalizations l10n,
  ) {
    final lines = <String, String>{};
    // The launcher can use a different locale. Keep the row aligned to
    // the app language even when the name starts in the other direction.
    final start = l10n.localeName == 'ar' ? '\u200f' : '\u200e';
    final formatter = DateFormat.MMMd(l10n.localeName);
    var after = DateTime(today.year, today.month, today.day - 1);
    final active = subs.where((s) => s.status == SubStatus.active);
    for (var i = 0; i < 12; i++) {
      Subscription? first;
      DateTime? next;
      for (final sub in active) {
        final date = RenewalCalculator.nextRenewal(
          sub.firstBillingDate,
          sub.cycle,
          after: after,
        );
        if (next == null || date.isBefore(next)) {
          first = sub;
          next = date;
        }
      }
      if (first == null || next == null) break;
      lines[next.toIso8601String().split('T').first] =
          // Date first: a long name must not cut it off.
          '$start${l10n.nextOn(formatter.format(next))} · \u2068${first.name}\u2069';
      after = next;
    }
    return lines;
  }

  static Future<void> push({
    required List<Subscription> subs,
    required DateTime today,
    required SpendTotal total,
    required String currency,
    required AppLocalizations l10n,
    required bool locked,
  }) async {
    try {
      // One write per snapshot. A slow prior update can only request a
      // redraw, never overwrite one field after the lock has been enabled.
      final snapshot = locked
          ? null
          : jsonEncode({
              'title': l10n.totalMonthlySpend,
              'total': Money.format(
                total.minor,
                currency,
                locale: l10n.localeName,
              ),
              'renewals': _renewals(subs, today, l10n),
            });
      await HomeWidget.saveWidgetData<String>('snapshot', snapshot);
      // Redraw independently of cleanup. The provider only reads snapshot.
      await Future.wait([
        HomeWidget.updateWidget(androidName: 'SubtrackWidgetProvider'),
        if (locked) ...[
          HomeWidget.saveWidgetData<String>('total', null),
          HomeWidget.saveWidgetData<String>('next', null),
        ],
      ]);
    } catch (_) {
      // Widget update is best-effort.
    }
  }
}
