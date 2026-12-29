// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, SubscriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SubCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SubCategory>($SubscriptionsTable.$convertercategory);
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<String> cycle = GeneratedColumn<String>(
    'cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstBillingDateMeta = const VerificationMeta(
    'firstBillingDate',
  );
  @override
  late final GeneratedColumn<DateTime> firstBillingDate =
      GeneratedColumn<DateTime>(
        'first_billing_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SubStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SubStatus>($SubscriptionsTable.$converterstatus);
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTrialMeta = const VerificationMeta(
    'isTrial',
  );
  @override
  late final GeneratedColumn<bool> isTrial = GeneratedColumn<bool>(
    'is_trial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_trial" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remindDaysBeforeMeta = const VerificationMeta(
    'remindDaysBefore',
  );
  @override
  late final GeneratedColumn<String> remindDaysBefore = GeneratedColumn<String>(
    'remind_days_before',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('3'),
  );
  static const VerificationMeta _remindSameDayMeta = const VerificationMeta(
    'remindSameDay',
  );
  @override
  late final GeneratedColumn<bool> remindSameDay = GeneratedColumn<bool>(
    'remind_same_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("remind_same_day" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<bool> remindersEnabled = GeneratedColumn<bool>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    priceMinor,
    currencyCode,
    cycle,
    firstBillingDate,
    status,
    paymentMethod,
    notes,
    colorValue,
    iconKey,
    emoji,
    imagePath,
    isTrial,
    statusChangedAt,
    remindDaysBefore,
    remindSameDay,
    remindersEnabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubscriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleMeta);
    }
    if (data.containsKey('first_billing_date')) {
      context.handle(
        _firstBillingDateMeta,
        firstBillingDate.isAcceptableOrUnknown(
          data['first_billing_date']!,
          _firstBillingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstBillingDateMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('is_trial')) {
      context.handle(
        _isTrialMeta,
        isTrial.isAcceptableOrUnknown(data['is_trial']!, _isTrialMeta),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('remind_days_before')) {
      context.handle(
        _remindDaysBeforeMeta,
        remindDaysBefore.isAcceptableOrUnknown(
          data['remind_days_before']!,
          _remindDaysBeforeMeta,
        ),
      );
    }
    if (data.containsKey('remind_same_day')) {
      context.handle(
        _remindSameDayMeta,
        remindSameDay.isAcceptableOrUnknown(
          data['remind_same_day']!,
          _remindSameDayMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubscriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $SubscriptionsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle'],
      )!,
      firstBillingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_billing_date'],
      )!,
      status: $SubscriptionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      isTrial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_trial'],
      )!,
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      remindDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remind_days_before'],
      )!,
      remindSameDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remind_same_day'],
      )!,
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SubCategory, String, String> $convertercategory =
      const EnumNameConverter<SubCategory>(SubCategory.values);
  static JsonTypeConverter2<SubStatus, String, String> $converterstatus =
      const EnumNameConverter<SubStatus>(SubStatus.values);
}

class SubscriptionRow extends DataClass implements Insertable<SubscriptionRow> {
  final int id;
  final String name;
  final SubCategory category;

  /// Minor units (cents/piasters) — never store money as double.
  final int priceMinor;
  final String currencyCode;

  /// Encoded [BillingCycle], e.g. `monthly` or `custom:45`.
  final String cycle;
  final DateTime firstBillingDate;
  final SubStatus status;
  final String paymentMethod;
  final String notes;
  final int? colorValue;
  final String? iconKey;

  /// User-picked emoji shown instead of the monogram (Premium).
  final String? emoji;

  /// Absolute path of a user-picked image inside the app documents dir
  /// (Premium). Takes precedence over [emoji] and the monogram.
  final String? imagePath;

  /// Free-trial subscription: costs nothing until [firstBillingDate]
  /// (= trial end / first charge) and gets stronger pre-charge reminders.
  final bool isTrial;

  /// When the subscription left the active state (paused/archived) — powers
  /// the "you saved X since cancelling" counter. Null while active.
  final DateTime? statusChangedAt;

