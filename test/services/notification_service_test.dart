import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/domain/logic/reminder_planner.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  const timezone = MethodChannel('flutter_timezone');
  const cancelPending = 'cancelAllPendingNotifications';
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late NotificationService service;
  late DateTime now;
  late bool initializeResult;
  final calls = <String>[];
  final scheduled = <Map<String, dynamic>>[];
  final pending = <int, String>{};
  Future<void> Function(String method)? beforeReply;

  DateTime day(int offset, [int hour = 0]) =>
      DateTime(now.year, now.month, now.day + offset, hour);

  Subscription sub(
    int id,
    int daysAhead, {
    BillingCycle cycle = const BillingCycle.yearly(),
  }) => Subscription(
    id: id,
    name: 'Service $id',
    category: SubCategory.other,
    priceMinor: 100,
    currencyCode: 'USD',
    cycle: cycle,
    firstBillingDate: day(daysAhead),
    status: SubStatus.active,
    remindDaysBefore: const [],
    createdAt: now,
  );

  Future<void> refresh(List<Subscription> subs, {bool summary = false}) =>
      service.rescheduleAll(
        subs,
        channelName: 'Reminders',
        channelDescription: 'Upcoming renewals',
        titleBuilder: (_, sub) => sub.name,
        bodyBuilder: (planned, _) => '${planned.daysBefore}',
        monthlySummaryEnabled: summary,
        summaryTitle: 'Monthly summary',
        summaryBody: 'Spending',
      );

  String? icon;
  test('initializes with a transparent small icon', () async {
    await service.init();
    expect(icon, 'ic_stat_subtrack');
  });

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    now = DateTime.now();
    service = NotificationService.forTesting();
    initializeResult = true;
    calls.clear();
    scheduled.clear();
    pending.clear();
    beforeReply = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      await beforeReply?.call(call.method);
      switch (call.method) {
        case 'initialize':
          icon = call.arguments['defaultIcon'];
          return initializeResult;
        case cancelPending:
        case 'cancelAll':
          pending.clear();
        case 'zonedSchedule':
          final args = Map<String, dynamic>.from(call.arguments as Map);
          scheduled.add(args);
          pending[args['id'] as int] = args['payload'] as String;
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(timezone, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('alarms use UTC even when the device reports Cairo', () async {
    messenger.setMockMethodCallHandler(timezone, (_) async => 'Africa/Cairo');
    await refresh([sub(1, 2)], summary: true);
    expect(scheduled.map((a) => a['timeZoneName']), everyElement('UTC'));
    expect(
      DateTime.parse(scheduled.first['scheduledDateTimeISO8601']).toLocal(),
      day(2, 9),
    );
  });

  test('first morning refresh keeps the summary until its hour', () async {
    final first = DateTime(now.year, now.month + 1);
    service = NotificationService.forTesting(now: () => now);
    Future<DateTime> summaryAt(int hour) async {
      now = DateTime(first.year, first.month, 1, hour);
      await refresh([sub(1, 2)], summary: true);
      expect(scheduled.last['id'], 1900000000);
      return DateTime.parse(
        scheduled.last['scheduledDateTimeISO8601'],
      ).toLocal();
    }

    expect(await summaryAt(8), DateTime(first.year, first.month, 1, 9));
    expect(await summaryAt(9), DateTime(first.year, first.month + 1, 1, 9));
  });

  test('empty subscriptions never schedule a monthly summary', () async {
    await refresh([], summary: true);
    expect(scheduled, isEmpty);
  });

  test('clears pending notifications only, even for an empty plan', () async {
    pending[123] = 'old';
    await refresh([]);
    expect(calls, ['initialize', cancelPending]);
    expect(calls, isNot(contains('cancelAll')));
    expect(pending, isEmpty);
  });

  test('schedules the nearest 200 renewals plus the monthly summary', () async {
    // Alternating dates, with the later subscription first in the input.
    const cycle = BillingCycle.custom(2);
    await refresh([
      sub(2, 3, cycle: cycle),
      sub(1, 2, cycle: cycle),
    ], summary: true);

    expect(scheduled, hasLength(201));
    expect(pending, hasLength(201));
    for (var i = 0; i < 200; i++) {
      final args = scheduled[i];
      final fireAt = DateTime.parse(args['scheduledDateTimeISO8601'] as String);
      expect(fireAt.toLocal(), day(i + 2, 9));
      expect(args['payload'], i.isEven ? '1' : '2');
    }
    expect(scheduled.last['title'], 'Monthly summary');
    expect(scheduled.last['id'], 1900000000);
  });

  test('concurrent init calls share a single future', () async {
    final first = service.init();
    final second = service.init();
    expect(second, same(first));
    await Future.wait([first, second]);
    expect(calls, ['initialize']);
  });

  test('a failed init allows the next queued refresh to retry', () async {
    beforeReply = (method) async {
      if (method == 'initialize') throw PlatformException(code: 'init_failed');
    };
    await expectLater(refresh([]), throwsA(isA<PlatformException>()));
    beforeReply = null;
    await refresh([sub(2, 5)]);
    expect(calls, [
      'initialize',
      'initialize',
      cancelPending,
      'createNotificationChannel',
      'zonedSchedule',
    ]);
    expect(pending.values, ['2']);
  });

  test('retries initialization after initialize returns false', () async {
    initializeResult = false;
    await expectLater(refresh([sub(1, 2)]), throwsStateError);
    expect(calls, ['initialize']);

    initializeResult = true;
    await refresh([sub(2, 5)]);
    expect(calls, [
      'initialize',
      'initialize',
      cancelPending,
      'createNotificationChannel',
      'zonedSchedule',
    ]);
    expect(pending.values, ['2']);
  });

  test('a failed cancel allows a retry without reinitializing', () async {
    beforeReply = (method) async {
      if (method == cancelPending) {
        throw PlatformException(code: 'cancel_failed');
      }
    };
    await expectLater(refresh([sub(1, 2)]), throwsA(isA<PlatformException>()));
    expect(calls, ['initialize', cancelPending]);

    beforeReply = null;
    await refresh([sub(2, 5)]);
    expect(calls, [
      'initialize',
      cancelPending,
      cancelPending,
      'createNotificationChannel',
      'zonedSchedule',
    ]);
    expect(pending.values, ['2']);
  });

  Future<void> checkOverlap(String hold, {bool lastReminder = false}) async {
    final entered = Completer<void>();
    final release = Completer<void>();
    beforeReply = (method) async {
      if (method == hold && !entered.isCompleted) {
        entered.complete();
        await release.future;
      }
    };

    final removed = sub(1, 2);
    final kept = sub(2, 5).copyWith(remindDaysBefore: const [1]);
    final first = refresh([removed, if (!lastReminder) kept], summary: true);
    await entered.future;
    final second = refresh([kept]);
    // Give the newer run a chance to interleave while the old call is held.
    await Future<void>.delayed(Duration.zero);
    final whileHeld = [...calls];
    release.complete();
    await Future.wait([first, second]);

    final started = [
      'initialize',
      if (hold == 'zonedSchedule') ...[
        cancelPending,
        'createNotificationChannel',
        'zonedSchedule',
      ],
    ];
    expect(whileHeld, started);
    expect(calls, [
      ...started,
      cancelPending,
      if (hold == 'initialize') 'createNotificationChannel',
      'zonedSchedule',
      'zonedSchedule',
    ]);
    expect(pending, hasLength(2));
    expect(pending, {
      for (final p in ReminderPlanner.plan(kept, now: now))
        p.notificationId: '${kept.id}',
    });
  }

  test('a refresh during initialize supersedes the old plan before cancel', () {
    return checkOverlap('initialize');
  });

  test('a refresh during zonedSchedule removes all stale reminders', () {
    return checkOverlap('zonedSchedule');
  });

  test('a refresh during the last schedule skips the stale summary', () {
    return checkOverlap('zonedSchedule', lastReminder: true);
  });
}
