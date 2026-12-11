import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/domain/logic/fx.dart';
import 'package:subtrack/src/domain/logic/insights.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

Subscription sub({
  required int id,
  String name = 'Sub',
  BillingCycle cycle = const BillingCycle.monthly(),
  required DateTime first,
  int priceMinor = 1000,
  String currency = 'EGP',
  SubStatus status = SubStatus.active,
}) {
  return Subscription(
    id: id,
    name: name,
    category: SubCategory.entertainment,
    priceMinor: priceMinor,
    currencyCode: currency,
    cycle: cycle,
    firstBillingDate: first,
    status: status,
    createdAt: first,
  );
}

void main() {
  final fx = FxConverter(displayCurrency: 'EGP', rates: const {});

  group('SpendingInsights.partnerDebt', () {
    // Monthly sub anchored on the 20th; "now" is July 10 → current period's
    // renewal is July 20.
    final netflix = sub(id: 1, first: DateTime(2026, 1, 20));
    final now = DateTime(2026, 7, 10);

    test('unpaid share counts toward the total', () {
      final partners = [
        Partner(
          id: 11,
          subscriptionId: 1,
          name: 'Mazen',
          shareMinor: 5000,
          createdAt: now,
        ),
      ];
      final debt = SpendingInsights.partnerDebt(
        [netflix],
        partners,
        const [],
        fx,
        now: now,
      );
      expect(debt.totalMinor, 5000);
      expect(debt.unpaidCount, 1);
    });

    test('a payment for the current period clears the debt', () {
      final partners = [
        Partner(
          id: 11,
          subscriptionId: 1,
          name: 'Mazen',
          shareMinor: 5000,
          createdAt: now,
        ),
      ];
      final payments = [
        PartnerPayment(
          partnerId: 11,
          periodDue: DateTime(2026, 7, 20),
          paidAt: now,
        ),
      ];
      final debt = SpendingInsights.partnerDebt(
        [netflix],
        partners,
        payments,
        fx,
        now: now,
      );
      expect(debt.totalMinor, 0);
      expect(debt.unpaidCount, 0);
    });

    test('a payment for a PAST period does not clear the current one', () {
      final partners = [
        Partner(
          id: 11,
          subscriptionId: 1,
          name: 'Mazen',
          shareMinor: 5000,
          createdAt: now,
        ),
      ];
      final payments = [
        PartnerPayment(
          partnerId: 11,
          periodDue: DateTime(2026, 6, 20),
          paidAt: now,
        ),
      ];
      final debt = SpendingInsights.partnerDebt(
        [netflix],
        partners,
        payments,
        fx,
        now: now,
      );
      expect(debt.totalMinor, 5000);
      expect(debt.unpaidCount, 1);
    });

    test('paused/archived subscriptions are excluded', () {
      final paused = sub(
        id: 2,
        first: DateTime(2026, 1, 5),
        status: SubStatus.paused,
      );
      final partners = [
        Partner(
          id: 21,
          subscriptionId: 2,
          name: 'Omar',
          shareMinor: 3000,
          createdAt: now,
        ),
      ];
      final debt = SpendingInsights.partnerDebt(
        [paused],
        partners,
        const [],
        fx,
        now: now,
      );
      expect(debt.totalMinor, 0);
      expect(debt.unpaidCount, 0);
    });

    test('sums across multiple subs and partners', () {
      final spotify = sub(id: 3, first: DateTime(2026, 2, 3));
      final partners = [
        Partner(
          id: 11,
          subscriptionId: 1,
          name: 'A',
          shareMinor: 5000,
          createdAt: now,
        ),
        Partner(
          id: 12,
          subscriptionId: 1,
          name: 'B',
          shareMinor: 4000,
          createdAt: now,
        ),
        Partner(
          id: 31,
          subscriptionId: 3,
          name: 'C',
          shareMinor: 2500,
          createdAt: now,
        ),
      ];
      // B paid for the current Netflix period.
      final payments = [
        PartnerPayment(
          partnerId: 12,
          periodDue: DateTime(2026, 7, 20),
          paidAt: now,
        ),
      ];
      final debt = SpendingInsights.partnerDebt(
        [netflix, spotify],
        partners,
        payments,
        fx,
        now: now,
      );
      expect(debt.totalMinor, 5000 + 2500);
      expect(debt.unpaidCount, 2);
    });
  });

  group('Backup v2 partners roundtrip', () {
    final subscription = sub(id: 1, first: DateTime(2026, 1, 20));
    final partners = [
      Partner(
        id: 7,
        subscriptionId: 1,
        name: 'مازن',
        shareMinor: 5000,
        createdAt: DateTime(2026, 7, 1),
      ),
    ];
    final payments = [
      PartnerPayment(
        partnerId: 7,
        periodDue: DateTime(2026, 7, 20),
        paidAt: DateTime(2026, 7, 5, 14, 30),
      ),
    ];

    test('partners and payments survive encode/decode', () {
      final json = BackupCodec.encodeJson(
        subscriptions: [subscription],
        priceChanges: const [],
        renewals: const [],
        partners: partners,
        partnerPayments: payments,
        settings: const {},
      );
      final decoded = BackupCodec.decodeJson(json);
      expect(decoded.partners.length, 1);
      expect(decoded.partners[0].name, 'مازن');
      expect(decoded.partners[0].shareMinor, 5000);
      expect(decoded.partners[0].subscriptionId, 1);
      expect(decoded.partnerPayments.length, 1);
      expect(decoded.partnerPayments[0].partnerId, 7);
      expect(decoded.partnerPayments[0].periodDue, DateTime(2026, 7, 20));
    });

    test('v1 backups without partner arrays still import', () {
      final doc =
          jsonDecode(
                BackupCodec.encodeJson(
                  subscriptions: [subscription],
                  priceChanges: const [],
                  renewals: const [],
                  settings: const {},
                ),
              )
              as Map<String, Object?>;
      // A real v1 file predates both arrays and declares version 1.
      doc['version'] = 1;
      doc.remove('partners');
      doc.remove('partnerPayments');

      final decoded = BackupCodec.decodeJson(jsonEncode(doc));
      expect(decoded.subscriptions.length, 1);
      expect(decoded.partners, isEmpty);
      expect(decoded.partnerPayments, isEmpty);
    });

    test('oversized partner name is rejected', () {
      final json = BackupCodec.encodeJson(
        subscriptions: [subscription],
        priceChanges: const [],
        renewals: const [],
        partners: [
          Partner(
            id: 1,
            subscriptionId: 1,
            name: 'x' * 61,
            shareMinor: 100,
            createdAt: DateTime(2026, 1, 1),
          ),
        ],
        settings: const {},
      );
      expect(
        () => BackupCodec.decodeJson(json),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('negative share is rejected', () {
      final json = BackupCodec.encodeJson(
        subscriptions: [subscription],
        priceChanges: const [],
        renewals: const [],
        partners: [
          Partner(
            id: 1,
            subscriptionId: 1,
            name: 'ok',
            shareMinor: -5,
            createdAt: DateTime(2026, 1, 1),
          ),
        ],
        settings: const {},
      );
      expect(
        () => BackupCodec.decodeJson(json),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });

  group('custom reminder offsets in backups', () {
    test('offset 30 (premium custom) is now importable', () {
      final s = sub(
        id: 1,
        first: DateTime(2026, 1, 20),
      ).copyWith(remindDaysBefore: const [1, 14, 30]);
      final json = BackupCodec.encodeJson(
        subscriptions: [s],
        priceChanges: const [],
        renewals: const [],
        settings: const {},
      );
      final decoded = BackupCodec.decodeJson(json);
      expect(decoded.subscriptions[0].remindDaysBefore, [1, 14, 30]);
    });

    test('offset 31 and 0 are still rejected', () {
      for (final bad in [31, 0]) {
        final s = sub(
          id: 1,
          first: DateTime(2026, 1, 20),
        ).copyWith(remindDaysBefore: [bad]);
        final json = BackupCodec.encodeJson(
          subscriptions: [s],
          priceChanges: const [],
          renewals: const [],
          settings: const {},
        );
        expect(
          () => BackupCodec.decodeJson(json),
          throwsA(isA<BackupFormatException>()),
          reason: 'offset $bad must be rejected',
        );
      }
    });
  });
}
