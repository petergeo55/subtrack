import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

// Git history starts at schema 4. The statements below are what that version
// ran on a new install, without the columns and tables that the upgrade steps
// in database.dart add later. No upgrade step creates price_changes,
// renewal_records or fx_rates, so they must already exist in version 1.
List<String> _schema(int version) => [
  '''
  CREATE TABLE "subscriptions" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "name" TEXT NOT NULL, "category" TEXT NOT NULL,
    "price_minor" INTEGER NOT NULL, "currency_code" TEXT NOT NULL,
    "cycle" TEXT NOT NULL, "first_billing_date" INTEGER NOT NULL,
    "status" TEXT NOT NULL, "payment_method" TEXT NOT NULL DEFAULT '',
    "notes" TEXT NOT NULL DEFAULT '', "color_value" INTEGER NULL,
    "icon_key" TEXT NULL,
    ${version >= 2 ? '"emoji" TEXT NULL, "image_path" TEXT NULL,' : ''}
    ${version >= 3 ? '''
    "is_trial" INTEGER NOT NULL DEFAULT 0 CHECK ("is_trial" IN (0, 1)),
    "status_changed_at" INTEGER NULL,''' : ''}
    "remind_days_before" TEXT NOT NULL DEFAULT '3',
    "remind_same_day" INTEGER NOT NULL DEFAULT 1
      CHECK ("remind_same_day" IN (0, 1)),
    "reminders_enabled" INTEGER NOT NULL DEFAULT 1
      CHECK ("reminders_enabled" IN (0, 1)),
    "created_at" INTEGER NOT NULL)''',
  '''
  CREATE TABLE "price_changes" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "subscription_id" INTEGER NOT NULL, "old_price_minor" INTEGER NOT NULL,
    "new_price_minor" INTEGER NOT NULL, "changed_at" INTEGER NOT NULL)''',
  '''
  CREATE TABLE "renewal_records" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "subscription_id" INTEGER NOT NULL, "due_date" INTEGER NOT NULL,
    "outcome" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL,
    "currency_code" TEXT NOT NULL, "recorded_at" INTEGER NOT NULL)''',
  '''
  CREATE TABLE "fx_rates" (
    "currency_code" TEXT NOT NULL, "rate_per_unit" REAL NOT NULL,
    PRIMARY KEY ("currency_code"))''',
];

int _at(int year, int month, int day, [int hour = 0]) =>
    DateTime(year, month, day, hour).millisecondsSinceEpoch ~/ 1000;

/// Every row of a version [version] database, by table.
Map<String, List<Map<String, Object?>>> _rows(int version) => {
  'subscriptions': [
    {
      'id': 3,
      'name': 'Music',
      'category': 'music',
      'price_minor': 500,
      'currency_code': 'USD',
      'cycle': 'monthly',
      'first_billing_date': _at(2025, 1, 31),
      'status': 'active',
      'payment_method': 'Card',
      'notes': "It's shared",
      'color_value': 0xff112233,
      'icon_key': 'spotify',
      if (version >= 2) ...{'emoji': '🎵', 'image_path': '/a/b.jpg'},
      if (version >= 3) ...{'is_trial': 1, 'status_changed_at': null},
      'remind_days_before': '1,7',
      'remind_same_day': 0,
      'reminders_enabled': 1,
      'created_at': _at(2025, 1, 2, 13),
    },
    {
      'id': 8,
      'name': 'خدمة',
      'category': 'other',
      'price_minor': 12345,
      'currency_code': 'EGP',
      'cycle': 'custom:45',
      'first_billing_date': _at(2025, 7, 1),
      'status': 'archived',
      'payment_method': '',
      'notes': '',
      'color_value': null,
      'icon_key': null,
      if (version >= 2) ...{'emoji': null, 'image_path': null},
      if (version >= 3) ...{
        'is_trial': 0,
        'status_changed_at': _at(2025, 9, 5, 18),
      },
      'remind_days_before': '3',
      'remind_same_day': 1,
      'reminders_enabled': 0,
      'created_at': _at(2025, 6, 30, 9),
    },
  ],
  'price_changes': [
    {
      'id': 4,
      'subscription_id': 3,
      'old_price_minor': 400,
      'new_price_minor': 500,
      'changed_at': _at(2025, 3, 3, 10),
    },
  ],
  'renewal_records': [
    for (final (id, sub, due, outcome) in [
      (5, 3, _at(2025, 2, 28), 'paid'),
      (6, 3, _at(2025, 3, 31, 15), 'skipped'),
      (9, 8, _at(2025, 7, 1), 'paid'),
    ])
      {
        'id': id,
        'subscription_id': sub,
        'due_date': due,
        'outcome': outcome,
        'amount_minor': 100 + id,
        'currency_code': 'USD',
        'recorded_at': _at(2025, 8, id, 11),
      },
  ],
  'fx_rates': [
    {'currency_code': 'USD', 'rate_per_unit': 48.5},
  ],
};

/// Passes the statements of the upgrade itself through [interceptor].
class _User implements QueryExecutorUser {
  _User(this.user, this.interceptor);

  final QueryExecutorUser user;
  final QueryInterceptor interceptor;

  @override
  int get schemaVersion => user.schemaVersion;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      user.beforeOpen(executor.interceptWith(interceptor), details);
}

/// Fails at one statement of the upgrade, before or after running it.
class _Interrupt extends QueryInterceptor {
  _Interrupt(this.failAt, {required this.after});

  final int failAt;
  final bool after;
  int _count = 0;
  bool fired = false;

