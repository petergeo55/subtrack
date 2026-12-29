import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/models/subscription.dart';

part 'database.g.dart';

@DataClassName('SubscriptionRow')
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get category => textEnum<SubCategory>()();

  /// Minor units (cents/piasters) — never store money as double.
  IntColumn get priceMinor => integer()();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();

  /// Encoded [BillingCycle], e.g. `monthly` or `custom:45`.
  TextColumn get cycle => text()();
  DateTimeColumn get firstBillingDate => dateTime()();
  TextColumn get status => textEnum<SubStatus>()();
  TextColumn get paymentMethod => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get colorValue => integer().nullable()();
  TextColumn get iconKey => text().nullable()();

  /// User-picked emoji shown instead of the monogram (Premium).
  TextColumn get emoji => text().nullable()();

  /// Absolute path of a user-picked image inside the app documents dir
  /// (Premium). Takes precedence over [emoji] and the monogram.
  TextColumn get imagePath => text().nullable()();

  /// Free-trial subscription: costs nothing until [firstBillingDate]
  /// (= trial end / first charge) and gets stronger pre-charge reminders.
  BoolColumn get isTrial => boolean().withDefault(const Constant(false))();

  /// When the subscription left the active state (paused/archived) — powers
  /// the "you saved X since cancelling" counter. Null while active.
  DateTimeColumn get statusChangedAt => dateTime().nullable()();

  /// Comma-separated reminder offsets in days (1 through 30).
  TextColumn get remindDaysBefore => text().withDefault(const Constant('3'))();
  BoolColumn get remindSameDay => boolean().withDefault(const Constant(true))();
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

// The pinned generator drops .references() constraints. Keep these explicit
// so fresh databases enforce the same cascades as upgraded installations.
@DataClassName('PriceChangeRow')
class PriceChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId => integer().customConstraint(
    'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  )();
  IntColumn get oldPriceMinor => integer()();
  IntColumn get newPriceMinor => integer()();
  DateTimeColumn get changedAt => dateTime()();
}

@DataClassName('RenewalRecordRow')
@TableIndex(
  name: 'renewal_period',
  columns: {#subscriptionId, #dueDate},
  unique: true,
)
class RenewalRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId => integer().customConstraint(
    'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  )();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get outcome => textEnum<RenewalOutcome>()();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  DateTimeColumn get recordedAt => dateTime()();
}

/// Someone who shares a subscription's cost with the user (e.g. a friend on
/// the same Netflix plan). [shareMinor] is what they owe per billing cycle,
/// in the subscription's currency.
@DataClassName('PartnerRow')
class Partners extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId => integer().customConstraint(
    'NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE',
  )();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get shareMinor => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

/// One settled share: [partnerId] paid their share for the billing period
/// whose renewal falls on [periodDue] (date-only). Absence of a row means
/// "not paid yet" — the toggle inserts/deletes.
@DataClassName('PartnerPaymentRow')
class PartnerPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get partnerId => integer().customConstraint(
    'NOT NULL REFERENCES partners(id) ON DELETE CASCADE',
  )();
  DateTimeColumn get periodDue => dateTime()();
  DateTimeColumn get paidAt => dateTime()();
}

/// 1 unit of [currencyCode] = [ratePerUnit] units of the display currency.
class FxRates extends Table {
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  RealColumn get ratePerUnit => real()();

  @override
  Set<Column> get primaryKey => {currencyCode};
}

@DriftDatabase(
  tables: [
    Subscriptions,
    PriceChanges,
    RenewalRecords,
    Partners,
    PartnerPayments,
    FxRates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'subtrack'));

  /// In-memory database for widget/unit tests.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) {
      // One transaction for all steps and the version number. Drift sets the
      // version only after this returns, so an app that stopped in between
      // would repeat steps that are already done, and fail at every start.
      return transaction(() async {
        if (from < 2) {
          // v2: emoji + custom image identity for subscriptions.
          await m.addColumn(subscriptions, subscriptions.emoji);
          await m.addColumn(subscriptions, subscriptions.imagePath);
        }
        if (from < 3) {
          // v3: free-trial tracking + savings counter.
          await m.addColumn(subscriptions, subscriptions.isTrial);
          await m.addColumn(subscriptions, subscriptions.statusChangedAt);
        }
        if (from < 4) {
          // v4: cost-splitting partners + their settled payments.
          await m.createTable(partners);
          await m.createTable(partnerPayments);
        }
        if (from < 5) {
          // Older imports could include a time. Use the same local calendar
          // as new writes, including days when the clock skips midnight.
          final dates = selectOnly(renewalRecords, distinct: true)
            ..addColumns([renewalRecords.dueDate]);
          for (final row in await dates.get()) {
            final due = row.read(renewalRecords.dueDate)!;
            final day = DateTime(due.year, due.month, due.day);
            if (due != day) {
              await (update(renewalRecords)
                    ..where((t) => t.dueDate.equals(due)))
                  .write(RenewalRecordsCompanion(dueDate: Value(day)));
            }
          }
          await customStatement('''
            DELETE FROM renewal_records WHERE id NOT IN (
              SELECT MAX(id) FROM renewal_records GROUP BY subscription_id, due_date
            )
          ''');
          await m.createIndex(renewalPeriod);
          await _protectLegacyReferences();
        }
        await customStatement('PRAGMA user_version = $to');
      });
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // Some v4 databases lack the declared foreign keys. SQLite can't add them
  // in place. Enforce new writes and cascades without discarding old orphans.
  Future<void> _protectLegacyReferences() async {
    for (final (child, key, parent) in const [
      ('renewal_records', 'subscription_id', 'subscriptions'),
      ('price_changes', 'subscription_id', 'subscriptions'),
      ('partners', 'subscription_id', 'subscriptions'),
      ('partner_payments', 'partner_id', 'partners'),
    ]) {
      final keys = await customSelect('PRAGMA foreign_key_list($child)').get();
      if (keys.any((row) => row.read<String>('from') == key)) continue;
      for (final action in ['INSERT', 'UPDATE OF $key']) {
        final event = action.split(' ').first;
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS ${child}_check_$event BEFORE $action ON $child
          WHEN NOT EXISTS (SELECT 1 FROM $parent WHERE id = NEW.$key)
          BEGIN SELECT RAISE(ABORT, 'FOREIGN KEY constraint failed'); END
        ''');
      }
      await customStatement('''
        CREATE TRIGGER IF NOT EXISTS ${child}_cascade AFTER DELETE ON $parent
        BEGIN DELETE FROM $child WHERE $key = OLD.id; END
      ''');
    }
  }
}
