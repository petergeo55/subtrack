import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/backup/backup_codec.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/subscription_repository.dart';

/// JSON backup, CSV and PDF export, plus backup import.
///
/// **Export goes through the Android share sheet, not a save dialog.**
/// `file_selector` implements `getSavePath()` only on desktop and web — on
/// Android it throws `UnimplementedError`, which silently broke every export
/// in the app. Sharing an [XFile] opens the system sheet where "Save to
/// Files", Drive, mail and messaging apps all appear, so the user still picks
/// the destination and the app still needs no storage permission.
///
/// Import stays on `file_selector`: `openFile()` *is* implemented on Android.
class ExportService {
  ExportService(this._subs);

  final SubscriptionRepository _subs;

  /// Returns true if the share sheet was opened, false if the user dismissed
  /// it without picking a target.
  Future<bool> exportJson(AppSettings settings) async {
    final data = BackupCodec.encodeJson(
      subscriptions: await _subs.getAll(),
      priceChanges: await _subs.getAllPriceChanges(),
      renewals: await _subs.getAllRenewals(),
      partners: await _subs.getAllPartners(),
      partnerPayments: await _subs.getAllPartnerPayments(),
      settings: settings.toBackupMap(),
    );
    return _share(
      bytes: Uint8List.fromList(utf8.encode(data)),
      name: 'subtrack-backup-${_stamp()}.json',
      mime: 'application/json',
    );
  }

  /// CSV of subscriptions (Premium).
  Future<bool> exportCsv() async {
    final csv = BackupCodec.encodeCsv(await _subs.getAll());
    return _share(
      bytes: Uint8List.fromList(utf8.encode(csv)),
      name: 'subtrack-${_stamp()}.csv',
      mime: 'text/csv',
    );
  }

  /// Shares an already-built PDF report (Premium). Building the bytes is
  /// [PdfReport]'s job — this method only owns the destination.
  Future<bool> savePdf(Uint8List bytes) {
    return _share(
      bytes: bytes,
      name: 'subtrack-report-${_stamp()}.pdf',
      mime: 'application/pdf',
    );
  }

  /// Writes [bytes] to a private cache file and hands it to the system share
  /// sheet. The cache copy is the only way to expose a file to other apps
  /// without a storage permission; Android reclaims the directory on its own,
  /// and each export overwrites its predecessor by name.
  Future<bool> _share({
    required Uint8List bytes,
    required String name,
    required String mime,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mime, name: name)]),
    );
    return result.status == ShareResultStatus.success;
  }

  /// Lets the user pick a backup file; parses and returns it (validation
  /// errors surface as [BackupFormatException]). Applying it to the DB is the
  /// caller's job so the UI can confirm the destructive replace first.
  Future<BackupData?> pickAndParseBackup() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: ['application/json'],
        ),
      ],
    );
    if (file == null) return null;
    // Check the size BEFORE reading the file into memory. The codec's row and
    // text caps only kick in after the whole file is materialized and parsed,
    // so a multi-GB file renamed to .json would OOM the process on
    // readAsString/jsonDecode. A legitimate backup (max 20k rows) is a few MB.
    if (await file.length() > BackupCodec.maxFileBytes) {
      throw const BackupFormatException('Backup file is too large.');
    }

    // NOT `file.readAsString()`. On Android, file_selector returns an
    // in-memory XFile.fromData, and cross_file decodes those bytes with
    // `String.fromCharCodes` — which treats every byte as a code unit and
    // ignores the encoding entirely. Any non-ASCII text (every Arabic name
    // in a backup) comes back as mojibake. Decoding the bytes as UTF-8
    // ourselves is the only correct read; `allowMalformed` keeps a corrupt
    // file a clean parse failure instead of a crash.
    final raw = utf8.decode(await file.readAsBytes(), allowMalformed: true);
    return BackupCodec.decodeJson(raw);
  }

  static String _stamp() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}';
  }
}
