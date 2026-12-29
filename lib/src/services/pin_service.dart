import 'dart:async';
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
  static const _kAttempts = 'pinAttempts';
  static const _kUntil = 'pinLockedUntil';
  static const _limit = 5;

  /// Number of digits the UI collects.
  static const pinLength = 4;

  bool get hasPin => (_prefs.getString(_kHash) ?? '').isNotEmpty;

  Future<void> setPin(String pin) async {
    final salt = _newSalt();
    await _prefs.setString(_kSalt, salt);
    await _prefs.setString(_kHash, _hash(pin, salt));
    await resetAttempts();
  }

  bool verify(String pin, {DateTime? now}) {
    now ??= DateTime.now();
    if (lockoutRemaining(now: now) > Duration.zero) return false;
    final salt = _prefs.getString(_kSalt);
    final stored = _prefs.getString(_kHash);
    if (salt == null || stored == null || stored.isEmpty) return false;
    if (_constEquals(_hash(pin, salt), stored)) {
      unawaited(resetAttempts());
      return true;
    }

    // SharedPreferences updates its in-memory cache synchronously.
    final attempts = (_prefs.getInt(_kAttempts) ?? 0) + 1;
    unawaited(_prefs.setInt(_kAttempts, attempts));
    if (attempts >= _limit) _startWait(now, _step(attempts));
    return false;
  }

  static Duration _step(int attempts) {
    final shift = (attempts - _limit).clamp(0, 5);
    return Duration(seconds: min(30 << shift, 15 * 60));
  }

  void _startWait(DateTime now, Duration step) {
    unawaited(_prefs.setInt(_kUntil, now.add(step).millisecondsSinceEpoch));
  }

  Duration lockoutRemaining({DateTime? now}) {
    final until = _prefs.getInt(_kUntil);
    if (until == null || !hasPin) return Duration.zero;
    now ??= DateTime.now();
    final left = until - now.millisecondsSinceEpoch;
    if (left <= 0) return Duration.zero;

    // Rebase after a clock rollback. Moving the clock forward can shorten a wait.
    final step = _step(_prefs.getInt(_kAttempts) ?? 0);
    if (left > step.inMilliseconds) {
      _startWait(now, step);
      return step;
    }
    return Duration(milliseconds: left);
  }

  Future<void> resetAttempts() async {
    await Future.wait([_prefs.remove(_kAttempts), _prefs.remove(_kUntil)]);
  }

  Future<void> clear() async {
    await _prefs.remove(_kHash);
    await _prefs.remove(_kSalt);
    await resetAttempts();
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
