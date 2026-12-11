import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/domain/logic/fx.dart';
import 'package:subtrack/src/domain/models/billing_cycle.dart';
import 'package:subtrack/src/domain/models/subscription.dart';
import 'package:subtrack/src/services/pdf_report.dart';

/// The report loads bundled fonts and shapes Arabic — the whole thing runs
/// silently behind a spinner in the app, so a broken asset path or a bad
/// widget tree would only surface as "nothing happened" for the user.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Subscription sub({
    required int id,
    required String name,
    BillingCycle cycle = const BillingCycle.monthly(),
    int priceMinor = 1599,
    String currency = 'USD',
    SubStatus status = SubStatus.active,
  }) {
    return Subscription(
      id: id,
      name: name,
      category: SubCategory.entertainment,
      priceMinor: priceMinor,
      currencyCode: currency,
      cycle: cycle,
      firstBillingDate: DateTime(2026, 1, 20),
      status: status,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  final subs = [
    sub(id: 1, name: 'Netflix'),
    sub(id: 2, name: 'Spotify', priceMinor: 999),
    sub(
      id: 3,
      name: 'Adobe',
      cycle: const BillingCycle.yearly(),
      priceMinor: 59999,
    ),
    sub(id: 4, name: 'Paused One', status: SubStatus.paused),
  ];
  final fx = FxConverter(displayCurrency: 'USD', rates: const {});

  Future<void> expectValidPdf({
    required String locale,
    required bool rtl,
    required List<Subscription> data,
  }) async {
    // The app gets this for free from the Flutter localization delegates.
    await initializeDateFormatting(locale);
    final l10n = await AppLocalizations.delegate.load(Locale(locale));
    final bytes = await PdfReport.build(
      l10n: l10n,
      locale: locale,
      rtl: rtl,
      displayCurrency: 'USD',
      subs: data,
      fx: fx,
    );
    expect(bytes, isNotEmpty);
    // Every PDF starts with the %PDF- magic and ends with an EOF marker.
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(String.fromCharCodes(bytes.skip(bytes.length - 6)), contains('EOF'));
  }

  test('builds a valid English report', () async {
    await expectValidPdf(locale: 'en', rtl: false, data: subs);
  });

  test('builds a valid Arabic (RTL) report', () async {
    await expectValidPdf(locale: 'ar', rtl: true, data: subs);
  });

  test('builds a report with no subscriptions at all', () async {
    // Empty state must not divide by zero or emit an invalid document.
    await expectValidPdf(locale: 'en', rtl: false, data: const []);
  });

  test('builds a report when every subscription is inactive', () async {
    await expectValidPdf(
      locale: 'ar',
      rtl: true,
      data: [sub(id: 9, name: 'Archived', status: SubStatus.archived)],
    );
  });
}
