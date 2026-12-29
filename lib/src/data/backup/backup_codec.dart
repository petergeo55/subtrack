import 'dart:convert';

import '../../domain/logic/reminder_planner.dart';
import '../../domain/models/billing_cycle.dart';
import '../../domain/models/subscription.dart';
import '../repositories/settings_repository.dart';

/// Serializes app data to/from the Subtrack backup format.
///
/// Format is versioned JSON so future schema changes stay importable.
/// CSV export is one-way (spreadsheets), not used for restore.
class BackupCodec {
  const BackupCodec._();

  /// v2 added `partners` + `partnerPayments`. v1 files import fine (the
  /// arrays just default to empty).
  static const formatVersion = 2;

  // ---------------------------------------------------------------- JSON --

  static String encodeJson({
    required List<Subscription> subscriptions,
    required List<PriceChange> priceChanges,
    required List<RenewalRecord> renewals,
    List<Partner> partners = const [],
    List<PartnerPayment> partnerPayments = const [],
    required Map<String, Object?> settings,
    DateTime? exportedAt,
  }) {
    // Old databases can hold rows whose parent is gone. They are invisible in
    // the app and restore rejects them, so they must not block a backup.
    final subIds = subscriptions.map((s) => s.id).toSet();
    final keptPartners = partners.where(
      (p) => subIds.contains(p.subscriptionId),
    );
    final partnerIds = keptPartners.map((p) => p.id).toSet();
    final doc = <String, Object?>{
      'app': 'Subtrack',
      'version': formatVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'settings': settings,
      'subscriptions': [
        for (final s in subscriptions)
          {
            'id': s.id,
            'name': s.name,
            'category': s.category.name,
            'priceMinor': s.priceMinor,
            'currency': s.currencyCode,
            'cycle': s.cycle.encode(),
            'firstBillingDate': _date(s.firstBillingDate),
            'status': s.status.name,
            'paymentMethod': s.paymentMethod,
            'notes': s.notes,
            'color': s.colorValue,
            'iconKey': s.iconKey,
            // Note: custom images (imagePath) are device files and are not
            // embedded in backups; the emoji identity survives restore.
            'emoji': s.emoji,
            'isTrial': s.isTrial,
            'statusChangedAt': s.statusChangedAt?.toIso8601String(),
            'remindDaysBefore': s.remindDaysBefore,
            'remindSameDay': s.remindSameDay,
            'remindersEnabled': s.remindersEnabled,
            'createdAt': s.createdAt.toIso8601String(),
          },
      ],
      'priceChanges': [
        for (final p in priceChanges)
          if (subIds.contains(p.subscriptionId)) {
            'subscriptionId': p.subscriptionId,
            'oldPriceMinor': p.oldPriceMinor,
            'newPriceMinor': p.newPriceMinor,
            'changedAt': p.changedAt.toIso8601String(),
          },
      ],
      'renewals': [
        for (final r in renewals)
          if (subIds.contains(r.subscriptionId)) {
            'subscriptionId': r.subscriptionId,
            'dueDate': _date(r.dueDate),
            'outcome': r.outcome.name,
            'amountMinor': r.amountMinor,
            'currency': r.currencyCode,
            'recordedAt': r.recordedAt.toIso8601String(),
          },
      ],
      'partners': [
        for (final p in keptPartners)
          {
            'id': p.id,
            'subscriptionId': p.subscriptionId,
            'name': p.name,
            'shareMinor': p.shareMinor,
            'createdAt': p.createdAt.toIso8601String(),
          },
      ],
      'partnerPayments': [
        for (final pay in partnerPayments)
          if (partnerIds.contains(pay.partnerId)) {
            'partnerId': pay.partnerId,
            'periodDue': _date(pay.periodDue),
            'paidAt': pay.paidAt.toIso8601String(),
          },
      ],
    };
    // Refuse to share an unrestorable file. Never truncate notes or history.
    _int(
      settings['monthlyBudgetMinor'],
      'monthlyBudgetMinor',
      max: AppSettings.maxBudgetMinor,
    );
    _decodeDocument(doc);
    final raw = const JsonEncoder.withIndent('  ').convert(doc);
    if (utf8.encode(raw).length > maxFileBytes) {
      throw const BackupFormatException('Backup file is too large.');
    }
    return raw;
  }

