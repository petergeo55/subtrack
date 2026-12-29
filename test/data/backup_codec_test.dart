import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

void main() {
  final subs = [
    Subscription(
      id: 1,
      name: 'Netflix, "The" Service', // exercises CSV escaping too
      category: SubCategory.entertainment,
      priceMinor: 1599,
      currencyCode: 'USD',
      cycle: const BillingCycle.monthly(),
      firstBillingDate: DateTime(2026, 1, 20),
      status: SubStatus.active,
      paymentMethod: 'Visa •••• 4242',
      notes: 'line1\nline2',
      colorValue: 0xFFE50914,
      iconKey: 'netflix',
      remindDaysBefore: const [1, 3],
      remindSameDay: true,
      remindersEnabled: true,
      createdAt: DateTime(2026, 1, 1, 10, 30),
    ),
    Subscription(
      id: 2,
      name: 'Custom Cycle Sub',
      category: SubCategory.other,
      priceMinor: 5000,
      currencyCode: 'EGP',
      cycle: const BillingCycle.custom(45),
      firstBillingDate: DateTime(2026, 3, 5),
      status: SubStatus.paused,
      createdAt: DateTime(2026, 3, 1),
    ),
  ];
  final changes = [
    PriceChange(
      subscriptionId: 1,
      oldPriceMinor: 1549,
      newPriceMinor: 1599,
      changedAt: DateTime(2026, 5, 1),
    ),
  ];
  final renewals = [
    RenewalRecord(
      subscriptionId: 1,
      dueDate: DateTime(2026, 6, 20),
      outcome: RenewalOutcome.paid,
      amountMinor: 1599,
      currencyCode: 'USD',
      recordedAt: DateTime(2026, 6, 20, 9, 15),
    ),
  ];
  final settings = {'displayCurrency': 'USD', 'firstDayOfMonth': 1};

  group('BackupCodec JSON roundtrip', () {
    test('largest form amount survives across all monetary rows', () {
      const max = 999999999;
      final data = BackupCodec.decodeJson(
        BackupCodec.encodeJson(
          subscriptions: [subs.first.copyWith(priceMinor: max)],
          priceChanges: [
            PriceChange(
              subscriptionId: 1,
              oldPriceMinor: max - 1,
              newPriceMinor: max,
              changedAt: DateTime(2026),
            ),
          ],
          renewals: [
            RenewalRecord(
              subscriptionId: 1,
              dueDate: DateTime(2026),
              outcome: RenewalOutcome.paid,
              amountMinor: max,
              currencyCode: 'USD',
              recordedAt: DateTime(2026),
            ),
          ],
          partners: [
            Partner(
              id: 1,
              subscriptionId: 1,
              name: 'P',
              shareMinor: max,
              createdAt: DateTime(2026),
            ),
          ],
          settings: settings,
        ),
      );
      expect(data.subscriptions.single.priceMinor, max);
      expect(data.priceChanges.single.oldPriceMinor, max - 1);
      expect(data.priceChanges.single.newPriceMinor, max);
      expect(data.renewals.single.amountMinor, max);
      expect(data.partners.single.shareMinor, max);
    });

    test('never emit a file that exceeds restore limits', () {
      expect(
        () => BackupCodec.encodeJson(
          subscriptions: [subs.first.copyWith(notes: 'x' * 2001)],
          priceChanges: changes,
          renewals: renewals,
          settings: settings,
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('old rows without a parent cannot block an export', () {
      final day = DateTime(2026, 1, 20);
      final raw = BackupCodec.encodeJson(
        subscriptions: subs,
        priceChanges: [
          for (final id in [1, 99])
            PriceChange(
              subscriptionId: id,
              oldPriceMinor: 1,
              newPriceMinor: 2,
              changedAt: day,
            ),
        ],
        renewals: [
          for (final id in [1, 99])
            RenewalRecord(
              subscriptionId: id,
              dueDate: day,
              outcome: RenewalOutcome.paid,
              amountMinor: 1,
              currencyCode: 'USD',
              recordedAt: day,
            ),
        ],
        partners: [
          for (final (id, subId) in [(5, 1), (6, 99)])
            Partner(
              id: id,
              subscriptionId: subId,
              name: 'A',
              shareMinor: 1,
              createdAt: day,
            ),
        ],
        partnerPayments: [
          // 6 belongs to a dropped partner, 7 to none.
          for (final id in [5, 6, 7])
            PartnerPayment(partnerId: id, periodDue: day, paidAt: day),
        ],
        settings: settings,
      );
      final data = BackupCodec.decodeJson(raw);
      expect(data.priceChanges.single.subscriptionId, 1);
      expect(data.renewals.single.subscriptionId, 1);
      expect(data.partners.single.id, 5);
      expect(data.partnerPayments.single.partnerId, 5);
    });

    test('never silently drop an oversized budget on restore', () {
      expect(
        () => BackupCodec.encodeJson(
          subscriptions: subs,
          priceChanges: changes,
          renewals: renewals,
          settings: {...settings, 'monthlyBudgetMinor': 1000000001},
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('preserves every field', () {
      final json = BackupCodec.encodeJson(
        subscriptions: subs,
        priceChanges: changes,
        renewals: renewals,
        settings: settings,
      );
      final decoded = BackupCodec.decodeJson(json);

      expect(decoded.subscriptions.length, 2);
      final n = decoded.subscriptions[0];
      expect(n.name, subs[0].name);
      expect(n.category, SubCategory.entertainment);
      expect(n.priceMinor, 1599);
      expect(n.currencyCode, 'USD');
      expect(n.cycle, const BillingCycle.monthly());
      expect(n.firstBillingDate, DateTime(2026, 1, 20));
      expect(n.status, SubStatus.active);
      expect(n.paymentMethod, 'Visa •••• 4242');
      expect(n.notes, 'line1\nline2');
      expect(n.colorValue, 0xFFE50914);
      expect(n.iconKey, 'netflix');
      expect(n.remindDaysBefore, [1, 3]);
      expect(n.remindSameDay, isTrue);

      final c = decoded.subscriptions[1];
      expect(c.cycle, const BillingCycle.custom(45));
      expect(c.status, SubStatus.paused);

      expect(decoded.priceChanges.single.oldPriceMinor, 1549);
      expect(decoded.renewals.single.outcome, RenewalOutcome.paid);
      expect(decoded.settings['displayCurrency'], 'USD');
    });

    test('rejects non-JSON and foreign files', () {
      expect(
        () => BackupCodec.decodeJson('not json'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupCodec.decodeJson('{"app":"OtherApp","version":1}'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupCodec.decodeJson('{"app":"Subtrack","version":999}'),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('accepts the legacy SubTracker app marker (pre-rename exports)', () {
      final json = BackupCodec.encodeJson(
        subscriptions: subs.take(1).toList(),
        priceChanges: const [],
        renewals: const [],
        settings: const {},
      ).replaceFirst('"app":"Subtrack"', '"app":"SubTracker"');
      expect(BackupCodec.decodeJson(json).subscriptions, hasLength(1));
    });

    test('unknown enum values degrade to safe defaults', () {
      final json = BackupCodec.encodeJson(
        subscriptions: subs.take(1).toList(),
        priceChanges: const [],
        renewals: const [],
        settings: const {},
      ).replaceAll('"entertainment"', '"hologram"');
      final decoded = BackupCodec.decodeJson(json);
      expect(decoded.subscriptions.single.category, SubCategory.other);
    });
  });

  group('BackupCodec CSV', () {
    test('escapes commas, quotes and newlines per RFC 4180', () {
      final csv = BackupCodec.encodeCsv(subs);
      final lines = csv.split('\r\n');
      expect(
        lines.first,
        'Name,Category,Price,Currency,Billing Cycle,First Billing Date,Status,Payment Method,Notes',
      );
      expect(csv, contains('"Netflix, ""The"" Service"'));
      expect(csv, contains('"line1\nline2"'));
      expect(csv, contains('15.99'));
      expect(csv, contains('custom:45'));
      expect(csv, contains('2026-01-20'));
    });
  });
}
