import '../models/subscription.dart';
import 'renewal_calc.dart';

/// One concrete notification to schedule.
class PlannedReminder {
  const PlannedReminder({
    required this.subscriptionId,
    required this.fireAt,
    required this.renewalDate,
    required this.daysBefore,
  });

  final int subscriptionId;
  final DateTime fireAt;
  final DateTime renewalDate;

  /// 0 = same-day reminder.
  final int daysBefore;

  /// Deterministic 31-bit notification id: unique per (subscription, offset).
  /// daysBefore is 0..[ReminderPlanner.maxOffsetDays] → one slot each.
  /// Safe to reshape between app versions: rescheduleAll() cancels
  /// everything before scheduling.
  int get notificationId {
    final slot = daysBefore.clamp(0, ReminderPlanner.maxOffsetDays);
    return (subscriptionId * (ReminderPlanner.maxOffsetDays + 1) + slot) &
        0x7fffffff;
  }
}

/// Computes which local notifications should exist for a subscription.
///
/// Pure logic — actual scheduling happens in NotificationService. Because we
/// re-plan on every app launch (and after reboot), we only ever need the
/// reminders for the *next* renewal of each subscription.
class ReminderPlanner {
  const ReminderPlanner._();

  static const defaultHour = 9; // fire at 09:00 local time unless overridden

  /// Largest supported "days before" offset (Premium custom reminders).
  static const maxOffsetDays = 30;

  static List<PlannedReminder> plan(
    Subscription sub, {
    required DateTime now,
    int hour = defaultHour,
  }) {
    if (!sub.remindersEnabled || sub.status != SubStatus.active) {
      return const [];
    }

    final renewal = RenewalCalculator.nextRenewal(
      sub.firstBillingDate,
      sub.cycle,
      after: now,
    );

    final offsets = <int>{
      ...sub.remindDaysBefore.where((d) => d >= 1 && d <= maxOffsetDays),
      if (sub.remindSameDay) 0,
    };

    final out = <PlannedReminder>[];
    for (final daysBefore in offsets) {
      final day = renewal.subtract(Duration(days: daysBefore));
      final fireAt = DateTime(day.year, day.month, day.day, hour.clamp(0, 23));
      // Skip offsets that land in the past (e.g. renewal is tomorrow but the
      // 7-day mark already passed) — and same-day reminders whose 09:00
      // already went by.
      if (fireAt.isAfter(now)) {
        out.add(
          PlannedReminder(
            subscriptionId: sub.id,
            fireAt: fireAt,
            renewalDate: renewal,
            daysBefore: daysBefore,
          ),
        );
      }
    }
    out.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return out;
  }
}
