import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/insights.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../subscriptions/details_screen.dart';
import '../widgets/common.dart';

/// Month calendar of renewals: each day shows colored dots for the
/// subscriptions renewing on it; tapping a day lists them with prices.
/// Opened from the dashboard app bar. Free feature.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  static Future<void> push(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CalendarScreen()));
  }

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month; // first day of the shown month
  int? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    _selectedDay = now.day;
  }

  void _shiftMonth(int delta) {
    Haptics.tap();
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
      _selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final subs = ref.watch(subscriptionsProvider).value ?? const [];
    final byDay = SpendingInsights.renewalsInMonth(
      subs,
      year: _month.year,
      month: _month.month,
    );
    final now = DateTime.now();
    final isThisMonth = _month.year == now.year && _month.month == now.month;

    final selected = _selectedDay == null
        ? const <Subscription>[]
        : (byDay[_selectedDay] ?? const <Subscription>[]);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.calendarTitle), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Month switcher
          Row(
            children: [
              IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: Icon(
                  Directionality.of(context) == ui.TextDirection.rtl
                      ? Icons.chevron_right
                      : Icons.chevron_left,
                ),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(_month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => _shiftMonth(1),
                icon: Icon(
                  Directionality.of(context) == ui.TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _MonthGrid(
            month: _month,
            byDay: byDay,
            today: isThisMonth ? now.day : null,
            selectedDay: _selectedDay,
            onDayTap: (d) {
              Haptics.tap();
              setState(() => _selectedDay = d);
            },
          ),
          const SizedBox(height: 16),
          if (_selectedDay != null) ...[
            SectionHeader(
              title: DateFormat.MMMEd(
                locale,
              ).format(DateTime(_month.year, _month.month, _selectedDay!)),
            ),
            if (selected.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.calendarNoRenewals,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (final s in selected) _DayRenewalRow(sub: s),
          ],
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.byDay,
    required this.today,
    required this.selectedDay,
    required this.onDayTap,
  });

  final DateTime month;
  final Map<int, List<Subscription>> byDay;
  final int? today;
  final int? selectedDay;
  final ValueChanged<int> onDayTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Column of the 1st, with Monday as the leading weekday.
    final leading = (month.weekday - DateTime.monday) % 7;

    // Localized Mon..Sun headers.
    final monday = DateTime(2024, 1, 1); // a Monday
    final headers = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(monday.add(Duration(days: i))),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
        child: Column(
          children: [
            Row(
              children: [
                for (final h in headers)
                  Expanded(
                    child: Text(
                      h,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (var week = 0; week * 7 < leading + daysInMonth; week++)
              Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _cell(
                        context,
                        week * 7 + col - leading + 1,
                        daysInMonth,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int day, int daysInMonth) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 52);
    final scheme = Theme.of(context).colorScheme;
    final subs = byDay[day] ?? const <Subscription>[];
    final isToday = day == today;
    final isSelected = day == selectedDay;

    return InkWell(
      onTap: () => onDayTap(day),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isToday
              ? Border.all(color: scheme.primary, width: 1.5)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isToday || isSelected
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: isToday ? scheme.primary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final s in subs.take(3))
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(s.colorValue ?? 0xFF6366F1),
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

class _DayRenewalRow extends ConsumerWidget {
  const _DayRenewalRow({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => DetailsScreen.push(context, sub.id),
        leading: ServiceAvatar(
          name: sub.name,
          colorValue: sub.colorValue,
          iconKey: sub.iconKey,
          emoji: sub.emoji,
          imagePath: sub.imagePath,
          size: 44,
        ),
        title: Text(sub.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          Money.format(sub.priceMinor, sub.currencyCode),
          style: Theme.of(context).textTheme.titleSmall?.merge(Money.tabular),
        ),
      ),
    );
  }
}
