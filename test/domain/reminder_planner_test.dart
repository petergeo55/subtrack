import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/reminder_planner.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription _sub({
  List<int> remindDays = const [1, 3, 7],
  bool sameDay = true,
  bool enabled = true,
  SubStatus status = SubStatus.active,
  DateTime? first,
}) {
  return Subscription(
    id: 42,
    name: 'Netflix',
    category: SubCategory.entertainment,
    priceMinor: 1599,
    currencyCode: 'USD',
    cycle: const BillingCycle.monthly(),
    firstBillingDate: first ?? DateTime(2026, 1, 20),
    status: status,
    remindDaysBefore: remindDays,
    remindSameDay: sameDay,
    remindersEnabled: enabled,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  final now = DateTime(2026, 7, 7, 12); // renewal lands on 2026-07-20

  group('ReminderPlanner.plan', () {
    test('plans one reminder per offset plus same-day, all at 09:00', () {
      final planned = ReminderPlanner.plan(_sub(), now: now);
      expect(planned.map((p) => p.daysBefore).toSet(), {0, 1, 3, 7});
      for (final p in planned) {
        expect(p.fireAt.hour, ReminderPlanner.defaultHour);
        expect(p.renewalDate, DateTime(2026, 7, 20));
        expect(
          p.fireAt,
          DateTime(2026, 7, 20 - p.daysBefore, ReminderPlanner.defaultHour),
        );
      }
    });

    test('drops offsets that already passed', () {
      // Renewal on July 10 → the 7-day mark (July 3, 09:00) is in the past,
      // and the 3-day mark (July 7, 09:00) already fired before `now` (12:00).
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 1, 10)),
        now: now,
      );
      expect(planned.map((p) => p.daysBefore), isNot(contains(7)));
      expect(planned.map((p) => p.daysBefore).toSet(), {0, 1});
    });

    test('nothing for paused/archived or disabled subscriptions', () {
      expect(
        ReminderPlanner.plan(_sub(status: SubStatus.paused), now: now),
        isEmpty,
      );
      expect(
        ReminderPlanner.plan(_sub(status: SubStatus.archived), now: now),
        isEmpty,
      );
      expect(ReminderPlanner.plan(_sub(enabled: false), now: now), isEmpty);
    });

    test('same-day only when enabled', () {
      final planned = ReminderPlanner.plan(
        _sub(remindDays: [3], sameDay: false),
        now: now,
      );
      expect(planned.map((p) => p.daysBefore), [3]);
    });

    test('out-of-range offsets ignored, in-range custom ones kept', () {
      // Renewal is 2026-07-20, now is 2026-07-07: the 30-day mark already
      // passed, and -1/0/31 are invalid. Sorted by fire time → 3 before 2.
      final planned = ReminderPlanner.plan(
        _sub(remindDays: [-1, 0, 2, 3, 30, 31], sameDay: false),
        now: now,
      );
      expect(planned.map((p) => p.daysBefore), [3, 2]);
    });

    test('notification ids are unique per (subscription, slot)', () {
      final planned = ReminderPlanner.plan(_sub(), now: now);
      final ids = planned.map((p) => p.notificationId).toSet();
      expect(ids.length, planned.length);
      for (final id in ids) {
        expect(id, inInclusiveRange(0, 0x7fffffff));
      }
    });

    test('results are sorted by fire time', () {
      final planned = ReminderPlanner.plan(_sub(), now: now);
      final sorted = [...planned]..sort((a, b) => a.fireAt.compareTo(b.fireAt));
      expect(
        planned.map((p) => p.fireAt).toList(),
        sorted.map((p) => p.fireAt).toList(),
      );
    });
  });
}
