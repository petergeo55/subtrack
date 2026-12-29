import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

final _day = DateTime(2026, 4, 24);
final _sub = Subscription(
  id: 42,
  name: 'Music',
  category: SubCategory.music,
  priceMinor: 500,
  currencyCode: 'USD',
  cycle: const BillingCycle.monthly(),
  firstBillingDate: _day,
  status: SubStatus.active,
  createdAt: _day,
);

RenewalRecord _record(int id, {bool skipped = false}) => RenewalRecord(
  subscriptionId: id,
  dueDate: skipped ? DateTime(2026, 4, 24, 17) : _day,
  outcome: skipped ? RenewalOutcome.skipped : RenewalOutcome.paid,
  amountMinor: skipped ? 700 : 500,
  currencyCode: skipped ? 'EGP' : 'USD',
  recordedAt: skipped ? DateTime(2026, 4, 25) : _day,
);

void _expectSkipped(RenewalRecord record, int id) {
  expect(record.subscriptionId, id);
  expect(record.dueDate, _day);
  expect(record.outcome, RenewalOutcome.skipped);
  expect(record.amountMinor, 700);
  expect(record.currencyCode, 'EGP');
  expect(record.recordedAt, DateTime(2026, 4, 25));
}

void main() {
  group('Renewals', () {
    late AppDatabase db;
    late SubscriptionRepository repo;
    late int id;
    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = SubscriptionRepository(db);
      id = await repo.add(_sub);
    });
    tearDown(() => db.close());
    test(
      'legacy local midnight and tagged dates update as one period',
      () async {
        await repo.recordRenewal(_record(id));
        await db
            .update(db.renewalRecords)
            .write(RenewalRecordsCompanion(dueDate: Value(_day)));
        expect((await repo.getAllRenewals()).single.dueDate, _day);
        await repo.recordRenewal(_record(id, skipped: true));
        _expectSkipped((await repo.getAllRenewals()).single, id);
        await repo.removeRenewal(id, _day);
        expect(await repo.getAllRenewals(), isEmpty);
      },
    );
    test('repeated partner payment taps store one row per period', () async {
      final p = await repo.addPartner(
        Partner(
          id: 0,
          subscriptionId: id,
          name: 'P',
          shareMinor: 100,
          createdAt: _day,
        ),
      );
      await Future.wait([
        repo.setPartnerPaid(p, _day, true),
        repo.setPartnerPaid(p, _day, true),
      ]);
      expect(await repo.getAllPartnerPayments(), hasLength(1));
      await repo.setPartnerPaid(p, _day, false);
      expect(await repo.getAllPartnerPayments(), isEmpty);
    });

    test('date-only keys use the same UTC day across time zones', () async {
      await repo.recordRenewal(_record(id));
      final partner = await repo.addPartner(
        Partner(
          id: 0,
          subscriptionId: id,
          name: 'P',
          shareMinor: 1,
          createdAt: _day,
        ),
      );
      await repo.setPartnerPaid(partner, _day, true);
      for (final stored in [
        (await db.select(db.subscriptions).getSingle()).firstBillingDate,
        (await db.select(db.renewalRecords).getSingle()).dueDate,
        (await db.select(db.partnerPayments).getSingle()).periodDue,
      ]) {
        expect(stored.toUtc(), DateTime.utc(2026, 4, 24, 0, 0, 1));
      }
      expect((await repo.getAll()).single.firstBillingDate, _day);
      expect((await repo.getAllPartnerPayments()).single.periodDue, _day);
    });

    test('ambiguous backup ids roll back without merging histories', () async {
      await repo.recordRenewal(_record(id));
      await expectLater(
        repo.replaceAll(
          subs: [
            _sub,
            _sub.copyWith(name: 'Other'),
          ],
          changes: [],
          renewals: [_record(42), _record(42, skipped: true)],
        ),
        throwsFormatException,
      );
      expect((await repo.getAll()).single.id, id);
      expect((await repo.getAllRenewals()).single.subscriptionId, id);
    });

    test('recording twice keeps one row and switching updates it', () async {
      await repo.recordRenewal(_record(id));
      final first = await db.select(db.renewalRecords).getSingle();
      await repo.recordRenewal(_record(id));
      expect(await repo.getAllRenewals(), hasLength(1));
      await repo.recordRenewal(_record(id, skipped: true));
      _expectSkipped((await repo.getAllRenewals()).single, id);
      expect((await db.select(db.renewalRecords).getSingle()).id, first.id);
    });

    test(
      'undo removes only the matching subscription and calendar day',
      () async {
        final other = await repo.add(_sub);
        await repo.recordRenewal(_record(id));
        await repo.recordRenewal(_record(other));
        await repo.removeRenewal(id, DateTime(2026, 4, 25));
        expect(await repo.getAllRenewals(), hasLength(2));
        await repo.removeRenewal(id, DateTime(2026, 4, 24, 17));
        expect((await repo.getAllRenewals()).single.subscriptionId, other);
      },
    );

    test(
      'duplicate backup periods use the last entry after remapping',
      () async {
        await repo.replaceAll(
          subs: [_sub, _sub.copyWith(id: 99)],
          changes: [],
          renewals: [_record(42), _record(99), _record(42, skipped: true)],
        );
        final subs = await repo.getAll();
        expect(subs.first.id, isNot(42));
        final rows = await repo.getAllRenewals();
        expect(rows, hasLength(2));
        _expectSkipped(
          rows.singleWhere((r) => r.subscriptionId == subs.first.id),
          subs.first.id,
        );
        expect(
          rows.singleWhere((r) => r.subscriptionId == subs.last.id).outcome,
          RenewalOutcome.paid,
        );
      },
    );
  });

  for (final legacy in [true, false]) {
    test(
      'v4 upgrade keeps highest id, other data and cascades (legacy: $legacy)',
      () async {
        final dir = await Directory('build').createTemp('migration-');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/v4.sqlite');
        final old = AppDatabase.forTesting(NativeDatabase(file));
        // Reproduce both variants before inserting any data. The checked-in v4
        // generator output had no REFERENCES clauses despite the declarations.
        await old.customStatement('DROP INDEX IF EXISTS renewal_period');
        await old.customStatement('PRAGMA user_version = 4');
        if (legacy) {
          for (final table in [
            'partner_payments',
            'partners',
            'price_changes',
            'renewal_records',
          ]) {
            final schema = await old
                .customSelect(
                  "SELECT sql FROM sqlite_master WHERE name = '$table'",
                )
                .getSingle();
            await old.customStatement('DROP TABLE $table');
            await old.customStatement(
              schema
                  .read<String>('sql')
                  .replaceAll(
                    RegExp(r' REFERENCES \w+\(id\) ON DELETE CASCADE'),
                    '',
                  ),
            );
            expect(
              await old.customSelect('PRAGMA foreign_key_list($table)').get(),
              isEmpty,
            );
          }
        }
        final repo = SubscriptionRepository(old);
        final id = await repo.add(_sub);
        final other = await repo.add(_sub.copyWith(name: 'Other'));
        await repo.upsertFxRate('USD', 50);
        await repo.update(_sub.copyWith(id: id, priceMinor: 600));
        final partner = await repo.addPartner(
          Partner(
            id: 0,
            subscriptionId: id,
            name: 'A',
            shareMinor: 300,
            createdAt: _day,
          ),
        );
        await repo.setPartnerPaid(partner, _day, true);
        for (final (key, subId, due, outcome) in [
          (1, id, _day, 'paid'),
          (2, other, _day, 'paid'),
          (3, id, DateTime(2026, 5, 24), 'paid'),
          (4, id, _day, 'skipped'),
          (5, id, DateTime(2026, 5, 24, 10), 'skipped'),
        ]) {
          await old.customStatement(
            'INSERT INTO renewal_records VALUES (?, ?, ?, ?, 500, \'USD\', ?)',
            [
              key,
              subId,
              due.millisecondsSinceEpoch ~/ 1000,
              outcome,
              100 - key,
            ],
          );
        }
        await old.close();

        final db = AppDatabase.forTesting(NativeDatabase(file));
        addTearDown(db.close);
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.read<int>('user_version'), 5);
        final rows = await db.select(db.renewalRecords).get();
        expect(rows.map((r) => r.id), unorderedEquals([2, 4, 5]));
        expect(
          rows.singleWhere((r) => r.id == 5).dueDate,
          DateTime(2026, 5, 24),
        );
        expect(
          rows.singleWhere((r) => r.id == 4).outcome,
          RenewalOutcome.skipped,
        );
        expect(
          (await db.select(db.subscriptions).get()).map((r) => r.name),
          unorderedEquals(['Music', 'Other']),
        );
        expect(
          (await db.select(db.priceChanges).getSingle()).newPriceMinor,
          600,
        );
        expect((await db.select(db.fxRates).getSingle()).ratePerUnit, 50);
        expect((await db.select(db.partners).getSingle()).name, 'A');
        expect(
          (await db.select(db.partnerPayments).getSingle()).partnerId,
          partner,
        );
        await expectLater(
          db.into(db.renewalRecords).insert(rows.first.copyWith(id: 10)),
          throwsA(anything),
        );
        await SubscriptionRepository(db).delete(id);
        expect(
          (await db.select(db.renewalRecords).getSingle()).subscriptionId,
          other,
        );
        expect(await db.select(db.partnerPayments).get(), isEmpty);
        expect(await db.select(db.priceChanges).get(), isEmpty);
        await expectLater(
          SubscriptionRepository(db).recordRenewal(_record(id)),
          throwsA(anything),
        );
      },
    );
  }
}
