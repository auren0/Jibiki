import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/dictionary_db.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/about_page.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/boot_page.dart';
import 'package:jibiki/ui/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// A one-part gzipped "dictionary".
class _Bundle extends CachingAssetBundle {
  _Bundle(this.content);
  final String content;

  @override
  Future<ByteData> load(String key) async {
    final bytes = key.endsWith('parts.txt')
        ? utf8.encode('1')
        : key.endsWith('version.txt')
            ? utf8.encode('v1')
            : gzip.encode(utf8.encode(content));
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('boot'));
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('install failure shows the error screen, Retry recovers, Settings reinstalls', (t) async {
    final db = UserDb.openAt(p.join(dir.path, 'user.db'));
    final forced = <bool>[];
    var resets = 0;
    final full = FileSystemException('write', 'x', OSError('full', Platform.isWindows ? 112 : 28));
    await t.pumpWidget(JibikiApp(
      settings: AppSettings(db),
      home: BootPage(
        prepare: ({onProgress, force = false}) async {
          forced.add(force);
          if (forced.length == 1) throw full;
          return 'db';
        },
        onReset: () => resets++,
        builder: (path) => Builder(
          builder: (c) => TextButton(
            onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
            child: Text('ready $path'),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('Not enough free space'), findsOneWidget);

    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('ready db'), findsOneWidget);

    await t.tap(find.text('ready db'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Reinstall dictionary data'), 200);
    await t.tap(find.text('Reinstall dictionary data'));
    await t.pumpAndSettle();
    await t.tap(find.text('Reinstall'));
    await t.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
    expect(find.text('ready db'), findsOneWidget);
    expect(forced, [false, false, true]);
    expect(resets, 1);
    db.close();
  });

  test('reinstall replaces the dictionary and keeps user.db', () async {
    final userPath = p.join(dir.path, 'user.db');
    UserDb.openAt(userPath)
      ..setSetting('theme', 'oled')
      ..close();
    final before = File(userPath).readAsBytesSync();

    final path = await DictionaryDb.prepare(dir: dir, bundle: _Bundle('fresh'));
    File(path).writeAsStringSync('damaged');
    await DictionaryDb.prepare(dir: dir, bundle: _Bundle('fresh'));
    expect(File(path).readAsStringSync(), 'damaged'); // same version: left alone
    await DictionaryDb.prepare(dir: dir, bundle: _Bundle('fresh'), force: true);
    expect(File(path).readAsStringSync(), 'fresh');
    expect(File(userPath).readAsBytesSync(), before);
  });

  test('About versions come from pubspec and version.txt', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final v = await loadVersions();
    expect(v.version, matches(r'^\d+\.\d+\.\d+$'));
    expect(v.build, matches(r'^\d+$'));
    expect(v.data, File('assets/db/version.txt').readAsStringSync().trim());
  });
}
