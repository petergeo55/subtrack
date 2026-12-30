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
import '../../data/backup/backup_codec.dart';
import '../../data/catalog/service_catalog.dart';
import '../../domain/models/billing_cycle.dart';
import '../../domain/models/subscription.dart';
import '../../providers.dart';
import '../../services/image_store.dart';
import '../../services/premium_service.dart';
import '../widgets/common.dart';
import '../widgets/premium_sheet.dart';
import '../widgets/reminder_chips.dart';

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
  Locale? _formLocale;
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

  static const _palette = [
    0xFFEF4444,
    0xFFD9A514,
    0xFF22C55E,
    0xFF3B82F6,
    0xFF8B5CF6,
    0xFFDB2777,
  ];

  bool _saving = false;
  late final Record _initial;
  Record get _values => (
    _name.text,
    _amount.text,
    _customDays.text,
    _payment.text,
    _notes.text,
    _currency,
    _category,
    _cycleType,
    _firstDate,
    _colorValue,
    _iconKey,
    _emoji,
    _imagePath,
    _isTrial,
    (_remindDays.toList()..sort()).join(','),
    _remindSameDay,
  );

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
    _initial = _values;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    final form = _formKey.currentState;
    if (_formLocale != locale && form != null) {
      // Validators capture the new translations during the next build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!form.mounted) return;
        for (final field in form.fields) {
          if (field.hasError) field.validate();
        }
      });
    }
    _formLocale = locale;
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
        onChanged: () => setState(() {}),
        canPop: !_saving && _values == _initial,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || _saving) return;
          // A dialog changes the lock observer's route registration. Let
          // ModalRoute finish iterating its pop entries first.
          await Future<void>.microtask(() {});
          if (!context.mounted || ModalRoute.isCurrentOf(context) != true) {
            return;
          }
          final discard = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.discardChanges),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if (discard == true && context.mounted) Navigator.pop(context);
        },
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
                    style: Theme.of(context).textTheme.titleMedium,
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
                    title: Text(
                      l10n.trialSwitch,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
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
                  SizedBox(width: double.infinity, child: _colorRow()),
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
                    validator: _validateBackupText,
                    decoration: InputDecoration(
                      labelText: l10n.paymentMethod,
                      hintText: l10n.paymentMethodHint,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notes,
                    validator: _validateBackupText,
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
                  ReminderChips(
                    days: _remindDays.toSet(),
                    sameDay: _remindSameDay,
                    premium: ref
                        .watch(premiumServiceProvider)
                        .canUseCustomReminders,
                    onChanged: (days, sameDay) {
                      Haptics.tap();
                      setState(() {
                        _remindDays = days.toList();
                        _remindSameDay = sameDay;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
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
                  title: Text(
                    option.name,
                    textDirection: nameDirection(option.name),
                    textAlign: startAlign(context),
                  ),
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
          textDirection: controller.text.isEmpty
              ? null
              : nameDirection(controller.text),
          textAlign: startAlign(context),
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
          validator: (v) {
            final name = v?.trim() ?? '';
            if (name.isEmpty) return l10n.nameRequired;
            // Flutter counts graphemes, Drift validates UTF-16 length.
            return name.length > 120 ? l10n.textTooLong(120) : null;
          },
        );
      },
    );
  }

  String? _validateBackupText(String? value) =>
      (value?.trim().length ?? 0) > BackupCodec.maxTextLength
      ? context.l10n.textTooLong(BackupCodec.maxTextLength)
      : null;

  Widget _currencyField(AppLocalizations l10n) {
    return DropdownButtonFormField<String>(
      initialValue: _currency,
      isExpanded: true,
      isDense: true,
      decoration: InputDecoration(labelText: l10n.currency),
      items: [
        ...{
          ...kPopularCurrencies,
          _currency,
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
            label: Text(label),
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
            firstDate: DateTime(1970),
            lastDate: DateTime(2100, 12, 31),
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
                    : Icon(
                        Icons.lock_outline,
                        size: 16,
                        semanticLabel: l10n.premiumLocked,
                      ),
                label: Text(l10n.emojiLabel),
                onPressed: () => requirePremium(_pickEmoji),
              ),
              ActionChip(
                avatar: premium.canUseCustomIcons
                    ? const Icon(Icons.image_outlined, size: 16)
                    : Icon(
                        Icons.lock_outline,
                        size: 16,
                        semanticLabel: l10n.premiumLocked,
                      ),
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
                child: LayoutBuilder(
                  builder: (context, constraints) => GridView.count(
                    shrinkWrap: true,
                    crossAxisCount:
                        (constraints.maxWidth ~/ kMinInteractiveDimension)
                            .clamp(1, 8),
                    children: [
                      for (final e in _emojiChoices)
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(sheetContext).pop(e),
                          child: Center(
                            child: Text(
                              e,
                              style: const TextStyle(fontSize: 26),
                              textScaler: TextScaler.noScaling,
                            ),
                          ),
                        ),
                    ],
                  ),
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
    final l10n = context.l10n;
    final labels = [
      l10n.colorRed,
      l10n.colorGold,
      l10n.colorGreen,
      l10n.colorBlue,
      l10n.colorPurple,
      l10n.colorPink,
    ];
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 4,
      children: [
        for (final (i, color) in _palette.indexed)
          Semantics(
            button: true,
            selected: _colorValue == color,
            label: labels[i],
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Haptics.tap();
                setState(() => _colorValue = color);
              },
              child: Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(4),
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
          ),
      ],
    );
  }

  // --------------------------------------------------------------- save --

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_saving) return;
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // Custom days can register after Notes even though it is above it.
      double top(FormFieldState<Object?> field) {
        final box = field.context.findRenderObject()! as RenderBox;
        return box.localToGlobal(Offset.zero).dy;
      }

      final first = invalid.reduce((a, b) => top(a) <= top(b) ? a : b);
      await Scrollable.ensureVisible(
        first.context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _persist(l10n);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _persist(AppLocalizations l10n) async {
    final repo = ref.read(subscriptionRepoProvider);
    final premium = ref.read(premiumServiceProvider);

    if (!isEdit) {
      final activeCount = await repo.countActive();
      if (!mounted) return;
      if (!premium.canAddSubscription(activeCount)) {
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
      statusChangedAt: widget.existing?.statusChangedAt,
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
    final old = widget.existing;
    // Compare like units. Changing currency alone has no known price delta.
    final deltaMonthly = old == null || old.currencyCode != sub.currencyCode
        ? 0.0
        : CycleMath.monthlyCost(priceMinor, cycle) -
              CycleMath.monthlyCost(old.priceMinor, old.cycle);
    // Less than half a cent would be shown as an increase of 0.00.
    if (deltaMonthly >= 0.5 && mounted) {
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
