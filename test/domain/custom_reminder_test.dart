import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/reminder_planner.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription sub({
  List<int> daysBefore = const [],
  bool sameDay = false,
  DateTime? first,
}) {
  final f = first ?? DateTime(2026, 7, 20);
  return Subscription(
    id: 7,
    name: 'Adobe',
    priceMinor: 5000,
    currencyCode: 'USD',
    category: SubCategory.software,
    cycle: const BillingCycle.yearly(),
    firstBillingDate: f,
    status: SubStatus.active,
    remindDaysBefore: daysBefore,
    remindSameDay: sameDay,
    createdAt: f,
  );
}

void main() {
  final now = DateTime(2026, 7, 1, 12);

  group('custom reminder offsets', () {
    test('a 14-day offset schedules (rejected by the old {1,3,7} filter)', () {
      final plans = ReminderPlanner.plan(sub(daysBefore: const [14]), now: now);
      expect(plans, hasLength(1));
      expect(plans.single.daysBefore, 14);
      expect(plans.single.fireAt, DateTime(2026, 7, 6, 9));
    });

    test('offsets outside 1..maxOffsetDays are dropped', () {
      // Renewal far enough out that even the 30-day mark is still ahead.
      final plans = ReminderPlanner.plan(
        sub(
          daysBefore: const [0, -3, 31, 999, 30],
          first: DateTime(2026, 9, 1),
        ),
        now: now,
      );
      // 0 only comes from remindSameDay; -3/31/999 invalid; 30 is the max.
      expect(plans.map((p) => p.daysBefore), [30]);
    });

    test('custom hour is honoured for every offset', () {
      final plans = ReminderPlanner.plan(
        sub(daysBefore: const [3, 14], sameDay: true),
        now: now,
        hour: 21,
      );
      expect(plans.every((p) => p.fireAt.hour == 21), isTrue);
      expect(plans.map((p) => p.daysBefore).toList()..sort(), [0, 3, 14]);
    });

    test('an out-of-range hour is clamped, never thrown', () {
      final plans = ReminderPlanner.plan(
        sub(daysBefore: const [3]),
        now: now,
        hour: 99,
      );
      expect(plans.single.fireAt.hour, 23);
    });

    test('notification ids stay unique across offsets of one subscription', () {
      final plans = ReminderPlanner.plan(
        sub(daysBefore: const [1, 3, 7, 14, 30], sameDay: true),
        now: now,
      );
      final ids = plans.map((p) => p.notificationId).toSet();
      expect(ids, hasLength(plans.length));
      expect(ids.every((id) => id >= 0), isTrue);
    });

    test('ids of two subscriptions never collide', () {
      final renewal = DateTime(2026, 9, 1);
      final a = ReminderPlanner.plan(
        sub(daysBefore: const [30], first: renewal),
        now: now,
      );
      // Same offset, different subscription id → different slot block.
      final b = Subscription(
        id: 8,
        name: 'Other',
        priceMinor: 100,
        currencyCode: 'USD',
        category: SubCategory.other,
        cycle: const BillingCycle.yearly(),
        firstBillingDate: renewal,
        status: SubStatus.active,
        remindDaysBefore: const [30],
        remindSameDay: false,
        createdAt: renewal,
      );
      final bp = ReminderPlanner.plan(b, now: now);
      expect(a.single.notificationId, isNot(bp.single.notificationId));
    });
  });
}
