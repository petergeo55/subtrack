import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/logic/reminder_planner.dart';

/// App preferences (theme, currency, reminder defaults, language…) backed by
/// SharedPreferences. Loaded once at startup; exposed as an immutable
/// snapshot + setters that persist and return the updated snapshot.
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.displayCurrency,
    required this.defaultReminderDays,
    required this.defaultRemindSameDay,
    required this.firstDayOfMonth,
    required this.localeOverride,
    required this.onboardingDone,
    this.appLockEnabled = false,
    this.biometricUnlockEnabled = false,
    this.monthlyBudgetMinor = 0,
    this.monthlySummaryEnabled = true,
    this.reminderHour = 9,
  });

  final ThemeMode themeMode;

  /// ISO 4217 code all totals are shown in.
  final String displayCurrency;

  /// Default "days before" offsets pre-selected for new subscriptions.
  final List<int> defaultReminderDays;
  final bool defaultRemindSameDay;

  /// 1..28 — where the budgeting month starts.
  final int firstDayOfMonth;

  /// null → follow system locale. 'en' / 'ar'.
  final String? localeOverride;
  final bool onboardingDone;

  /// Require a PIN to open the app.
  final bool appLockEnabled;

  /// When the app lock is on, also offer fingerprint/face as a faster way to
  /// unlock (the PIN stays the fallback). Ignored unless [appLockEnabled].
  final bool biometricUnlockEnabled;

  /// Monthly spending budget in minor units of [displayCurrency]. 0 = off.
  /// Premium feature — only settable when premium is active.
  final int monthlyBudgetMinor;

  /// Fire a start-of-month notification with last month's total spend.
  final bool monthlySummaryEnabled;

  /// Local hour (0..23) reminders fire at. Premium — free stays at 9.
  final int reminderHour;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? displayCurrency,
    List<int>? defaultReminderDays,
    bool? defaultRemindSameDay,
    int? firstDayOfMonth,
    String? localeOverride,
    bool clearLocale = false,
    bool? onboardingDone,
    bool? appLockEnabled,
    bool? biometricUnlockEnabled,
    int? monthlyBudgetMinor,
    bool? monthlySummaryEnabled,
    int? reminderHour,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
      defaultRemindSameDay: defaultRemindSameDay ?? this.defaultRemindSameDay,
      firstDayOfMonth: firstDayOfMonth ?? this.firstDayOfMonth,
      localeOverride: clearLocale
          ? null
          : (localeOverride ?? this.localeOverride),
      onboardingDone: onboardingDone ?? this.onboardingDone,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricUnlockEnabled:
          biometricUnlockEnabled ?? this.biometricUnlockEnabled,
      monthlyBudgetMinor: monthlyBudgetMinor ?? this.monthlyBudgetMinor,
      monthlySummaryEnabled:
          monthlySummaryEnabled ?? this.monthlySummaryEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
    );
  }

  Map<String, Object?> toBackupMap() => {
    'themeMode': themeMode.name,
    'displayCurrency': displayCurrency,
    'defaultReminderDays': defaultReminderDays,
    'defaultRemindSameDay': defaultRemindSameDay,
    'firstDayOfMonth': firstDayOfMonth,
    'localeOverride': localeOverride,
    'monthlyBudgetMinor': monthlyBudgetMinor,
    'monthlySummaryEnabled': monthlySummaryEnabled,
    'reminderHour': reminderHour,
  };
}

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kTheme = 'themeMode';
  static const _kCurrency = 'displayCurrency';
  static const _kReminderDays = 'defaultReminderDays';
  static const _kRemindSameDay = 'defaultRemindSameDay';
  static const _kFirstDay = 'firstDayOfMonth';
  static const _kLocale = 'localeOverride';
  static const _kOnboarding = 'onboardingDone';
  static const _kAppLock = 'appLockEnabled';
  static const _kBiometric = 'biometricUnlockEnabled';
  static const _kBudget = 'monthlyBudgetMinor';
  static const _kMonthlySummary = 'monthlySummaryEnabled';
  static const _kReminderHour = 'reminderHour';

  AppSettings load({required String deviceCurrency}) {
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_kTheme)] ??
          ThemeMode.system,
      displayCurrency: _prefs.getString(_kCurrency) ?? deviceCurrency,
      // Tolerant parse: a corrupted entry must not crash the app on every
      // launch (an unrecoverable state for the user).
      defaultReminderDays: _sanitizeReminderDays(
        (_prefs.getStringList(_kReminderDays) ?? const ['3'])
            .map(int.tryParse)
            .toList(),
      ),
      defaultRemindSameDay: _prefs.getBool(_kRemindSameDay) ?? true,
      firstDayOfMonth: _prefs.getInt(_kFirstDay) ?? 1,
      localeOverride: _prefs.getString(_kLocale),
      onboardingDone: _prefs.getBool(_kOnboarding) ?? false,
      appLockEnabled: _prefs.getBool(_kAppLock) ?? false,
      biometricUnlockEnabled: _prefs.getBool(_kBiometric) ?? false,
      monthlyBudgetMinor: _prefs.getInt(_kBudget) ?? 0,
      monthlySummaryEnabled: _prefs.getBool(_kMonthlySummary) ?? true,
      reminderHour: (_prefs.getInt(_kReminderHour) ?? 9).clamp(0, 23),
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString(_kTheme, s.themeMode.name);
    await _prefs.setString(_kCurrency, s.displayCurrency);
    await _prefs.setStringList(
      _kReminderDays,
      s.defaultReminderDays.map((e) => '$e').toList(),
    );
    await _prefs.setBool(_kRemindSameDay, s.defaultRemindSameDay);
    await _prefs.setInt(_kFirstDay, s.firstDayOfMonth);
    if (s.localeOverride == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, s.localeOverride!);
    }
    await _prefs.setBool(_kOnboarding, s.onboardingDone);
    // Deliberately NOT in toBackupMap(): a security setting shouldn't ride
    // along to another device via a backup file.
    await _prefs.setBool(_kAppLock, s.appLockEnabled);
    await _prefs.setBool(_kBiometric, s.biometricUnlockEnabled);
    await _prefs.setInt(_kBudget, s.monthlyBudgetMinor);
    await _prefs.setBool(_kMonthlySummary, s.monthlySummaryEnabled);
    await _prefs.setInt(_kReminderHour, s.reminderHour);
  }

  /// Restores settings from a backup map (import). The map is untrusted input
  /// — every value is type-checked and range-clamped, and unknown or bad keys
  /// silently keep the current value rather than throwing mid-import.
  AppSettings applyBackup(AppSettings current, Map<String, Object?> map) {
    final currency = map['displayCurrency'];
    final firstDay = map['firstDayOfMonth'];
    final locale = map['localeOverride'];
    final days = map['defaultReminderDays'];
    final budget = map['monthlyBudgetMinor'];
    final hour = map['reminderHour'];

    return current.copyWith(
      // Clamp to a sane ceiling (10 million major units) so a hostile file
      // can't inject an absurd budget; negatives fall back to 0 (off).
      monthlyBudgetMinor: (budget is int && budget >= 0 && budget <= 1000000000)
          ? budget
          : null,
      monthlySummaryEnabled: map['monthlySummaryEnabled'] is bool
          ? map['monthlySummaryEnabled'] as bool
          : null,
      themeMode: ThemeMode.values.asNameMap()[map['themeMode']],
      displayCurrency:
          (currency is String && RegExp(r'^[A-Za-z]{3}$').hasMatch(currency))
          ? currency.toUpperCase()
          : null,
      defaultReminderDays: days is List
          ? _sanitizeReminderDays(days.map((e) => e is int ? e : null).toList())
          : null,
      defaultRemindSameDay: map['defaultRemindSameDay'] is bool
          ? map['defaultRemindSameDay'] as bool
          : null,
      firstDayOfMonth: (firstDay is int && firstDay >= 1 && firstDay <= 28)
          ? firstDay
          : null,
      localeOverride: (locale is String && const ['en', 'ar'].contains(locale))
          ? locale
          : null,
      reminderHour: (hour is int && hour >= 0 && hour <= 23) ? hour : null,
    );
  }

  /// Keeps only offsets the planner can schedule (1..maxOffsetDays); an empty
  /// result simply means "no days-before reminders", which is valid.
  static List<int> _sanitizeReminderDays(List<int?> raw) {
    final clean = raw
        .whereType<int>()
        .where((d) => d >= 1 && d <= ReminderPlanner.maxOffsetDays)
        .toSet();
    return clean.toList()..sort();
  }
}
