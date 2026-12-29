import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/src/services/pin_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PinService> makeService() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return PinService(prefs);
  }

  test('a fresh install has no PIN', () async {
    final pins = await makeService();
    expect(pins.hasPin, isFalse);
    for (var i = 0; i < 5; i++) {
      expect(pins.verify('1234'), isFalse);
    }
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  final start = DateTime.utc(2026, 1, 1);

  Future<PinService> locked() async {
    final pins = await makeService();
    await pins.setPin('4821');
    for (var i = 0; i < 5; i++) {
      expect(pins.verify('0000', now: start), isFalse);
    }
    return pins;
  }

  test(
    'the fifth miss starts a persistent wait even for the right PIN',
    () async {
      final pins = await makeService();
      await pins.setPin('4821');
      for (var i = 0; i < 4; i++) {
        expect(pins.verify('0000', now: start), isFalse);
        expect(pins.lockoutRemaining(now: start), Duration.zero);
      }
      final restarted = PinService(await SharedPreferences.getInstance());
      expect(restarted.verify('0000', now: start), isFalse);
      expect(pins.lockoutRemaining(now: start), const Duration(seconds: 30));
      final during = start.add(const Duration(seconds: 29));
      expect(pins.verify('4821', now: during), isFalse);
      expect(pins.verify('0000', now: during), isFalse);
      expect(
        restarted.lockoutRemaining(now: during),
        const Duration(seconds: 1),
      );
      final end = start.add(const Duration(seconds: 30));
      expect(restarted.verify('4821', now: end), isTrue);
      expect(restarted.verify('0000', now: end), isFalse);
      expect(pins.lockoutRemaining(now: end), Duration.zero);
    },
  );

  test('only misses outside the wait double it, up to 15 minutes', () async {
    final pins = await locked();
    var now = start;
    for (final seconds in [30, 60, 120, 240, 480, 900, 900]) {
      expect(pins.verify('0000', now: now), isFalse);
      final wait = Duration(seconds: seconds);
      expect(pins.lockoutRemaining(now: now), wait);
      now = now.add(wait);
      expect(pins.verify('0000', now: now), isFalse);
    }
  });

  test('a clock rollback rewrites the deadline', () async {
    final pins = await locked();
    final earlier = start.subtract(const Duration(days: 1));
    expect(pins.lockoutRemaining(now: earlier), const Duration(seconds: 30));
    expect(
      pins.verify('4821', now: earlier.add(const Duration(seconds: 30))),
      isTrue,
    );
  });

  test('biometric reset, replacement and removal clear attempts', () async {
    final pins = await locked();
    await pins.resetAttempts();
    expect(pins.verify('0000', now: start), isFalse);
    expect(pins.lockoutRemaining(now: start), Duration.zero);

    final changed = await locked();
    await changed.setPin('9999');
    expect(changed.verify('0000', now: start), isFalse);
    expect(changed.lockoutRemaining(now: start), Duration.zero);
    expect(changed.verify('9999', now: start), isTrue);

    final cleared = await locked();
    await cleared.clear();
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  test('setting a PIN makes it verifiable and hasPin true', () async {
    final pins = await makeService();
    await pins.setPin('4821');
    expect(pins.hasPin, isTrue);
    expect(pins.verify('4821'), isTrue);
  });

  test('a wrong PIN is rejected', () async {
    final pins = await makeService();
    await pins.setPin('4821');
    expect(pins.verify('0000'), isFalse);
    expect(pins.verify('4822'), isFalse);
    expect(pins.verify(''), isFalse);
  });

  test('the raw PIN is never stored — only a hash', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pins = PinService(prefs);
    await pins.setPin('1357');
    final stored = prefs.getString('pinHash') ?? '';
    expect(stored, isNot(contains('1357')));
    expect(stored.length, greaterThanOrEqualTo(32)); // sha256 hex = 64 chars
  });

  test(
    'two PinService instances backed by the same prefs verify the same PIN',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await PinService(prefs).setPin('9999');
      // A fresh instance re-reading the same store must still verify it.
      expect(PinService(prefs).verify('9999'), isTrue);
    },
  );

  test('changing the PIN invalidates the old one', () async {
    final pins = await makeService();
    await pins.setPin('1111');
    await pins.setPin('2222');
    expect(pins.verify('1111'), isFalse);
    expect(pins.verify('2222'), isTrue);
  });

  test('clear() removes the PIN entirely', () async {
    final pins = await makeService();
    await pins.setPin('4821');
    await pins.clear();
    expect(pins.hasPin, isFalse);
    expect(pins.verify('4821'), isFalse);
  });

  test('same PIN set twice produces different hashes (salted)', () async {
    SharedPreferences.setMockInitialValues({});
    final prefsA = await SharedPreferences.getInstance();
    await PinService(prefsA).setPin('4821');
    final hashA = prefsA.getString('pinHash');

    SharedPreferences.setMockInitialValues({});
    final prefsB = await SharedPreferences.getInstance();
    await PinService(prefsB).setPin('4821');
    final hashB = prefsB.getString('pinHash');

    expect(hashA, isNot(equals(hashB)));
  });
}
