import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/backup/backup_codec.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';

/// Regression guard for a bug that silently corrupted real user data:
/// `XFile.readAsString()` on Android decodes in-memory bytes with
/// `String.fromCharCodes`, which ignores UTF-8 and turns every Arabic
/// character into two broken symbols. Importing an Arabic backup restored
/// mojibake. `ExportService.pickAndParseBackup` now decodes the bytes as
/// UTF-8 itself; these tests pin the byte-level contract it relies on.
void main() {
  final arabicSub = Subscription(
    id: 1,
    name: 'اشتراك تجريبي',
    category: SubCategory.entertainment,
    priceMinor: 12000,
    currencyCode: 'EGP',
    cycle: const BillingCycle.monthly(),
    firstBillingDate: DateTime(2026, 7, 5),
    status: SubStatus.active,
    notes: 'ملاحظة بالعربي',
    paymentMethod: 'فيزا',
    createdAt: DateTime(2026, 7, 1),
  );

  final arabicPartner = Partner(
    id: 2,
    subscriptionId: 1,
    name: 'مازن أحمد',
    shareMinor: 6000,
    createdAt: DateTime(2026, 7, 2),
  );

  String encoded() => BackupCodec.encodeJson(
    subscriptions: [arabicSub],
    priceChanges: const [],
    renewals: const [],
    partners: [arabicPartner],
    settings: const {},
  );

  test('Arabic survives a UTF-8 byte roundtrip', () {
    // Exactly what the import path does: encode to bytes, decode as UTF-8.
    final bytes = utf8.encode(encoded());
    final decoded = BackupCodec.decodeJson(utf8.decode(bytes));

    expect(decoded.subscriptions.single.name, 'اشتراك تجريبي');
    expect(decoded.subscriptions.single.notes, 'ملاحظة بالعربي');
    expect(decoded.subscriptions.single.paymentMethod, 'فيزا');
    expect(decoded.partners.single.name, 'مازن أحمد');
  });

  test('String.fromCharCodes mangles the same bytes — the bug we fixed', () {
    final bytes = utf8.encode(encoded());
    final wrong = String.fromCharCodes(bytes);

    // Proves the two paths genuinely differ, so this test fails loudly if
    // anyone "simplifies" the import back to readAsString().
    expect(wrong, isNot(equals(utf8.decode(bytes))));
    final mangled = BackupCodec.decodeJson(wrong);
    expect(mangled.subscriptions.single.name, isNot('اشتراك تجريبي'));
  });

  test('emoji (surrogate pairs) survive too', () {
    final withEmoji = BackupCodec.encodeJson(
      subscriptions: [arabicSub.copyWith(emoji: '🎬', name: 'Netflix 🍿')],
      priceChanges: const [],
      renewals: const [],
      settings: const {},
    );
    final decoded = BackupCodec.decodeJson(
      utf8.decode(utf8.encode(withEmoji)),
    );
    expect(decoded.subscriptions.single.emoji, '🎬');
    expect(decoded.subscriptions.single.name, 'Netflix 🍿');
  });

  test('malformed bytes degrade to a parse error, not a crash', () {
    // A truncated multi-byte sequence — what a half-copied file looks like.
    final bad = <int>[...utf8.encode('{"app":"Subtrack","name":"'), 0xD8];
    final raw = utf8.decode(bad, allowMalformed: true);
    expect(
      () => BackupCodec.decodeJson(raw),
      throwsA(isA<BackupFormatException>()),
    );
  });
}
