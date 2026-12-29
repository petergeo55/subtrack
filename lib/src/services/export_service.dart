import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/backup/backup_codec.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/subscription_repository.dart';
import 'bounded_picker.dart';

/// JSON backup, CSV and PDF export, plus backup import.
///
/// **Export goes through the Android share sheet, not a save dialog.**
/// `file_selector` implements `getSavePath()` only on desktop and web — on
/// Android it throws `UnimplementedError`, which silently broke every export
/// in the app. Sharing an [XFile] opens the system sheet where "Save to
/// Files", Drive, mail and messaging apps all appear, so the user still picks
/// the destination and the app still needs no storage permission.
class ExportService {
  ExportService(this._subs);

  final SubscriptionRepository _subs;

  /// Returns true if the share sheet was opened, false if the user dismissed
  /// it without picking a target.
  Future<bool> exportJson(
    AppSettings settings, {
    required Future<bool> Function() beforeShare,
  }) async {
    final data = BackupCodec.encodeJson(
      subscriptions: await _subs.getAll(),
      priceChanges: await _subs.getAllPriceChanges(),
      renewals: await _subs.getAllRenewals(),
      partners: await _subs.getAllPartners(),
      partnerPayments: await _subs.getAllPartnerPayments(),
      settings: settings.toBackupMap(),
    );
    return _share(
      beforeShare: beforeShare,
      bytes: Uint8List.fromList(utf8.encode(data)),
      name: 'subtrack-backup-${_stamp()}.json',
      mime: 'application/json',
    );
  }

  /// CSV of subscriptions (Premium).
  Future<bool> exportCsv({required Future<bool> Function() beforeShare}) async {
    final csv = BackupCodec.encodeCsv(await _subs.getAll());
    return _share(
      beforeShare: beforeShare,
      bytes: Uint8List.fromList(utf8.encode(csv)),
      name: 'subtrack-${_stamp()}.csv',
      mime: 'text/csv',
    );
  }

  /// Shares an already-built PDF report (Premium). Building the bytes is
  /// [PdfReport]'s job — this method only owns the destination.
  Future<bool> savePdf(
    Uint8List bytes, {
    required Future<bool> Function() beforeShare,
  }) {
    return _share(
      beforeShare: beforeShare,
      bytes: bytes,
      name: 'subtrack-report-${_stamp()}.pdf',
      mime: 'application/pdf',
    );
  }

  /// Android share_plus copies into its own provider directory. Remove
  /// our source even when sharing is cancelled or throws.
  Future<bool> _share({
    required Future<bool> Function() beforeShare,
    required Uint8List bytes,
    required String name,
    required String mime,
  }) async {
    final dir = await getTemporaryDirectory();
    final staging = await dir.createTemp('subtrack-');
    final file = File('${staging.path}/$name');
    try {
      await file.writeAsBytes(bytes, flush: true);

      if (!await beforeShare()) return false;
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mime, name: name)],
        ),
      );
      return result.status == ShareResultStatus.success;
    } finally {
      try {
        if (await file.exists()) await file.delete();
        await staging.delete();
      } on FileSystemException {
        // Cache eviction is best effort.
      }
    }
  }

  /// Lets the user pick a backup file; parses and returns it (validation
  /// errors surface as [BackupFormatException]). Applying it to the DB is the
  /// caller's job so the UI can confirm the destructive replace first.
  Future<BackupData?> pickAndParseBackup() => pickBounded(
    type: const XTypeGroup(
      label: 'JSON',
      extensions: ['json'],
      mimeTypes: ['application/json'],
    ),
    limit: BackupCodec.maxFileBytes,
    image: false,
    tooLarge: const BackupFormatException('Backup file is too large.'),
    read: (file, _) async {
      // Decode bytes explicitly so Arabic survives in-memory XFiles too.
      final raw = utf8.decode(await file.readAsBytes());
      return BackupCodec.decodeJson(raw);
    },
  );

  static String _stamp() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}';
  }
}
