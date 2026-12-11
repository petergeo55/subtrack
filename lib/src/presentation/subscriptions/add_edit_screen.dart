import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/currencies.dart';
import '../../core/haptics.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/money.dart';
import '../../domain/logic/cycle_math.dart';
import '../../domain/logic/reminder_planner.dart';
import '../../data/catalog/service_catalog.dart';
import '../../domain/models/billing_cycle.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../../services/image_store.dart';
import '../../services/premium_service.dart';
import '../widgets/common.dart';
import '../widgets/premium_sheet.dart';

/// Add / Edit subscription form (Stitch `add_subscription` screen).
class AddEditScreen extends ConsumerStatefulWidget {
  const AddEditScreen({super.key, this.existing});

  final Subscription? existing;

  static Future<void> push(BuildContext context, {Subscription? existing}) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditScreen(existing: existing)),
    );
  }

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _customDays;
  late final TextEditingController _payment;
  late final TextEditingController _notes;

  late String _currency;
  late SubCategory _category;
  late BillingCycleType _cycleType;
  DateTime? _firstDate;
  int? _colorValue;
  String? _iconKey;
  String? _emoji;
  String? _imagePath;
  String? _originalImagePath;
  bool _isTrial = false;
  late List<int> _remindDays;
  late bool _remindSameDay;

  /// Free-tier offsets. Anything else is a Premium custom value and renders
  /// as a deletable chip instead — see [_customReminderDays].
  static const _reminderPresets = [1, 3, 7];

  List<int> get _customReminderDays =>
      _remindDays.where((d) => !_reminderPresets.contains(d)).toList()..sort();

  static const _palette = [
    0xFFEF4444,
    0xFFD9A514,
    0xFF22C55E,
    0xFF3B82F6,
    0xFF8B5CF6,
    0xFFDB2777,
  ];

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final settings = ref.read(settingsProvider);
    _name = TextEditingController(text: e?.name ?? '');
    _amount = TextEditingController(
      text: e == null ? '' : (e.priceMinor / 100).toStringAsFixed(2),
    );
    _customDays = TextEditingController(
      text: e?.cycle.customDays?.toString() ?? '',
    );
    _payment = TextEditingController(text: e?.paymentMethod ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _currency = e?.currencyCode ?? settings.displayCurrency;
    _category = e?.category ?? SubCategory.entertainment;
    _cycleType = e?.cycle.type ?? BillingCycleType.monthly;
    _firstDate = e?.firstBillingDate;
    _colorValue = e?.colorValue;
    _iconKey = e?.iconKey;
    _emoji = e?.emoji;
    _imagePath = e?.imagePath;
    _originalImagePath = e?.imagePath;
    _isTrial = e?.isTrial ?? false;
    _remindDays = List.of(e?.remindDaysBefore ?? settings.defaultReminderDays);
    _remindSameDay = e?.remindSameDay ?? settings.defaultRemindSameDay;
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _name.dispose();
    _amount.dispose();
    _customDays.dispose();
    _payment.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(isEdit ? l10n.editSubscription : l10n.addSubscription),
      ),
      body: Form(
        key: _formKey,
        // Non-lazy scroll view: a lazy ListView would dispose off-screen
        // fields, silently dropping their state and validation.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionCard(
                children: [
                  _serviceNameField(l10n),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 120, child: _currencyField(l10n)),
                      const SizedBox(width: 12),
                      Expanded(child: _amountField(l10n)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.category,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  _categoryChips(l10n),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                children: [
                  Text(
                    l10n.billingCycle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _cycleGrid(l10n),
                  if (_cycleType == BillingCycleType.custom) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _customDays,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        const EasternDigitFormatter(),
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(labelText: l10n.customDays),
                      validator: (v) {
                        if (_cycleType != BillingCycleType.custom) return null;
                        final days = int.tryParse(normalizeDigits(v ?? ''));
                        if (days == null || days < 1 || days > 999) {
                          return l10n.customDaysInvalid;
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.trialSwitch),
                    subtitle: Text(
                      l10n.trialSwitchSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: _isTrial,
                    onChanged: (v) {
                      Haptics.tap();
                      setState(() => _isTrial = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  _dateField(l10n),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                children: [
                  Text(
                    l10n.colorIndicator,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _colorRow(),
                  const SizedBox(height: 20),
                  Text(
                    l10n.iconSection,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _identityRow(l10n),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _payment,
                    decoration: InputDecoration(
                      labelText: l10n.paymentMethod,
                      hintText: l10n.paymentMethodHint,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notes,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.notes,
                      hintText: l10n.notesHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                children: [
                  Text(
                    l10n.reminderNotifications,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in _reminderPresets)
                        FilterChip(
                          label: Text(l10n.reminderDaysBefore(d)),
                          selected: _remindDays.contains(d),
                          labelStyle: TextStyle(
                            color: _remindDays.contains(d)
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                          onSelected: (sel) {
                            Haptics.tap();
                            setState(() {
                              sel ? _remindDays.add(d) : _remindDays.remove(d);
                            });
                          },
                        ),
                      // Offsets outside the presets (Premium custom values, or
                      // ones restored from a backup) would otherwise be
                      // invisible here — the reminder would still fire with no
                      // chip explaining it and no way to remove it.
                      for (final d in _customReminderDays)
                        InputChip(
                          label: Text(l10n.reminderDaysBefore(d)),
                          selected: true,
                          labelStyle: const TextStyle(color: Colors.white),
                          deleteIconColor: Colors.white,
                          onDeleted: () {
                            Haptics.tap();
                            setState(() => _remindDays.remove(d));
                          },
                        ),
                      FilterChip(
                        label: Text(l10n.sameDayReminder),
                        selected: _remindSameDay,
                        labelStyle: TextStyle(
                          color: _remindSameDay
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        onSelected: (sel) {
                          Haptics.tap();
                          setState(() => _remindSameDay = sel);
                        },
                      ),
                      ActionChip(
                        avatar: Icon(
                          ref
                                  .watch(premiumServiceProvider)
                                  .canUseCustomReminders
                              ? Icons.add
                              : Icons.lock_outline,
                          size: 18,
                        ),
                        label: Text(l10n.customReminderCta),
                        onPressed: _addCustomReminderDay,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.saveSubscription),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- fields --

  Widget _serviceNameField(AppLocalizations l10n) {
    return RawAutocomplete<CatalogEntry>(
      textEditingController: _name,
      focusNode: _nameFocus,
      optionsBuilder: (v) => ServiceCatalog.search(v.text).take(6),
      displayStringForOption: (e) => e.name,
      onSelected: (e) {
        setState(() {
          _iconKey = e.key;
          _category = e.category;
        });
      },
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 320),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, i) {
                final option = options.elementAt(i);
                return ListTile(
                  dense: true,
                  title: Text(option.name),
                  onTap: () => onSelected(option),
                );
              },
            ),
          ),
        ),
      ),
      fieldViewBuilder: (context, controller, focusNode, onSubmit) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.next,
          // DB column is withLength(1..120); cap here so a long name can never
          // reach the insert and trip the CHECK constraint.
          maxLength: 120,
          buildCounter:
              (_, {required currentLength, required isFocused, maxLength}) =>
                  null,
          decoration: InputDecoration(
            labelText: l10n.serviceName,
            hintText: l10n.serviceNameHint,
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l10n.nameRequired : null,
        );
      },
    );
  }

  Widget _currencyField(AppLocalizations l10n) {
    return DropdownButtonFormField<String>(
      initialValue: _currency,
      isDense: true,
      decoration: InputDecoration(labelText: l10n.currency),
      items: [
        ...{
          ...kPopularCurrencies,
          ...kIsoCurrencies,
        }.map((c) => DropdownMenuItem(value: c, child: Text(c))),
      ],
      onChanged: (v) => setState(() => _currency = v ?? _currency),
    );
  }

  Widget _amountField(AppLocalizations l10n) {
    return TextFormField(
      controller: _amount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        // Arabic-Indic digits → ASCII first, then keep only a valid amount.
        const EasternDigitFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?$')),
      ],
      decoration: InputDecoration(labelText: l10n.amount, hintText: '0.00'),
      validator: (v) {
        final normalized = normalizeDigits(v ?? '').replaceAll(',', '.');
        final parsed = double.tryParse(normalized);
        if (parsed == null || parsed <= 0) return l10n.amountInvalid;
        return null;
      },
    );
  }

  Widget _categoryChips(AppLocalizations l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final cat in SubCategory.values)
          ChoiceChip(
            avatar: Icon(
              cat.icon,
              size: 18,
              color: _category == cat
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            label: Text(cat.label(l10n)),
            labelStyle: TextStyle(
              color: _category == cat
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
            selected: _category == cat,
            onSelected: (_) {
              Haptics.tap();
              setState(() => _category = cat);
            },
          ),
      ],
    );
  }

  Widget _cycleGrid(AppLocalizations l10n) {
    final options = [
      (BillingCycleType.weekly, l10n.cycleWeekly),
      (BillingCycleType.monthly, l10n.cycleMonthly),
      (BillingCycleType.quarterly, l10n.cycleQuarterly),
      (BillingCycleType.yearly, l10n.cycleYearly),
      (BillingCycleType.custom, l10n.cycleCustom),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (type, label) in options)
          ChoiceChip(
            label: SizedBox(
              width: 96,
              child: Text(label, textAlign: TextAlign.center),
            ),
            labelStyle: TextStyle(
              color: _cycleType == type
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            selected: _cycleType == type,
            onSelected: (_) {
              Haptics.tap();
              setState(() => _cycleType = type);
            },
          ),
      ],
    );
  }

  Widget _dateField(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    return FormField<DateTime>(
      validator: (_) => _firstDate == null ? l10n.dateRequired : null,
      builder: (state) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: _firstDate ?? now,
            firstDate: DateTime(now.year - 10),
            lastDate: DateTime(now.year + 5),
          );
          if (picked != null) {
            setState(() => _firstDate = picked);
            state.didChange(picked);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: _isTrial
                ? l10n.trialEndDateLabel
                : l10n.firstBillingDate,
            errorText: state.errorText,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(
            _firstDate == null
                // Localized format hint (e.g. "mm/dd/yyyy", "يوم/شهر/سنة").
                ? MaterialLocalizations.of(context).dateHelpText
                : DateFormat.yMMMd(locale).format(_firstDate!),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: _firstDate == null
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  /// Live avatar preview + emoji/photo pickers (Premium) + remove.
  Widget _identityRow(AppLocalizations l10n) {
    final premium = ref.watch(premiumServiceProvider);

    Future<void> requirePremium(VoidCallback action) async {
      if (premium.canUseCustomIcons) {
        action();
      } else {
        await showPremiumSheet(context);
      }
    }

    return Row(
      children: [
        ServiceAvatar(
          name: _name.text.isEmpty ? '•' : _name.text,
          colorValue: _colorValue,
          iconKey: _iconKey,
          emoji: _emoji,
          imagePath: _imagePath,
          size: 56,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: premium.canUseCustomIcons
                    ? const Text('😀')
                    : const Icon(Icons.lock_outline, size: 16),
                label: Text(l10n.emojiLabel),
                onPressed: () => requirePremium(_pickEmoji),
              ),
              ActionChip(
                avatar: premium.canUseCustomIcons
                    ? const Icon(Icons.image_outlined, size: 16)
                    : const Icon(Icons.lock_outline, size: 16),
                label: Text(l10n.photoLabel),
                onPressed: () => requirePremium(_pickImage),
              ),
              if (_emoji != null || _imagePath != null)
                ActionChip(
                  avatar: const Icon(Icons.close, size: 16),
                  label: Text(l10n.removeLabel),
                  onPressed: () {
                    Haptics.tap();
                    setState(() {
                      _emoji = null;
                      _imagePath = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  static const _emojiChoices = [
    '🎬',
    '📺',
    '🎵',
    '🎧',
    '🎮',
    '📚',
    '📰',
    '☁️',
    '💾',
    '📱',
    '💻',
    '🖥️',
    '📷',
    '🤖',
    '🧠',
    '🎓',
    '🏋️',
    '💪',
    '🧘',
    '🚴',
    '⚽',
    '🏀',
    '🎾',
    '🏊',
    '🍔',
    '🍕',
    '☕',
    '🍿',
    '🛒',
    '🎁',
    '💳',
    '💼',
    '🚗',
    '✈️',
    '🏠',
    '💡',
    '🔌',
    '💧',
    '🔥',
    '📶',
    '🌐',
    '🔒',
    '🩺',
    '💊',
    '❤️',
    '🐶',
    '🐱',
    '👶',
  ];

  Future<void> _pickEmoji() async {
    Haptics.tap();
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.pickEmojiTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 8,
                  children: [
                    for (final e in _emojiChoices)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(sheetContext).pop(e),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 26)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _emoji = picked;
        _imagePath = null; // image outranks emoji — drop it explicitly
      });
    }
  }

  Future<void> _pickImage() async {
    Haptics.tap();
    final messenger = ScaffoldMessenger.of(context);
    final tooLargeMsg = context.l10n.imageTooLarge;
    final String? path;
    try {
      path = await ImageStore.pickAndStore(
        subscriptionId: widget.existing?.id ?? 0,
      );
    } on ImageTooLargeException {
      messenger.showSnackBar(SnackBar(content: Text(tooLargeMsg)));
      return;
    } catch (_) {
      // Unreadable file / picker failure — keep the current icon.
      return;
    }
    if (path != null && mounted) {
      setState(() {
        _imagePath = path;
        _emoji = null;
      });
    }
  }

  Widget _colorRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final color in _palette)
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              Haptics.tap();
              setState(() => _colorValue = color);
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Color(color),
                shape: BoxShape.circle,
                border: _colorValue == color
                    ? Border.all(
                        width: 3,
                        color: Theme.of(context).colorScheme.onSurface,
                      )
                    : null,
              ),
              child: _colorValue == color
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          ),
      ],
    );
  }

  // --------------------------------------------------------------- save --

  /// Number-pad dialog for a Premium custom "days before" offset, mirroring
  /// the one in Settings so both places accept the same range.
  Future<void> _addCustomReminderDay() async {
    final l10n = context.l10n;
    if (!ref.read(premiumServiceProvider).canUseCustomReminders) {
      await showPremiumSheet(context);
      return;
    }

    final controller = TextEditingController();
    String? error;
    final picked = await showDialog<int>(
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
    controller.dispose();

    if (picked != null && !_remindDays.contains(picked)) {
      Haptics.tap();
      setState(() => _remindDays.add(picked));
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;

    final repo = ref.read(subscriptionRepoProvider);
    final premium = ref.read(premiumServiceProvider);

    if (!isEdit) {
      final activeCount = await repo.countActive();
      if (!premium.canAddSubscription(activeCount)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.freeLimitReached(PremiumService.freeSubscriptionLimit),
            ),
          ),
        );
        await showPremiumSheet(context);
        return;
      }
    }

    final cycle = switch (_cycleType) {
      BillingCycleType.custom => BillingCycle.custom(
        int.parse(normalizeDigits(_customDays.text)),
      ),
      _ => BillingCycle(_cycleType),
    };
    final priceMinor =
        (double.parse(normalizeDigits(_amount.text).replaceAll(',', '.')) * 100)
            .round();

    final sub = Subscription(
      id: widget.existing?.id ?? 0,
      name: _name.text.trim(),
      category: _category,
      priceMinor: priceMinor,
      currencyCode: _currency,
      cycle: cycle,
      firstBillingDate: _firstDate!,
      status: widget.existing?.status ?? SubStatus.active,
      paymentMethod: _payment.text.trim(),
      notes: _notes.text.trim(),
      isTrial: _isTrial,
      colorValue: _colorValue,
      iconKey: _iconKey,
      emoji: _emoji,
      imagePath: _imagePath,
      remindDaysBefore: _remindDays..sort(),
      remindSameDay: _remindSameDay,
      remindersEnabled: widget.existing?.remindersEnabled ?? true,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    if (isEdit) {
      await repo.update(sub);
    } else {
      await repo.add(sub);
    }

    // A replaced/removed custom image leaves an orphan file — clean it up.
    if (_originalImagePath != null && _originalImagePath != _imagePath) {
      await ImageStore.delete(_originalImagePath);
    }

    // Price went up? Make the yearly impact impossible to miss.
    final oldPrice = widget.existing?.priceMinor;
    if (isEdit && oldPrice != null && priceMinor > oldPrice && mounted) {
      final deltaMonthly = CycleMath.monthlyCost(priceMinor - oldPrice, cycle);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.trending_up, color: dialogContext.appColors.warning),
          title: Text(l10n.priceIncreaseTitle),
          content: Text(
            l10n.priceIncreaseBody(
              sub.name,
              Money.format(deltaMonthly, sub.currencyCode),
              Money.format(deltaMonthly * 12, sub.currencyCode),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
    }

    Haptics.success();
    if (mounted) Navigator.of(context).pop();
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}
