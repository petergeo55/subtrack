import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../core/utils/digits.dart';
import '../../domain/logic/reminder_planner.dart';
import 'premium_sheet.dart';

class ReminderChips extends StatelessWidget {
  const ReminderChips({
    super.key,
    required this.days,
    required this.sameDay,
    required this.premium,
    required this.onChanged,
  });

  final Set<int> days;
  final bool sameDay;
  final bool premium;
  final void Function(Set<int>, bool) onChanged;

  @override
  Widget build(BuildContext context) {
    const presets = [1, 3, 7];
    final custom = days.where((d) => !presets.contains(d)).toList()..sort();
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Color chipText(bool selected) => selected ? Colors.white : scheme.onSurface;
    void toggle(int day, bool selected) {
      final next = {...days};
      selected ? next.add(day) : next.remove(day);
      onChanged(next, sameDay);
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final d in presets)
          FilterChip(
            label: Text(l10n.reminderDaysBefore(d)),
            selected: days.contains(d),
            labelStyle: TextStyle(color: chipText(days.contains(d))),
            onSelected: (sel) => toggle(d, sel),
          ),
        for (final d in custom)
          InputChip(
            label: Text(l10n.reminderDaysBefore(d)),
            selected: true,
            labelStyle: TextStyle(color: chipText(true)),
            deleteIconColor: Colors.white,
            onDeleted: () => toggle(d, false),
          ),
        FilterChip(
          label: Text(l10n.sameDayReminder),
          selected: sameDay,
          labelStyle: TextStyle(color: chipText(sameDay)),
          onSelected: (sel) => onChanged(days, sel),
        ),
        ActionChip(
          avatar: Icon(
            premium ? Icons.add : Icons.lock_outline,
            size: 18,
            semanticLabel: premium ? null : l10n.premiumLocked,
          ),
          label: Text(l10n.customReminderCta),
          onPressed: () async {
            if (!premium) {
              await showPremiumSheet(context);
              return;
            }
            final picked = await _askCustomDays(context);
            if (picked != null && context.mounted) {
              toggle(picked, true);
            }
          },
        ),
      ],
    );
  }

  /// Number-pad dialog for a Premium custom "days before" offset.
  Future<int?> _askCustomDays(BuildContext context) async {
    final l10n = context.l10n;
    var text = '';
    String? error;

    return showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.customReminderTitle),
          content: TextField(
            onChanged: (v) => text = v,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [EasternDigitFormatter()],
            decoration: InputDecoration(
              labelText: l10n.customReminderLabel(
                ReminderPlanner.maxOffsetDays,
              ),
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final n = int.tryParse(normalizeDigits(text));
                if (n == null || n < 1 || n > ReminderPlanner.maxOffsetDays) {
                  setDialogState(
                    () => error = l10n.customReminderLabel(
                      ReminderPlanner.maxOffsetDays,
                    ),
                  );
                  return;
                }
                Navigator.of(context).pop(n);
              },
              child: Text(l10n.confirm),
            ),
          ],
        ),
      ),
    );
  }
}
