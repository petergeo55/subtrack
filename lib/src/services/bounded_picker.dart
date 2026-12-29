import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

/// Android streams the document into a size-limited private cache file.
/// Only that temporary copy belongs to us, never the original document.
Future<T?> pickBounded<T>({
  required XTypeGroup type,
  required int limit,
  required bool image,
  required Exception tooLarge,
  required Future<T> Function(XFile file, String name) read,
}) async {
  if (!Platform.isAndroid) {
    final file = await openFile(acceptedTypeGroups: [type]);
    if (file == null) return null;
    if (await file.length() > limit) throw tooLarge;
    return read(file, file.name);
  }

  final List<String>? picked;
  try {
    picked = await const MethodChannel('subtrack/files')
        .invokeListMethod<String>('pick', {'limit': limit, 'image': image});
  } on PlatformException catch (e) {
    if (e.code == 'too_large') throw tooLarge;
    rethrow;
  }
  if (picked == null) return null;
  final copy = File(picked.first);
  try {
    return await read(XFile(copy.path), 'picked.${picked.last}');
  } finally {
    try {
      await copy.delete();
    } on FileSystemException {
      // Cache files can be evicted by Android.
    }
  }
}
