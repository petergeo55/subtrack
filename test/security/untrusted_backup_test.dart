import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

/// A backup file is untrusted input: anyone can hand the user a crafted
/// "Subtrack backup" to import. Every case below used to crash the app,
/// hang it, or poison an export.
String _backup(List<Map<String, Object?>> subs) =>
    jsonEncode({'app': 'Subtrack', 'version': 1, 'subscriptions': subs});

Map<String, Object?> _sub([Map<String, Object?> overrides = const {}]) => {
  'id': 1,
  'name': 'Netflix',
  'category': 'entertainment',
  'priceMinor': 1599,
  'currency': 'USD',
  'cycle': 'monthly',
  'firstBillingDate': '2026-01-20',
  'status': 'active',
  'createdAt': '2026-01-01T00:00:00.000',
  ...overrides,
};

void main() {
  group('malicious backup import', () {
    test('blank names are rejected even with Unicode spaces', () {
      for (final partner in [false, true]) {
        const spaces = ' \t\u00a0';
        expect(() => BackupCodec.decodeJson(jsonEncode({
          'app': 'Subtrack', 'version': 2,
          'subscriptions': [_sub({if (!partner) 'name': spaces})],
          if (partner) 'partners': [{'id': 1, 'subscriptionId': 1, 'name': spaces}],
        })), throwsA(isA<BackupFormatException>()));
      }
    });

    test('invalid references cannot silently discard restored history', () {
      for (final row in [
        {'priceChanges': [{'subscriptionId': 2, 'changedAt': '2026-01-20'}]},
        {'renewals': [{'subscriptionId': 2, 'dueDate': '2026-01-20'}]},
        {'partners': [{'subscriptionId': 2, 'id': 5, 'name': 'A'}]},
        {'partnerPayments': [{'partnerId': 5, 'periodDue': '2026-01-20'}]},
        {'subscriptions': [_sub(), _sub()]},
      ]) {
        expect(() => BackupCodec.decodeJson(jsonEncode({
          'app': 'Subtrack', 'version': 2, 'subscriptions': [_sub()], ...row,
        })), throwsA(isA<BackupFormatException>()));
      }
    });

    test('missing subscription list cannot replace the database', () {
      expect(
        () => BackupCodec.decodeJson('{"app":"Subtrack","version":2}'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(BackupCodec.decodeJson(_backup([])).subscriptions, isEmpty);
    });
    test('impossible billing date cannot roll forward silently', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'firstBillingDate': '2026-02-31'}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });
    test(
      'string in remindDaysBefore is rejected at decode, not deep in the DB',
      () {
        // `List.cast<int>()` is lazy: this used to decode fine and then blow up
        // inside the import transaction with an unhandled TypeError.
        expect(
          () => BackupCodec.decodeJson(
            _backup([
              _sub({
                'remindDaysBefore': ['DROP TABLE'],
              }),
            ]),
          ),
          throwsA(isA<BackupFormatException>()),
        );
      },
    );

    test('unsupported reminder offsets are rejected', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({
              'remindDaysBefore': [999],
            }),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('negative and absurd prices are rejected', () {
      for (final price in [-1, 999999999999]) {
        expect(
          () => BackupCodec.decodeJson(
            _backup([
              _sub({'priceMinor': price}),
            ]),
          ),
          throwsA(isA<BackupFormatException>()),
          reason: 'priceMinor $price should be rejected',
        );
      }
    });

    test('a double price does not throw a raw TypeError', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'priceMinor': 15.99}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('year-1000 billing dates are rejected (renewal loops would hang)', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'firstBillingDate': '1000-01-01'}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test(
      'bogus currency codes are rejected before hitting the CHECK column',
      () {
        expect(
          () => BackupCodec.decodeJson(
            _backup([
              _sub({'currency': 'NOT-A-CURRENCY'}),
            ]),
          ),
          throwsA(isA<BackupFormatException>()),
        );
      },
    );

    test('zero-day custom cycles are rejected', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'cycle': 'custom:0'}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('non-object rows and non-list sections are rejected', () {
      expect(
        () => BackupCodec.decodeJson(
          jsonEncode({
            'app': 'Subtrack',
            'version': 1,
            'subscriptions': [42],
          }),
        ),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupCodec.decodeJson(
          jsonEncode({'app': 'Subtrack', 'version': 1, 'subscriptions': 'x'}),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('oversized files are refused instead of exhausting memory', () {
      final rows = List.generate(20001, (i) => _sub({'id': i}));
      expect(
        () => BackupCodec.decodeJson(_backup(rows)),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('absurdly long text is refused', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'name': 'A' * 5000}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('empty and over-120-char names are rejected (DB CHECK match)', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'name': ''}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'name': 'A' * 121}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('out-of-range custom cycles are rejected (match the add form)', () {
      expect(
        () => BackupCodec.decodeJson(
          _backup([
            _sub({'cycle': 'custom:99999999'}),
          ]),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('maxFileBytes is small enough to catch a giant file early', () {
      // The caller checks file.length() against this before reading; a real
      // 20k-row backup is a few MB, so the cap must be modest.
      expect(BackupCodec.maxFileBytes, lessThanOrEqualTo(64 * 1024 * 1024));
    });

    test('a well-formed backup still round-trips', () {
      final data = BackupCodec.decodeJson(_backup([_sub()]));
      expect(data.subscriptions.single.name, 'Netflix');
      expect(data.subscriptions.single.cycle, const BillingCycle.monthly());
    });
  });

  group('CSV formula injection', () {
    Subscription named(String name) => Subscription(
      id: 1,
      name: name,
      category: SubCategory.other,
      priceMinor: 100,
      currencyCode: 'USD',
      cycle: const BillingCycle.monthly(),
      firstBillingDate: DateTime(2026, 1, 1),
      status: SubStatus.active,
      createdAt: DateTime(2026, 1, 1),
    );

    test('formula triggers are neutralized with a leading apostrophe', () {
      for (final payload in [
        '=HYPERLINK("http://evil.example","Click")',
        '+1+1',
        '-1+1',
        '@SUM(A1:A9)',
        '  =1+1',
        '\n=1+1',
      ]) {
        final csv = BackupCodec.encodeCsv([named(payload)]);
        final dataRow = csv.split('\r\n')[1];
        expect(
          dataRow.startsWith("'") || dataRow.startsWith("\"'"),
          isTrue,
          reason: 'payload "$payload" must not start a formula cell',
        );
      }
    });

    test('a comma-containing formula stays quoted AND neutralized', () {
      final csv = BackupCodec.encodeCsv([named('=cmd|calc,x')]);
      expect(csv, contains('"\'=cmd|calc,x"'));
    });

    test('ordinary names are untouched', () {
      final csv = BackupCodec.encodeCsv([named('Netflix')]);
      expect(csv.split('\r\n')[1], startsWith('Netflix,'));
    });
  });
}
