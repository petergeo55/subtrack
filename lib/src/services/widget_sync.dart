import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../core/utils/money.dart';
import '../domain/logic/fx.dart';
import '../domain/logic/insights.dart';
import '../domain/models/subscription.dart';

/// Pushes the monthly total + next renewal to the Android home-screen
/// widget. Called whenever subscription data changes; language follows the
/// app locale at sync time. Failures are swallowed — the widget is a bonus
/// surface, never worth crashing the app for.
class WidgetSync {
  const WidgetSync._();

  static Future<void> push({
    required List<Subscription> subs,
    required FxConverter fx,
    required String displayCurrency,
    required AppLocalizations l10n,
    required String localeName,
  }) async {
    try {
      final now = DateTime.now();
      final total = SpendingInsights.monthlyTotal(subs, fx, now: now);
      final upcoming = SpendingInsights.upcoming(subs, now: now);

      final totalText = Money.format(
        total.minor,
        displayCurrency,
        locale: localeName,
      );
      String nextText = '';
      if (upcoming.isNotEmpty) {
        final first = upcoming.first;
        final date = DateFormat.MMMd(localeName).format(first.renewalDate);
        nextText = '${first.subscription.name} · ${l10n.nextOn(date)}';
      }

      await HomeWidget.saveWidgetData<String>('title', l10n.totalMonthlySpend);
      await HomeWidget.saveWidgetData<String>('total', totalText);
      await HomeWidget.saveWidgetData<String>('next', nextText);
      await HomeWidget.updateWidget(androidName: 'SubtrackWidgetProvider');
    } catch (_) {
      // Widget update is best-effort.
    }
  }
}
