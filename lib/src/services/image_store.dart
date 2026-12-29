import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';

import 'bounded_picker.dart';

/// Stores user-picked subscription images inside the app documents dir so
/// they survive gallery cleanups and need no storage permissions (the pick
/// itself goes through the system photo picker / SAF).
class ImageStore {
  const ImageStore._();

  static const _dirName = 'sub_images';

  /// The picker returns whatever the user chose — a 2 GB "image" would OOM the
  /// process on readAsBytes. Icons never need more than a few MB.
  static const maxBytes = 12 * 1024 * 1024;

  /// Lets the user pick an image and copies it into app storage.
  /// Returns the stored absolute path, or null if cancelled.
  static Future<String?> pickAndStore({required int subscriptionId}) =>
      pickBounded(
        type: const XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'webp'],
          mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
        ),
        image: true,
        limit: maxBytes,
        tooLarge: const ImageTooLargeException(),
        read: (file, name) => _store(file, name, subscriptionId),
      );

  static Future<String> _store(XFile file, String name, int subscriptionId) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}$_dirName');
    await dir.create(recursive: true);

    final ext = _extension(name);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = File(
      '${dir.path}${Platform.pathSeparator}sub_${subscriptionId}_$stamp$ext',
    );
    await target.writeAsBytes(await file.readAsBytes());
    return target.path;
  }

  /// Run once after the first successful subscription query. Never follow
  /// links or remove an unfamiliar file or a photo from a recent edit.
  static Future<void> sweep(Iterable<String> referenced) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}${Platform.pathSeparator}$_dirName');
      final keep = referenced.map((p) => File(p).uri.pathSegments.last).toSet();
      final cutoff = DateTime.now().subtract(const Duration(hours: 1));
      final pattern = RegExp(r'^sub_\d+_\d+\.(jpg|jpeg|webp|png)$');
      await for (final file in dir.list(followLinks: false)) {
        if (file is! File) continue;
        final name = file.uri.pathSegments.last;
        if (pattern.hasMatch(name) &&
            !keep.contains(name) &&
            (await file.lastModified()).isBefore(cutoff)) {
          await file.delete();
        }
      }
    } catch (_) {
      // Storage may be unavailable. No cleanup is required for startup.
    }
  }

  /// Deletes a stored image; ignores files outside our directory or already
  /// gone (import from another device, manual cleanup...).
  static Future<void> delete(String? path) async {
    if (path == null || !path.contains(_dirName)) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Losing an orphan image beats crashing a delete flow.
    }
  }

  /// Whitelist-only. The stored filename is built from ints plus this
  /// extension, so a hostile `file.name` can never steer the write path.
  static String _extension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot == -1) return '.jpg';
    final ext = name.substring(dot).toLowerCase();
    return const {'.jpg', '.jpeg', '.png', '.webp'}.contains(ext)
        ? ext
        : '.jpg';
  }
}

class ImageTooLargeException implements Exception {
  const ImageTooLargeException();
}
