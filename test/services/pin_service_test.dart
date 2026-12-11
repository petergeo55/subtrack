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
    expect(pins.verify('1234'), isFalse);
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
