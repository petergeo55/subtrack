import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/insights.dart';
import '../../providers.dart';
import '../widgets/chart_axis.dart';
import '../widgets/common.dart';
import '../widgets/premium_sheet.dart';

/// Spending Insights (Stitch `spending_insights` screen): average monthly
/// spend + delta, trends chart, category analysis bars, savings opportunity.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key, this.onReviewSubscriptions});

  final VoidCallback? onReviewSubscriptions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(
      settingsProvider.select((s) => s.displayCurrency),
    );
    final trend = ref.watch(monthlyTrendProvider);
    final byCategory = ref.watch(categorySpendProvider);
    final savings = ref.watch(savingsHintProvider);
    final premium = ref.watch(premiumServiceProvider);
    final data = ref.watch(subscriptionsProvider);
    final prices = ref.watch(trendPricesProvider);
    if (data.asData == null || prices.asData == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.spendingInsights)),
        body: data.hasError || prices.hasError
            ? Center(child: Text(l10n.genericError))
            : const Padding(padding: EdgeInsets.all(16), child: SkeletonCard()),
      );
    }
    final subs = data.requireValue;

    if (subs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.spendingInsights)),
        body: EmptyState(
          icon: Icons.insights_outlined,
          title: l10n.emptyListTitle,
          body: l10n.emptyListSubtitle,
        ),
      );
    }

    final nonZero = trend.where((m) => m.minor > 0).toList();
    final avg = nonZero.isEmpty
        ? 0.0
        : nonZero.fold(0.0, (a, m) => a + m.minor) / nonZero.length;
    final deltaPct = _monthDelta(trend);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.spendingInsights)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _AverageCard(avgMinor: avg, deltaPct: deltaPct, currency: currency),
          Consumer(
            builder: (context, ref, _) {
              final saved = ref.watch(cancelSavingsProvider);
              if (saved.totalMinor < 100) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: _SavedCard(savings: saved, currency: currency),
              );
            },
          ),
          if (premium.canSeeAdvancedInsights) ...[
            const SizedBox(height: 16),
            _ForecastCard(
              forecast: ref.watch(forecastProvider),
              currency: currency,
            ),
            const SizedBox(height: 16),
            _TrendsCard(trend: trend, currency: currency),
            const SizedBox(height: 16),
            _CategoryAnalysisCard(spends: byCategory, currency: currency),
            if (savings != null) ...[
              const SizedBox(height: 16),
              _SavingsCard(
                hint: savings,
                currency: currency,
                onReview: onReviewSubscriptions,
              ),
            ],
          ] else ...[
            const SizedBox(height: 16),
            const _AdvancedLockedCard(),
          ],
        ],
      ),
    );
  }

  static double? _monthDelta(List<MonthSpend> trend) {
    if (trend.length < 2) return null;
    final current = trend[trend.length - 1].minor;
    final previous = trend[trend.length - 2].minor;
    if (previous == 0) return null;
    return (current - previous) / previous * 100;
  }
}

class _AverageCard extends StatelessWidget {
  const _AverageCard({
    required this.avgMinor,
    required this.deltaPct,
    required this.currency,
  });

