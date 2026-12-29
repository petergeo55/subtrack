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

  Iterable<int> offsetsFor(List<PlannedReminder> planned, DateTime renewal) =>
      planned.where((p) => p.renewalDate == renewal).map((p) => p.daysBefore);

  group('ReminderPlanner.plan', () {
    test('subtracts calendar days across the April clock change', () {
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 4, 26), remindDays: [3], sameDay: false),
        now: DateTime(2026, 4, 20),
      );
      expect(planned.first.fireAt, DateTime(2026, 4, 23, 9));
    });

    test('keeps today’s 09:00 reminder at 08:00 on the renewal day', () {
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 1, 7), remindDays: []),
        now: DateTime(2026, 7, 7, 8),
        hour: 9,
      );
      expect(planned.first.renewalDate, DateTime(2026, 7, 7));
      expect(planned.first.fireAt, DateTime(2026, 7, 7, 9));
    });

    test('skips today’s 09:00 reminder at 09:00 and 10:00', () {
      for (final hour in [9, 10]) {
        final now = DateTime(2026, 7, 7, hour);
        final planned = ReminderPlanner.plan(
          _sub(first: DateTime(2026, 1, 7), remindDays: []),
          now: now,
          hour: 9,
        );
        expect(planned.every((p) => p.fireAt.isAfter(now)), isTrue);
        expect(planned.first.fireAt, DateTime(2026, 8, 7, 9));
      }
    });

    test('plans exactly 12 monthly reminders starting today', () {
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 1, 7), remindDays: []),
        now: DateTime(2026, 7, 7, 8),
        hour: 9,
      );
      expect(planned, hasLength(12));
      expect(planned.map((p) => p.fireAt), [
        for (var i = 0; i < 12; i++) DateTime(2026, 7 + i, 7, 9),
      ]);
    });

    test('excludes offsets for a renewal at the end of the window', () {
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2027, 7, 7), remindDays: [3]),
        now: DateTime(2026, 7, 7, 8),
      );
      expect(planned, isEmpty);
    });

    test('keeps the January 31 anchor after a short February', () {
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 1, 31), remindDays: []),
        now: DateTime(2027, 2, 1),
      );
      expect(planned.take(2).map((p) => p.renewalDate), [
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
      ]);
    });

    test('an old daily cycle covers every local date in the window', () {
      final daily = _sub(
        first: DateTime(2000, 1, 1),
        remindDays: [],
      ).copyWith(cycle: const BillingCycle.custom(1));
      final planned = ReminderPlanner.plan(
        daily,
        now: DateTime(2026, 4, 23, 8),
      );
      expect(planned.map((p) => p.fireAt), [
        for (var i = 0; i < 365; i++) DateTime(2026, 4, 23 + i, 9),
      ]);
    });

    test('trial text applies only to the first charge, ignoring its time', () {
      final trial = _sub(
        first: DateTime(2026, 7, 20, 16, 30),
      ).copyWith(isTrial: true);
      final planned = ReminderPlanner.plan(trial, now: now);
      expect(
        planned.where((p) => p.isTrialCharge(trial)).map((p) => p.fireAt),
        [
          for (final day in [13, 17, 19, 20]) DateTime(2026, 7, day, 9),
        ],
      );
      expect(
        planned.first.isTrialCharge(trial.copyWith(isTrial: false)),
        isFalse,
      );
    });

    test('plans one reminder per offset per renewal, all at 09:00', () {
      final planned = ReminderPlanner.plan(_sub(), now: now);
      expect(planned.map((p) => (p.renewalDate, p.daysBefore, p.fireAt)), [
        for (var i = 0; i < 12; i++)
          for (final offset in [7, 3, 1, 0])
            (
              DateTime(2026, 7 + i, 20),
              offset,
              DateTime(2026, 7 + i, 20 - offset, ReminderPlanner.defaultHour),
            ),
      ]);
    });

    test('drops offsets that already passed', () {
      // Renewal on July 10 → the 7-day mark (July 3, 09:00) is in the past,
      // and the 3-day mark (July 7, 09:00) already fired before `now` (12:00).
      final planned = ReminderPlanner.plan(
        _sub(first: DateTime(2026, 1, 10)),
        now: now,
      );
      expect(planned, hasLength(2 + 11 * 4));
      expect(offsetsFor(planned, DateTime(2026, 7, 10)), [1, 0]);
      for (var i = 1; i < 12; i++) {
        expect(offsetsFor(planned, DateTime(2026, 7 + i, 10)), [7, 3, 1, 0]);
      }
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
      expect(planned.map((p) => (p.renewalDate, p.daysBefore)), [
        for (var i = 0; i < 12; i++) (DateTime(2026, 7 + i, 20), 3),
      ]);
    });

    test('out-of-range offsets ignored, in-range custom ones kept', () {
      // Renewal is 2026-07-20, now is 2026-07-07: the 30-day mark already
      // passed, and -1/0/31 are invalid. Sorted by fire time → 3 before 2.
      final planned = ReminderPlanner.plan(
        _sub(remindDays: [-1, 0, 2, 3, 30, 31], sameDay: false),
        now: now,
      );
      expect(planned, hasLength(2 + 11 * 3));
      expect(offsetsFor(planned, DateTime(2026, 7, 20)), [3, 2]);
      for (var i = 1; i < 12; i++) {
        expect(offsetsFor(planned, DateTime(2026, 7 + i, 20)), [30, 3, 2]);
      }
    });

    test('notification ids are unique per subscription, offset and date', () {
      final planned = ReminderPlanner.plan(_sub(), now: now);
      final ids = planned.map((p) => p.notificationId).toSet();
      expect(ids.length, planned.length);
      // July 20, 2026 is UTC day 20654. The first reminder is 7 days early.
      expect(planned.first.notificationId, (42 * 31 + 7) * 1024 + 20654 % 1024);
      for (final id in ids) {
        expect(id, inInclusiveRange(0, 0x7fffffff));
      }
    });

    test('weekly ids stay unique across all four offsets for a year', () {
      final weekly = _sub(
        first: DateTime(2026, 1, 5),
      ).copyWith(cycle: const BillingCycle.weekly());
      final planned = ReminderPlanner.plan(weekly, now: now);
      expect(planned.length, greaterThanOrEqualTo(200));
      expect(
        planned.map((p) => p.notificationId).toSet(),
        hasLength(planned.length),
      );
      final sameDay = planned.where((p) => p.daysBefore == 0).take(2).toList();
      expect(sameDay.map((p) => p.renewalDate), [
        DateTime(2026, 7, 13),
        DateTime(2026, 7, 20),
      ]);
      expect(sameDay.first.notificationId, isNot(sameDay.last.notificationId));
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
