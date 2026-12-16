import 'package:sqlite3/sqlite3.dart';

import 'search_service.dart' show levelClause;

/// A kanji component (radical) from EDRDG RADKFILE.
class Component {
  const Component(this.id, this.strokes, this.display);
  final String id; // key used in queries
  final int strokes;
  final String display; // glyph shown in the UI (may differ from id)
}

class ComponentKanji {
  const ComponentKanji(this.literal, this.strokes, this.common);
  final String literal;
  final int? strokes;
  final bool common;
}

class ComponentResult {
  const ComponentResult(this.total, this.kanji, this.enabled);
  final int total; // all matches
  final List<ComponentKanji> kanji; // first [limit], strokes then common first
  /// Components that still give >=1 result when added; null = no restriction
  /// (nothing selected).
  final Set<String>? enabled;
}

List<Component> componentsSync(String dbPath) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    return [
      for (final r in db.select('SELECT id, strokes, display FROM radical ORDER BY strokes, rowid'))
        Component(r['id'] as String, r['strokes'] as int, r['display'] as String),
    ];
  } finally {
    db.close();
  }
}

/// Kanji containing ALL [selected] components, optionally within a stroke range.
ComponentResult byComponentsSync(String dbPath, List<String> selected,
    {int? minStrokes, int? maxStrokes, Set<int> levels = const {}, int limit = 400}) {
  final hasFilter = minStrokes != null || maxStrokes != null || levels.isNotEmpty;
  if (selected.isEmpty && !hasFilter) return const ComponentResult(0, [], null);
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final stroke = [
      if (minStrokes != null) 'k.strokes >= $minStrokes',
      if (maxStrokes != null) 'k.strokes <= $maxStrokes',
      if (levels.isNotEmpty) levelClause('k.jlpt', levels),
    ].join(' AND ');
    final String from;
    final List<Object?> args;
    if (selected.isEmpty) {
      from = 'FROM kanji k WHERE $stroke';
      args = const [];
    } else {
      final ph = List.filled(selected.length, '?').join(',');
      from = 'FROM kanji k WHERE k.literal IN (SELECT literal FROM kanji_radical '
          'WHERE radical IN ($ph) GROUP BY literal HAVING count(*) = ${selected.length})'
          '${stroke.isEmpty ? '' : ' AND $stroke'}';
      args = selected;
    }
    final total = db.select('SELECT count(*) AS n $from', args).first['n'] as int;
    final rows = db.select(
        'SELECT k.literal, k.strokes, k.freq IS NOT NULL AS c $from '
        'ORDER BY k.strokes IS NULL, k.strokes, k.freq IS NULL, k.freq, k.literal LIMIT $limit',
        args);
    final enabled = {
      for (final r in db.select(
          'SELECT DISTINCT radical FROM kanji_radical WHERE literal IN (SELECT k.literal $from)', args))
        r['radical'] as String,
      ...selected,
    };
    return ComponentResult(
      total,
      [
        for (final r in rows)
          ComponentKanji(r['literal'] as String, r['strokes'] as int?, (r['c'] as int) == 1),
      ],
      enabled,
    );
  } finally {
    db.close();
  }
}