  final double avgMinor;
  final double? deltaPct;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final delta = deltaPct?.toStringAsFixed(1) ?? '';
    final flat = delta == '0.0' || delta == '-0.0';
    final down = (deltaPct ?? 0) < 0;
    final deltaColor = flat
        ? scheme.onSurfaceVariant
        : down
        ? colors.success
        : colors.warning;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.averageMonthlySpend,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: Money.format(avgMinor, currency),
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.merge(Money.tabular),
                  ),
                  TextSpan(
                    text: ' ${l10n.perMonthShort}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (deltaPct != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: deltaColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      flat
                          ? Icons.trending_flat
                          : down
                          ? Icons.trending_down
                          : Icons.trending_up,
                      size: 18,
                      color: deltaColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.vsLastMonth(
                          ltr(flat ? '0%' : '${down ? '' : '+'}$delta%'),
                        ),
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(color: deltaColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "You've saved X since cancelling Y" — the proof the app pays for itself.
class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.savings, required this.currency});

  final CancelSavings savings;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();

    return Card(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF10291F)
          : colors.successContainer.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.savings_outlined, color: colors.success),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.savedSinceTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              Money.format(savings.totalMinor, currency),
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(color: colors.success)
                  .merge(Money.tabular),
            ),
            Text(
              l10n.savedCaption,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            for (final item in savings.items.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.subscription.name,
                        textDirection: nameDirection(item.subscription.name),
                        textAlign: startAlign(context),
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      l10n.savedSinceDate(
                        DateFormat.yMMM(
                          locale,
                        ).format(item.subscription.statusChangedAt!),
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Money.format(item.savedMinor, currency),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: colors.success)
                          .merge(Money.tabular),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrendsCard extends StatelessWidget {
  const _TrendsCard({required this.trend, required this.currency});

  final List<MonthSpend> trend;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final maxVal = trend.fold(0.0, (a, m) => m.minor > a ? m.minor : a);
    final axis = niceAxis(0, maxVal / 100);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.spendingTrends,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: maxVal == 0
                  ? Center(
                      child: Text(
                        l10n.noHistoryYet,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        // Equal month slots, as monthTitles expects.
                        alignment: BarChartAlignment.spaceAround,
                        maxY: axis.max,
                        gridData: FlGridData(
                          show: true,
                          horizontalInterval: axis.step,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                            strokeWidth: 1,
                            dashArray: const [4, 4],
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: moneyTitles(context, axis.step, currency),
                          bottomTitles: monthTitles(context, [
                            for (final m in trend) DateTime(m.year, m.month),
                          ]),
                        ),
                        borderData: FlBorderData(show: false),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, _, rod, _) =>
                                BarTooltipItem(
                                  Money.format(rod.toY * 100, currency),
                                  Theme.of(context).textTheme.labelMedium!
                                      .copyWith(color: scheme.onInverseSurface),
                                ),
                          ),
                        ),
                        barGroups: [
                          for (final (i, m) in trend.indexed)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: m.minor / 100,
                                  width: 14,
                                  borderRadius: BorderRadius.circular(4),
                                  color: i == trend.length - 1
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.5),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "What will actually hit your card in the next 30 days" — exact renewal
/// dates, not cycle averages. Premium.
class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.forecast, required this.currency});

  final ForecastWindow forecast;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.update_outlined, color: scheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.forecastTitle(forecast.days),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.forecastBody(forecast.renewalCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RowEnd(
              child: Text(
                Money.format(forecast.totalMinor, currency),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: scheme.primary)
                    .merge(Money.tabular),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown to free users in place of the trends / category / savings cards.
class _AdvancedLockedCard extends StatelessWidget {
  const _AdvancedLockedCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.insights_outlined, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.advancedInsightsTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.advancedInsightsLockedBody,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => showPremiumSheet(context),
              icon: const Icon(Icons.workspace_premium_outlined, size: 20),
              label: Text(l10n.unlockPremiumCta),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryAnalysisCard extends StatelessWidget {
  const _CategoryAnalysisCard({required this.spends, required this.currency});

  final List<CategorySpend> spends;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.categoryAnalysis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final s in spends) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: s.category
                          .accentIn(context)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      s.category.icon,
                      size: 18,
                      color: s.category.accentIn(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.category.label(l10n),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  RowEnd(
                    child: Text(
                      Money.format(s.minor, currency),
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall?.merge(Money.tabular),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: s.share,
                  minHeight: 8,
                  color: s.category.accentIn(context),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '${(s.share * 100).round()}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({
    required this.hint,
    required this.currency,
    this.onReview,
  });

  final SavingsHint hint;
  final String currency;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF221E4A)
          : scheme.secondaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lightbulb_outline, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.savingsOpportunity,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.savingsBody(
                hint.overlapCount,
                hint.category.label(l10n),
                Money.format(hint.potentialMonthlySavingMinor, currency),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onReview,
              child: Text(l10n.reviewSubscriptions),
            ),
          ],
        ),
      ),
    );
  }
}
