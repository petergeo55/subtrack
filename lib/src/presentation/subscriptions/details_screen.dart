import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/renewal_calc.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../../services/image_store.dart';
import '../../services/premium_service.dart';
import '../widgets/common.dart';
import '../widgets/premium_sheet.dart';
import 'add_edit_screen.dart';

/// Subscription details (Stitch `subscription_details` screen): hero avatar,
/// price + cycle, status chip, price-history chart, details rows, reminder
/// toggle, actions.
class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({super.key, required this.id, this.heroTag});

  final int id;

  /// The Hero tag of the avatar that launched this screen. Passed in so the
  /// flight matches its source and no two live heroes ever share a tag
  /// (dashboard and the list both show the same subscription in one route).
  final String? heroTag;

  static Future<void> push(BuildContext context, int id, {String? heroTag}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailsScreen(id: id, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subAsync = ref.watch(subscriptionProvider(id));

    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: Text(l10n.appTitle)),
      body: subAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.genericError,
          body: '$e',
        ),
        data: (sub) {
          if (sub == null) {
            // Deleted while open — pop back gracefully.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.of(context).maybePop();
            });
            return const SizedBox.shrink();
          }
          return _Body(sub: sub, heroTag: heroTag);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.sub, this.heroTag});

  final Subscription sub;
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final next = RenewalCalculator.nextRenewal(
      sub.firstBillingDate,
      sub.cycle,
      after: DateTime.now(),
    );
    final locale = Localizations.localeOf(context).toString();

    final (statusBg, statusFg) = switch (sub.status) {
      SubStatus.active => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      SubStatus.paused => (colors.warningContainer, colors.onWarningContainer),
      SubStatus.archived => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Center(
          child: Column(
            children: [
              Hero(
                tag: heroTag ?? 'avatar-detail-${sub.id}',
                child: ServiceAvatar(
                  name: sub.name,
                  colorValue: sub.colorValue,
                  iconKey: sub.iconKey,
                  emoji: sub.emoji,
                  imagePath: sub.imagePath,
                  size: 96,
                ),
              ),
              const SizedBox(height: 16),
              Text(sub.name, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    Money.format(sub.priceMinor, sub.currencyCode),
                    style: Theme.of(
                      context,
                    ).textTheme.headlineLarge?.merge(Money.tabular),
                  ),
                  Text(
                    ' / ${sub.cycle.label(l10n)}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              // Converted equivalent in the user's display currency, shown
              // only when a real manual FX rate exists (never a 1:1 lie).
              Builder(
                builder: (context) {
                  final display = ref.watch(
                    settingsProvider.select((s) => s.displayCurrency),
                  );
                  final fx = ref.watch(fxConverterProvider);
                  if (sub.currencyCode == display ||
                      !fx.hasRate(sub.currencyCode)) {
                    return const SizedBox.shrink();
                  }
                  final converted = fx
                      .toDisplayMinor(sub.priceMinor, sub.currencyCode)
                      .minor;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '≈ ${Money.format(converted, display)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              StatusChip(
                label: sub.status.label(l10n),
                background: statusBg,
                foreground: statusFg,
                leadingDot: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _PriceHistoryCard(sub: sub),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.details,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  label: l10n.nextBilling,
                  value: DateFormat.yMMMd(locale).format(next),
                ),
                if (sub.paymentMethod.isNotEmpty)
                  _DetailRow(
                    label: l10n.paymentMethod,
                    value: sub.paymentMethod,
                  ),
                _DetailRow(
                  label: l10n.category,
                  value: sub.category.label(l10n),
                ),
                if (sub.notes.isNotEmpty)
                  _DetailRow(label: l10n.notes, value: sub.notes),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            title: Text(
              l10n.reminderNotifications,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              [
                for (final d in sub.remindDaysBefore)
                  l10n.reminderDaysBefore(d),
                if (sub.remindSameDay) l10n.sameDayReminder,
              ].join(' · '),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            value: sub.remindersEnabled,
            onChanged: (v) {
              Haptics.tap();
              ref
                  .read(subscriptionRepoProvider)
                  .update(sub.copyWith(remindersEnabled: v));
            },
          ),
        ),
        const SizedBox(height: 16),
        _PartnersCard(sub: sub),
        const SizedBox(height: 16),
        _RenewalHistoryCard(sub: sub),
        const SizedBox(height: 24),
        _Actions(sub: sub),
      ],
    );
  }
}

class _PriceHistoryCard extends ConsumerWidget {
  const _PriceHistoryCard({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final changes = ref.watch(priceChangesProvider(sub.id)).value ?? const [];
    final months = ref.watch(premiumServiceProvider).chartMonthsAllowed();

    // Build a month-by-month price series from the change log.
    final now = DateTime.now();
    final points = <FlSpot>[];
    for (var i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 15);
      var price = sub.priceMinor;
      // Walk back: price at `month` = last change before it, else current.
      for (final c in changes.reversed) {
        if (c.changedAt.isAfter(month)) price = c.oldPriceMinor;
      }
      points.add(FlSpot((months - 1 - i).toDouble(), price / 100));
    }

    final values = points.map((p) => p.y);
    final minY = (values.reduce((a, b) => a < b ? a : b) * 0.7).floorToDouble();
    final maxY = (values.reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble();
    final locale = Localizations.localeOf(context).toString();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.priceHistory,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  l10n.lastNMonths(months),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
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
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        getTitlesWidget: (v, _) => Text(
                          Money.compact(v * 100, sub.currencyCode),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (months / 4).ceilToDouble(),
                        getTitlesWidget: (v, _) {
                          final m = DateTime(
                            now.year,
                            now.month - (months - 1 - v.toInt()),
                          );
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              DateFormat.MMM(locale).format(m),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: points,
                      isCurved: false,
                      color: scheme.primary,
                      barWidth: 2.5,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, data) =>
                            spot.x % 2 == 0 || spot.x == points.length - 1,
                      ),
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

/// Cost splitting: who shares this subscription and whether they've paid
/// their share for the current billing period. Deliberately quiet — an
/// add-button-only card until the user actually adds someone.
class _PartnersCard extends ConsumerWidget {
  const _PartnersCard({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final partners = (ref.watch(partnersProvider).value ?? const <Partner>[])
        .where((p) => p.subscriptionId == sub.id)
        .toList();
    final payments =
        ref.watch(partnerPaymentsProvider).value ?? const <PartnerPayment>[];
    final due = RenewalCalculator.nextRenewal(
      sub.firstBillingDate,
      sub.cycle,
      after: DateTime.now(),
    );

    bool isPaid(Partner p) => payments.any(
      (pay) =>
          pay.partnerId == p.id &&
          pay.periodDue.year == due.year &&
          pay.periodDue.month == due.month &&
          pay.periodDue.day == due.day,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.partnersSection,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (partners.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                l10n.partnersSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            for (final p in partners)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onLongPress: () => _confirmRemove(context, ref, p),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: scheme.surfaceContainerHigh,
                        child: Text(
                          p.name.characters.first.toUpperCase(),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: Theme.of(context).textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              Money.format(p.shareMinor, sub.currencyCode),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      FilterChip(
                        label: Text(
                          isPaid(p) ? l10n.paidLabel : l10n.partnerNotPaid,
                        ),
                        selected: isPaid(p),
                        labelStyle: TextStyle(
                          color: isPaid(p) ? Colors.white : scheme.onSurface,
                        ),
                        onSelected: (v) {
                          Haptics.tap();
                          ref
                              .read(subscriptionRepoProvider)
                              .setPartnerPaid(p.id, due, v);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _addPartner(context, ref),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: Text(l10n.addPartner),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    Partner partner,
  ) async {
    final l10n = context.l10n;
    Haptics.warning();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removePartner),
        content: Text(partner.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(subscriptionRepoProvider).deletePartner(partner.id);
    }
  }

  Future<void> _addPartner(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<({String name, int shareMinor})>(
      context: context,
      builder: (_) => _AddPartnerDialog(currencyCode: sub.currencyCode),
    );
    if (result == null) return;
    Haptics.success();
    await ref
        .read(subscriptionRepoProvider)
        .addPartner(
          Partner(
            id: 0,
            subscriptionId: sub.id,
            name: result.name,
            shareMinor: result.shareMinor,
            createdAt: DateTime.now(),
          ),
        );
  }
}

/// Stateful so the controllers and focus node are owned and disposed, and so
/// focus lands on the name field deterministically — `autofocus` on one of
/// two sibling fields is not reliable inside a dialog.
class _AddPartnerDialog extends StatefulWidget {
  const _AddPartnerDialog({required this.currencyCode});

  final String currencyCode;

  @override
  State<_AddPartnerDialog> createState() => _AddPartnerDialogState();
}

class _AddPartnerDialogState extends State<_AddPartnerDialog> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _nameFocus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final major = double.tryParse(normalizeDigits(_amount.text).trim());
    if (name.isEmpty) {
      setState(() => _error = l10n.partnerNameRequired);
      return;
    }
    if (major == null || major <= 0) {
      setState(() => _error = l10n.amountInvalid);
      return;
    }
    Navigator.of(
      context,
    ).pop((name: name, shareMinor: (major * 100).round()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addPartner),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            focusNode: _nameFocus,
            maxLength: 60,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.partnerName,
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [EasternDigitFormatter()],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.partnerShare,
              prefixText: '${widget.currencyCode} ',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.confirm)),
      ],
    );
  }
}

class _RenewalHistoryCard extends ConsumerWidget {
  const _RenewalHistoryCard({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toString();
    final renewalsAsync = ref.watch(renewalRecordsProvider(sub.id));
    final records = renewalsAsync.value ?? const <RenewalRecord>[];

    // Lifetime total actually paid, per currency (the price/currency may
    // have changed over the subscription's life).
    final paidByCurrency = <String, int>{};
    for (final r in records) {
      if (r.outcome == RenewalOutcome.paid) {
        paidByCurrency[r.currencyCode] =
            (paidByCurrency[r.currencyCode] ?? 0) + r.amountMinor;
      }
    }
    final totalPaid = paidByCurrency.entries
        .map((e) => Money.format(e.value, e.key))
        .join(' + ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.historySection,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (paidByCurrency.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.totalPaidSoFar,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        totalPaid,
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.merge(Money.tabular),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              Text(
                l10n.noHistoryYet,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              for (final r in records.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        r.outcome == RenewalOutcome.paid
                            ? Icons.check_circle_outline
                            : Icons.remove_circle_outline,
                        size: 20,
                        color: r.outcome == RenewalOutcome.paid
                            ? colors.success
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          DateFormat.yMMMd(locale).format(r.dueDate),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        r.outcome == RenewalOutcome.paid
                            ? l10n.paidLabel
                            : l10n.skippedLabel,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        Money.format(r.amountMinor, r.currencyCode),
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.merge(Money.tabular),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _record(context, ref, RenewalOutcome.paid),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(l10n.markPaid),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _record(context, ref, RenewalOutcome.skipped),
                    icon: const Icon(Icons.skip_next, size: 18),
                    label: Text(l10n.markSkipped),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    RenewalOutcome outcome,
  ) async {
    Haptics.success();
    final due = RenewalCalculator.nextRenewal(
      sub.firstBillingDate,
      sub.cycle,
      after: DateTime.now(),
    );
    await ref
        .read(subscriptionRepoProvider)
        .recordRenewal(
          RenewalRecord(
            subscriptionId: sub.id,
            dueDate: due,
            outcome: outcome,
            amountMinor: sub.priceMinor,
            currencyCode: sub.currencyCode,
            recordedAt: DateTime.now(),
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.renewalRecorded)));
    }
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => AddEditScreen.push(context, existing: sub),
          icon: const Icon(Icons.edit_outlined, size: 20),
          label: Text(l10n.editAction),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _setStatus(
                  context,
                  ref,
                  sub.status == SubStatus.paused
                      ? SubStatus.active
                      : SubStatus.paused,
                ),
                icon: Icon(
                  sub.status == SubStatus.paused
                      ? Icons.play_arrow_outlined
                      : Icons.pause_outlined,
                  size: 20,
                ),
                label: Text(
                  sub.status == SubStatus.paused
                      ? l10n.resumeAction
                      : l10n.pauseAction,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _setStatus(
                  context,
                  ref,
                  sub.status == SubStatus.archived
                      ? SubStatus.active
                      : SubStatus.archived,
                ),
                icon: Icon(
                  sub.status == SubStatus.archived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                  size: 20,
                ),
                label: Text(
                  sub.status == SubStatus.archived
                      ? l10n.unarchiveAction
                      : l10n.archiveAction,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.errorContainer,
            foregroundColor: scheme.onErrorContainer,
          ),
          onPressed: () => _confirmDelete(context, ref),
          icon: const Icon(Icons.delete_outline, size: 20),
          label: Text(l10n.deleteAction),
        ),
      ],
    );
  }

  /// Status changes that would re-activate a subscription go through the
  /// same free-tier gate as adding one, so archive→unarchive can't be used
  /// to bypass the 5-subscription limit.
  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    SubStatus next,
  ) async {
    Haptics.tap();
    final repo = ref.read(subscriptionRepoProvider);
    if (next == SubStatus.active) {
      final premium = ref.read(premiumServiceProvider);
      final activeCount = await repo.countActive();
      if (!premium.canAddSubscription(activeCount)) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.freeLimitReached(
                PremiumService.freeSubscriptionLimit,
              ),
            ),
          ),
        );
        await showPremiumSheet(context);
        return;
      }
    }
    await repo.setStatus(sub.id, next);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    Haptics.warning();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmBody(sub.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      Haptics.destructive();
      await ref.read(subscriptionRepoProvider).delete(sub.id);
      await ImageStore.delete(sub.imagePath);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
