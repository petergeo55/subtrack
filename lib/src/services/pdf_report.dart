import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/l10n_ext.dart';
import '../core/utils/money.dart';
import '../domain/logic/fx.dart';
import '../domain/logic/insights.dart';
import '../domain/logic/renewal_calc.dart';
import '../domain/models/subscription.dart';

/// Builds the Premium monthly PDF report — entirely offline. Amiri is
/// bundled because the PDF engine shapes Arabic itself and Inter has no
/// Arabic glyphs; the font covers Latin too, so one theme serves both
/// locales.
class PdfReport {
  const PdfReport._();

  static const _indigo = PdfColor.fromInt(0xFF4F46E5);
  static const _muted = PdfColor.fromInt(0xFF64748B);
  static const _line = PdfColor.fromInt(0xFFE2E8F0);

  static Future<Uint8List> build({
    required AppLocalizations l10n,
    required String locale,
    required bool rtl,
    required String displayCurrency,
    required List<Subscription> subs,
    required FxConverter fx,
  }) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Amiri-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Amiri-Bold.ttf'),
    );

    final now = DateTime.now();
    final active =
        subs.where((s) => s.status == SubStatus.active).toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final monthly = SpendingInsights.monthlyTotal(subs, fx, now: now);
    final yearly = SpendingInsights.yearlyTotal(subs, fx, now: now);
    final byCategory = SpendingInsights.byCategory(subs, fx, now: now);
    final forecast = SpendingInsights.upcomingCharges(subs, fx, now: now);

    String money(num minor) => Money.format(minor.round(), displayCurrency);
    final monthTitle = DateFormat.yMMMM(locale).format(now);

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Subtrack',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: _indigo,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    '${l10n.pdfReportTitle} — $monthTitle',
                    style: const pw.TextStyle(fontSize: 13),
                  ),
                ],
              ),
              pw.Text(
                l10n.pdfGeneratedOn(DateFormat.yMMMd(locale).format(now)),
                style: const pw.TextStyle(fontSize: 9, color: _muted),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Divider(color: _line, thickness: 1),
          pw.SizedBox(height: 10),

          // Summary tiles
          pw.Row(
            children: [
              _tile(l10n.pdfMonthlyTotal, money(monthly.minor)),
              pw.SizedBox(width: 10),
              _tile(l10n.pdfYearlyTotal, money(yearly.minor)),
              pw.SizedBox(width: 10),
              _tile(l10n.pdfActiveCount, '${active.length}'),
            ],
          ),
          pw.SizedBox(height: 16),

          // Category breakdown
          if (byCategory.isNotEmpty) ...[
            _sectionTitle(l10n.pdfByCategory),
            pw.Table(
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(color: _line, width: 0.5),
              ),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(2),
              },
              children: [
                for (final c in byCategory)
                  pw.TableRow(
                    children: [
                      _cell(c.category.label(l10n)),
                      _cell(money(c.minor), alignEnd: !rtl),
                    ],
                  ),
              ],
            ),
            pw.SizedBox(height: 16),
          ],

          // Subscriptions table
          _sectionTitle(l10n.pdfSubsTable),
          pw.Table(
            border: const pw.TableBorder(
              horizontalInside: pw.BorderSide(color: _line, width: 0.5),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFF1F5F9),
                ),
                children: [
                  _cell(l10n.pdfColService, bold: true),
                  _cell(l10n.pdfColPrice, bold: true),
                  _cell(l10n.pdfColCycle, bold: true),
                  _cell(l10n.pdfColNext, bold: true),
                ],
              ),
              for (final s in active)
                pw.TableRow(
                  children: [
                    _cell(s.name),
                    _cell(Money.format(s.priceMinor, s.currencyCode)),
                    _cell(s.cycle.label(l10n)),
                    _cell(
                      DateFormat.yMMMd(locale).format(
                        RenewalCalculator.nextRenewal(
                          s.firstBillingDate,
                          s.cycle,
                          after: now,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          pw.SizedBox(height: 16),

          // 30-day forecast
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFFEEF2FF),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  l10n.pdfNext30,
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  money(forecast.totalMinor),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: _indigo,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _tile(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _line),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _cell(String text, {bool bold = false, bool alignEnd = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 6),
      child: pw.Text(
        text,
        textAlign: alignEnd ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
