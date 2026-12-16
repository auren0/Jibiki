import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  migrationTests();
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('userdb'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('history dedupes (moves to top) and keeps the last 200', () {
    final db = UserDb.openAt(p.join(dir.path, 'user.db'));
    db.addHistory(EntryType.word, '1', 'a');
    db.addHistory(EntryType.kanji, '食', '食');
    db.addHistory(EntryType.word, '1', 'a');
    expect(db.history().map((e) => e.id), ['1', '食']);
    for (var i = 0; i < 250; i++) {
      db.addHistory(EntryType.word, '${1000 + i}', 'w$i');
    }
    final h = db.history();
    expect(h.length, UserDb.historyLimit);
    expect(h.first.id, '1249');
    expect(h.any((e) => e.id == '1'), isFalse);
    db.removeHistory(EntryType.word, '1249');
    db.clearHistory();
    expect(db.history(), isEmpty);
    db.close();
  });

  test('favorites add/remove, newest first, per type', () {
    final db = UserDb.openAt(p.join(dir.path, 'user.db'));
    expect(db.toggleFavorite(EntryType.word, '1'), isTrue);
    expect(db.toggleFavorite(EntryType.word, '2'), isTrue);
    db.toggleFavorite(EntryType.kanji, '食');
    expect(db.favorites(EntryType.word).map((e) => e.id), ['2', '1']);
    expect(db.favorites(EntryType.kanji).length, 1);
    expect(db.toggleFavorite(EntryType.word, '2'), isFalse);
    expect(db.isFavorite(EntryType.word, '2'), isFalse);
    expect(db.favorites(EntryType.word).map((e) => e.id), ['1']);
    db.close();
  });

  test('user.db survives a dictionary.db re-copy', () {
    final userPath = p.join(dir.path, 'user.db');
    final dict = File(p.join(dir.path, 'dictionary.db'))..writeAsStringSync('v1');
    var db = UserDb.openAt(userPath);
    db.toggleFavorite(EntryType.word, '7');
    db.addHistory(EntryType.word, '7', 'x');
    db.close();
    // Same steps as DictionaryDb.prepare on a version change.
    File('${dict.path}.tmp').writeAsStringSync('v2');
    File('${dict.path}.tmp').renameSync(dict.path);
    db = UserDb.openAt(userPath);
    expect(db.isFavorite(EntryType.word, '7'), isTrue);
    expect(db.history().single.id, '7');
    db.close();
  });
}

void migrationTests() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('userdbm'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('v3 -> v4 migrates the meaning language, keeps all data', () {
    final expected = {'english': 'en', 'german': 'de', 'both': 'en,de'};
    for (final e in expected.entries) {
      final path = p.join(dir.path, 'user-${e.key}.db');
      final old = sqlite3.open(path);
      old.execute('''
        CREATE TABLE history (type TEXT NOT NULL, id TEXT NOT NULL, text TEXT NOT NULL, ts INTEGER NOT NULL, PRIMARY KEY (type, id));
        CREATE TABLE favorites (type TEXT NOT NULL, id TEXT NOT NULL, created_at INTEGER NOT NULL, PRIMARY KEY (type, id));
        CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
        INSERT INTO favorites VALUES ('word', '9', 1);
        INSERT INTO settings VALUES ('gloss_lang', '${e.key}'), ('theme', 'oled');
        PRAGMA user_version = 3;
      ''');
      old.close();
      final db = UserDb.openAt(path);
      expect(db.getSetting('gloss_langs'), e.value);
      expect(db.getSetting('gloss_lang'), e.key);
      expect(db.getSetting('theme'), 'oled');
      expect(db.isFavorite(EntryType.word, '9'), isTrue);
      db.close();
    }
  });

  test('v1 -> v2 migration keeps data and adds settings', () {
    final path = p.join(dir.path, 'user.db');
    final old = sqlite3.open(path);
    old.execute('''
      CREATE TABLE history (type TEXT NOT NULL, id TEXT NOT NULL, text TEXT NOT NULL, ts INTEGER NOT NULL, PRIMARY KEY (type, id));
      CREATE TABLE favorites (type TEXT NOT NULL, id TEXT NOT NULL, created_at INTEGER NOT NULL, PRIMARY KEY (type, id));
      INSERT INTO favorites VALUES ('word', '9', 1);
      PRAGMA user_version = 1;
    ''');
    old.close();
    var db = UserDb.openAt(path);
    expect(db.isFavorite(EntryType.word, '9'), isTrue);
    expect(db.getSetting('theme'), isNull);
    expect(db.getSetting('gloss_lang'), 'both'); // v3 default
    expect(db.getSetting('gloss_langs'), 'en,de'); // v4 migration of 'both'
    db.setSetting('theme', 'oled');
    db.setSetting('theme', 'dark'); // overwrite
    db.close();
    db = UserDb.openAt(path);
    expect(db.getSetting('theme'), 'dark');
    db.close();
    final raw = sqlite3.open(path);
    expect(raw.select('PRAGMA user_version').first.values.first, UserDb.schemaVersion);
    raw.close();
  });
}


