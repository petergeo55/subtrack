import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/src/data/db/database.dart';
import 'package:subtrack/src/data/repositories/subscription_repository.dart';
import 'package:subtrack/src/services/export_service.dart';
import 'package:subtrack/src/services/image_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('subtrack_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('profile strips network and advertising permissions', () {
    final xml = File('android/app/src/profile/AndroidManifest.xml').readAsStringSync();
    for (final permission in ['android.permission.INTERNET', 'com.google.android.gms.permission.AD_ID']) {
      expect(xml, contains('android:name="$permission" tools:node="remove"'));
    }
  });

  test('Android limits both picks before buffering file contents', () {
    for (final service in ['image_store', 'export_service']) {
      final code = File('lib/src/services/$service.dart').readAsStringSync();
      expect(code, contains('pickBounded('));
      expect(code, isNot(contains('await openFile(')));
    }
  });

  test('aborted export leaves no private copy', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = ExportService(SubscriptionRepository(db));
    await service.savePdf(Uint8List(1), beforeShare: () async => false);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('sweep only removes stale unused icons', () async {
    final icons = Directory('${dir.path}/sub_images')..createSync();
    File old(String name) => File('${icons.path}/$name')
      ..createSync()
      ..setLastModifiedSync(DateTime(2020));
    final keep = old('sub_1_123.png');
    final stale = old('sub_2_456.png');
    final other = old('other.png');
    final recent = File('${icons.path}/sub_3_789.png')..createSync();
    await ImageStore.sweep([
      keep.absolute.path.replaceAll('/', Platform.pathSeparator),
    ]);
    expect(stale.existsSync(), isFalse);
    expect([keep, other, recent].every((f) => f.existsSync()), isTrue);
  });

  test('launcher widget leaves space for the last line at 115% text', () {
    final xml = File('android/app/src/main/res/layout/subtrack_widget.xml')
        .readAsStringSync();
    // Launchers can allocate less than minHeight. The total must yield space
    // to the two wrap-content labels when their font grows.
    expect(xml, contains('android:layout_weight="1"'));
    expect(xml, contains('android:layout_height="0dp"'));
    expect('android:textAlignment="textStart"'.allMatches(xml), hasLength(3));
  });

  test('Android widget has room for three lines and supports RTL', () {
    final root = Directory('android/app/src/main');
    String xml(String path) =>
        File('${root.path}/$path.xml').readAsStringSync();
    expect(
      xml('res/xml/subtrack_widget_info'),
      contains('targetCellHeight="2"'),
    );
    expect(xml('AndroidManifest'), contains('supportsRtl="true"'));
    expect(
      xml('res/layout/subtrack_widget'),
      contains('autoSizeTextType="uniform"'),
    );
  });
}
