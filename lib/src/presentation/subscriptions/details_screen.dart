import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/money.dart';
import '../../data/backup/backup_codec.dart';
import '../../domain/logic/insights.dart';
import '../../domain/logic/renewal_calc.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../../services/image_store.dart';
import '../../services/premium_service.dart';
import '../widgets/chart_axis.dart';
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
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(l10n.subscriptionDetails),
      ),
      body: subAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.genericError,
          body: l10n.loadFailed,
        ),
        data: (sub) {
          if (sub == null) {
            // Deleted while open — pop back gracefully.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted && ModalRoute.isCurrentOf(context) == true) {
                Navigator.of(context).maybePop();
              }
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
      after: ref.watch(todayProvider),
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
              Text(
                sub.name,
                textDirection: nameDirection(sub.name),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: Money.format(sub.priceMinor, sub.currencyCode),
                      style: Theme.of(
                        context,
                      ).textTheme.headlineLarge?.merge(Money.tabular),
                    ),
                    TextSpan(
                      text: ' / ${sub.cycle.label(l10n)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              ConvertedHint(sub: sub),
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
    final now = ref.watch(todayProvider);
    final points = <FlSpot>[];
    for (var i = months - 1; i >= 0; i--) {
      final nextMonth = DateTime(now.year, now.month - i + 1);
      var price = sub.priceMinor;
      // Undo changes from later months, including midnight on the first.
      for (final c in changes.reversed) {
        if (!c.changedAt.isBefore(nextMonth)) price = c.oldPriceMinor;
      }
      points.add(FlSpot((months - 1 - i).toDouble(), price / 100));
    }

    final values = points.map((p) => p.y);
    final axis = niceAxis(values.reduce(math.min), values.reduce(math.max));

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
                const SizedBox(width: 8),
                RowEnd(
                  child: Text(
                    l10n.lastNMonths(months),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  // Half a month of room on both sides of the line.
                  minX: -0.5,
                  maxX: months - 0.5,
                  minY: axis.min,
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
                    leftTitles: moneyTitles(
                      context,
                      axis.step,
                      sub.currencyCode,
                    ),
                    bottomTitles: monthTitles(context, [
                      for (var i = months - 1; i >= 0; i--)
                        DateTime(now.year, now.month - i),
                    ]),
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
                        // Today's price and every month it changed.
                        checkToShowDot: (spot, _) {
                          final i = spot.x.toInt();
                          return i == months - 1 ||
                              (i > 0 && points[i - 1].y != spot.y);
                        },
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
      after: ref.watch(todayProvider),
    );

    bool isPaid(Partner p) => SpendingInsights.isPartnerPaid(p, payments, due);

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
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked =
                          constraints.maxWidth < 300 ||
                          MediaQuery.textScalerOf(context).scale(14) > 18;
                      final statusText = isPaid(p)
                          ? l10n.paidLabel
                          : l10n.partnerNotPaid;
                      final menu = PopupMenuButton<bool>(
                        tooltip: l10n.partnerOptions(p.name),
                        icon: const Icon(Icons.more_vert),
                        onSelected: (edit) => edit
                            ? _editPartner(context, ref, p)
                            : _confirmRemove(context, ref, p),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: true,
                            child: Text(l10n.editPartner),
                          ),
                          PopupMenuItem(
                            value: false,
                            child: Text(l10n.removePartner),
                          ),
                        ],
                      );
                      final identity = Row(
                        children: [
                          ExcludeSemantics(
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: scheme.surfaceContainerHigh,
                              child: Text(
                                p.name.characters.first.toUpperCase(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  textDirection: nameDirection(p.name),
                                  textAlign: startAlign(context),
                                  style: Theme.of(context).textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  Money.format(p.shareMinor, sub.currencyCode),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (stacked) menu,
                        ],
                      );
                      final status = FilterChip(
                        label: Text(
                          statusText,
                          semanticsLabel: l10n.partnerStatus(p.name, statusText),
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
                      );
                      if (stacked) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [identity, status],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: identity),
                          status,
                          menu,
                        ],
                      );
                    },
                  ),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _editPartner(context, ref),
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
    final confirmed = await confirmDialog(
      context,
      l10n.removePartner,
      partner.name,
    );
    if (confirmed && context.mounted) {
      await ref.read(subscriptionRepoProvider).deletePartner(partner.id);
    }
  }

  Future<void> _editPartner(
    BuildContext context,
    WidgetRef ref, [
    Partner? partner,
  ]) async {
    final result = await showDialog<({String name, int shareMinor})>(
      context: context,
      builder: (_) =>
          _PartnerDialog(currencyCode: sub.currencyCode, partner: partner),
    );
    if (result == null || !context.mounted) return;
    if (partner != null) {
      await ref
          .read(subscriptionRepoProvider)
          .updatePartner(partner.id, result.name, result.shareMinor);
      return;
    }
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
class _PartnerDialog extends StatefulWidget {
  const _PartnerDialog({required this.currencyCode, this.partner});
  final Partner? partner;

  final String currencyCode;

  @override
  State<_PartnerDialog> createState() => _PartnerDialogState();
}

enum _PartnerError { missingName, longName, invalidAmount }

class _PartnerDialogState extends State<_PartnerDialog> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _nameFocus = FocusNode();
  _PartnerError? _error;

  @override
  void initState() {
    super.initState();
    final partner = widget.partner;
    if (partner != null) {
      _name.text = partner.name;
      _amount.text = (partner.shareMinor / 100).toStringAsFixed(2);
    }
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
    final name = _name.text.trim();
    final major = double.tryParse(normalizeDigits(_amount.text).trim());
    if (name.isEmpty || name.length > 60) {
      setState(() {
        _error = name.isEmpty
            ? _PartnerError.missingName
            : _PartnerError.longName;
      });
      return;
    }
    if (major == null ||
        !major.isFinite ||
        major < 0.01 ||
        major * 100 > BackupCodec.maxPriceMinor) {
      setState(() => _error = _PartnerError.invalidAmount);
      return;
    }
    Navigator.of(context).pop((name: name, shareMinor: (major * 100).round()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.partner == null ? l10n.addPartner : l10n.editPartner),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            textDirection: _name.text.isEmpty
                ? null
                : nameDirection(_name.text),
            textAlign: startAlign(context),
            onChanged: (_) => setState(() {}),
            focusNode: _nameFocus,
            maxLength: 60,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.partnerName,
              errorText: switch (_error) {
                _PartnerError.missingName => l10n.partnerNameRequired,
                _PartnerError.longName => l10n.textTooLong(60),
                _ => null,
              },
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
              errorText: _error == _PartnerError.invalidAmount
                  ? l10n.amountInvalid
                  : null,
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

class _RenewalHistoryCard extends ConsumerStatefulWidget {
  const _RenewalHistoryCard({required this.sub});

  final Subscription sub;

  @override
  ConsumerState<_RenewalHistoryCard> createState() =>
      _RenewalHistoryCardState();
}

class _RenewalHistoryCardState extends ConsumerState<_RenewalHistoryCard> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final sub = widget.sub;
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toString();
    final renewalsAsync = ref.watch(renewalRecordsProvider(sub.id));
    final records = renewalsAsync.value ?? const <RenewalRecord>[];
    final due = RenewalCalculator.currentRenewal(
      sub.firstBillingDate,
      sub.cycle,
      today: ref.watch(todayProvider),
    );
    final saved = records.where((r) => r.dueDate == due).firstOrNull?.outcome;

    Widget button(RenewalOutcome outcome, IconData icon, String label) {
      final selected = outcome == saved;
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: selected ? scheme.primaryContainer : null,
          foregroundColor: selected ? scheme.onPrimaryContainer : null,
        ),
        onPressed: renewalsAsync.hasValue && !_writing
            ? () => _record(due, outcome, undo: selected)
            : null,
        icon: Icon(icon, size: 18),
        label: Semantics(selected: selected, child: Text(label)),
      );
    }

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
            const SizedBox(height: 12),
            Text(
              DateFormat.yMMMd(locale).format(due),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final paid = button(
                  RenewalOutcome.paid,
                  Icons.check,
                  l10n.markPaid,
                );
                final skipped = button(
                  RenewalOutcome.skipped,
                  Icons.skip_next,
                  l10n.markSkipped,
                );
                if (constraints.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(14) > 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [paid, const SizedBox(height: 8), skipped],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: paid),
                    const SizedBox(width: 12),
                    Expanded(child: skipped),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _record(
    DateTime due,
    RenewalOutcome outcome, {
    required bool undo,
  }) async {
    if (_writing) return;
    setState(() => _writing = true);
    final repo = ref.read(subscriptionRepoProvider);
    final sub = widget.sub;
    try {
      if (undo) {
        await repo.removeRenewal(sub.id, due);
      } else {
        await repo.recordRenewal(
          RenewalRecord(
            subscriptionId: sub.id,
            dueDate: due,
            outcome: outcome,
            amountMinor: sub.priceMinor,
            currencyCode: sub.currencyCode,
            recordedAt: DateTime.now(),
          ),
        );
      }
      Haptics.success();
      if (mounted && !undo) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.renewalRecorded)));
      }
    } finally {
      if (mounted) setState(() => _writing = false);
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
          // The dark filled-button theme would otherwise repaint tonal too.
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          ),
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
    final confirmed = await confirmDialog(
      context,
      l10n.deleteConfirmTitle,
      l10n.deleteConfirmBody(sub.name),
      destructiveAction: l10n.deleteAction,
    );
    if (confirmed && context.mounted) {
      Haptics.destructive();
      await ref.read(subscriptionRepoProvider).delete(sub.id);
      // The subscription stream closes this route exactly once.
      await ImageStore.delete(sub.imagePath);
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