  Future<T> _run<T>(Future<T> Function() statement) async {
    final fail = _count++ == failAt;
    if (fail && !after) _stop();
    final result = await statement();
    if (fail) _stop();
    return result;
  }

  Never _stop() {
    fired = true;
    throw StateError('interrupted');
  }

  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      executor.ensureOpen(_User(user, this));

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runCustom(statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runUpdate(statement, args));

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runSelect(statement, args));

  @override
  Future<void> commitTransaction(TransactionExecutor inner) => _run(inner.send);
}

void main() {
  // Each test opens one file several times, one after the other.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() async {
    dir = await Directory('build').createTemp('migration-');
  });
  tearDown(() => dir.delete(recursive: true));

  /// Writes a version [version] file, then opens it with the current app.
  AppDatabase openOld(File file, int version, [QueryInterceptor? interceptor]) {
    final executor = NativeDatabase(
      file,
      setup: (raw) {
        _schema(version).forEach(raw.execute);
        for (final MapEntry(key: table, value: rows) in _rows(
          version,
        ).entries) {
          for (final row in rows) {
            raw.execute(
              'INSERT INTO $table (${row.keys.join(', ')}) '
              'VALUES (${row.keys.map((_) => '?').join(', ')})',
              row.values.toList(),
            );
          }
        }
        raw.execute('PRAGMA user_version = $version');
      },
    );
    return AppDatabase.forTesting(
      interceptor == null ? executor : executor.interceptWith(interceptor),
    );
  }

  Future<List<Map<String, Object?>>> read(AppDatabase db, String sql) async => [
    for (final row in await db.customSelect(sql).get()) row.data,
  ];

  Future<void> expectUpgraded(AppDatabase db, int version) async {
    expect(await read(db, 'PRAGMA user_version'), [
      {'user_version': 5},
    ]);
    for (final MapEntry(key: table, value: old) in _rows(version).entries) {
      final rows = await read(db, 'SELECT * FROM $table ORDER BY 1');
      expect(rows, hasLength(old.length), reason: table);
      for (final (i, row) in old.indexed) {
        // The upgrade to 5 stores renewal dates without a time of day.
        if (row['id'] == 6) row['due_date'] = _at(2025, 3, 31);
        expect(rows[i], containsPairs(row), reason: '$table row $i');
      }
    }
  }

  for (final version in [1, 2, 3]) {
    test('version $version upgrades with rows, dates and references', () async {
      final db = openOld(File('${dir.path}/old.sqlite'), version);
      addTearDown(db.close);
      await expectUpgraded(db, version);

      final fresh = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(fresh.close);
      for (final table in db.allTables.map((t) => t.actualTableName)) {
        Future<List<Object?>> columns(AppDatabase db) async => [
          for (final row in await read(db, 'PRAGMA table_info($table)'))
            [row['name'], row['type'], row['notnull'], row['dflt_value']],
        ];
        expect(
          await columns(db),
          unorderedEquals(await columns(fresh)),
          reason: table,
        );
      }

      final repo = SubscriptionRepository(db);
      final [music, other] = await repo.getAll();
      expect((music.id, other.id), (3, 8));
      expect(music.firstBillingDate, DateTime(2025, 1, 31));
      expect(music.createdAt, DateTime(2025, 1, 2, 13));
      expect(music.emoji, version >= 2 ? '🎵' : null);
      expect(music.imagePath, version >= 2 ? '/a/b.jpg' : null);
      expect(music.isTrial, version >= 3);
      expect(other.status, SubStatus.archived);
      expect(
        other.statusChangedAt,
        version >= 3 ? DateTime(2025, 9, 5, 18) : null,
      );
      expect((await repo.getAllRenewals()).map((r) => r.dueDate), [
        DateTime(2025, 2, 28),
        DateTime(2025, 3, 31),
        DateTime(2025, 7),
      ]);

      // New rows must point at a real parent, and deleting one cascades.
      Partner partner(int subscription) => Partner(
        id: 0,
        subscriptionId: subscription,
        name: 'P',
        shareMinor: 1,
        createdAt: DateTime(2026),
      );
      final id = await repo.addPartner(partner(3));
      await repo.setPartnerPaid(id, DateTime(2025, 2, 28), true);
      await expectLater(repo.addPartner(partner(99)), throwsA(anything));
      await repo.delete(3);
      for (final (table, left) in [
        ('subscriptions', 1),
        ('price_changes', 0),
        ('renewal_records', 1),
        ('partners', 0),
        ('partner_payments', 0),
      ]) {
        expect(
          await read(db, 'SELECT * FROM $table'),
          hasLength(left),
          reason: table,
        );
      }
    });

    for (final after in [false, true]) {
      test('version $version opens after an upgrade that stopped '
          '${after ? 'after' : 'before'} any statement', () async {
        var stops = 0;
        for (var fired = true; fired; stops++) {
          final file = File('${dir.path}/$stops.sqlite');
          final interrupt = _Interrupt(stops, after: after);
          final broken = openOld(file, version, interrupt);
          try {
            await broken.customSelect('SELECT 1').get();
          } catch (_) {
            expect(interrupt.fired, isTrue);
          }
          await broken.close();
          fired = interrupt.fired;

          final db = AppDatabase.forTesting(NativeDatabase(file));
          try {
            await expectUpgraded(db, version);
          } catch (error) {
            fail('Next open after stopping at statement $stops: $error');
          } finally {
            await db.close();
          }
        }
        expect(stops, greaterThan(10));
      });
    }
  }
}

Matcher containsPairs(Map<String, Object?> pairs) => allOf([
  for (final MapEntry(:key, :value) in pairs.entries) containsPair(key, value),
]);
