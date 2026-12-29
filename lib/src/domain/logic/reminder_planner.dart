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

  /// Only reminders for the first charge should mention the trial ending.
  bool isTrialCharge(Subscription sub) =>
      sub.isTrial &&
      renewalDate.year == sub.firstBillingDate.year &&
      renewalDate.month == sub.firstBillingDate.month &&
      renewalDate.day == sub.firstBillingDate.day;

  /// The low 10 bits distinguish renewals within the one-year window, so
  /// the same offset on the next renewal won't replace an unread reminder.
  int get notificationId {
    final slot = daysBefore.clamp(0, ReminderPlanner.maxOffsetDays);
    final date = DateTime.utc(
      renewalDate.year,
      renewalDate.month,
      renewalDate.day,
    );
    final epochDay = date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final key = subscriptionId * (ReminderPlanner.maxOffsetDays + 1) + slot;
    return (key * 1024 + epochDay % 1024) & 0x7fffffff;
  }
}

/// Plans future notifications for renewals from today up to, but excluding,
/// the same date next year. NotificationService schedules them in time order.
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

    final offsets = <int>{
      ...sub.remindDaysBefore.where((d) => d >= 1 && d <= maxOffsetDays),
      if (sub.remindSameDay) 0,
    };
    if (offsets.isEmpty) return const [];

    final fireHour = hour.clamp(0, 23);
    final end = DateTime(now.year + 1, now.month, now.day);
    final out = <PlannedReminder>[];
    // nextRenewal is exclusive. Start yesterday to include today, then
    // advance only the reference date, keeping the original billing anchor.
    var after = DateTime(now.year, now.month, now.day - 1);
    while (true) {
      final renewal = RenewalCalculator.nextRenewal(
        sub.firstBillingDate,
        sub.cycle,
        after: after,
      );
      if (!renewal.isBefore(end)) break;
      for (final daysBefore in offsets) {
        final fireAt = DateTime(
          renewal.year,
          renewal.month,
          renewal.day - daysBefore,
          fireHour,
        );
        if (!fireAt.isAfter(now)) continue;
        out.add(
          PlannedReminder(
            subscriptionId: sub.id,
            fireAt: fireAt,
            renewalDate: renewal,
            daysBefore: daysBefore,
          ),
        );
      }
      after = renewal;
    }
    out.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return out;
  }
}
