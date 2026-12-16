import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/search_service.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/examples.dart';
import 'package:jibiki/ui/word_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'fakes.dart';

Future<void> _pumpWord(WidgetTester t, AppSettings s, UserDb db, {Size size = const Size(360, 800), double scale = 1}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(JibikiApp(
      settings: s, home: WordPage(service: FakeService(), userDb: db, summary: fakeWord(1))));
  await t.pumpAndSettle();
}

void main() {
  test('real DB: 食べる has examples with translations and highlight surface', () {
    final d = detailSync('assets/db/dictionary.db', 1358280);
    expect(d, isNotNull);
    expect(d!.examples.length, inInclusiveRange(3, 6));
    final e = d.examples.first;
    expect(e.translations['eng'], isNotEmpty);
    expect(e.ja, contains(e.surface));
    expect(e.reading, isNotNull);
  });

  test('ex_readings setting: default on, persists; v4 -> v5 migration', () {
    final db = UserDb.openAt(':memory:');
    expect(AppSettings(db).showExampleReadings, isTrue);
    AppSettings(db).showExampleReadings = false;
    expect(AppSettings(db).showExampleReadings, isFalse);
    final dir = Directory.systemTemp.createTempSync('jibiki_mig');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/u.db';
    final old = sqlite3.open(path);
    old.execute('''
      CREATE TABLE history (type TEXT NOT NULL, id TEXT NOT NULL, text TEXT NOT NULL, ts INTEGER NOT NULL, PRIMARY KEY (type, id));
      CREATE TABLE favorites (type TEXT NOT NULL, id TEXT NOT NULL, created_at INTEGER NOT NULL, PRIMARY KEY (type, id));
      CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
      INSERT INTO settings VALUES ('gloss_langs', 'ru'), ('theme', 'dark');
      PRAGMA user_version = 4;
    ''');
    old.close();
    final m = UserDb.openAt(path);
    expect(m.getSetting('ex_readings'), '1');
    expect(m.getSetting('gloss_langs'), 'ru');
    expect(m.getSetting('theme'), 'dark');
    m.close();
  });

  testWidgets('shows 3 examples, Show all expands, Show fewer collapses', (t) async {
    final db = UserDb.openAt(':memory:');
    await _pumpWord(t, AppSettings(db), db, size: const Size(1280, 800));
    Finder tile(int id) => find.byKey(ValueKey('example-$id'));
    await t.scrollUntilVisible(find.byKey(const ValueKey('examples-more')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byType(ExampleTile), findsNWidgets(3));
    await t.ensureVisible(find.byKey(const ValueKey('examples-more')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('examples-more')));
    await t.pumpAndSettle();
    expect(find.byType(ExampleTile, skipOffstage: false), findsNWidgets(5));
    expect(tile(5), findsOneWidget);
    await t.ensureVisible(find.text('Show fewer'));
    await t.pumpAndSettle();
    await t.tap(find.text('Show fewer'));
    await t.pumpAndSettle();
    expect(find.byType(ExampleTile, skipOffstage: false), findsNWidgets(3));
  });

  testWidgets('translations follow meaning languages with English fallback', (t) async {
    final db = UserDb.openAt(':memory:');
    final s = AppSettings(db)..toggleGloss(GlossLang.ru)..toggleGloss(GlossLang.en)..toggleGloss(GlossLang.de); // ru only
    await _pumpWord(t, s, db);
    await t.scrollUntilVisible(find.byKey(const ValueKey('example-1')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Овцы едят траву.'), findsOneWidget);
    expect(find.text('Sheep eat grass.'), findsNothing);
    await t.scrollUntilVisible(find.byKey(const ValueKey('example-3')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('He eats a lot.'), findsOneWidget); // no Russian -> English fallback
    s.toggleGloss(GlossLang.en);
    await t.pumpAndSettle();
    expect(find.textContaining('Sheep eat grass.'), findsOneWidget);
    expect(find.textContaining('Овцы едят траву.'), findsOneWidget);
  });

  testWidgets('reading line follows the setting', (t) async {
    final db = UserDb.openAt(':memory:');
    final s = AppSettings(db);
    await _pumpWord(t, s, db);
    await t.scrollUntilVisible(find.byKey(const ValueKey('example-1')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('ひつじはくさをたべる。'), findsOneWidget);
    s.showExampleReadings = false;
    await t.pumpAndSettle();
    expect(find.text('ひつじはくさをたべる。'), findsNothing);
  });

  testWidgets('empty state when a word has no examples', (t) async {
    final db = UserDb.openAt(':memory:');
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: const Scaffold(body: ExamplesSection(examples: []))));
    expect(find.byKey(const ValueKey('examples-empty')), findsOneWidget);
  });

  for (final size in const [Size(360, 800), Size(1280, 800)]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('long examples do not overflow ${size.width.toInt()} @$scale', (t) async {
        final db = UserDb.openAt(':memory:');
        await _pumpWord(t, AppSettings(db)..toggleGloss(GlossLang.ru), db, size: size, scale: scale);
        await t.scrollUntilVisible(find.byKey(const ValueKey('examples-more')), 300, scrollable: find.byType(Scrollable).first);
        await t.ensureVisible(find.byKey(const ValueKey('examples-more')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('examples-more')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}

