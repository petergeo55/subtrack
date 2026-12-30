import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/insights.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../calendar/calendar_screen.dart';
import '../subscriptions/add_edit_screen.dart';
import '../subscriptions/details_screen.dart';
import '../widgets/common.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subsAsync = ref.watch(subscriptionsProvider);
    final currency = ref.watch(
      settingsProvider.select((s) => s.displayCurrency),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.calendarTitle,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => CalendarScreen.push(context),
          ),
        ],
      ),
      body: subsAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Skeleton(height: 140, radius: 24),
            SizedBox(height: 24),
            SkeletonCard(),
            SizedBox(height: 12),
            SkeletonCard(),
          ],
        ),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.genericError,
          body: l10n.loadFailed,
        ),
        data: (subs) {
          if (subs.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.emptyListTitle,
              body: l10n.emptyListSubtitle,
              action: FilledButton.icon(
                onPressed: () => AddEditScreen.push(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.addSubscriptionCta),
              ),
            );
          }

          final monthly = ref.watch(monthlyTotalProvider);
          final yearly = ref.watch(yearlyTotalProvider);
          final byCategory = ref.watch(categorySpendProvider);
          final upcoming = ref.watch(upcomingRenewalsProvider).take(5).toList();
          final budgetMinor = ref.watch(
            settingsProvider.select((s) => s.monthlyBudgetMinor),
          );
          final isPremium = ref.watch(
            premiumServiceProvider.select((p) => p.isPremium),
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (subs.any(
                (s) => s.remindersEnabled && s.status == SubStatus.active,
              ))
                const NotificationWarning(),
              _TotalsCard(monthly: monthly, yearly: yearly, currency: currency),
              if (isPremium && budgetMinor > 0) ...[
                const SizedBox(height: 12),
                _BudgetCard(
                  spentMinor: monthly.minor,
                  budgetMinor: budgetMinor,
                  currency: currency,
                ),
              ],
              // Only exists once a partner actually owes something — users
              // who never split costs never see it.
              Builder(
                builder: (context) {
                  final debt = ref.watch(partnerDebtProvider);
                  if (debt.totalMinor <= 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _PartnerDebtCard(debt: debt, currency: currency),
                  );
                },
              ),
              SectionHeader(title: l10n.spendingByCategory),
              _CategoryGrid(spends: byCategory, currency: currency),
              SectionHeader(title: l10n.upcomingRenewals),
              for (final item in upcoming) ...[
                _RenewalCard(item: item),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Indigo gradient hero card with both normalized totals (Stitch dashboard).
class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.monthly,
    required this.yearly,
    required this.currency,
  });

  final SpendTotal monthly;
  final SpendTotal yearly;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelStyle = text.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      letterSpacing: Localizations.localeOf(context).languageCode == 'ar'
          ? 0
          : 1.2,
    );

    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF1E2A4A), Color(0xFF15203C)]
                : const [Color(0xFFDDD9FF), Color(0xFFC9CFF8)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.totalMonthlySpend,
                    style: labelStyle,
                  ),
                ),
                if (monthly.isApproximate)
                  Tooltip(
                    message: context.l10n.approxTotalsHint,
                    child: Icon(
                      Icons.info_outline,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              Money.format(monthly.minor, currency),
              style: text.headlineLarge?.merge(Money.tabular),
            ),
            const SizedBox(height: 16),
            Text(context.l10n.totalYearlySpend, style: labelStyle),
            const SizedBox(height: 4),
            Text(
              // Money values are the app's core data — never dim them.
              Money.format(yearly.minor, currency),
              style: text.headlineMedium?.merge(Money.tabular),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium budget tracker: this month's spend against the user's limit, with
/// a progress bar that goes amber near the limit and red once over.
/// "Partners owe you X" — appears only while at least one share for the
/// current billing period is unpaid.
class _PartnerDebtCard extends StatelessWidget {
  const _PartnerDebtCard({required this.debt, required this.currency});

  final PartnerDebt debt;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.group_outlined,
                size: 22,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.partnerOwesYou(
                      Money.format(debt.totalMinor.round(), currency),
                    ),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.partnerUnpaidCount(debt.unpaidCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.spentMinor,
    required this.budgetMinor,
    required this.currency,
  });

  final double spentMinor;
  final int budgetMinor;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // A converted total can carry a fraction that never shows on screen.
    final spent = spentMinor.round();
    final ratio = budgetMinor == 0 ? 0.0 : spent / budgetMinor;
    final over = spent > budgetMinor;
    final near = !over && ratio >= 0.8;
    final barColor = over
        ? scheme.error
        : switch ((near, scheme.brightness)) {
            (true, Brightness.light) => colors.onWarningContainer,
            (false, Brightness.light) => colors.onSuccessContainer,
            (true, Brightness.dark) => colors.warning,
            (false, Brightness.dark) => colors.success,
          };
    final remaining = (budgetMinor - spent).abs();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        over || near
                            ? Icons.warning_amber_rounded
                            : Icons.account_balance_wallet_outlined,
                        size: 20,
                        color: barColor,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.monthlyBudget,
                          style: text.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    // Isolated so a Latin code like EGP cannot merge the two amounts.
                    '\u2068${Money.format(spentMinor, currency)}\u2069 / \u2068${Money.format(budgetMinor, currency)}\u2069',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)
                        .merge(Money.tabular),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                semanticsLabel: l10n.monthlyBudget,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: barColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              over
                  ? l10n.budgetOverBy(Money.format(remaining, currency))
                  : l10n.budgetRemaining(Money.format(remaining, currency)),
              style: text.bodyMedium?.copyWith(
                color: over ? scheme.error : scheme.onSurfaceVariant,
                fontWeight: over ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.spends, required this.currency});

  final List<CategorySpend> spends;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final columns =
        MediaQuery.sizeOf(context).width < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 18
        ? 1
        : 2;
    return Column(
      children: [
        for (var i = 0; i < spends.length; i += columns) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (j, s) in spends.skip(i).take(columns).indexed) ...[
                  if (j > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _CategoryTile(spend: s, currency: currency),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.spend, required this.currency});

  final CategorySpend spend;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = spend.category.accentIn(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(spend.category.icon, color: accent, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      Money.format(spend.minor, currency),
                      style: text.titleMedium?.merge(Money.tabular),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              spend.category.label(context.l10n),
              style: text.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _RenewalCard extends ConsumerWidget {
  const _RenewalCard({required this.item});

  final UpcomingRenewal item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sub = item.subscription;
    final color = urgencyColor(context, item.daysLeft);
    final dayText = switch (item.daysLeft) {
      0 => l10n.dueToday,
      1 => l10n.dueTomorrow,
      _ => l10n.daysLeft(item.daysLeft),
    };

    final heroTag = 'avatar-dash-${sub.id}';
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => DetailsScreen.push(context, sub.id, heroTag: heroTag),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: ServiceAvatar(
                  name: sub.name,
                  colorValue: sub.colorValue,
                  iconKey: sub.iconKey,
                  emoji: sub.emoji,
                  imagePath: sub.imagePath,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      textDirection: nameDirection(sub.name),
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 16, color: color),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            dayText,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w500,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RowEnd(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Money.format(sub.priceMinor, sub.currencyCode),
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.merge(Money.tabular),
                      ),
                    ),
                    ConvertedHint(sub: sub),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
