import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import 'core/app_scroll_behavior.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/money.dart';
import 'domain/logic/insights.dart';
import 'domain/models/subscription.dart';
import 'presentation/lock/lock_gate.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/root_shell.dart';
import 'presentation/subscriptions/details_screen.dart';
import 'providers.dart';
import 'services/image_store.dart';
import 'services/notification_service.dart';
import 'services/secure_window.dart';
import 'services/widget_sync.dart';

const _supportedLocales = [Locale('en'), Locale('ar')];

final _systemLocales = Provider(
  (_) => WidgetsBinding.instance.platformDispatcher.locales,
);

final _refreshInputs = Provider((ref) {
  final settings = ref.watch(
    settingsProvider.select(
      (s) => (
        language: s.localeOverride,
        locked: s.appLockEnabled,
        hour: s.reminderHour,
        summary: s.monthlySummaryEnabled,
      ),
    ),
  );
  final language = settings.language;
  final locale = basicLocaleListResolution(
    language == null ? ref.watch(_systemLocales) : [Locale(language)],
    _supportedLocales,
  );
  final subs = ref.watch(subscriptionsProvider).asData?.value;
  final fx = ref.watch(fxConverterProvider);
  final ready = subs != null && ref.watch(fxRatesProvider).asData != null;
  // Clear private surfaces immediately on locking, even while data loads.
  if (!ready && !settings.locked) return null;
  return (
    subs: subs ?? const <Subscription>[],
    fx: fx,
    locale: locale,
    today: ref.watch(todayProvider),
    settings: settings,
  );
});

class SubtrackApp extends ConsumerStatefulWidget {
  const SubtrackApp({super.key});

  @override
  ConsumerState<SubtrackApp> createState() => _SubtrackAppState();
}

class _SubtrackAppState extends ConsumerState<SubtrackApp>
    with WidgetsBindingObserver {
  Timer? _midnight;
  final _navigator = GlobalKey<NavigatorState>();
  late final NotificationService _notifications;

  void _openPending() {
    if (_notifications.pendingTap.value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          ref.read(lockedProvider) ||
          !ref.read(settingsProvider).onboardingDone ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      final id = _notifications.pendingTap.value;
      final subs = ref.read(subscriptionsProvider).asData?.value;
      final navigator = _navigator.currentState;
      if (id == null || subs == null || navigator == null) return;
      _notifications.pendingTap.value = null;
      if (subs.any((s) => s.id == id)) {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => DetailsScreen(id: id)),
        );
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
    _notifications = ref.read(notificationServiceProvider);
    _notifications.pendingTap.addListener(_openPending);
    ref.listenManual(lockedProvider, (_, _) => _openPending());
    var swept = false;
    ref.listenManual(subscriptionsProvider, (_, data) {
      _openPending();
      if (!swept && data.asData != null) {
        swept = true;
        unawaited(
          ImageStore.sweep(
            data.requireValue.map((s) => s.imagePath).whereType<String>(),
          ),
        );
      }
    }, fireImmediately: true);
    ref.listenManual(
      settingsProvider.select((s) => s.onboardingDone),
      (_, _) => _openPending(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifications.checkLaunch();
    });
    ref.listenManual(_refreshInputs, (_, inputs) {
      if (inputs == null) return;
      final (:subs, :fx, :locale, :today, :settings) = inputs;
      final l10n = lookupAppLocalizations(locale);
      final localeName = locale.languageCode;
      final locked = settings.locked;
      final monthlyTotal = SpendingInsights.monthlyTotal(subs, fx, now: today);
      WidgetSync.push(
        subs: subs,
        today: today,
        total: monthlyTotal,
        currency: fx.displayCurrency,
        l10n: l10n,
        locked: locked,
      );
      final refresh = ref
          .read(notificationServiceProvider)
          .rescheduleAll(
            subs,
            channelName: l10n.reminderNotifications,
            channelDescription: l10n.reminderNotifications,
            hideOnLockScreen: locked,
            reminderHour: settings.hour,
            monthlySummaryEnabled: settings.summary && monthlyTotal.minor > 0,
            summaryTitle: l10n.notifSummaryTitle,
            summaryBody: locked
                ? l10n.privateReminder
                : l10n.notifSummaryBody(
                    Money.format(
                      monthlyTotal.minor,
                      fx.displayCurrency,
                      locale: localeName,
                    ),
                  ),
            titleBuilder: (planned, sub) {
              if (locked) return l10n.appTitle;
              if (planned.isTrialCharge(sub)) {
                return l10n.notifTrialTitle(sub.name);
              }
              return planned.daysBefore == 0
                  ? l10n.notifTitleToday(sub.name)
                  : l10n.notifTitleUpcoming(sub.name);
            },
            bodyBuilder: (planned, sub) {
              if (locked) return l10n.privateReminder;
              final price = Money.format(
                sub.priceMinor,
                sub.currencyCode,
                locale: localeName,
              );
              final date = DateFormat.yMMMd(
                localeName,
              ).format(planned.renewalDate);
              if (planned.isTrialCharge(sub)) {
                return l10n.notifTrialBody(price, date);
              }
              if (planned.daysBefore == 0) return l10n.notifBodyToday(price);
              return l10n.notifBodyUpcoming(price, planned.daysBefore, date);
            },
          );
      refresh.catchError((Object error) {
        if (kDebugMode) {
          debugPrint('Failed to reschedule reminders (${error.runtimeType})');
        }
      });
    }, fireImmediately: true);
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDay);
  }

  void _refreshDay() {
    ref.invalidate(todayProvider);
    _scheduleMidnight();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDay();
      ref.invalidate(notificationsEnabledProvider);
      unawaited(ref.read(premiumServiceProvider).checkAcknowledgement());
      _openPending();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      ref.invalidate(_systemLocales);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifications.pendingTap.removeListener(_openPending);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    // Hide financial data from Recents/screenshots while the app lock is on.
    SecureWindow.setEnabled(settings.appLockEnabled);

    return LockBackHandler(
      builder: (observer) => MaterialApp(
        navigatorKey: _navigator,
        navigatorObservers: [observer],
        builder: (context, child) => LockGate(child: child!),
        title: 'Subtrack',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settings.themeMode,
        locale: settings.localeOverride == null
            ? null
            : Locale(settings.localeOverride!),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: _supportedLocales,
        home: settings.onboardingDone
            ? const RootShell()
            : const OnboardingScreen(),
      ),
    );
  }
}
