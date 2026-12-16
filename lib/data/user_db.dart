import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

enum EntryType { word, kanji }

class UserEntry {
  const UserEntry(this.type, this.id, this.text, this.time);
  final EntryType type;

  /// Word id (as text) or the kanji literal.
  final String id;
  final String text;
  final int time;
}

/// User data (history, favorites) in its own small SQLite file, separate from
/// dictionary.db, which is replaced whenever the bundled version changes.
class UserDb {
  UserDb._(this._db);
  final Database _db;

  static const schemaVersion = 6;
  static const historyLimit = 200;

  static Future<UserDb> open() async {
    final dir = await getApplicationSupportDirectory();
    return openAt(p.join(dir.path, 'user.db'));
  }

  static UserDb openAt(String path) {
    final db = sqlite3.open(path);
    final v = db.select('PRAGMA user_version').first.values.first as int;
    if (v < 1) {
      db.execute('''
        CREATE TABLE IF NOT EXISTS history (
          type TEXT NOT NULL, id TEXT NOT NULL, text TEXT NOT NULL, ts INTEGER NOT NULL,
          PRIMARY KEY (type, id));
        CREATE INDEX IF NOT EXISTS history_ts ON history(ts DESC);
        CREATE TABLE IF NOT EXISTS favorites (
          type TEXT NOT NULL, id TEXT NOT NULL, created_at INTEGER NOT NULL,
          PRIMARY KEY (type, id));
        CREATE INDEX IF NOT EXISTS favorites_ts ON favorites(created_at DESC);
      ''');
    }
    if (v < 2) {
      db.execute('CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    }
    if (v < 3) {
      // Meaning language (default: both). Keeps any value already stored.
      db.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('gloss_lang', 'both')");
    }
    if (v < 4) {
      // Multi-select meaning languages ('en,de,ru'); the old 'gloss_lang' row is kept untouched.
      final r = db.select("SELECT value FROM settings WHERE key = 'gloss_lang'");
      final old = r.isEmpty ? null : r.first['value'] as String;
      final langs = switch (old) { 'english' => 'en', 'german' => 'de', _ => 'en,de' };
      db.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('gloss_langs', ?)", [langs]);
    }
    if (v < 5) {
      // Readings under example sentences (default on).
      db.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('ex_readings', '1')");
    }
    if (v < 6) {
      // Interface language (default English).
      db.execute("INSERT OR IGNORE INTO settings (key, value) VALUES ('ui_lang', 'en')");
    }
    // Future migrations: add `if (v < 7) {...}` blocks above.
    if (v < schemaVersion) db.execute('PRAGMA user_version = $schemaVersion');
    return UserDb._(db);
  }

  // Settings ----------------------------------------------------------------

  String? getSetting(String key) {
    final r = _db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  void setSetting(String key, String value) =>
      _db.execute('INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)', [key, value]);

  void close() => _db.close();

  int _now() => DateTime.now().microsecondsSinceEpoch;

  // History -----------------------------------------------------------------

  /// Records an opened entry: an existing one moves to the top; keeps the last [historyLimit].
  void addHistory(EntryType type, String id, String text) {
    _db.execute('INSERT OR REPLACE INTO history (type, id, text, ts) VALUES (?, ?, ?, ?)',
        [type.name, id, text, _now()]);
    _db.execute(
        'DELETE FROM history WHERE rowid NOT IN (SELECT rowid FROM history ORDER BY ts DESC LIMIT ?)',
        [historyLimit]);
  }

  List<UserEntry> history() => [
        for (final r in _db.select('SELECT type, id, text, ts FROM history ORDER BY ts DESC'))
          _entry(r, 'ts'),
      ];

  void removeHistory(EntryType type, String id) =>
      _db.execute('DELETE FROM history WHERE type = ? AND id = ?', [type.name, id]);

  void clearHistory() => _db.execute('DELETE FROM history');

  // Favorites ---------------------------------------------------------------

  bool isFavorite(EntryType type, String id) =>
      _db.select('SELECT 1 FROM favorites WHERE type = ? AND id = ?', [type.name, id]).isNotEmpty;

  /// Toggles and returns the new state.
  bool toggleFavorite(EntryType type, String id) {
    if (isFavorite(type, id)) {
      removeFavorite(type, id);
      return false;
    }
    _db.execute('INSERT INTO favorites (type, id, created_at) VALUES (?, ?, ?)',
        [type.name, id, _now()]);
    return true;
  }

  void removeFavorite(EntryType type, String id) =>
      _db.execute('DELETE FROM favorites WHERE type = ? AND id = ?', [type.name, id]);

  /// Newest first.
  List<UserEntry> favorites(EntryType type) => [
        for (final r in _db.select(
            "SELECT type, id, '' AS text, created_at FROM favorites WHERE type = ? "
            'ORDER BY created_at DESC',
            [type.name]))
          _entry(r, 'created_at'),
      ];

  UserEntry _entry(Row r, String tsCol) => UserEntry(
      EntryType.values.byName(r['type'] as String), r['id'] as String, r['text'] as String, r[tsCol] as int);
}