  /// Hard limits. A backup file is untrusted input — someone can hand the user
  /// a crafted "backup" to import. Every bound below turns a crash, a hang or
  /// a nonsense total into a clean [BackupFormatException].
  static const _maxRows = 20000;
  static const maxTextLength = 2000;

  /// Upper bound on the raw file, checked by the caller BEFORE the file is
  /// read into memory. 20k rows of JSON is comfortably under this; anything
  /// larger is refused instead of OOM-ing on readAsString/jsonDecode.
  static const maxFileBytes = 32 * 1024 * 1024;

  /// Seven whole digits and two fractional digits, as in the price form.
  static const maxPriceMinor = 999999999;
  static final _minDate = DateTime.utc(1970);
  static final _maxDate = DateTime.utc(2100);

  static BackupData decodeJson(String raw) {
    final Object? parsed;
    try {
      parsed = jsonDecode(raw);
    } on FormatException {
      throw const BackupFormatException('File is not valid JSON.');
    }
    return _decodeDocument(parsed);
  }

  static BackupData _decodeDocument(Object? parsed) {
    // 'SubTracker' accepted for backups exported before the app was renamed.
    if (parsed is! Map<String, Object?> ||
        (parsed['app'] != 'Subtrack' && parsed['app'] != 'SubTracker')) {
      throw const BackupFormatException('Not a Subtrack backup file.');
    }
    final version = parsed['version'];
    if (version is! int || version < 1 || version > formatVersion) {
      throw BackupFormatException('Unsupported backup version: $version.');
    }

    if (parsed['subscriptions'] is! List) {
      throw const BackupFormatException('Missing subscriptions.');
    }
    final subs = <Subscription>[];
    for (final m in _rows(parsed['subscriptions'])) {
      subs.add(
        Subscription(
          id: _int(m['id'], 'id', min: 0),
          name: _name(m['name']),
          category:
              SubCategory.values.asNameMap()[m['category']] ??
              SubCategory.other,
          priceMinor: _int(
            m['priceMinor'],
            'priceMinor',
            min: 0,
            max: maxPriceMinor,
          ),
          currencyCode: _currency(m['currency']),
          cycle: _cycle(m['cycle']),
          firstBillingDate: _date2(m['firstBillingDate'], 'firstBillingDate'),
          status: SubStatus.values.asNameMap()[m['status']] ?? SubStatus.active,
          paymentMethod: _text(m['paymentMethod'], 'paymentMethod'),
          notes: _text(m['notes'], 'notes'),
          colorValue: _nullableInt(m['color'], 'color'),
          iconKey: _nullableText(m['iconKey'], 'iconKey'),
          emoji: _nullableText(m['emoji'], 'emoji'),
          isTrial: _bool(m['isTrial'], false),
          statusChangedAt: _optionalDate(m['statusChangedAt']),
          remindDaysBefore: _reminderDays(m['remindDaysBefore']),
          remindSameDay: _bool(m['remindSameDay'], true),
          remindersEnabled: _bool(m['remindersEnabled'], true),
          createdAt: _optionalDate(m['createdAt']) ?? DateTime.now(),
        ),
      );
    }

    final changes = <PriceChange>[];
    for (final m in _rows(parsed['priceChanges'])) {
      changes.add(
        PriceChange(
          subscriptionId: _int(m['subscriptionId'], 'subscriptionId', min: 0),
          oldPriceMinor: _int(
            m['oldPriceMinor'],
            'oldPriceMinor',
            min: 0,
            max: maxPriceMinor,
          ),
          newPriceMinor: _int(
            m['newPriceMinor'],
            'newPriceMinor',
            min: 0,
            max: maxPriceMinor,
          ),
          changedAt: _date2(m['changedAt'], 'changedAt'),
        ),
      );
    }

    final renewals = <RenewalRecord>[];
    for (final m in _rows(parsed['renewals'])) {
      renewals.add(
        RenewalRecord(
          subscriptionId: _int(m['subscriptionId'], 'subscriptionId', min: 0),
          dueDate: _date2(m['dueDate'], 'dueDate'),
          outcome:
              RenewalOutcome.values.asNameMap()[m['outcome']] ??
              RenewalOutcome.paid,
          amountMinor: _int(
            m['amountMinor'],
            'amountMinor',
            min: 0,
            max: maxPriceMinor,
          ),
          currencyCode: _currency(m['currency']),
          recordedAt: _optionalDate(m['recordedAt']) ?? DateTime.now(),
        ),
      );
    }

    final partners = <Partner>[];
    for (final m in _rows(parsed['partners'])) {
      partners.add(
        Partner(
          id: _int(m['id'], 'id', min: 0),
          subscriptionId: _int(m['subscriptionId'], 'subscriptionId', min: 0),
          name: _partnerName(m['name']),
          shareMinor: _int(
            m['shareMinor'],
            'shareMinor',
            min: 0,
            max: maxPriceMinor,
          ),
          createdAt: _optionalDate(m['createdAt']) ?? DateTime.now(),
        ),
      );
    }

    final partnerPayments = <PartnerPayment>[];
    for (final m in _rows(parsed['partnerPayments'])) {
      partnerPayments.add(
        PartnerPayment(
          partnerId: _int(m['partnerId'], 'partnerId', min: 0),
          periodDue: _date2(m['periodDue'], 'periodDue'),
          paidAt: _optionalDate(m['paidAt']) ?? DateTime.now(),
        ),
      );
    }

    // replaceAll remaps IDs. Reject ambiguous or missing parents before
    // offering to replace the current data, so no history disappears.
    final subIds = subs.map((s) => s.id).toSet();
    final partnerIds = partners.map((p) => p.id).toSet();
    if (subIds.length != subs.length ||
        partnerIds.length != partners.length ||
        changes.any((p) => !subIds.contains(p.subscriptionId)) ||
        renewals.any((r) => !subIds.contains(r.subscriptionId)) ||
        partners.any((p) => !subIds.contains(p.subscriptionId)) ||
        partnerPayments.any((p) => !partnerIds.contains(p.partnerId))) {
      throw const BackupFormatException('Invalid backup references.');
    }

    final settings = parsed['settings'];
    return BackupData(
      subscriptions: subs,
      priceChanges: changes,
      renewals: renewals,
      partners: partners,
      partnerPayments: partnerPayments,
      settings: settings is Map
          ? Map<String, Object?>.from(settings)
          : const {},
    );
  }

