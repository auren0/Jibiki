import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/deinflect.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/main.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/favorites_page.dart';
import 'package:jibiki/ui/l10n.dart';
import 'package:jibiki/ui/search_page.dart';
import 'package:jibiki/ui/settings_page.dart';
import 'package:jibiki/ui/word_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'fakes.dart';

void main() {
  test('ARB files have the same keys and placeholders', () {
    Map<String, Set<String>> read(String lang) {
      final m = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      return {
        for (final e in m.entries)
          if (!e.key.startsWith('@'))
            e.key: {for (final p in RegExp(r'\{(\w+)[},]').allMatches(e.value as String)) p[1]!},
      };
    }

    final en = read('en');
    for (final lang in ['ru', 'de']) {
      final other = read(lang);
      expect(other.keys.toSet(), en.keys.toSet(), reason: lang);
      for (final k in en.keys) {
        expect(other[k], en[k], reason: '$lang $k');
      }
    }
  });

  test('plurals, deinflection labels and part-of-speech labels', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ru = lookupAppLocalizations(const Locale('ru'));
    final de = lookupAppLocalizations(const Locale('de'));
    expect([en.strokes(1), en.strokes(2)], ['1 stroke', '2 strokes']);
    expect([ru.strokes(1), ru.strokes(3), ru.strokes(11), ru.strokes(21)], ['1 черта', '3 черты', '11 черт', '21 черта']);
    expect([de.strokes(1), de.strokes(5)], ['1 Strich', '5 Striche']);
    for (final r in deinflectRules.map((r) => r.reason).where((r) => r.isNotEmpty)) {
      expect(deinflectLabel(de, r), isNot(r), reason: r);
      expect(deinflectLabel(ru, r), isNot(r), reason: r);
    }
    for (final tag in posTags(tAny)) {
      expect(posLabel(ru, tag), isNotNull, reason: tag);
    }
    expect(posLabel(en, 'v2a-s'), isNull); // falls back to the dictionary text
  });

  test('interface language: default English, persists; v5 -> v6 migration', () {
    final dir = Directory.systemTemp.createTempSync('jibiki_ui');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/u.db';
    final old = sqlite3.open(path);
    old.execute('''
      CREATE TABLE history (type TEXT NOT NULL, id TEXT NOT NULL, text TEXT NOT NULL, ts INTEGER NOT NULL, PRIMARY KEY (type, id));
      CREATE TABLE favorites (type TEXT NOT NULL, id TEXT NOT NULL, created_at INTEGER NOT NULL, PRIMARY KEY (type, id));
      CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
      INSERT INTO settings VALUES ('theme', 'dark');
      PRAGMA user_version = 5;
    ''');
    old.close();
    var db = UserDb.openAt(path);
    expect(db.getSetting('ui_lang'), 'en');
    expect(AppSettings(db).uiLang, UiLang.en);
    expect(db.getSetting('theme'), 'dark');
    AppSettings(db).uiLang = UiLang.ru;
    db.close();
    db = UserDb.openAt(path);
    expect(AppSettings(db).uiLang, UiLang.ru);
    db.close();
  });

  testWidgets('switching the interface language updates the UI at once and persists', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = UserDb.openAt(':memory:');
    final settings = AppSettings(db);
    await t.pumpWidget(JibikiApp(settings: settings, home: const SettingsPage()));
    await t.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    Future<void> pick(UiLang u) async {
      await t.scrollUntilVisible(find.byKey(ValueKey('ui-${u.name}')), 200);
      await t.ensureVisible(find.byKey(ValueKey('ui-${u.name}')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(ValueKey('ui-${u.name}')));
      await t.pumpAndSettle();
    }

    await pick(UiLang.ru);
    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Язык интерфейса', skipOffstage: false), findsOneWidget);
    expect(settings.glossLangs, {GlossLang.en, GlossLang.de}, reason: 'meaning language is separate');
    await pick(UiLang.de);
    expect(find.text('Einstellungen'), findsOneWidget);
    expect(db.getSetting('ui_lang'), 'de');

    // "Restart".
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: const SettingsPage()));
    await t.pumpAndSettle();
    expect(find.text('Einstellungen'), findsOneWidget);
  });

  testWidgets('reduce motion makes page transitions instant', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final db = UserDb.openAt(':memory:');
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: SearchPage(service: FakeService(), userDb: db)));
    await t.tap(find.byTooltip('Settings'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1));
    expect(find.byType(SearchPage), findsNothing); // already covered
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('removing a favorite animates the row away', (t) async {
    final db = UserDb.openAt(':memory:')
      ..toggleFavorite(EntryType.word, '1')
      ..toggleFavorite(EntryType.word, '2');
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: FavoritesPage(service: FakeService(), userDb: db)));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Remove').first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(WordRow), findsNWidgets(2), reason: 'still shrinking');
    await t.pumpAndSettle();
    expect(find.byType(WordRow), findsOneWidget);
    expect(db.favorites(EntryType.word), hasLength(1));
  });

  testWidgets('font licences are registered for the licence page', (t) async {
    registerFontLicences();
    final packages = await t.runAsync(() => LicenseRegistry.licenses.expand((l) => l.packages).toList());
    expect(packages, containsAll(['Manrope', 'Noto Sans JP']));
  });
}
