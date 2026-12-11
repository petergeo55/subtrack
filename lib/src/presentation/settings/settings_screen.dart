import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/currencies.dart';
import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/reminder_planner.dart';
import '../../data/backup/backup_codec.dart';
import '../../providers.dart';
import '../../services/notification_service.dart';
import '../../services/pdf_report.dart';
import '../lock/pin_screen.dart';
import '../widgets/premium_sheet.dart';

/// Settings (Stitch `settings` screen): appearance, finance, notifications,
/// data import/export, language, premium.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const _developer = 'Peter George · Mazen Ahmed';
  static const _contactEmail = 'peter.george1357@gmail.com';

  bool? _notificationsEnabled;
  String _versionLabel = '';

  @override
  void initState() {
    super.initState();
    _refreshNotifState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _versionLabel = '${info.version} (${info.buildNumber})');
    }
  }

  Future<void> _refreshNotifState() async {
    final enabled = await NotificationService.instance
        .areNotificationsEnabled();
    if (mounted) setState(() => _notificationsEnabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final premium = ref.watch(premiumServiceProvider);
    final scheme = Theme.of(context).colorScheme;

    final themeLabel = switch (settings.themeMode) {
      ThemeMode.system => l10n.themeSystem,
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
    };
    final langLabel = switch (settings.localeOverride) {
      'en' => l10n.langEnglish,
      'ar' => l10n.langArabic,
      _ => l10n.langSystem,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(
            l10n.settingsTitle,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.settingsSubtitle,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),

          _SectionLabel(l10n.appearanceSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.palette_outlined,
                title: l10n.theme,
                subtitle: themeLabel,
                onTap: () => _pickTheme(context),
              ),
            ],
          ),

          _SectionLabel(l10n.securitySection),
          _SettingsCard(
            children: [
              _LockSwitchTile(
                icon: Icons.lock_outline,
                title: l10n.appLock,
                subtitle: l10n.appLockSubtitle,
                value: settings.appLockEnabled,
                onChanged: (v) => _toggleAppLock(context, v),
              ),
              if (settings.appLockEnabled) ...[
                _SettingsTile(
                  icon: Icons.pin_outlined,
                  title: l10n.changePin,
                  subtitle: l10n.changePinSubtitle,
                  onTap: () => _changePin(context),
                ),
                _LockSwitchTile(
                  icon: Icons.fingerprint,
                  title: l10n.biometricUnlock,
                  subtitle: l10n.biometricUnlockSubtitle,
                  value: settings.biometricUnlockEnabled,
                  onChanged: (v) => _toggleBiometric(context, v),
                ),
              ],
            ],
          ),

          _SectionLabel(l10n.financeSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.payments_outlined,
                title: l10n.defaultCurrency,
                subtitle: _currencyLabel(settings.displayCurrency),
                onTap: () => _pickCurrency(context),
              ),
              _SettingsTile(
                icon: Icons.currency_exchange_outlined,
                title: l10n.exchangeRates,
                subtitle: l10n.exchangeRatesSubtitle,
                onTap: () => _editRates(context),
              ),
              _SettingsTile(
                icon: Icons.account_balance_wallet_outlined,
                title: l10n.monthlyBudget,
                subtitle: settings.monthlyBudgetMinor > 0
                    ? Money.format(
                        settings.monthlyBudgetMinor,
                        settings.displayCurrency,
                      )
                    : l10n.budgetOff,
                onTap: () => _editBudget(context),
              ),
            ],
          ),

          _SectionLabel(l10n.notificationsSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.schedule_outlined,
                title: l10n.defaultReminderTime,
                subtitle: [
                  for (final d in settings.defaultReminderDays)
                    l10n.reminderDaysBefore(d),
                  if (settings.defaultRemindSameDay) l10n.sameDayReminder,
                ].join(' · '),
                onTap: () => _pickReminderDefaults(context),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                secondary: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.summarize_outlined,
                    size: 22,
                    color: scheme.onSurface,
                  ),
                ),
                title: Text(
                  l10n.monthlySummary,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  l10n.monthlySummarySubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                value: settings.monthlySummaryEnabled,
                onChanged: (v) {
                  Haptics.tap();
                  ref
                      .read(settingsProvider.notifier)
                      .update((s) => s.copyWith(monthlySummaryEnabled: v));
                },
              ),
              if (_notificationsEnabled == false)
                ListTile(
                  leading: Icon(
                    Icons.notifications_off_outlined,
                    color: scheme.error,
                  ),
                  title: Text(
                    l10n.notifPermissionOff,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: scheme.error),
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      await NotificationService.instance.requestPermission();
                      _refreshNotifState();
                    },
                    child: Text(l10n.notifPermissionCta),
                  ),
                ),
            ],
          ),

          _SectionLabel(l10n.dataSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.download_outlined,
                title: l10n.exportData,
                subtitle: l10n.exportDataSubtitle,
                onTap: () => _exportSheet(context),
              ),
              _SettingsTile(
                icon: Icons.upload_outlined,
                title: l10n.importData,
                subtitle: l10n.importDataSubtitle,
                onTap: () => _import(context),
              ),
            ],
          ),

          _SectionLabel(l10n.languageSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.language_outlined,
                title: l10n.appLanguage,
                subtitle: langLabel,
                onTap: () => _pickLanguage(context),
              ),
            ],
          ),

          _SectionLabel(l10n.premiumSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.workspace_premium_outlined,
                title: l10n.premiumTitle,
                subtitle: premium.isPremium
                    ? l10n.premiumActive
                    : l10n.premiumPitch,
                onTap: () => showPremiumSheet(context),
              ),
            ],
          ),

          _SectionLabel(l10n.aboutSection),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_outline,
                title: l10n.aboutVersion,
                subtitle: _versionLabel,
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.person_outline,
                title: l10n.aboutDeveloper,
                subtitle: _developer,
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.email_outlined,
                title: l10n.aboutContact,
                subtitle: _contactEmail,
                onTap: () => _copyEmail(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _contactEmail));
    Haptics.tap();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.copiedToClipboard)));
    }
  }

  String _currencyLabel(String code) {
    final symbol = NumberFormat.simpleCurrency(name: code).currencySymbol;
    return '$code ($symbol)';
  }

  Future<void> _toggleAppLock(BuildContext context, bool enable) async {
    Haptics.tap();
    final pins = ref.read(pinServiceProvider);
    if (enable) {
      // Create a PIN first; the switch only flips once one exists.
      final pin = await PinFlowScreen.create(context);
      if (pin == null) return;
      await pins.setPin(pin);
      await ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(appLockEnabled: true));
    } else {
      // Turning the lock off is a protected action: prove the PIN first.
      final ok = await PinFlowScreen.verify(context);
      if (ok == null) return;
      await pins.clear();
      await ref
          .read(settingsProvider.notifier)
          .update(
            (s) => s.copyWith(
              appLockEnabled: false,
              biometricUnlockEnabled: false,
            ),
          );
    }
  }

  Future<void> _changePin(BuildContext context) async {
    Haptics.tap();
    // Prove the old PIN, then capture a new one.
    final ok = await PinFlowScreen.verify(context);
    if (ok == null || !context.mounted) return;
    final pin = await PinFlowScreen.create(context);
    if (pin == null) return;
    await ref.read(pinServiceProvider).setPin(pin);
    if (context.mounted) {
      Haptics.success();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.pinChanged)));
    }
  }

  Future<void> _toggleBiometric(BuildContext context, bool enable) async {
    Haptics.tap();
    if (enable) {
      // Needs real biometric hardware with something enrolled.
      final auth = LocalAuthentication();
      var supported = false;
      try {
        supported =
            await auth.isDeviceSupported() &&
            (await auth.getAvailableBiometrics()).isNotEmpty;
      } catch (_) {}
      if (!supported) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.appLockUnsupported)),
          );
        }
        return;
      }
    }
    await ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(biometricUnlockEnabled: enable));
  }

  /// Monthly budget is premium — free users get the upgrade sheet. Premium
  /// users get a dialog to set the amount or turn the budget off.
  Future<void> _editBudget(BuildContext context) async {
    if (!ref.read(premiumServiceProvider).isPremium) {
      await showPremiumSheet(context);
      return;
    }
    final l10n = context.l10n;
    final settings = ref.read(settingsProvider);
    final currency = settings.displayCurrency;
    final controller = TextEditingController(
      text: settings.monthlyBudgetMinor > 0
          ? (settings.monthlyBudgetMinor / 100).toStringAsFixed(2)
          : '',
    );

    // -1 = cancel, 0 = turn off, >0 = new budget in minor units.
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.monthlyBudget),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.budgetDialogBody,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [EasternDigitFormatter()],
              decoration: InputDecoration(
                prefixText: '$currency ',
                hintText: '0.00',
              ),
            ),
          ],
        ),
        actions: [
          if (settings.monthlyBudgetMinor > 0)
            TextButton(
              onPressed: () => Navigator.of(context).pop(0),
              child: Text(l10n.budgetTurnOff),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(-1),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final raw = normalizeDigits(controller.text).trim();
              final major = double.tryParse(raw);
              if (major == null || major <= 0) {
                Navigator.of(context).pop(-1);
                return;
              }
              Navigator.of(context).pop((major * 100).round());
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );

    if (result == null || result < 0) return;
    Haptics.tap();
    await ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(monthlyBudgetMinor: result));
  }

  // ------------------------------------------------------------- pickers --

  Future<void> _pickTheme(BuildContext context) async {
    final l10n = context.l10n;
    final current = ref.read(settingsProvider).themeMode;
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.theme),
        children: [
          RadioGroup<ThemeMode>(
            groupValue: current,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (m, label) in [
                  (ThemeMode.system, l10n.themeSystem),
                  (ThemeMode.light, l10n.themeLight),
                  (ThemeMode.dark, l10n.themeDark),
                ])
                  RadioListTile<ThemeMode>(value: m, title: Text(label)),
              ],
            ),
          ),
        ],
      ),
    );
    if (mode != null) {
      Haptics.tap();
      ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(themeMode: mode));
    }
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final l10n = context.l10n;
    final current = ref.read(settingsProvider).localeOverride ?? 'system';
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.appLanguage),
        children: [
          RadioGroup<String>(
            groupValue: current,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (code, label) in [
                  ('system', l10n.langSystem),
                  ('en', l10n.langEnglish),
                  ('ar', l10n.langArabic),
                ])
                  RadioListTile<String>(value: code, title: Text(label)),
              ],
            ),
          ),
        ],
      ),
    );
    if (choice != null) {
      Haptics.tap();
      ref
          .read(settingsProvider.notifier)
          .update(
            (s) => choice == 'system'
                ? s.copyWith(clearLocale: true)
                : s.copyWith(localeOverride: choice),
          );
    }
  }

  Future<void> _pickCurrency(BuildContext context) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CurrencyPicker(),
    );
    if (code != null) {
      Haptics.tap();
      ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(displayCurrency: code));
    }
  }

  /// Localized "9:00 AM" / "٩:٠٠ ص" for the reminder hour row.
  static String _formatHour(BuildContext context, int hour) {
    final t = TimeOfDay(hour: hour, minute: 0);
    return t.format(context);
  }

  /// Number-pad dialog for a Premium custom "days before" offset.
  Future<int?> _askCustomDays(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    String? error;

    return showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.customReminderTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [EasternDigitFormatter()],
            decoration: InputDecoration(
              labelText: l10n.customReminderLabel(
                ReminderPlanner.maxOffsetDays,
              ),
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final n = int.tryParse(normalizeDigits(controller.text));
                if (n == null || n < 1 || n > ReminderPlanner.maxOffsetDays) {
                  setDialogState(
                    () => error = l10n.customReminderLabel(
                      ReminderPlanner.maxOffsetDays,
                    ),
                  );
                  return;
                }
                Navigator.of(context).pop(n);
              },
              child: Text(l10n.confirm),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickReminderDefaults(BuildContext context) async {
    final l10n = context.l10n;
    final settings = ref.read(settingsProvider);
    final premium = ref.read(premiumServiceProvider);
    final days = {...settings.defaultReminderDays};
    var sameDay = settings.defaultRemindSameDay;
    var hour = settings.reminderHour;

    const presets = [1, 3, 7];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          // Anything outside the free presets is a Premium custom offset.
          final custom = days.where((d) => !presets.contains(d)).toList()
            ..sort();
          final scheme = Theme.of(context).colorScheme;

          Color chipText(bool selected) =>
              selected ? Colors.white : scheme.onSurface;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.defaultReminderTime,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in presets)
                        FilterChip(
                          label: Text(l10n.reminderDaysBefore(d)),
                          selected: days.contains(d),
                          labelStyle: TextStyle(
                            color: chipText(days.contains(d)),
                          ),
                          onSelected: (sel) => setSheetState(
                            () => sel ? days.add(d) : days.remove(d),
                          ),
                        ),
                      for (final d in custom)
                        InputChip(
                          label: Text(l10n.reminderDaysBefore(d)),
                          selected: true,
                          labelStyle: TextStyle(color: chipText(true)),
                          deleteIconColor: Colors.white,
                          onDeleted: () => setSheetState(() => days.remove(d)),
                        ),
                      FilterChip(
                        label: Text(l10n.sameDayReminder),
                        selected: sameDay,
                        labelStyle: TextStyle(color: chipText(sameDay)),
                        onSelected: (sel) => setSheetState(() => sameDay = sel),
                      ),
                      ActionChip(
                        avatar: Icon(
                          premium.canUseCustomReminders
                              ? Icons.add
                              : Icons.lock_outline,
                          size: 18,
                        ),
                        label: Text(l10n.customReminderCta),
                        onPressed: () async {
                          if (!premium.canUseCustomReminders) {
                            await showPremiumSheet(context);
                            return;
                          }
                          final picked = await _askCustomDays(context);
                          if (picked != null) {
                            setSheetState(() => days.add(picked));
                          }
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      premium.canUseCustomReminders
                          ? Icons.schedule_outlined
                          : Icons.lock_outline,
                      color: scheme.onSurfaceVariant,
                    ),
                    title: Text(l10n.reminderTimeOfDay),
                    subtitle: Text(_formatHour(context, hour)),
                    trailing: const Icon(Icons.edit_outlined, size: 20),
                    onTap: () async {
                      if (!premium.canUseCustomReminders) {
                        await showPremiumSheet(context);
                        return;
                      }
                      final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(hour: hour, minute: 0),
                        helpText: l10n.reminderTimeOfDay,
                      );
                      if (t != null) setSheetState(() => hour = t.hour);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            defaultReminderDays: days.toList()..sort(),
            defaultRemindSameDay: sameDay,
            reminderHour: hour,
          ),
        );
  }

  Future<void> _editRates(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _FxRatesSheet(),
    );
  }

  // --------------------------------------------------------- import/export --

  Future<void> _exportSheet(BuildContext context) async {
    final l10n = context.l10n;
    final premium = ref.read(premiumServiceProvider);

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.data_object),
              title: Text(l10n.exportJson),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final shared = await ref
                    .read(exportServiceProvider)
                    .exportJson(ref.read(settingsProvider));
                if (shared && context.mounted) {
                  Haptics.success();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.exportDone)));
                }
              },
            ),
            ListTile(
              leading: Icon(
                premium.canExportCsv
                    ? Icons.table_view_outlined
                    : Icons.lock_outline,
              ),
              title: Text(l10n.exportCsv),
              subtitle: premium.canExportCsv ? null : Text(l10n.premiumLocked),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                if (!premium.canExportCsv) {
                  if (context.mounted) await showPremiumSheet(context);
                  return;
                }
                final shared = await ref.read(exportServiceProvider).exportCsv();
                if (shared && context.mounted) {
                  Haptics.success();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.exportDone)));
                }
              },
            ),
            ListTile(
              leading: Icon(
                premium.canExportPdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.lock_outline,
              ),
              title: Text(l10n.exportPdf),
              subtitle: Text(
                premium.canExportPdf
                    ? l10n.pdfPremiumSubtitle
                    : l10n.premiumLocked,
              ),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                if (!premium.canExportPdf) {
                  if (context.mounted) await showPremiumSheet(context);
                  return;
                }
                await _exportPdf(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Rendering the report shapes Arabic text against a bundled font, which
  /// takes long enough to look like a freeze on a mid-range phone. Show a
  /// blocking spinner while it runs, and never fail silently.
  Future<void> _exportPdf(BuildContext context) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final rtl = Directionality.of(context) == ui.TextDirection.rtl;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      ),
    );

    Uint8List bytes;
    try {
      bytes = await PdfReport.build(
        l10n: l10n,
        locale: locale.toString(),
        rtl: rtl,
        displayCurrency: ref.read(settingsProvider).displayCurrency,
        subs: ref.read(subscriptionsProvider).value ?? const [],
        fx: ref.read(fxConverterProvider),
      );
    } catch (_) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
      return;
    }
    navigator.pop();

    final shared = await ref.read(exportServiceProvider).savePdf(bytes);
    if (shared) {
      Haptics.success();
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportDone)));
    }
  }

  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    final BackupData? data;
    try {
      data = await ref.read(exportServiceProvider).pickAndParseBackup();
    } on BackupFormatException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importInvalid)));
      return;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importInvalid)));
      return;
    }
    if (data == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.importConfirmTitle),
        content: Text(l10n.importConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // Applying is as untrusted as parsing: anything that slips past the
    // codec must not take the app down (drift rolls the transaction back).
    try {
      await _applyBackup(data);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importInvalid)));
      return;
    }

    Haptics.success();
    messenger.showSnackBar(SnackBar(content: Text(l10n.importDone)));
  }

  Future<void> _applyBackup(BackupData data) async {
    await ref
        .read(subscriptionRepoProvider)
        .replaceAll(
          subs: data.subscriptions,
          changes: data.priceChanges,
          renewals: data.renewals,
          partners: data.partners,
          partnerPayments: data.partnerPayments,
        );
    final repo = ref.read(settingsRepoProvider);
    final restored = repo.applyBackup(
      ref.read(settingsProvider),
      data.settings,
    );
    await ref.read(settingsProvider.notifier).update((_) => restored);
  }
}