  // ------------------------------------------------------ input validators --

  static Iterable<Map<String, Object?>> _rows(Object? value) sync* {
    if (value == null) return;
    if (value is! List) {
      throw const BackupFormatException('Malformed backup: expected a list.');
    }
    if (value.length > _maxRows) {
      throw const BackupFormatException('Backup file is too large.');
    }
    for (final item in value) {
      if (item is! Map) {
        throw const BackupFormatException('Malformed backup entry.');
      }
      yield Map<String, Object?>.from(item);
    }
  }

  static int _int(Object? v, String field, {int min = 0, int? max}) {
    if (v == null) return min;
    if (v is! int) throw BackupFormatException('Invalid $field.');
    if (v < min || (max != null && v > max)) {
      throw BackupFormatException('$field out of range.');
    }
    return v;
  }

  static int? _nullableInt(Object? v, String field) {
    if (v == null) return null;
    if (v is! int) throw BackupFormatException('Invalid $field.');
    return v;
  }

  static bool _bool(Object? v, bool fallback) {
    if (v == null) return fallback;
    if (v is! bool) throw const BackupFormatException('Invalid boolean.');
    return v;
  }

  static String _text(Object? v, String field) {
    if (v == null) return '';
    if (v is! String) throw BackupFormatException('Invalid $field.');
    if (v.length > maxTextLength) {
      throw BackupFormatException('$field is too long.');
    }
    return v;
  }

  static String? _nullableText(Object? v, String field) {
    if (v == null) return null;
    return _text(v, field);
  }

  /// The DB column is `withLength(min: 1, max: 120)`. Reject out-of-range
  /// names at the codec so import fails with a clear message instead of a
  /// rolled-back DB CHECK violation.
  static String _name(Object? v) {
    final name = _text(v, 'name').trim();
    if (name.isEmpty || name.length > 120) {
      throw const BackupFormatException('Invalid subscription name.');
    }
    return name;
  }

  /// DB column is `withLength(min: 1, max: 60)` — same reasoning as [_name].
  static String _partnerName(Object? v) {
    final name = _text(v, 'partner name').trim();
    if (name.isEmpty || name.length > 60) {
      throw const BackupFormatException('Invalid partner name.');
    }
    return name;
  }

  static String _currency(Object? v) {
    final code = (v == null ? 'USD' : _text(v, 'currency')).toUpperCase();
    // The DB column is CHECK(length = 3); a bad code would blow up mid-import.
    if (code.length != 3 || !RegExp(r'^[A-Z]{3}$').hasMatch(code)) {
      throw const BackupFormatException('Invalid currency code.');
    }
    return code;
  }

