import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import 'core/app_scroll_behavior.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/money.dart';
import 'domain/logic/fx.dart';
import 'domain/logic/insights.dart';
import 'domain/models/subscription.dart';
import 'presentation/lock/lock_gate.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/root_shell.dart';
import 'data/repositories/settings_repository.dart';
import 'providers.dart';
import 'services/notification_service.dart';
import 'services/secure_window.dart';
import 'services/widget_sync.dart';

class SubtrackApp extends ConsumerWidget {
  const SubtrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    // Re-schedule reminders + refresh the home-screen widget whenever data
    // changes (also runs on first load, covering launch and post-reboot).
    ref.listen(subscriptionsProvider, (_, next) {
      final subs = next.value;
      if (subs != null) {
        _rescheduleReminders(subs, settings, ref.read(fxConverterProvider));
        _syncWidget(ref, subs, settings);
      }
    });
    // The widget also shows converted money — keep it fresh when the display
    // currency or manual FX rates change, not only on subscription edits.
    ref.listen(fxConverterProvider, (_, _) {
      final subs = ref.read(subscriptionsProvider).value;
      if (subs != null) _syncWidget(ref, subs, ref.read(settingsProvider));
    });

    // Hide financial data from Recents/screenshots while the app lock is on.
    SecureWindow.setEnabled(settings.appLockEnabled);

    return MaterialApp(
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
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: settings.onboardingDone
          ? const LockGate(child: RootShell())
          : _OnboardingHost(),
    );
  }

  void _rescheduleReminders(
    List<Subscription> subs,
    AppSettings settings,
    FxConverter fx,
  ) {
    final localeName =
        settings.localeOverride ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final l10n = lookupAppLocalizations(
      AppLocalizations.supportedLocales.firstWhere(
        (l) => l.languageCode == localeName,
        orElse: () => const Locale('en'),
      ),
    );

    final monthlyTotal = SpendingInsights.monthlyTotal(subs, fx);

    NotificationService.instance.rescheduleAll(
      subs,
      channelName: l10n.reminderNotifications,
      channelDescription: l10n.reminderNotifications,
      hideOnLockScreen: settings.appLockEnabled,
      reminderHour: settings.reminderHour,
      monthlySummaryEnabled: settings.monthlySummaryEnabled,
      summaryTitle: l10n.notifSummaryTitle,
      summaryBody: l10n.notifSummaryBody(
        Money.format(
          monthlyTotal.minor,
          settings.displayCurrency,
          locale: localeName,
        ),
      ),
      titleBuilder: (planned, sub) {
        // A trial's next "renewal" is its first real charge — warn louder.
        if (sub.inTrial(DateTime.now())) return l10n.notifTrialTitle(sub.name);
        return planned.daysBefore == 0
            ? l10n.notifTitleToday(sub.name)
            : l10n.notifTitleUpcoming(sub.name);
      },
      bodyBuilder: (planned, sub) {
        final price = Money.format(
          sub.priceMinor,
          sub.currencyCode,
          locale: localeName,
        );
        final date = DateFormat.yMMMd(localeName).format(planned.renewalDate);
        if (sub.inTrial(DateTime.now())) {
          return l10n.notifTrialBody(price, date);
        }
        if (planned.daysBefore == 0) return l10n.notifBodyToday(price);
        return l10n.notifBodyUpcoming(price, planned.daysBefore, date);
      },
    );
  }

  void _syncWidget(
    WidgetRef ref,
    List<Subscription> subs,
    AppSettings settings,
  ) {
    final localeName =
        settings.localeOverride ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final l10n = lookupAppLocalizations(
      AppLocalizations.supportedLocales.firstWhere(
        (l) => l.languageCode == localeName,
        orElse: () => const Locale('en'),
      ),
    );
    WidgetSync.push(
      subs: subs,
      fx: ref.read(fxConverterProvider),
      displayCurrency: settings.displayCurrency,
      l10n: l10n,
      localeName: localeName,
    );
  }
}

class _OnboardingHost extends StatefulWidget {
  @override
  State<_OnboardingHost> createState() => _OnboardingHostState();
}

class _OnboardingHostState extends State<_OnboardingHost> {
  @override
  Widget build(BuildContext context) {
    return OnboardingScreen(onDone: () => setState(() {}));
  }
}
