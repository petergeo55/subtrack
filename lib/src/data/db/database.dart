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

  /// Comma-separated subset of `1,3,7`.
  TextColumn get remindDaysBefore => text().withDefault(const Constant('3'))();
  BoolColumn get remindSameDay => boolean().withDefault(const Constant(true))();
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('PriceChangeRow')
class PriceChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId =>
      integer().references(Subscriptions, #id, onDelete: KeyAction.cascade)();
  IntColumn get oldPriceMinor => integer()();
  IntColumn get newPriceMinor => integer()();
  DateTimeColumn get changedAt => dateTime()();
}

@DataClassName('RenewalRecordRow')
class RenewalRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId =>
      integer().references(Subscriptions, #id, onDelete: KeyAction.cascade)();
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
  IntColumn get subscriptionId =>
      integer().references(Subscriptions, #id, onDelete: KeyAction.cascade)();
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
  IntColumn get partnerId =>
      integer().references(Partners, #id, onDelete: KeyAction.cascade)();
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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
