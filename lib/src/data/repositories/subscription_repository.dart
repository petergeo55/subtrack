import 'package:drift/drift.dart';

import '../../domain/models/billing_cycle.dart';
import '../../domain/models/subscription.dart' as domain;
import '../db/database.dart';

/// Single source of truth for subscription data. Maps drift rows to domain
/// entities so upper layers never touch the database directly.
class SubscriptionRepository {
  SubscriptionRepository(this._db);

  final AppDatabase _db;

  // Drift stores seconds. Tag new civil days with second 1 so old local
  // midnights remain readable without guessing their original time zone.
  static DateTime _key(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day, 0, 0, 1);
  static DateTime _legacy(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _civil(DateTime stored) {
    final utc = stored.toUtc();
    return _legacy(utc == _key(utc) ? utc : stored);
  }

  // ------------------------------------------------------------- streams --

  Stream<List<domain.Subscription>> watchAll() {
    final q = _db.select(_db.subscriptions)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return q.watch().map((rows) => rows.map(_toDomain).toList());
  }

  Stream<domain.Subscription?> watchById(int id) {
    final q = _db.select(_db.subscriptions)..where((t) => t.id.equals(id));
    return q.watchSingleOrNull().map((r) => r == null ? null : _toDomain(r));
  }

  Stream<List<domain.PriceChange>> watchPriceChanges([int? subscriptionId]) {
    final q = _db.select(_db.priceChanges)
      ..orderBy([
        (t) => OrderingTerm.asc(t.changedAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (subscriptionId != null) {
      q.where((t) => t.subscriptionId.equals(subscriptionId));
    }
    return q.watch().map(
      (rows) => rows
          .map(
            (r) => domain.PriceChange(
              subscriptionId: r.subscriptionId,
              oldPriceMinor: r.oldPriceMinor,
              newPriceMinor: r.newPriceMinor,
              changedAt: r.changedAt,
            ),
          )
          .toList(),
    );
  }

  Stream<List<domain.RenewalRecord>> watchRenewals(int subscriptionId) {
    final q = _db.select(_db.renewalRecords)
      ..where((t) => t.subscriptionId.equals(subscriptionId))
      ..orderBy([(t) => OrderingTerm.desc(t.dueDate)]);
    return q.watch().map((rows) => rows.map(_renewalToDomain).toList());
  }

  /// All partners across all subscriptions — the tables are tiny, so the
  /// dashboard/details filter in memory instead of running per-sub queries.
  Stream<List<domain.Partner>> watchPartners() {
    final q = _db.select(_db.partners)
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return q.watch().map((rows) => rows.map(_partnerToDomain).toList());
  }

  Stream<List<domain.PartnerPayment>> watchPartnerPayments() {
    return _db
        .select(_db.partnerPayments)
        .watch()
        .map((rows) => rows.map(_paymentToDomain).toList());
  }

  // ------------------------------------------------------------- queries --

  Future<List<domain.Subscription>> getAll() async {
    final rows = await _db.select(_db.subscriptions).get();
    return rows.map(_toDomain).toList();
  }

  Future<int> countActive() async {
    final count = _db.subscriptions.id.count();
    final q = _db.selectOnly(_db.subscriptions)
      ..addColumns([count])
      ..where(_db.subscriptions.status.equalsValue(domain.SubStatus.active));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  Future<List<domain.PriceChange>> getAllPriceChanges() async {
    final rows = await _db.select(_db.priceChanges).get();
    return rows
        .map(
          (r) => domain.PriceChange(
            subscriptionId: r.subscriptionId,
            oldPriceMinor: r.oldPriceMinor,
            newPriceMinor: r.newPriceMinor,
            changedAt: r.changedAt,
          ),
        )
        .toList();
  }

  Future<List<domain.RenewalRecord>> getAllRenewals() async {
    final rows = await _db.select(_db.renewalRecords).get();
    return rows.map(_renewalToDomain).toList();
  }

  Future<List<domain.Partner>> getAllPartners() async {
    final rows = await _db.select(_db.partners).get();
    return rows.map(_partnerToDomain).toList();
  }

  Future<List<domain.PartnerPayment>> getAllPartnerPayments() async {
    final rows = await _db.select(_db.partnerPayments).get();
    return rows.map(_paymentToDomain).toList();
  }

  // ------------------------------------------------------------ mutations --

  /// Inserts and returns the new id.
  Future<int> add(domain.Subscription sub) {
    return _db.into(_db.subscriptions).insert(_toCompanion(sub));
  }

  /// Updates the row; when the price changed, appends to the price log.
  Future<void> update(domain.Subscription sub) async {
    await _db.transaction(() async {
      final old = await (_db.select(
        _db.subscriptions,
      )..where((t) => t.id.equals(sub.id))).getSingleOrNull();
      await (_db.update(
        _db.subscriptions,
      )..where((t) => t.id.equals(sub.id))).write(_toCompanion(sub));
      if (old != null && old.priceMinor != sub.priceMinor) {
        await _db
            .into(_db.priceChanges)
            .insert(
              PriceChangesCompanion.insert(
                subscriptionId: sub.id,
                oldPriceMinor: old.priceMinor,
                newPriceMinor: sub.priceMinor,
                changedAt: DateTime.now(),
              ),
            );
      }
    });
  }

  Future<void> setStatus(int id, domain.SubStatus status) {
    // Stamp when the subscription stopped being active — the savings
    // counter measures from this moment. Cleared on re-activation.
    return (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(
        status: Value(status),
        statusChangedAt: Value(
          status == domain.SubStatus.active ? null : DateTime.now(),
        ),
      ),
    );
  }

  Future<void> delete(int id) {
    return (_db.delete(_db.subscriptions)..where((t) => t.id.equals(id))).go();
  }

  Future<void> recordRenewal(domain.RenewalRecord record) {
    return _db.transaction(() async {
      await (_db.delete(_db.renewalRecords)..where(
            (t) =>
                t.subscriptionId.equals(record.subscriptionId) &
                t.dueDate.equals(_legacy(record.dueDate)),
          ))
          .go();
      await _writeRenewal(record.subscriptionId, record);
    });
  }

  Future<void> _writeRenewal(int subscriptionId, domain.RenewalRecord record) {
    final due = record.dueDate;
    final row = RenewalRecordsCompanion.insert(
      subscriptionId: subscriptionId,
      dueDate: _key(due),
      outcome: record.outcome,
      amountMinor: record.amountMinor,
      currencyCode: record.currencyCode,
      recordedAt: record.recordedAt,
    );
    final table = _db.renewalRecords;
    return _db
        .into(table)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            target: [table.subscriptionId, table.dueDate],
          ),
        );
  }

  Future<void> removeRenewal(int subscriptionId, DateTime due) {
    return (_db.delete(_db.renewalRecords)..where(
          (t) =>
              t.subscriptionId.equals(subscriptionId) &
              t.dueDate.isIn([_legacy(due), _key(due)]),
        ))
        .go();
  }

  // ------------------------------------------------------------- partners --

  Future<int> addPartner(domain.Partner partner) {
    return _db
        .into(_db.partners)
        .insert(
          PartnersCompanion.insert(
            subscriptionId: partner.subscriptionId,
            name: partner.name,
            shareMinor: partner.shareMinor,
            createdAt: partner.createdAt,
          ),
        );
  }

  Future<void> updatePartner(int id, String name, int shareMinor) {
    return (_db.update(_db.partners)..where((t) => t.id.equals(id))).write(
      PartnersCompanion(name: Value(name), shareMinor: Value(shareMinor)),
    );
  }

  /// Payments cascade with the partner row.
  Future<void> deletePartner(int id) {
    return (_db.delete(_db.partners)..where((t) => t.id.equals(id))).go();
  }

  /// Marks/unmarks the partner as having paid their share for the billing
  /// period whose renewal falls on [periodDue] (normalized to date-only so
  /// equality is stable).
  Future<void> setPartnerPaid(int partnerId, DateTime periodDue, bool paid) {
    final day = _key(periodDue);
    if (paid) {
      return _db.transaction(() async {
        final matching = _db.select(_db.partnerPayments)
          ..where(
            (t) =>
                t.partnerId.equals(partnerId) &
                t.periodDue.isIn([day, _legacy(periodDue)]),
          )
          ..limit(1);
        if (await matching.getSingleOrNull() != null) return;
        await _db
            .into(_db.partnerPayments)
            .insert(
              PartnerPaymentsCompanion.insert(
                partnerId: partnerId,
                periodDue: day,
                paidAt: DateTime.now(),
              ),
            );
      });
    }
    return (_db.delete(_db.partnerPayments)..where(
          (t) =>
              t.partnerId.equals(partnerId) &
              t.periodDue.isIn([day, _legacy(periodDue)]),
        ))
        .go();
  }

  // ------------------------------------------------------------ FX rates --

  Stream<Map<String, double>> watchFxRates() {
    return _db
        .select(_db.fxRates)
        .watch()
        .map((rows) => {for (final r in rows) r.currencyCode: r.ratePerUnit});
  }

  Future<void> upsertFxRate(String currencyCode, double ratePerUnit) {
    return _db
        .into(_db.fxRates)
        .insertOnConflictUpdate(
          FxRatesCompanion.insert(
            currencyCode: currencyCode.toUpperCase(),
            ratePerUnit: ratePerUnit,
          ),
        );
  }

  Future<void> clearFxRates() => _db.delete(_db.fxRates).go();

  Future<void> deleteFxRate(String currencyCode) {
    return (_db.delete(
      _db.fxRates,
    )..where((t) => t.currencyCode.equals(currencyCode.toUpperCase()))).go();
  }

  // -------------------------------------------------------------- backup --

  /// Replaces the entire database content with the backup's rows (used by
  /// import). Runs in one transaction — all-or-nothing.
  Future<void> replaceAll({
    required List<domain.Subscription> subs,
    required List<domain.PriceChange> changes,
    required List<domain.RenewalRecord> renewals,
    List<domain.Partner> partners = const [],
    List<domain.PartnerPayment> partnerPayments = const [],
    bool clearRates = false,
  }) async {
    await _db.transaction(() async {
      if (clearRates) await clearFxRates();
      await _db.delete(_db.partnerPayments).go();
      await _db.delete(_db.partners).go();
      await _db.delete(_db.renewalRecords).go();
      await _db.delete(_db.priceChanges).go();
      await _db.delete(_db.subscriptions).go();

      // Remap original ids so price/renewal references stay valid.
      final idMap = <int, int>{};
      for (final s in subs) {
        if (idMap.containsKey(s.id)) {
          throw const FormatException('Duplicate subscription id in backup.');
        }
        final newId = await _db.into(_db.subscriptions).insert(_toCompanion(s));
        idMap[s.id] = newId;
      }
      for (final p in changes) {
        final mapped = idMap[p.subscriptionId];
        if (mapped == null) continue;
        await _db
            .into(_db.priceChanges)
            .insert(
              PriceChangesCompanion.insert(
                subscriptionId: mapped,
                oldPriceMinor: p.oldPriceMinor,
                newPriceMinor: p.newPriceMinor,
                changedAt: p.changedAt,
              ),
            );
      }
      for (final r in renewals) {
        final mapped = idMap[r.subscriptionId];
        if (mapped == null) continue;
        await _writeRenewal(mapped, r);
      }

      // Partners get fresh ids too; payments follow through a second map.
      final partnerIdMap = <int, int>{};
      for (final p in partners) {
        final mappedSub = idMap[p.subscriptionId];
        if (mappedSub == null) continue;
        if (partnerIdMap.containsKey(p.id)) {
          throw const FormatException('Duplicate partner id in backup.');
        }
        final newId = await _db
            .into(_db.partners)
            .insert(
              PartnersCompanion.insert(
                subscriptionId: mappedSub,
                name: p.name,
                shareMinor: p.shareMinor,
                createdAt: p.createdAt,
              ),
            );
        partnerIdMap[p.id] = newId;
      }
      for (final pay in partnerPayments) {
        final mapped = partnerIdMap[pay.partnerId];
        if (mapped == null) continue;
        await _db
            .into(_db.partnerPayments)
            .insert(
              PartnerPaymentsCompanion.insert(
                partnerId: mapped,
                periodDue: _key(pay.periodDue),
                paidAt: pay.paidAt,
              ),
            );
      }
    });
  }

  // ------------------------------------------------------------- mapping --

  domain.Subscription _toDomain(SubscriptionRow row) {
    return domain.Subscription(
      id: row.id,
      name: row.name,
      category: row.category,
      priceMinor: row.priceMinor,
      currencyCode: row.currencyCode,
      cycle: BillingCycle.decode(row.cycle),
      firstBillingDate: _civil(row.firstBillingDate),
      status: row.status,
      paymentMethod: row.paymentMethod,
      notes: row.notes,
      colorValue: row.colorValue,
      iconKey: row.iconKey,
      emoji: row.emoji,
      imagePath: row.imagePath,
      isTrial: row.isTrial,
      statusChangedAt: row.statusChangedAt,
      remindDaysBefore: row.remindDaysBefore.isEmpty
          ? const []
          : row.remindDaysBefore.split(',').map(int.parse).toList(),
      remindSameDay: row.remindSameDay,
      remindersEnabled: row.remindersEnabled,
      createdAt: row.createdAt,
    );
  }

  domain.RenewalRecord _renewalToDomain(RenewalRecordRow r) {
    return domain.RenewalRecord(
      subscriptionId: r.subscriptionId,
      dueDate: _civil(r.dueDate),
      outcome: r.outcome,
      amountMinor: r.amountMinor,
      currencyCode: r.currencyCode,
      recordedAt: r.recordedAt,
    );
  }

  domain.Partner _partnerToDomain(PartnerRow r) {
    return domain.Partner(
      id: r.id,
      subscriptionId: r.subscriptionId,
      name: r.name,
      shareMinor: r.shareMinor,
      createdAt: r.createdAt,
    );
  }

  domain.PartnerPayment _paymentToDomain(PartnerPaymentRow r) {
    return domain.PartnerPayment(
      partnerId: r.partnerId,
      periodDue: _civil(r.periodDue),
      paidAt: r.paidAt,
    );
  }

  SubscriptionsCompanion _toCompanion(domain.Subscription s) {
    return SubscriptionsCompanion(
      name: Value(s.name),
      category: Value(s.category),
      priceMinor: Value(s.priceMinor),
      currencyCode: Value(s.currencyCode.toUpperCase()),
      cycle: Value(s.cycle.encode()),
      firstBillingDate: Value(_key(s.firstBillingDate)),
      status: Value(s.status),
      paymentMethod: Value(s.paymentMethod),
      notes: Value(s.notes),
      colorValue: Value(s.colorValue),
      iconKey: Value(s.iconKey),
      emoji: Value(s.emoji),
      imagePath: Value(s.imagePath),
      isTrial: Value(s.isTrial),
      statusChangedAt: Value(s.statusChangedAt),
      remindDaysBefore: Value(s.remindDaysBefore.join(',')),
      remindSameDay: Value(s.remindSameDay),
      remindersEnabled: Value(s.remindersEnabled),
      createdAt: Value(s.createdAt),
    );
  }
}
