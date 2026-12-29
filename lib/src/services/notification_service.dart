import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/logic/reminder_planner.dart';
import '../domain/models/subscription.dart';

/// Local renewal reminders.
///
/// Each refresh replaces pending alarms with the nearest reminders across
/// all subscriptions. Locking also clears previously visible alerts.
///
/// Exactness: uses `inexactAllowWhileIdle` by default — renewal reminders
/// don't need second-precision, and this avoids the Android 14+
/// SCHEDULE_EXACT_ALARM friction entirely (graceful behavior everywhere).
class NotificationService {
  NotificationService._() : _now = DateTime.now;

  @visibleForTesting
  NotificationService.forTesting({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initFuture;
  Future<void> _queue = Future<void>.value();
  int _generation = 0;
  bool? _lastLockState;
  String? _channelName;

  static const _channelId = 'renewal_reminders';

  // Leave room under Android's alarm limit for the separate monthly summary.
  static const _maxRenewalReminders = 200;
  static const _summaryId = 1900000000;

  Future<void> init() =>
      _initFuture ??= _initialize().onError<Object>((error, stack) {
        _initFuture = null;
        Error.throwWithStackTrace(error, stack);
      });

  Future<void> _initialize() async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_subtrack'),
    );
    if (await _plugin.initialize(
          initSettings,
          onDidReceiveNotificationResponse: _tap,
        ) ==
        false) {
      throw StateError('Could not initialize local notifications');
    }
  }

  final pendingTap = ValueNotifier<int?>(null);

  void _tap(NotificationResponse response) {
    final id = int.tryParse(response.payload ?? '');
    if (id != null && id > 0) pendingTap.value = id;
  }

  Future<void> checkLaunch() async {
    try {
      await init();
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true &&
          launch?.notificationResponse != null &&
          pendingTap.value == null) {
        _tap(launch!.notificationResponse!);
      }
    } catch (_) {
      // Opening the app never depends on notification support.
    }
  }

  Future<void> enableNotifications() async {
    if (!await requestPermission()) {
      await const MethodChannel(
        'subtrack/secure_window',
      ).invokeMethod<void>('openNotificationSettings');
    }
  }

  /// Android 13+ runtime permission. Returns whether notifications are
  /// allowed. The app degrades gracefully when denied — no crash, reminders
  /// simply don't fire and Settings shows a hint.
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> areNotificationsEnabled() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.areNotificationsEnabled() ?? false;
  }

  /// Serialize refreshes so an older run can't add alarms after a newer
  /// run has cleared them. Superseded runs stop at the next opportunity.
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    required String Function(PlannedReminder reminder, Subscription sub)
    titleBuilder,
    required String Function(PlannedReminder reminder, Subscription sub)
    bodyBuilder,
    required String channelName,
    required String channelDescription,
    bool hideOnLockScreen = false,
    bool monthlySummaryEnabled = false,
    String? summaryTitle,
    String? summaryBody,
    int reminderHour = ReminderPlanner.defaultHour,
  }) {
    final generation = ++_generation;
    final run = _queue.then((_) async {
      if (generation != _generation) return;
      await init();
      if (generation != _generation) return;
      // On locking (including first refresh after an upgrade), remove any
      // already posted names and amounts. Otherwise keep unread alerts.
      if (hideOnLockScreen && _lastLockState != true) {
        await _plugin.cancelAll();
      } else {
        await _plugin.cancelAllPendingNotifications();
      }
      _lastLockState = hideOnLockScreen;
      if (generation != _generation) return;

      // Android allows an existing channel's localized name to be updated.
      // The per-notification "update" action alone cannot create a channel.
      if (subscriptions.isNotEmpty && _channelName != channelName) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        try {
          await android?.createNotificationChannel(
            AndroidNotificationChannel(
              _channelId,
              channelName,
              description: channelDescription,
              importance: Importance.high,
            ),
          );
          _channelName = channelName;
        } catch (_) {
          // Scheduling can still create a missing channel.
        }
        if (generation != _generation) return;
      }

      final now = _now();
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF4F46E5),
          category: AndroidNotificationCategory.reminder,
          // Reminders name the service and its price. With the app lock on, the
          // user has said this is private — keep it off the lock screen too.
          visibility: hideOnLockScreen
              ? NotificationVisibility.secret
              : NotificationVisibility.private,
        ),
      );

      final reminders = [
        for (final sub in subscriptions)
          for (final planned in ReminderPlanner.plan(
            sub,
            now: now,
            hour: reminderHour,
          ))
            (planned: planned, sub: sub),
      ]..sort((a, b) => a.planned.fireAt.compareTo(b.planned.fireAt));

      for (final (:planned, :sub) in reminders.take(_maxRenewalReminders)) {
        if (generation != _generation) return;
        try {
          await _plugin.zonedSchedule(
            planned.notificationId,
            titleBuilder(planned, sub),
            bodyBuilder(planned, sub),
            tz.TZDateTime.from(planned.fireAt, tz.UTC),
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: '${sub.id}',
          );
        } catch (e) {
          // One bad schedule must not break the rest. Never log the service
          // name in release — logcat is not the place for the user's finances.
          if (kDebugMode) {
            debugPrint('Failed to schedule reminder (${e.runtimeType})');
          }
        }
      }

      if (generation != _generation) return;
      if (monthlySummaryEnabled &&
          subscriptions.isNotEmpty &&
          summaryTitle != null &&
          summaryBody != null) {
        // A midnight refresh on the first also cancels this morning's alarm.
        final hour = reminderHour.clamp(0, 23);
        final first = DateTime(now.year, now.month, 1, hour);
        final fireAt = first.isAfter(now)
            ? first
            : DateTime(now.year, now.month + 1, 1, hour);
        try {
          await _plugin.zonedSchedule(
            _summaryId,
            summaryTitle,
            summaryBody,
            tz.TZDateTime.from(fireAt, tz.UTC),
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (_) {
          // Best-effort — a failed summary must not break renewal reminders.
        }
      }
    });

    // Report errors to this caller while keeping the queue usable.
    _queue = run.catchError((Object _) {});
    return run;
  }
}