  static BillingCycle _cycle(Object? v) {
    final BillingCycle cycle;
    try {
      cycle = BillingCycle.decode(v == null ? 'monthly' : _text(v, 'cycle'));
    } on FormatException {
      throw const BackupFormatException('Invalid billing cycle.');
    }
    // Match the add-form's 1..999 bound so an imported `custom:99999999`
    // can't produce nonsense cost normalization.
    if (cycle.type == BillingCycleType.custom &&
        (cycle.customDays! < 1 || cycle.customDays! > 999)) {
      throw const BackupFormatException('Custom cycle out of range.');
    }
    return cycle;
  }

  /// Dates outside [1970, 2100] would make renewal loops iterate for tens of
  /// thousands of periods (a hang the user can't escape).
  static DateTime _date2(Object? v, String field) {
    final raw = _text(v, field);
    final parsed = DateTime.tryParse(raw);
    // DateTime.parse silently normalizes impossible dates. Compare civil
    // days, including at the limits in time zones east and west of UTC.
    if (parsed == null ||
        !raw.startsWith(_date(parsed)) ||
        parsed.year < _minDate.year ||
        parsed.year > _maxDate.year) {
      throw BackupFormatException('Invalid $field.');
    }
    return parsed;
  }

  static DateTime? _optionalDate(Object? v) {
    if (v == null) return null;
    final parsed = DateTime.tryParse(_text(v, 'date'));
    if (parsed == null ||
        parsed.isBefore(_minDate) ||
        parsed.isAfter(_maxDate)) {
      return null;
    }
    return parsed;
  }

  /// `List.cast<int>()` is lazy — a list of strings passes decoding and only
  /// explodes later, deep inside the DB write. Validate eagerly instead.
  /// Any offset in 1..[ReminderPlanner.maxOffsetDays] is valid — custom
  /// reminder days (Premium) are no longer limited to the 1/3/7 presets.
  static List<int> _reminderDays(Object? v) {
    if (v == null) return const [3];
    if (v is! List) throw const BackupFormatException('Invalid reminders.');
    final out = <int>[];
    for (final e in v) {
      if (e is! int || e < 1 || e > ReminderPlanner.maxOffsetDays) {
        throw const BackupFormatException('Invalid reminder offset.');
      }
      out.add(e);
    }
    return out..sort();
  }

  // ----------------------------------------------------------------- CSV --

  /// RFC-4180-style CSV of subscriptions (Premium feature).
  static String encodeCsv(List<Subscription> subscriptions) {
    final b = StringBuffer(
      'Name,Category,Price,Currency,Billing Cycle,First Billing Date,Status,Payment Method,Notes\r\n',
    );
    for (final s in subscriptions) {
      b.writeAll([
        _csv(s.name),
        s.category.name,
        (s.priceMinor / 100).toStringAsFixed(2),
        s.currencyCode,
        s.cycle.encode(),
        _date(s.firstBillingDate),
        s.status.name,
        _csv(s.paymentMethod),
        _csv(s.notes),
      ], ',');
      b.write('\r\n');
    }
    return b.toString();
  }

  /// Characters that make Excel / LibreOffice / Google Sheets treat a cell as
  /// a formula the moment the file is opened.
  static const _formulaTriggers = {'=', '+', '-', '@', '\t', '\r'};

  static String _csv(String v) {
    // Defuse spreadsheet formula injection: a subscription named
    // `=HYPERLINK("http://evil","Click")` (e.g. arriving via an imported
    // backup) would execute on export+open. Prefixing with an apostrophe
    // makes the cell literal text everywhere.
    var value = v;
    final trimmed = value.trimLeft();
    if ((value.isNotEmpty && _formulaTriggers.contains(value[0])) ||
        (trimmed.isNotEmpty && _formulaTriggers.contains(trimmed[0]))) {
      value = "'$value";
    }
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class BackupData {
  const BackupData({
    required this.subscriptions,
    required this.priceChanges,
    required this.renewals,
    this.partners = const [],
    this.partnerPayments = const [],
    required this.settings,
  });

  final List<Subscription> subscriptions;
  final List<PriceChange> priceChanges;
  final List<RenewalRecord> renewals;
  final List<Partner> partners;
  final List<PartnerPayment> partnerPayments;
  final Map<String, Object?> settings;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}