// ---------------------------------------------------------------- widgets --

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 4, 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 68,
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 22, color: scheme.onSurface),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(
        // Mirror the affordance chevron in RTL layouts. (ui.TextDirection:
        // the intl import shadows Flutter's TextDirection here.)
        Directionality.of(context) == ui.TextDirection.rtl
            ? Icons.chevron_left
            : Icons.chevron_right,
        color: scheme.outline,
      ),
    );
  }
}

class _LockSwitchTile extends StatelessWidget {
  const _LockSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      secondary: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 22, color: scheme.onSurface),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _CurrencyPicker extends StatefulWidget {
  const _CurrencyPicker();

  @override
  State<_CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<_CurrencyPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = [
      ...kPopularCurrencies,
      ...kIsoCurrencies.where((c) => !kPopularCurrencies.contains(c)),
    ];
    final list = _query.isEmpty
        ? all
        : all
              .where((c) => c.toLowerCase().contains(_query.toLowerCase()))
              .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: list.length,
              itemBuilder: (context, i) {
                final code = list[i];
                final symbol = NumberFormat.simpleCurrency(
                  name: code,
                ).currencySymbol;
                return ListTile(
                  title: Text(code),
                  subtitle: Text(symbol),
                  onTap: () => Navigator.of(context).pop(code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Manual FX table: one row per currency used by any subscription (other
/// than the display currency), each editable.
class _FxRatesSheet extends ConsumerWidget {
  const _FxRatesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final display = ref.watch(
      settingsProvider.select((s) => s.displayCurrency),
    );
    final rates = ref.watch(fxRatesProvider).value ?? const {};
    final subs = ref.watch(subscriptionsProvider).value ?? const [];
    final used = {
      for (final s in subs)
        if (s.currencyCode != display) s.currencyCode,
      ...rates.keys.where((c) => c != display),
    }.toList()..sort();

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exchangeRates,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.exchangeRatesSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (used.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('—', style: Theme.of(context).textTheme.bodyLarge),
            )
          else
            for (final code in used)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.exchangeRateHint(code))),
                    SizedBox(
                      width: 140,
                      child: TextFormField(
                        initialValue: rates[code]?.toString() ?? '',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textAlign: TextAlign.end,
                        decoration: InputDecoration(
                          isDense: true,
                          suffixText: display,
                        ),
                        // Persist as the user types (submit alone loses the
                        // value when the sheet is dismissed with the keyboard
                        // still open). Partial input like "0." simply skips.
                        onChanged: (v) {
                          final rate = double.tryParse(v.replaceAll(',', '.'));
                          if (rate != null && rate > 0) {
                            ref
                                .read(subscriptionRepoProvider)
                                .upsertFxRate(code, rate);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
