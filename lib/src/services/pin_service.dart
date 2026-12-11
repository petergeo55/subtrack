import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the app-lock PIN as a salted SHA-256 hash in SharedPreferences.
///
/// This gates the UI only — the local database itself is not encrypted — so
/// it's a snooping barrier for a lost/borrowed phone, not encryption-at-rest.
/// Deliberately kept out of [AppSettings] and the backup map: a security
/// secret must never ride along to another device in an export file.
class PinService {
  PinService(this._prefs);

  final SharedPreferences _prefs;

  static const _kHash = 'pinHash';
  static const _kSalt = 'pinSalt';

  /// Number of digits the UI collects.
  static const pinLength = 4;

  bool get hasPin => (_prefs.getString(_kHash) ?? '').isNotEmpty;

  Future<void> setPin(String pin) async {
    final salt = _newSalt();
    await _prefs.setString(_kSalt, salt);
    await _prefs.setString(_kHash, _hash(pin, salt));
  }

  bool verify(String pin) {
    final salt = _prefs.getString(_kSalt);
    final stored = _prefs.getString(_kHash);
    if (salt == null || stored == null || stored.isEmpty) return false;
    return _constEquals(_hash(pin, salt), stored);
  }

  Future<void> clear() async {
    await _prefs.remove(_kHash);
    await _prefs.remove(_kSalt);
  }

  static String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt|$pin')).toString();

  static String _newSalt() {
    final r = Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// Length-independent comparison so a wrong PIN can't be inferred from how
  /// long the check takes.
  static bool _constEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