  /// Comma-separated subset of `1,3,7`.
  final String remindDaysBefore;
  final bool remindSameDay;
  final bool remindersEnabled;
  final DateTime createdAt;
  const SubscriptionRow({
    required this.id,
    required this.name,
    required this.category,
    required this.priceMinor,
    required this.currencyCode,
    required this.cycle,
    required this.firstBillingDate,
    required this.status,
    required this.paymentMethod,
    required this.notes,
    this.colorValue,
    this.iconKey,
    this.emoji,
    this.imagePath,
    required this.isTrial,
    this.statusChangedAt,
    required this.remindDaysBefore,
    required this.remindSameDay,
    required this.remindersEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $SubscriptionsTable.$convertercategory.toSql(category),
      );
    }
    map['price_minor'] = Variable<int>(priceMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    map['cycle'] = Variable<String>(cycle);
    map['first_billing_date'] = Variable<DateTime>(firstBillingDate);
    {
      map['status'] = Variable<String>(
        $SubscriptionsTable.$converterstatus.toSql(status),
      );
    }
    map['payment_method'] = Variable<String>(paymentMethod);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || colorValue != null) {
      map['color_value'] = Variable<int>(colorValue);
    }
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['is_trial'] = Variable<bool>(isTrial);
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    map['remind_days_before'] = Variable<String>(remindDaysBefore);
    map['remind_same_day'] = Variable<bool>(remindSameDay);
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      priceMinor: Value(priceMinor),
      currencyCode: Value(currencyCode),
      cycle: Value(cycle),
      firstBillingDate: Value(firstBillingDate),
      status: Value(status),
      paymentMethod: Value(paymentMethod),
      notes: Value(notes),
      colorValue: colorValue == null && nullToAbsent
          ? const Value.absent()
          : Value(colorValue),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      isTrial: Value(isTrial),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      remindDaysBefore: Value(remindDaysBefore),
      remindSameDay: Value(remindSameDay),
      remindersEnabled: Value(remindersEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory SubscriptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: $SubscriptionsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      cycle: serializer.fromJson<String>(json['cycle']),
      firstBillingDate: serializer.fromJson<DateTime>(json['firstBillingDate']),
      status: $SubscriptionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      notes: serializer.fromJson<String>(json['notes']),
      colorValue: serializer.fromJson<int?>(json['colorValue']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      isTrial: serializer.fromJson<bool>(json['isTrial']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      remindDaysBefore: serializer.fromJson<String>(json['remindDaysBefore']),
      remindSameDay: serializer.fromJson<bool>(json['remindSameDay']),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $SubscriptionsTable.$convertercategory.toJson(category),
      ),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'cycle': serializer.toJson<String>(cycle),
      'firstBillingDate': serializer.toJson<DateTime>(firstBillingDate),
      'status': serializer.toJson<String>(
        $SubscriptionsTable.$converterstatus.toJson(status),
      ),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'notes': serializer.toJson<String>(notes),
      'colorValue': serializer.toJson<int?>(colorValue),
      'iconKey': serializer.toJson<String?>(iconKey),
      'emoji': serializer.toJson<String?>(emoji),
      'imagePath': serializer.toJson<String?>(imagePath),
      'isTrial': serializer.toJson<bool>(isTrial),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'remindDaysBefore': serializer.toJson<String>(remindDaysBefore),
      'remindSameDay': serializer.toJson<bool>(remindSameDay),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SubscriptionRow copyWith({
    int? id,
    String? name,
    SubCategory? category,
    int? priceMinor,
    String? currencyCode,
    String? cycle,
    DateTime? firstBillingDate,
    SubStatus? status,
    String? paymentMethod,
    String? notes,
    Value<int?> colorValue = const Value.absent(),
    Value<String?> iconKey = const Value.absent(),
    Value<String?> emoji = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    bool? isTrial,
    Value<DateTime?> statusChangedAt = const Value.absent(),
    String? remindDaysBefore,
    bool? remindSameDay,
    bool? remindersEnabled,
    DateTime? createdAt,
  }) => SubscriptionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    priceMinor: priceMinor ?? this.priceMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    cycle: cycle ?? this.cycle,
    firstBillingDate: firstBillingDate ?? this.firstBillingDate,
    status: status ?? this.status,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    notes: notes ?? this.notes,
    colorValue: colorValue.present ? colorValue.value : this.colorValue,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    emoji: emoji.present ? emoji.value : this.emoji,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    isTrial: isTrial ?? this.isTrial,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
    remindSameDay: remindSameDay ?? this.remindSameDay,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  SubscriptionRow copyWithCompanion(SubscriptionsCompanion data) {
    return SubscriptionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      firstBillingDate: data.firstBillingDate.present
          ? data.firstBillingDate.value
          : this.firstBillingDate,
      status: data.status.present ? data.status.value : this.status,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      notes: data.notes.present ? data.notes.value : this.notes,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      isTrial: data.isTrial.present ? data.isTrial.value : this.isTrial,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      remindDaysBefore: data.remindDaysBefore.present
          ? data.remindDaysBefore.value
          : this.remindDaysBefore,
      remindSameDay: data.remindSameDay.present
          ? data.remindSameDay.value
          : this.remindSameDay,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('cycle: $cycle, ')
          ..write('firstBillingDate: $firstBillingDate, ')
          ..write('status: $status, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('notes: $notes, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconKey: $iconKey, ')
          ..write('emoji: $emoji, ')
          ..write('imagePath: $imagePath, ')
          ..write('isTrial: $isTrial, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('remindDaysBefore: $remindDaysBefore, ')
          ..write('remindSameDay: $remindSameDay, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    priceMinor,
    currencyCode,
    cycle,
    firstBillingDate,
    status,
    paymentMethod,
    notes,
    colorValue,
    iconKey,
    emoji,
    imagePath,
    isTrial,
    statusChangedAt,
    remindDaysBefore,
    remindSameDay,
    remindersEnabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.priceMinor == this.priceMinor &&
          other.currencyCode == this.currencyCode &&
          other.cycle == this.cycle &&
          other.firstBillingDate == this.firstBillingDate &&
          other.status == this.status &&
          other.paymentMethod == this.paymentMethod &&
          other.notes == this.notes &&
          other.colorValue == this.colorValue &&
          other.iconKey == this.iconKey &&
          other.emoji == this.emoji &&
          other.imagePath == this.imagePath &&
          other.isTrial == this.isTrial &&
          other.statusChangedAt == this.statusChangedAt &&
          other.remindDaysBefore == this.remindDaysBefore &&
          other.remindSameDay == this.remindSameDay &&
          other.remindersEnabled == this.remindersEnabled &&
          other.createdAt == this.createdAt);
}

class SubscriptionsCompanion extends UpdateCompanion<SubscriptionRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<SubCategory> category;
  final Value<int> priceMinor;
  final Value<String> currencyCode;
  final Value<String> cycle;
  final Value<DateTime> firstBillingDate;
  final Value<SubStatus> status;
  final Value<String> paymentMethod;
  final Value<String> notes;
  final Value<int?> colorValue;
  final Value<String?> iconKey;
  final Value<String?> emoji;
  final Value<String?> imagePath;
  final Value<bool> isTrial;
  final Value<DateTime?> statusChangedAt;
  final Value<String> remindDaysBefore;
  final Value<bool> remindSameDay;
  final Value<bool> remindersEnabled;
  final Value<DateTime> createdAt;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.cycle = const Value.absent(),
    this.firstBillingDate = const Value.absent(),
    this.status = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.emoji = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isTrial = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.remindDaysBefore = const Value.absent(),
    this.remindSameDay = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required SubCategory category,
    required int priceMinor,
    required String currencyCode,
    required String cycle,
    required DateTime firstBillingDate,
    required SubStatus status,
    this.paymentMethod = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.emoji = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isTrial = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.remindDaysBefore = const Value.absent(),
    this.remindSameDay = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       category = Value(category),
       priceMinor = Value(priceMinor),
       currencyCode = Value(currencyCode),
       cycle = Value(cycle),
       firstBillingDate = Value(firstBillingDate),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<SubscriptionRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<int>? priceMinor,
    Expression<String>? currencyCode,
    Expression<String>? cycle,
    Expression<DateTime>? firstBillingDate,
    Expression<String>? status,
    Expression<String>? paymentMethod,
    Expression<String>? notes,
    Expression<int>? colorValue,
    Expression<String>? iconKey,
    Expression<String>? emoji,
    Expression<String>? imagePath,
    Expression<bool>? isTrial,
    Expression<DateTime>? statusChangedAt,
    Expression<String>? remindDaysBefore,
    Expression<bool>? remindSameDay,
    Expression<bool>? remindersEnabled,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (cycle != null) 'cycle': cycle,
      if (firstBillingDate != null) 'first_billing_date': firstBillingDate,
      if (status != null) 'status': status,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (notes != null) 'notes': notes,
      if (colorValue != null) 'color_value': colorValue,
      if (iconKey != null) 'icon_key': iconKey,
      if (emoji != null) 'emoji': emoji,
      if (imagePath != null) 'image_path': imagePath,
      if (isTrial != null) 'is_trial': isTrial,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (remindDaysBefore != null) 'remind_days_before': remindDaysBefore,
      if (remindSameDay != null) 'remind_same_day': remindSameDay,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<SubCategory>? category,
    Value<int>? priceMinor,
    Value<String>? currencyCode,
    Value<String>? cycle,
    Value<DateTime>? firstBillingDate,
    Value<SubStatus>? status,
    Value<String>? paymentMethod,
    Value<String>? notes,
    Value<int?>? colorValue,
    Value<String?>? iconKey,
    Value<String?>? emoji,
    Value<String?>? imagePath,
    Value<bool>? isTrial,
    Value<DateTime?>? statusChangedAt,
    Value<String>? remindDaysBefore,
    Value<bool>? remindSameDay,
    Value<bool>? remindersEnabled,
    Value<DateTime>? createdAt,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      priceMinor: priceMinor ?? this.priceMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      cycle: cycle ?? this.cycle,
      firstBillingDate: firstBillingDate ?? this.firstBillingDate,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      emoji: emoji ?? this.emoji,
      imagePath: imagePath ?? this.imagePath,
      isTrial: isTrial ?? this.isTrial,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
      remindSameDay: remindSameDay ?? this.remindSameDay,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $SubscriptionsTable.$convertercategory.toSql(category.value),
      );
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<String>(cycle.value);
    }
    if (firstBillingDate.present) {
      map['first_billing_date'] = Variable<DateTime>(firstBillingDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SubscriptionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isTrial.present) {
      map['is_trial'] = Variable<bool>(isTrial.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (remindDaysBefore.present) {
      map['remind_days_before'] = Variable<String>(remindDaysBefore.value);
    }
    if (remindSameDay.present) {
      map['remind_same_day'] = Variable<bool>(remindSameDay.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('cycle: $cycle, ')
          ..write('firstBillingDate: $firstBillingDate, ')
          ..write('status: $status, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('notes: $notes, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconKey: $iconKey, ')
          ..write('emoji: $emoji, ')
          ..write('imagePath: $imagePath, ')
          ..write('isTrial: $isTrial, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('remindDaysBefore: $remindDaysBefore, ')
          ..write('remindSameDay: $remindSameDay, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PriceChangesTable extends PriceChanges
    with TableInfo<$PriceChangesTable, PriceChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<int> subscriptionId = GeneratedColumn<int>(
    'subscription_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _oldPriceMinorMeta = const VerificationMeta(
    'oldPriceMinor',
  );
  @override
  late final GeneratedColumn<int> oldPriceMinor = GeneratedColumn<int>(
    'old_price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newPriceMinorMeta = const VerificationMeta(
    'newPriceMinor',
  );
  @override
  late final GeneratedColumn<int> newPriceMinor = GeneratedColumn<int>(
    'new_price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subscriptionId,
    oldPriceMinor,
    newPriceMinor,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subscriptionIdMeta);
    }
    if (data.containsKey('old_price_minor')) {
      context.handle(
        _oldPriceMinorMeta,
        oldPriceMinor.isAcceptableOrUnknown(
          data['old_price_minor']!,
          _oldPriceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_oldPriceMinorMeta);
    }
    if (data.containsKey('new_price_minor')) {
      context.handle(
        _newPriceMinorMeta,
        newPriceMinor.isAcceptableOrUnknown(
          data['new_price_minor']!,
          _newPriceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newPriceMinorMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_id'],
      )!,
      oldPriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_price_minor'],
      )!,
      newPriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_price_minor'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  $PriceChangesTable createAlias(String alias) {
    return $PriceChangesTable(attachedDatabase, alias);
  }
}

class PriceChangeRow extends DataClass implements Insertable<PriceChangeRow> {
  final int id;
  final int subscriptionId;
  final int oldPriceMinor;
  final int newPriceMinor;
  final DateTime changedAt;
  const PriceChangeRow({
    required this.id,
    required this.subscriptionId,
    required this.oldPriceMinor,
    required this.newPriceMinor,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subscription_id'] = Variable<int>(subscriptionId);
    map['old_price_minor'] = Variable<int>(oldPriceMinor);
    map['new_price_minor'] = Variable<int>(newPriceMinor);
    map['changed_at'] = Variable<DateTime>(changedAt);
    return map;
  }

  PriceChangesCompanion toCompanion(bool nullToAbsent) {
    return PriceChangesCompanion(
      id: Value(id),
      subscriptionId: Value(subscriptionId),
      oldPriceMinor: Value(oldPriceMinor),
      newPriceMinor: Value(newPriceMinor),
      changedAt: Value(changedAt),
    );
  }

  factory PriceChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceChangeRow(
      id: serializer.fromJson<int>(json['id']),
      subscriptionId: serializer.fromJson<int>(json['subscriptionId']),
      oldPriceMinor: serializer.fromJson<int>(json['oldPriceMinor']),
      newPriceMinor: serializer.fromJson<int>(json['newPriceMinor']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subscriptionId': serializer.toJson<int>(subscriptionId),
      'oldPriceMinor': serializer.toJson<int>(oldPriceMinor),
      'newPriceMinor': serializer.toJson<int>(newPriceMinor),
      'changedAt': serializer.toJson<DateTime>(changedAt),
    };
  }

  PriceChangeRow copyWith({
    int? id,
    int? subscriptionId,
    int? oldPriceMinor,
    int? newPriceMinor,
    DateTime? changedAt,
  }) => PriceChangeRow(
    id: id ?? this.id,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    oldPriceMinor: oldPriceMinor ?? this.oldPriceMinor,
    newPriceMinor: newPriceMinor ?? this.newPriceMinor,
    changedAt: changedAt ?? this.changedAt,
  );
  PriceChangeRow copyWithCompanion(PriceChangesCompanion data) {
    return PriceChangeRow(
      id: data.id.present ? data.id.value : this.id,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      oldPriceMinor: data.oldPriceMinor.present
          ? data.oldPriceMinor.value
          : this.oldPriceMinor,
      newPriceMinor: data.newPriceMinor.present
          ? data.newPriceMinor.value
          : this.newPriceMinor,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceChangeRow(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('oldPriceMinor: $oldPriceMinor, ')
          ..write('newPriceMinor: $newPriceMinor, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subscriptionId, oldPriceMinor, newPriceMinor, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceChangeRow &&
          other.id == this.id &&
          other.subscriptionId == this.subscriptionId &&
          other.oldPriceMinor == this.oldPriceMinor &&
          other.newPriceMinor == this.newPriceMinor &&
          other.changedAt == this.changedAt);
}

class PriceChangesCompanion extends UpdateCompanion<PriceChangeRow> {
  final Value<int> id;
  final Value<int> subscriptionId;
  final Value<int> oldPriceMinor;
  final Value<int> newPriceMinor;
  final Value<DateTime> changedAt;
  const PriceChangesCompanion({
    this.id = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.oldPriceMinor = const Value.absent(),
    this.newPriceMinor = const Value.absent(),
    this.changedAt = const Value.absent(),
  });
  PriceChangesCompanion.insert({
    this.id = const Value.absent(),
    required int subscriptionId,
    required int oldPriceMinor,
    required int newPriceMinor,
    required DateTime changedAt,
  }) : subscriptionId = Value(subscriptionId),
       oldPriceMinor = Value(oldPriceMinor),
       newPriceMinor = Value(newPriceMinor),
       changedAt = Value(changedAt);
  static Insertable<PriceChangeRow> custom({
    Expression<int>? id,
    Expression<int>? subscriptionId,
    Expression<int>? oldPriceMinor,
    Expression<int>? newPriceMinor,
    Expression<DateTime>? changedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (oldPriceMinor != null) 'old_price_minor': oldPriceMinor,
      if (newPriceMinor != null) 'new_price_minor': newPriceMinor,
      if (changedAt != null) 'changed_at': changedAt,
    });
  }

  PriceChangesCompanion copyWith({
    Value<int>? id,
    Value<int>? subscriptionId,
    Value<int>? oldPriceMinor,
    Value<int>? newPriceMinor,
    Value<DateTime>? changedAt,
  }) {
    return PriceChangesCompanion(
      id: id ?? this.id,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      oldPriceMinor: oldPriceMinor ?? this.oldPriceMinor,
      newPriceMinor: newPriceMinor ?? this.newPriceMinor,
      changedAt: changedAt ?? this.changedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<int>(subscriptionId.value);
    }
    if (oldPriceMinor.present) {
      map['old_price_minor'] = Variable<int>(oldPriceMinor.value);
    }
    if (newPriceMinor.present) {
      map['new_price_minor'] = Variable<int>(newPriceMinor.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceChangesCompanion(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('oldPriceMinor: $oldPriceMinor, ')
          ..write('newPriceMinor: $newPriceMinor, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }
}

class $RenewalRecordsTable extends RenewalRecords
    with TableInfo<$RenewalRecordsTable, RenewalRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RenewalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<int> subscriptionId = GeneratedColumn<int>(
    'subscription_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RenewalOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RenewalOutcome>($RenewalRecordsTable.$converteroutcome);
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subscriptionId,
    dueDate,
    outcome,
    amountMinor,
    currencyCode,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'renewal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<RenewalRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subscriptionIdMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RenewalRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RenewalRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_id'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      outcome: $RenewalRecordsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $RenewalRecordsTable createAlias(String alias) {
    return $RenewalRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RenewalOutcome, String, String> $converteroutcome =
      const EnumNameConverter<RenewalOutcome>(RenewalOutcome.values);
}

class RenewalRecordRow extends DataClass
    implements Insertable<RenewalRecordRow> {
  final int id;
  final int subscriptionId;
  final DateTime dueDate;
  final RenewalOutcome outcome;
  final int amountMinor;
  final String currencyCode;
  final DateTime recordedAt;
  const RenewalRecordRow({
    required this.id,
    required this.subscriptionId,
    required this.dueDate,
    required this.outcome,
    required this.amountMinor,
    required this.currencyCode,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subscription_id'] = Variable<int>(subscriptionId);
    map['due_date'] = Variable<DateTime>(dueDate);
    {
      map['outcome'] = Variable<String>(
        $RenewalRecordsTable.$converteroutcome.toSql(outcome),
      );
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  RenewalRecordsCompanion toCompanion(bool nullToAbsent) {
    return RenewalRecordsCompanion(
      id: Value(id),
      subscriptionId: Value(subscriptionId),
      dueDate: Value(dueDate),
      outcome: Value(outcome),
      amountMinor: Value(amountMinor),
      currencyCode: Value(currencyCode),
      recordedAt: Value(recordedAt),
    );
  }

  factory RenewalRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RenewalRecordRow(
      id: serializer.fromJson<int>(json['id']),
      subscriptionId: serializer.fromJson<int>(json['subscriptionId']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      outcome: $RenewalRecordsTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subscriptionId': serializer.toJson<int>(subscriptionId),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'outcome': serializer.toJson<String>(
        $RenewalRecordsTable.$converteroutcome.toJson(outcome),
      ),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  RenewalRecordRow copyWith({
    int? id,
    int? subscriptionId,
    DateTime? dueDate,
    RenewalOutcome? outcome,
    int? amountMinor,
    String? currencyCode,
    DateTime? recordedAt,
  }) => RenewalRecordRow(
    id: id ?? this.id,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    dueDate: dueDate ?? this.dueDate,
    outcome: outcome ?? this.outcome,
    amountMinor: amountMinor ?? this.amountMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  RenewalRecordRow copyWithCompanion(RenewalRecordsCompanion data) {
    return RenewalRecordRow(
      id: data.id.present ? data.id.value : this.id,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RenewalRecordRow(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('dueDate: $dueDate, ')
          ..write('outcome: $outcome, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subscriptionId,
    dueDate,
    outcome,
    amountMinor,
    currencyCode,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RenewalRecordRow &&
          other.id == this.id &&
          other.subscriptionId == this.subscriptionId &&
          other.dueDate == this.dueDate &&
          other.outcome == this.outcome &&
          other.amountMinor == this.amountMinor &&
          other.currencyCode == this.currencyCode &&
          other.recordedAt == this.recordedAt);
}

class RenewalRecordsCompanion extends UpdateCompanion<RenewalRecordRow> {
  final Value<int> id;
  final Value<int> subscriptionId;
  final Value<DateTime> dueDate;
  final Value<RenewalOutcome> outcome;
  final Value<int> amountMinor;
  final Value<String> currencyCode;
  final Value<DateTime> recordedAt;
  const RenewalRecordsCompanion({
    this.id = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.outcome = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  RenewalRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int subscriptionId,
    required DateTime dueDate,
    required RenewalOutcome outcome,
    required int amountMinor,
    required String currencyCode,
    required DateTime recordedAt,
  }) : subscriptionId = Value(subscriptionId),
       dueDate = Value(dueDate),
       outcome = Value(outcome),
       amountMinor = Value(amountMinor),
       currencyCode = Value(currencyCode),
       recordedAt = Value(recordedAt);
  static Insertable<RenewalRecordRow> custom({
    Expression<int>? id,
    Expression<int>? subscriptionId,
    Expression<DateTime>? dueDate,
    Expression<String>? outcome,
    Expression<int>? amountMinor,
    Expression<String>? currencyCode,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (dueDate != null) 'due_date': dueDate,
      if (outcome != null) 'outcome': outcome,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  RenewalRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? subscriptionId,
    Value<DateTime>? dueDate,
    Value<RenewalOutcome>? outcome,
    Value<int>? amountMinor,
    Value<String>? currencyCode,
    Value<DateTime>? recordedAt,
  }) {
    return RenewalRecordsCompanion(
      id: id ?? this.id,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      dueDate: dueDate ?? this.dueDate,
      outcome: outcome ?? this.outcome,
      amountMinor: amountMinor ?? this.amountMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<int>(subscriptionId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $RenewalRecordsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RenewalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('dueDate: $dueDate, ')
          ..write('outcome: $outcome, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $PartnersTable extends Partners
    with TableInfo<$PartnersTable, PartnerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<int> subscriptionId = GeneratedColumn<int>(
    'subscription_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shareMinorMeta = const VerificationMeta(
    'shareMinor',
  );
  @override
  late final GeneratedColumn<int> shareMinor = GeneratedColumn<int>(
    'share_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subscriptionId,
    name,
    shareMinor,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partners';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subscriptionIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('share_minor')) {
      context.handle(
        _shareMinorMeta,
        shareMinor.isAcceptableOrUnknown(data['share_minor']!, _shareMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_shareMinorMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartnerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shareMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}share_minor'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PartnersTable createAlias(String alias) {
    return $PartnersTable(attachedDatabase, alias);
  }
}

class PartnerRow extends DataClass implements Insertable<PartnerRow> {
  final int id;
  final int subscriptionId;
  final String name;
  final int shareMinor;
  final DateTime createdAt;
  const PartnerRow({
    required this.id,
    required this.subscriptionId,
    required this.name,
    required this.shareMinor,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subscription_id'] = Variable<int>(subscriptionId);
    map['name'] = Variable<String>(name);
    map['share_minor'] = Variable<int>(shareMinor);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PartnersCompanion toCompanion(bool nullToAbsent) {
    return PartnersCompanion(
      id: Value(id),
      subscriptionId: Value(subscriptionId),
      name: Value(name),
      shareMinor: Value(shareMinor),
      createdAt: Value(createdAt),
    );
  }

  factory PartnerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerRow(
      id: serializer.fromJson<int>(json['id']),
      subscriptionId: serializer.fromJson<int>(json['subscriptionId']),
      name: serializer.fromJson<String>(json['name']),
      shareMinor: serializer.fromJson<int>(json['shareMinor']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subscriptionId': serializer.toJson<int>(subscriptionId),
      'name': serializer.toJson<String>(name),
      'shareMinor': serializer.toJson<int>(shareMinor),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PartnerRow copyWith({
    int? id,
    int? subscriptionId,
    String? name,
    int? shareMinor,
    DateTime? createdAt,
  }) => PartnerRow(
    id: id ?? this.id,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    name: name ?? this.name,
    shareMinor: shareMinor ?? this.shareMinor,
    createdAt: createdAt ?? this.createdAt,
  );
  PartnerRow copyWithCompanion(PartnersCompanion data) {
    return PartnerRow(
      id: data.id.present ? data.id.value : this.id,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      name: data.name.present ? data.name.value : this.name,
      shareMinor: data.shareMinor.present
          ? data.shareMinor.value
          : this.shareMinor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerRow(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('name: $name, ')
          ..write('shareMinor: $shareMinor, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subscriptionId, name, shareMinor, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerRow &&
          other.id == this.id &&
          other.subscriptionId == this.subscriptionId &&
          other.name == this.name &&
          other.shareMinor == this.shareMinor &&
          other.createdAt == this.createdAt);
}

class PartnersCompanion extends UpdateCompanion<PartnerRow> {
  final Value<int> id;
  final Value<int> subscriptionId;
  final Value<String> name;
  final Value<int> shareMinor;
  final Value<DateTime> createdAt;
  const PartnersCompanion({
    this.id = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.name = const Value.absent(),
    this.shareMinor = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PartnersCompanion.insert({
    this.id = const Value.absent(),
    required int subscriptionId,
    required String name,
    required int shareMinor,
    required DateTime createdAt,
  }) : subscriptionId = Value(subscriptionId),
       name = Value(name),
       shareMinor = Value(shareMinor),
       createdAt = Value(createdAt);
  static Insertable<PartnerRow> custom({
    Expression<int>? id,
    Expression<int>? subscriptionId,
    Expression<String>? name,
    Expression<int>? shareMinor,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (name != null) 'name': name,
      if (shareMinor != null) 'share_minor': shareMinor,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PartnersCompanion copyWith({
    Value<int>? id,
    Value<int>? subscriptionId,
    Value<String>? name,
    Value<int>? shareMinor,
    Value<DateTime>? createdAt,
  }) {
    return PartnersCompanion(
      id: id ?? this.id,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      name: name ?? this.name,
      shareMinor: shareMinor ?? this.shareMinor,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<int>(subscriptionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shareMinor.present) {
      map['share_minor'] = Variable<int>(shareMinor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnersCompanion(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('name: $name, ')
          ..write('shareMinor: $shareMinor, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PartnerPaymentsTable extends PartnerPayments
    with TableInfo<$PartnerPaymentsTable, PartnerPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _partnerIdMeta = const VerificationMeta(
    'partnerId',
  );
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
    'partner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES partners(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _periodDueMeta = const VerificationMeta(
    'periodDue',
  );
  @override
  late final GeneratedColumn<DateTime> periodDue = GeneratedColumn<DateTime>(
    'period_due',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, partnerId, periodDue, paidAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerPaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('partner_id')) {
      context.handle(
        _partnerIdMeta,
        partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('period_due')) {
      context.handle(
        _periodDueMeta,
        periodDue.isAcceptableOrUnknown(data['period_due']!, _periodDueMeta),
      );
    } else if (isInserting) {
      context.missing(_periodDueMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartnerPaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerPaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      partnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}partner_id'],
      )!,
      periodDue: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_due'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
    );
  }

  @override
  $PartnerPaymentsTable createAlias(String alias) {
    return $PartnerPaymentsTable(attachedDatabase, alias);
  }
}

class PartnerPaymentRow extends DataClass
    implements Insertable<PartnerPaymentRow> {
  final int id;
  final int partnerId;
  final DateTime periodDue;
  final DateTime paidAt;
  const PartnerPaymentRow({
    required this.id,
    required this.partnerId,
    required this.periodDue,
    required this.paidAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['partner_id'] = Variable<int>(partnerId);
    map['period_due'] = Variable<DateTime>(periodDue);
    map['paid_at'] = Variable<DateTime>(paidAt);
    return map;
  }

  PartnerPaymentsCompanion toCompanion(bool nullToAbsent) {
    return PartnerPaymentsCompanion(
      id: Value(id),
      partnerId: Value(partnerId),
      periodDue: Value(periodDue),
      paidAt: Value(paidAt),
    );
  }

  factory PartnerPaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerPaymentRow(
      id: serializer.fromJson<int>(json['id']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      periodDue: serializer.fromJson<DateTime>(json['periodDue']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'partnerId': serializer.toJson<int>(partnerId),
      'periodDue': serializer.toJson<DateTime>(periodDue),
      'paidAt': serializer.toJson<DateTime>(paidAt),
    };
  }

  PartnerPaymentRow copyWith({
    int? id,
    int? partnerId,
    DateTime? periodDue,
    DateTime? paidAt,
  }) => PartnerPaymentRow(
    id: id ?? this.id,
    partnerId: partnerId ?? this.partnerId,
    periodDue: periodDue ?? this.periodDue,
    paidAt: paidAt ?? this.paidAt,
  );
  PartnerPaymentRow copyWithCompanion(PartnerPaymentsCompanion data) {
    return PartnerPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      periodDue: data.periodDue.present ? data.periodDue.value : this.periodDue,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPaymentRow(')
          ..write('id: $id, ')
          ..write('partnerId: $partnerId, ')
          ..write('periodDue: $periodDue, ')
          ..write('paidAt: $paidAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, partnerId, periodDue, paidAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerPaymentRow &&
          other.id == this.id &&
          other.partnerId == this.partnerId &&
          other.periodDue == this.periodDue &&
          other.paidAt == this.paidAt);
}

class PartnerPaymentsCompanion extends UpdateCompanion<PartnerPaymentRow> {
  final Value<int> id;
  final Value<int> partnerId;
  final Value<DateTime> periodDue;
  final Value<DateTime> paidAt;
  const PartnerPaymentsCompanion({
    this.id = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.periodDue = const Value.absent(),
    this.paidAt = const Value.absent(),
  });
  PartnerPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int partnerId,
    required DateTime periodDue,
    required DateTime paidAt,
  }) : partnerId = Value(partnerId),
       periodDue = Value(periodDue),
       paidAt = Value(paidAt);
  static Insertable<PartnerPaymentRow> custom({
    Expression<int>? id,
    Expression<int>? partnerId,
    Expression<DateTime>? periodDue,
    Expression<DateTime>? paidAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partnerId != null) 'partner_id': partnerId,
      if (periodDue != null) 'period_due': periodDue,
      if (paidAt != null) 'paid_at': paidAt,
    });
  }

  PartnerPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? partnerId,
    Value<DateTime>? periodDue,
    Value<DateTime>? paidAt,
  }) {
    return PartnerPaymentsCompanion(
      id: id ?? this.id,
      partnerId: partnerId ?? this.partnerId,
      periodDue: periodDue ?? this.periodDue,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (periodDue.present) {
      map['period_due'] = Variable<DateTime>(periodDue.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('partnerId: $partnerId, ')
          ..write('periodDue: $periodDue, ')
          ..write('paidAt: $paidAt')
          ..write(')'))
        .toString();
  }
}

class $FxRatesTable extends FxRates with TableInfo<$FxRatesTable, FxRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FxRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratePerUnitMeta = const VerificationMeta(
    'ratePerUnit',
  );
  @override
  late final GeneratedColumn<double> ratePerUnit = GeneratedColumn<double>(
    'rate_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [currencyCode, ratePerUnit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fx_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<FxRate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('rate_per_unit')) {
      context.handle(
        _ratePerUnitMeta,
        ratePerUnit.isAcceptableOrUnknown(
          data['rate_per_unit']!,
          _ratePerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ratePerUnitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {currencyCode};
  @override
  FxRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FxRate(
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      ratePerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_per_unit'],
      )!,
    );
  }

  @override
  $FxRatesTable createAlias(String alias) {
    return $FxRatesTable(attachedDatabase, alias);
  }
}

class FxRate extends DataClass implements Insertable<FxRate> {
  final String currencyCode;
  final double ratePerUnit;
  const FxRate({required this.currencyCode, required this.ratePerUnit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['currency_code'] = Variable<String>(currencyCode);
    map['rate_per_unit'] = Variable<double>(ratePerUnit);
    return map;
  }

  FxRatesCompanion toCompanion(bool nullToAbsent) {
    return FxRatesCompanion(
      currencyCode: Value(currencyCode),
      ratePerUnit: Value(ratePerUnit),
    );
  }

  factory FxRate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FxRate(
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      ratePerUnit: serializer.fromJson<double>(json['ratePerUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'currencyCode': serializer.toJson<String>(currencyCode),
      'ratePerUnit': serializer.toJson<double>(ratePerUnit),
    };
  }

  FxRate copyWith({String? currencyCode, double? ratePerUnit}) => FxRate(
    currencyCode: currencyCode ?? this.currencyCode,
    ratePerUnit: ratePerUnit ?? this.ratePerUnit,
  );
  FxRate copyWithCompanion(FxRatesCompanion data) {
    return FxRate(
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      ratePerUnit: data.ratePerUnit.present
          ? data.ratePerUnit.value
          : this.ratePerUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FxRate(')
          ..write('currencyCode: $currencyCode, ')
          ..write('ratePerUnit: $ratePerUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(currencyCode, ratePerUnit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FxRate &&
          other.currencyCode == this.currencyCode &&
          other.ratePerUnit == this.ratePerUnit);
}

class FxRatesCompanion extends UpdateCompanion<FxRate> {
  final Value<String> currencyCode;
  final Value<double> ratePerUnit;
  final Value<int> rowid;
  const FxRatesCompanion({
    this.currencyCode = const Value.absent(),
    this.ratePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FxRatesCompanion.insert({
    required String currencyCode,
    required double ratePerUnit,
    this.rowid = const Value.absent(),
  }) : currencyCode = Value(currencyCode),
       ratePerUnit = Value(ratePerUnit);
  static Insertable<FxRate> custom({
    Expression<String>? currencyCode,
    Expression<double>? ratePerUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (currencyCode != null) 'currency_code': currencyCode,
      if (ratePerUnit != null) 'rate_per_unit': ratePerUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FxRatesCompanion copyWith({
    Value<String>? currencyCode,
    Value<double>? ratePerUnit,
    Value<int>? rowid,
  }) {
    return FxRatesCompanion(
      currencyCode: currencyCode ?? this.currencyCode,
      ratePerUnit: ratePerUnit ?? this.ratePerUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (ratePerUnit.present) {
      map['rate_per_unit'] = Variable<double>(ratePerUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FxRatesCompanion(')
          ..write('currencyCode: $currencyCode, ')
          ..write('ratePerUnit: $ratePerUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $PriceChangesTable priceChanges = $PriceChangesTable(this);
  late final $RenewalRecordsTable renewalRecords = $RenewalRecordsTable(this);
  late final $PartnersTable partners = $PartnersTable(this);
  late final $PartnerPaymentsTable partnerPayments = $PartnerPaymentsTable(
    this,
  );
  late final $FxRatesTable fxRates = $FxRatesTable(this);
  late final Index renewalPeriod = Index(
    'renewal_period',
    'CREATE UNIQUE INDEX renewal_period ON renewal_records (subscription_id, due_date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    subscriptions,
    priceChanges,
    renewalRecords,
    partners,
    partnerPayments,
    fxRates,
    renewalPeriod,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subscriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('price_changes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subscriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('renewal_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subscriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('partners', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'partners',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('partner_payments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      required String name,
      required SubCategory category,
      required int priceMinor,
      required String currencyCode,
      required String cycle,
      required DateTime firstBillingDate,
      required SubStatus status,
      Value<String> paymentMethod,
      Value<String> notes,
      Value<int?> colorValue,
      Value<String?> iconKey,
      Value<String?> emoji,
      Value<String?> imagePath,
      Value<bool> isTrial,
      Value<DateTime?> statusChangedAt,
      Value<String> remindDaysBefore,
      Value<bool> remindSameDay,
      Value<bool> remindersEnabled,
      required DateTime createdAt,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<SubCategory> category,
      Value<int> priceMinor,
      Value<String> currencyCode,
      Value<String> cycle,
      Value<DateTime> firstBillingDate,
      Value<SubStatus> status,
      Value<String> paymentMethod,
      Value<String> notes,
      Value<int?> colorValue,
      Value<String?> iconKey,
      Value<String?> emoji,
      Value<String?> imagePath,
      Value<bool> isTrial,
      Value<DateTime?> statusChangedAt,
      Value<String> remindDaysBefore,
      Value<bool> remindSameDay,
      Value<bool> remindersEnabled,
      Value<DateTime> createdAt,
    });

final class $$SubscriptionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PriceChangesTable, List<PriceChangeRow>>
  _priceChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceChanges,
    aliasName: $_aliasNameGenerator(
      db.subscriptions.id,
      db.priceChanges.subscriptionId,
    ),
  );

  $$PriceChangesTableProcessedTableManager get priceChangesRefs {
    final manager = $$PriceChangesTableTableManager(
      $_db,
      $_db.priceChanges,
    ).filter((f) => f.subscriptionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RenewalRecordsTable, List<RenewalRecordRow>>
  _renewalRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.renewalRecords,
    aliasName: $_aliasNameGenerator(
      db.subscriptions.id,
      db.renewalRecords.subscriptionId,
    ),
  );

  $$RenewalRecordsTableProcessedTableManager get renewalRecordsRefs {
    final manager = $$RenewalRecordsTableTableManager(
      $_db,
      $_db.renewalRecords,
    ).filter((f) => f.subscriptionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_renewalRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartnersTable, List<PartnerRow>>
  _partnersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.partners,
    aliasName: $_aliasNameGenerator(
      db.subscriptions.id,
      db.partners.subscriptionId,
    ),
  );

  $$PartnersTableProcessedTableManager get partnersRefs {
    final manager = $$PartnersTableTableManager(
      $_db,
      $_db.partners,
    ).filter((f) => f.subscriptionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_partnersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubCategory, SubCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstBillingDate => $composableBuilder(
    column: $table.firstBillingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubStatus, SubStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTrial => $composableBuilder(
    column: $table.isTrial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindSameDay => $composableBuilder(
    column: $table.remindSameDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> priceChangesRefs(
    Expression<bool> Function($$PriceChangesTableFilterComposer f) f,
  ) {
    final $$PriceChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceChangesTableFilterComposer(
            $db: $db,
            $table: $db.priceChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> renewalRecordsRefs(
    Expression<bool> Function($$RenewalRecordsTableFilterComposer f) f,
  ) {
    final $$RenewalRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.renewalRecords,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RenewalRecordsTableFilterComposer(
            $db: $db,
            $table: $db.renewalRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partnersRefs(
    Expression<bool> Function($$PartnersTableFilterComposer f) f,
  ) {
    final $$PartnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partners,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnersTableFilterComposer(
            $db: $db,
            $table: $db.partners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstBillingDate => $composableBuilder(
    column: $table.firstBillingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTrial => $composableBuilder(
    column: $table.isTrial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindSameDay => $composableBuilder(
    column: $table.remindSameDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SubCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<DateTime> get firstBillingDate => $composableBuilder(
    column: $table.firstBillingDate,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SubStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isTrial =>
      $composableBuilder(column: $table.isTrial, builder: (column) => column);

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindSameDay => $composableBuilder(
    column: $table.remindSameDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> priceChangesRefs<T extends Object>(
    Expression<T> Function($$PriceChangesTableAnnotationComposer a) f,
  ) {
    final $$PriceChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.priceChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> renewalRecordsRefs<T extends Object>(
    Expression<T> Function($$RenewalRecordsTableAnnotationComposer a) f,
  ) {
    final $$RenewalRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.renewalRecords,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RenewalRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.renewalRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> partnersRefs<T extends Object>(
    Expression<T> Function($$PartnersTableAnnotationComposer a) f,
  ) {
    final $$PartnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partners,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnersTableAnnotationComposer(
            $db: $db,
            $table: $db.partners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          SubscriptionRow,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (SubscriptionRow, $$SubscriptionsTableReferences),
          SubscriptionRow,
          PrefetchHooks Function({
            bool priceChangesRefs,
            bool renewalRecordsRefs,
            bool partnersRefs,
          })
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<SubCategory> category = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> cycle = const Value.absent(),
                Value<DateTime> firstBillingDate = const Value.absent(),
                Value<SubStatus> status = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isTrial = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<String> remindDaysBefore = const Value.absent(),
                Value<bool> remindSameDay = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                name: name,
                category: category,
                priceMinor: priceMinor,
                currencyCode: currencyCode,
                cycle: cycle,
                firstBillingDate: firstBillingDate,
                status: status,
                paymentMethod: paymentMethod,
                notes: notes,
                colorValue: colorValue,
                iconKey: iconKey,
                emoji: emoji,
                imagePath: imagePath,
                isTrial: isTrial,
                statusChangedAt: statusChangedAt,
                remindDaysBefore: remindDaysBefore,
                remindSameDay: remindSameDay,
                remindersEnabled: remindersEnabled,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required SubCategory category,
                required int priceMinor,
                required String currencyCode,
                required String cycle,
                required DateTime firstBillingDate,
                required SubStatus status,
                Value<String> paymentMethod = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isTrial = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<String> remindDaysBefore = const Value.absent(),
                Value<bool> remindSameDay = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                required DateTime createdAt,
              }) => SubscriptionsCompanion.insert(
                id: id,
                name: name,
                category: category,
                priceMinor: priceMinor,
                currencyCode: currencyCode,
                cycle: cycle,
                firstBillingDate: firstBillingDate,
                status: status,
                paymentMethod: paymentMethod,
                notes: notes,
                colorValue: colorValue,
                iconKey: iconKey,
                emoji: emoji,
                imagePath: imagePath,
                isTrial: isTrial,
                statusChangedAt: statusChangedAt,
                remindDaysBefore: remindDaysBefore,
                remindSameDay: remindSameDay,
                remindersEnabled: remindersEnabled,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SubscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                priceChangesRefs = false,
                renewalRecordsRefs = false,
                partnersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceChangesRefs) db.priceChanges,
                    if (renewalRecordsRefs) db.renewalRecords,
                    if (partnersRefs) db.partners,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceChangesRefs)
                        await $_getPrefetchedData<
                          SubscriptionRow,
                          $SubscriptionsTable,
                          PriceChangeRow
                        >(
                          currentTable: table,
                          referencedTable: $$SubscriptionsTableReferences
                              ._priceChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubscriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceChangesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.subscriptionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (renewalRecordsRefs)
                        await $_getPrefetchedData<
                          SubscriptionRow,
                          $SubscriptionsTable,
                          RenewalRecordRow
                        >(
                          currentTable: table,
                          referencedTable: $$SubscriptionsTableReferences
                              ._renewalRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubscriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).renewalRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.subscriptionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (partnersRefs)
                        await $_getPrefetchedData<
                          SubscriptionRow,
                          $SubscriptionsTable,
                          PartnerRow
                        >(
                          currentTable: table,
                          referencedTable: $$SubscriptionsTableReferences
                              ._partnersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubscriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).partnersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.subscriptionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      SubscriptionRow,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (SubscriptionRow, $$SubscriptionsTableReferences),
      SubscriptionRow,
      PrefetchHooks Function({
        bool priceChangesRefs,
        bool renewalRecordsRefs,
        bool partnersRefs,
      })
    >;
typedef $$PriceChangesTableCreateCompanionBuilder =
    PriceChangesCompanion Function({
      Value<int> id,
      required int subscriptionId,
      required int oldPriceMinor,
      required int newPriceMinor,
      required DateTime changedAt,
    });
typedef $$PriceChangesTableUpdateCompanionBuilder =
    PriceChangesCompanion Function({
      Value<int> id,
      Value<int> subscriptionId,
      Value<int> oldPriceMinor,
      Value<int> newPriceMinor,
      Value<DateTime> changedAt,
    });

final class $$PriceChangesTableReferences
    extends BaseReferences<_$AppDatabase, $PriceChangesTable, PriceChangeRow> {
  $$PriceChangesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SubscriptionsTable _subscriptionIdTable(_$AppDatabase db) =>
      db.subscriptions.createAlias(
        $_aliasNameGenerator(
          db.priceChanges.subscriptionId,
          db.subscriptions.id,
        ),
      );

  $$SubscriptionsTableProcessedTableManager get subscriptionId {
    final $_column = $_itemColumn<int>('subscription_id')!;

    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subscriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceChangesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oldPriceMinor => $composableBuilder(
    column: $table.oldPriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPriceMinor => $composableBuilder(
    column: $table.newPriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SubscriptionsTableFilterComposer get subscriptionId {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oldPriceMinor => $composableBuilder(
    column: $table.oldPriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPriceMinor => $composableBuilder(
    column: $table.newPriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubscriptionsTableOrderingComposer get subscriptionId {
    final $$SubscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get oldPriceMinor => $composableBuilder(
    column: $table.oldPriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newPriceMinor => $composableBuilder(
    column: $table.newPriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  $$SubscriptionsTableAnnotationComposer get subscriptionId {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceChangesTable,
          PriceChangeRow,
          $$PriceChangesTableFilterComposer,
          $$PriceChangesTableOrderingComposer,
          $$PriceChangesTableAnnotationComposer,
          $$PriceChangesTableCreateCompanionBuilder,
          $$PriceChangesTableUpdateCompanionBuilder,
          (PriceChangeRow, $$PriceChangesTableReferences),
          PriceChangeRow,
          PrefetchHooks Function({bool subscriptionId})
        > {
  $$PriceChangesTableTableManager(_$AppDatabase db, $PriceChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> subscriptionId = const Value.absent(),
                Value<int> oldPriceMinor = const Value.absent(),
                Value<int> newPriceMinor = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
              }) => PriceChangesCompanion(
                id: id,
                subscriptionId: subscriptionId,
                oldPriceMinor: oldPriceMinor,
                newPriceMinor: newPriceMinor,
                changedAt: changedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int subscriptionId,
                required int oldPriceMinor,
                required int newPriceMinor,
                required DateTime changedAt,
              }) => PriceChangesCompanion.insert(
                id: id,
                subscriptionId: subscriptionId,
                oldPriceMinor: oldPriceMinor,
                newPriceMinor: newPriceMinor,
                changedAt: changedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PriceChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({subscriptionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (subscriptionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.subscriptionId,
                                referencedTable: $$PriceChangesTableReferences
                                    ._subscriptionIdTable(db),
                                referencedColumn: $$PriceChangesTableReferences
                                    ._subscriptionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PriceChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceChangesTable,
      PriceChangeRow,
      $$PriceChangesTableFilterComposer,
      $$PriceChangesTableOrderingComposer,
      $$PriceChangesTableAnnotationComposer,
      $$PriceChangesTableCreateCompanionBuilder,
      $$PriceChangesTableUpdateCompanionBuilder,
      (PriceChangeRow, $$PriceChangesTableReferences),
      PriceChangeRow,
      PrefetchHooks Function({bool subscriptionId})
    >;
typedef $$RenewalRecordsTableCreateCompanionBuilder =
    RenewalRecordsCompanion Function({
      Value<int> id,
      required int subscriptionId,
      required DateTime dueDate,
      required RenewalOutcome outcome,
      required int amountMinor,
      required String currencyCode,
      required DateTime recordedAt,
    });
typedef $$RenewalRecordsTableUpdateCompanionBuilder =
    RenewalRecordsCompanion Function({
      Value<int> id,
      Value<int> subscriptionId,
      Value<DateTime> dueDate,
      Value<RenewalOutcome> outcome,
      Value<int> amountMinor,
      Value<String> currencyCode,
      Value<DateTime> recordedAt,
    });

final class $$RenewalRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $RenewalRecordsTable, RenewalRecordRow> {
  $$RenewalRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SubscriptionsTable _subscriptionIdTable(_$AppDatabase db) =>
      db.subscriptions.createAlias(
        $_aliasNameGenerator(
          db.renewalRecords.subscriptionId,
          db.subscriptions.id,
        ),
      );

  $$SubscriptionsTableProcessedTableManager get subscriptionId {
    final $_column = $_itemColumn<int>('subscription_id')!;

    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subscriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RenewalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $RenewalRecordsTable> {
  $$RenewalRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RenewalOutcome, RenewalOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SubscriptionsTableFilterComposer get subscriptionId {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RenewalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $RenewalRecordsTable> {
  $$RenewalRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubscriptionsTableOrderingComposer get subscriptionId {
    final $$SubscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RenewalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RenewalRecordsTable> {
  $$RenewalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RenewalOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$SubscriptionsTableAnnotationComposer get subscriptionId {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RenewalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RenewalRecordsTable,
          RenewalRecordRow,
          $$RenewalRecordsTableFilterComposer,
          $$RenewalRecordsTableOrderingComposer,
          $$RenewalRecordsTableAnnotationComposer,
          $$RenewalRecordsTableCreateCompanionBuilder,
          $$RenewalRecordsTableUpdateCompanionBuilder,
          (RenewalRecordRow, $$RenewalRecordsTableReferences),
          RenewalRecordRow,
          PrefetchHooks Function({bool subscriptionId})
        > {
  $$RenewalRecordsTableTableManager(
    _$AppDatabase db,
    $RenewalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RenewalRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RenewalRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RenewalRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> subscriptionId = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<RenewalOutcome> outcome = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => RenewalRecordsCompanion(
                id: id,
                subscriptionId: subscriptionId,
                dueDate: dueDate,
                outcome: outcome,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int subscriptionId,
                required DateTime dueDate,
                required RenewalOutcome outcome,
                required int amountMinor,
                required String currencyCode,
                required DateTime recordedAt,
              }) => RenewalRecordsCompanion.insert(
                id: id,
                subscriptionId: subscriptionId,
                dueDate: dueDate,
                outcome: outcome,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RenewalRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({subscriptionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (subscriptionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.subscriptionId,
                                referencedTable: $$RenewalRecordsTableReferences
                                    ._subscriptionIdTable(db),
                                referencedColumn:
                                    $$RenewalRecordsTableReferences
                                        ._subscriptionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RenewalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RenewalRecordsTable,
      RenewalRecordRow,
      $$RenewalRecordsTableFilterComposer,
      $$RenewalRecordsTableOrderingComposer,
      $$RenewalRecordsTableAnnotationComposer,
      $$RenewalRecordsTableCreateCompanionBuilder,
      $$RenewalRecordsTableUpdateCompanionBuilder,
      (RenewalRecordRow, $$RenewalRecordsTableReferences),
      RenewalRecordRow,
      PrefetchHooks Function({bool subscriptionId})
    >;
typedef $$PartnersTableCreateCompanionBuilder =
    PartnersCompanion Function({
      Value<int> id,
      required int subscriptionId,
      required String name,
      required int shareMinor,
      required DateTime createdAt,
    });
typedef $$PartnersTableUpdateCompanionBuilder =
    PartnersCompanion Function({
      Value<int> id,
      Value<int> subscriptionId,
      Value<String> name,
      Value<int> shareMinor,
      Value<DateTime> createdAt,
    });

final class $$PartnersTableReferences
    extends BaseReferences<_$AppDatabase, $PartnersTable, PartnerRow> {
  $$PartnersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SubscriptionsTable _subscriptionIdTable(_$AppDatabase db) =>
      db.subscriptions.createAlias(
        $_aliasNameGenerator(db.partners.subscriptionId, db.subscriptions.id),
      );

  $$SubscriptionsTableProcessedTableManager get subscriptionId {
    final $_column = $_itemColumn<int>('subscription_id')!;

    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subscriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PartnerPaymentsTable, List<PartnerPaymentRow>>
  _partnerPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.partnerPayments,
    aliasName: $_aliasNameGenerator(
      db.partners.id,
      db.partnerPayments.partnerId,
    ),
  );

  $$PartnerPaymentsTableProcessedTableManager get partnerPaymentsRefs {
    final manager = $$PartnerPaymentsTableTableManager(
      $_db,
      $_db.partnerPayments,
    ).filter((f) => f.partnerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _partnerPaymentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PartnersTableFilterComposer
    extends Composer<_$AppDatabase, $PartnersTable> {
  $$PartnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shareMinor => $composableBuilder(
    column: $table.shareMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SubscriptionsTableFilterComposer get subscriptionId {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> partnerPaymentsRefs(
    Expression<bool> Function($$PartnerPaymentsTableFilterComposer f) f,
  ) {
    final $$PartnerPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partnerPayments,
      getReferencedColumn: (t) => t.partnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnerPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.partnerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartnersTableOrderingComposer
    extends Composer<_$AppDatabase, $PartnersTable> {
  $$PartnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shareMinor => $composableBuilder(
    column: $table.shareMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubscriptionsTableOrderingComposer get subscriptionId {
    final $$SubscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartnersTable> {
  $$PartnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get shareMinor => $composableBuilder(
    column: $table.shareMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SubscriptionsTableAnnotationComposer get subscriptionId {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> partnerPaymentsRefs<T extends Object>(
    Expression<T> Function($$PartnerPaymentsTableAnnotationComposer a) f,
  ) {
    final $$PartnerPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partnerPayments,
      getReferencedColumn: (t) => t.partnerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnerPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.partnerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartnersTable,
          PartnerRow,
          $$PartnersTableFilterComposer,
          $$PartnersTableOrderingComposer,
          $$PartnersTableAnnotationComposer,
          $$PartnersTableCreateCompanionBuilder,
          $$PartnersTableUpdateCompanionBuilder,
          (PartnerRow, $$PartnersTableReferences),
          PartnerRow,
          PrefetchHooks Function({
            bool subscriptionId,
            bool partnerPaymentsRefs,
          })
        > {
  $$PartnersTableTableManager(_$AppDatabase db, $PartnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> subscriptionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> shareMinor = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PartnersCompanion(
                id: id,
                subscriptionId: subscriptionId,
                name: name,
                shareMinor: shareMinor,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int subscriptionId,
                required String name,
                required int shareMinor,
                required DateTime createdAt,
              }) => PartnersCompanion.insert(
                id: id,
                subscriptionId: subscriptionId,
                name: name,
                shareMinor: shareMinor,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PartnersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({subscriptionId = false, partnerPaymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (partnerPaymentsRefs) db.partnerPayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (subscriptionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subscriptionId,
                                    referencedTable: $$PartnersTableReferences
                                        ._subscriptionIdTable(db),
                                    referencedColumn: $$PartnersTableReferences
                                        ._subscriptionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (partnerPaymentsRefs)
                        await $_getPrefetchedData<
                          PartnerRow,
                          $PartnersTable,
                          PartnerPaymentRow
                        >(
                          currentTable: table,
                          referencedTable: $$PartnersTableReferences
                              ._partnerPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PartnersTableReferences(
                                db,
                                table,
                                p0,
                              ).partnerPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.partnerId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PartnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartnersTable,
      PartnerRow,
      $$PartnersTableFilterComposer,
      $$PartnersTableOrderingComposer,
      $$PartnersTableAnnotationComposer,
      $$PartnersTableCreateCompanionBuilder,
      $$PartnersTableUpdateCompanionBuilder,
      (PartnerRow, $$PartnersTableReferences),
      PartnerRow,
      PrefetchHooks Function({bool subscriptionId, bool partnerPaymentsRefs})
    >;
typedef $$PartnerPaymentsTableCreateCompanionBuilder =
    PartnerPaymentsCompanion Function({
      Value<int> id,
      required int partnerId,
      required DateTime periodDue,
      required DateTime paidAt,
    });
typedef $$PartnerPaymentsTableUpdateCompanionBuilder =
    PartnerPaymentsCompanion Function({
      Value<int> id,
      Value<int> partnerId,
      Value<DateTime> periodDue,
      Value<DateTime> paidAt,
    });

final class $$PartnerPaymentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PartnerPaymentsTable,
          PartnerPaymentRow
        > {
  $$PartnerPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PartnersTable _partnerIdTable(_$AppDatabase db) =>
      db.partners.createAlias(
        $_aliasNameGenerator(db.partnerPayments.partnerId, db.partners.id),
      );

  $$PartnersTableProcessedTableManager get partnerId {
    final $_column = $_itemColumn<int>('partner_id')!;

    final manager = $$PartnersTableTableManager(
      $_db,
      $_db.partners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partnerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PartnerPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PartnerPaymentsTable> {
  $$PartnerPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodDue => $composableBuilder(
    column: $table.periodDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PartnersTableFilterComposer get partnerId {
    final $$PartnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partnerId,
      referencedTable: $db.partners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnersTableFilterComposer(
            $db: $db,
            $table: $db.partners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnerPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PartnerPaymentsTable> {
  $$PartnerPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodDue => $composableBuilder(
    column: $table.periodDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PartnersTableOrderingComposer get partnerId {
    final $$PartnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partnerId,
      referencedTable: $db.partners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnersTableOrderingComposer(
            $db: $db,
            $table: $db.partners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnerPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartnerPaymentsTable> {
  $$PartnerPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get periodDue =>
      $composableBuilder(column: $table.periodDue, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  $$PartnersTableAnnotationComposer get partnerId {
    final $$PartnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partnerId,
      referencedTable: $db.partners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnersTableAnnotationComposer(
            $db: $db,
            $table: $db.partners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnerPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartnerPaymentsTable,
          PartnerPaymentRow,
          $$PartnerPaymentsTableFilterComposer,
          $$PartnerPaymentsTableOrderingComposer,
          $$PartnerPaymentsTableAnnotationComposer,
          $$PartnerPaymentsTableCreateCompanionBuilder,
          $$PartnerPaymentsTableUpdateCompanionBuilder,
          (PartnerPaymentRow, $$PartnerPaymentsTableReferences),
          PartnerPaymentRow,
          PrefetchHooks Function({bool partnerId})
        > {
  $$PartnerPaymentsTableTableManager(
    _$AppDatabase db,
    $PartnerPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnerPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> partnerId = const Value.absent(),
                Value<DateTime> periodDue = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
              }) => PartnerPaymentsCompanion(
                id: id,
                partnerId: partnerId,
                periodDue: periodDue,
                paidAt: paidAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int partnerId,
                required DateTime periodDue,
                required DateTime paidAt,
              }) => PartnerPaymentsCompanion.insert(
                id: id,
                partnerId: partnerId,
                periodDue: periodDue,
                paidAt: paidAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PartnerPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({partnerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (partnerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.partnerId,
                                referencedTable:
                                    $$PartnerPaymentsTableReferences
                                        ._partnerIdTable(db),
                                referencedColumn:
                                    $$PartnerPaymentsTableReferences
                                        ._partnerIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PartnerPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartnerPaymentsTable,
      PartnerPaymentRow,
      $$PartnerPaymentsTableFilterComposer,
      $$PartnerPaymentsTableOrderingComposer,
      $$PartnerPaymentsTableAnnotationComposer,
      $$PartnerPaymentsTableCreateCompanionBuilder,
      $$PartnerPaymentsTableUpdateCompanionBuilder,
      (PartnerPaymentRow, $$PartnerPaymentsTableReferences),
      PartnerPaymentRow,
      PrefetchHooks Function({bool partnerId})
    >;
typedef $$FxRatesTableCreateCompanionBuilder =
    FxRatesCompanion Function({
      required String currencyCode,
      required double ratePerUnit,
      Value<int> rowid,
    });
typedef $$FxRatesTableUpdateCompanionBuilder =
    FxRatesCompanion Function({
      Value<String> currencyCode,
      Value<double> ratePerUnit,
      Value<int> rowid,
    });

class $$FxRatesTableFilterComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratePerUnit => $composableBuilder(
    column: $table.ratePerUnit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FxRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratePerUnit => $composableBuilder(
    column: $table.ratePerUnit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FxRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ratePerUnit => $composableBuilder(
    column: $table.ratePerUnit,
    builder: (column) => column,
  );
}

class $$FxRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FxRatesTable,
          FxRate,
          $$FxRatesTableFilterComposer,
          $$FxRatesTableOrderingComposer,
          $$FxRatesTableAnnotationComposer,
          $$FxRatesTableCreateCompanionBuilder,
          $$FxRatesTableUpdateCompanionBuilder,
          (FxRate, BaseReferences<_$AppDatabase, $FxRatesTable, FxRate>),
          FxRate,
          PrefetchHooks Function()
        > {
  $$FxRatesTableTableManager(_$AppDatabase db, $FxRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FxRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FxRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FxRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> currencyCode = const Value.absent(),
                Value<double> ratePerUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FxRatesCompanion(
                currencyCode: currencyCode,
                ratePerUnit: ratePerUnit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String currencyCode,
                required double ratePerUnit,
                Value<int> rowid = const Value.absent(),
              }) => FxRatesCompanion.insert(
                currencyCode: currencyCode,
                ratePerUnit: ratePerUnit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FxRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FxRatesTable,
      FxRate,
      $$FxRatesTableFilterComposer,
      $$FxRatesTableOrderingComposer,
      $$FxRatesTableAnnotationComposer,
      $$FxRatesTableCreateCompanionBuilder,
      $$FxRatesTableUpdateCompanionBuilder,
      (FxRate, BaseReferences<_$AppDatabase, $FxRatesTable, FxRate>),
      FxRate,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$PriceChangesTableTableManager get priceChanges =>
      $$PriceChangesTableTableManager(_db, _db.priceChanges);
  $$RenewalRecordsTableTableManager get renewalRecords =>
      $$RenewalRecordsTableTableManager(_db, _db.renewalRecords);
  $$PartnersTableTableManager get partners =>
      $$PartnersTableTableManager(_db, _db.partners);
  $$PartnerPaymentsTableTableManager get partnerPayments =>
      $$PartnerPaymentsTableTableManager(_db, _db.partnerPayments);
  $$FxRatesTableTableManager get fxRates =>
      $$FxRatesTableTableManager(_db, _db.fxRates);
}
