import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

import '../domain/logic/reminder_planner.dart';
import '../domain/models/subscription.dart';

/// Local renewal reminders.
///
/// Strategy: we never schedule far into the future — on every app launch
/// (and after reboot, via flutter_local_notifications' BOOT_COMPLETED
/// receiver) we cancel everything and re-schedule the reminders for each
/// subscription's *next* renewal. This keeps the alarm count tiny and
/// self-heals after any missed state.
///
/// Exactness: uses `inexactAllowWhileIdle` by default — renewal reminders
/// don't need second-precision, and this avoids the Android 14+
/// SCHEDULE_EXACT_ALARM friction entirely (graceful behavior everywhere).
class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'renewal_reminders';

  /// Fixed id for the monthly-summary notification. Far above any per-sub id
  /// (`subId * 4 + slot`), so the two never collide.
  static const _summaryId = 1900000000;

  Future<void> init() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // Fall back to the bundled default (UTC) — reminders still fire,
      // possibly offset; better than crashing on exotic devices.
    }

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(initSettings);
    _initialized = true;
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

  /// Cancels and re-schedules everything. Call on launch, after any
  /// subscription mutation, and after import.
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
  }) async {
    if (!_initialized) await init();
    await _plugin.cancelAll();

    final now = DateTime.now();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        // Reminders name the service and its price. With the app lock on, the
        // user has said this is private — keep it off the lock screen too.
        visibility: hideOnLockScreen
            ? NotificationVisibility.secret
            : NotificationVisibility.private,
      ),
    );

    for (final sub in subscriptions) {
      for (final planned in ReminderPlanner.plan(
        sub,
        now: now,
        hour: reminderHour,
      )) {
        try {
          await _plugin.zonedSchedule(
            planned.notificationId,
            titleBuilder(planned, sub),
            bodyBuilder(planned, sub),
            tz.TZDateTime.from(planned.fireAt, tz.local),
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: '${sub.id}',
          );
        } catch (e) {
          // One bad schedule must not break the rest. Never log the service
          // name in release — logcat is not the place for the user's finances.
          if (kDebugMode) {
            debugPrint('Failed to schedule reminder for ${sub.name}: $e');
          }
        }
      }
    }

    // Start-of-month recap. Scheduled after cancelAll() above so it survives
    // each reschedule; the body is precomputed (recurring spend is stable).
    if (monthlySummaryEnabled && summaryTitle != null && summaryBody != null) {
      final fireAt = now.month == 12
          ? DateTime(now.year + 1, 1, 1, reminderHour.clamp(0, 23))
          : DateTime(now.year, now.month + 1, 1, reminderHour.clamp(0, 23));
      try {
        await _plugin.zonedSchedule(
          _summaryId,
          summaryTitle,
          summaryBody,
          tz.TZDateTime.from(fireAt, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (_) {
        // Best-effort — a failed summary must not break renewal reminders.
      }
    }
  }

  Future<void> cancelForSubscription(int subscriptionId) async {
    if (!_initialized) return;
    for (final slot in const [0, 1, 2, 3]) {
      await _plugin.cancel((subscriptionId * 4 + slot) & 0x7fffffff);
    }
  }

  /// Demo notification used by the screenshots plan.
  Future<void> showDemo(String title, String body) async {
    if (!_initialized) await init();
    await _plugin.show(
      999999999,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Renewal reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
