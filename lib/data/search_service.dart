import 'dart:isolate';

import 'package:kana_kit/kana_kit.dart';
import 'package:sqlite3/sqlite3.dart';

import '../recognition/hw_service.dart';
import '../recognition/recognizer.dart';
import 'component_service.dart';
import 'kanji_service.dart';
import 'models.dart';
import 'text_lookup.dart';

enum QueryKind { empty, written, kana, cyrillic, ascii }

const _kana = KanaKit();
final _kanjiRe = RegExp(r'[㐀-䶿一-鿿豈-﫿々〆]');
final _kanaOnlyRe = RegExp(r'^[ぁ-ゖァ-ヺーー・]+$');
final _kanaConvertedRe = RegExp(r'^[ぁ-ゖー]+$');
final _cyrillicRe = RegExp(r'[\u0400-\u04FF]');
final _tokenRe = RegExp(r'[\p{L}\p{N}]+', unicode: true);
const _hi = '\u{10FFFF}';

/// Detects what the user typed: kanji (written form), kana, or ASCII
/// (romaji and/or English).
QueryKind classifyQuery(String q) {
  q = q.trim();
  if (q.isEmpty) return QueryKind.empty;
  if (_kanjiRe.hasMatch(q)) return QueryKind.written;
  if (_kanaOnlyRe.hasMatch(q.replaceAll(RegExp(r'\s+'), ''))) return QueryKind.kana;
  if (_cyrillicRe.hasMatch(q)) return QueryKind.cyrillic;
  return QueryKind.ascii;
}

/// Hiragana reading for a romaji query, or null if it is not fully convertible.
String? romajiToHiragana(String q) {
  final h = _kana.toHiragana(q.toLowerCase().replaceAll(RegExp(r'\s+'), ''));
  return _kanaConvertedRe.hasMatch(h) ? h : null;
}

/// FTS5 MATCH expression: all tokens required, last one as prefix.
String? ftsExpression(String q) {
  final toks = _tokenRe.allMatches(q.toLowerCase()).map((m) => m.group(0)!).toList();
  if (toks.isEmpty) return null;
  final parts = [for (final t in toks) '"$t"'];
  parts[parts.length - 1] = '${parts.last}*';
  return parts.join(' ');
}

/// FTS5 expression for Russian: every token as a prefix of its stem (last 2 letters dropped from
/// tokens of 6+ letters), so inflected forms (читаю -> читать) still match.
String? ftsStemExpression(String q) {
  final toks = _tokenRe.allMatches(q.toLowerCase()).map((m) => m.group(0)!).toList();
  if (toks.isEmpty || toks.every((t) => t.length < 6)) return null;
  return toks.map((t) => '"${t.length >= 6 ? t.substring(0, t.length - 2) : t}"*').join(' ');
}

String _hira(String s) => String.fromCharCodes(
      s.runes.map((c) => (c >= 0x30a1 && c <= 0x30f6) ? c - 0x60 : c),
    );

class SearchService {
  SearchService(this.dbPath);
  final String dbPath;

  /// Runs [f] in an isolate; static so the closure never captures `this` (holds the hw worker).
  static Future<T> _run<T>(String dbPath, T Function(String) f) => Isolate.run(() => f(dbPath));

  /// Runs in a background isolate so the UI never blocks.
  Future<List<WordSummary>> search(String query,
          {int limit = 30, int offset = 0, Set<int> levels = const {}}) =>
      _run(dbPath, (dbPath) => searchSync(dbPath, query, limit: limit, offset: offset, levels: levels));

  /// Words and kanji of the given JLPT [levels] (kanji first, then common words first).
  Future<List<SearchItem>> browse(Set<int> levels, {int limit = 30, int offset = 0}) =>
      _run(dbPath, (dbPath) => browseSync(dbPath, levels, limit: limit, offset: offset));

  Future<List<Component>> components() => _run(dbPath, (dbPath) => componentsSync(dbPath));

  Future<ComponentResult> byComponents(List<String> selected,
          {int? minStrokes, int? maxStrokes, Set<int> levels = const {}}) =>
      _run(dbPath, (dbPath) => byComponentsSync(dbPath, selected,
          minStrokes: minStrokes, maxStrokes: maxStrokes, levels: levels));

  Future<WordDetail?> detail(int id) => _run(dbPath, (dbPath) => detailSync(dbPath, id));

  Future<KanjiDetail?> kanji(String literal) => _run(dbPath, (dbPath) => kanjiSync(dbPath, literal));

  Future<List<KanjiStroke>> strokes(String literal) =>
      _run(dbPath, (dbPath) => kanjiStrokesSync(dbPath, literal));

  Future<List<WordSummary>> wordsWithKanji(String literal, {int limit = 20}) =>
      _run(dbPath, (dbPath) => wordsWithKanjiSync(dbPath, literal, limit: limit));

  Future<List<WordSummary>> summaries(List<int> ids) =>
      _run(dbPath, (dbPath) => summariesSync(dbPath, ids));

  /// Longest dictionary match at the start of [span] (see `lookupSpan`); null if none.
  Future<TextMatch?> textLookup(String span) => _run(dbPath, (dbPath) => textLookupSync(dbPath, span));

  HandwritingService? _hw;

  /// Top handwriting candidates for [strokes] (flat x, y per stroke); null when superseded
  /// by a newer request.
  Future<List<HwCandidate>?> recognize(List<List<double>> strokes) =>
      (_hw ??= HandwritingService(dbPath)).recognize(strokes);

  /// Stops the handwriting isolate (its templates belong to this database).
  void dispose() => _hw?.dispose();
}

/// Word summaries for [ids], in the same order (missing ids are skipped).
List<WordSummary> summariesSync(String dbPath, List<int> ids) {
  if (ids.isEmpty) return const [];
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final rows = db.select(
        'SELECT id, common, written, reading, sum_en, sum_de, sum_ru, jlpt FROM word '
        'WHERE id IN (${List.filled(ids.length, '?').join(',')})',
        ids);
    final byId = {for (final r in rows) r['id'] as int: _summary(r)};
    return [for (final i in ids) if (byId[i] != null) byId[i]!];
  } finally {
    db.close();
  }
}

/// SQL fragment for a level filter (levels are ints 1-5, so inlining is safe).
String levelClause(String column, Set<int> levels) =>
    '$column IN (${(levels.where((l) => l >= 1 && l <= 5).toList()..sort()).join(',')})';

List<SearchItem> browseSync(String dbPath, Set<int> levels, {int limit = 30, int offset = 0}) {
  if (levels.isEmpty) return const [];
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final kanjiWhere = levelClause('jlpt', levels);
    final nKanji = db.select('SELECT count(*) AS n FROM kanji WHERE $kanjiWhere').first['n'] as int;
    final items = <SearchItem>[];
    if (offset < nKanji) {
      for (final r in db.select(
          'SELECT $kanjiColumns FROM kanji WHERE $kanjiWhere '
          'ORDER BY jlpt DESC, freq IS NULL, freq, literal LIMIT ? OFFSET ?',
          [limit, offset])) {
        items.add(SearchItem.kanji(kanjiFromRow(r)));
      }
    }
    final rest = limit - items.length;
    if (rest > 0) {
      for (final r in db.select(
          'SELECT id, common, written, reading, sum_en, sum_de, sum_ru, jlpt FROM word '
          'WHERE ${levelClause('jlpt', levels)} ORDER BY common DESC, jlpt DESC, id LIMIT ? OFFSET ?',
          [rest, offset > nKanji ? offset - nKanji : 0])) {
        items.add(SearchItem.word(_summary(r)));
      }
    }
    return items;
  } finally {
    db.close();
  }
}

List<WordSummary> searchSync(String dbPath, String query,
    {int limit = 30, int offset = 0, Set<int> levels = const {}}) {
  final kind = classifyQuery(query);
  if (kind == QueryKind.empty) return const [];
  final q = query.trim();
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final parts = <String>[];
    final args = <Object?>[];

    void reading(String key) {
      parts.add('SELECT word_id, CASE WHEN key = ? THEN 0 ELSE 1 END AS ex '
          'FROM lookup WHERE key >= ? AND key < ?');
      args.addAll([key, key, '$key$_hi']);
    }

    switch (kind) {
      case QueryKind.written:
        reading(q.replaceAll(RegExp(r'\s+'), ''));
      case QueryKind.kana:
        reading(_hira(q.replaceAll(RegExp(r'\s+'), '')));
      case QueryKind.ascii:
        final hira = romajiToHiragana(q);
        if (hira != null) reading(hira);
        final lower = q.toLowerCase();
        final to = 'to $lower';
        for (final g in [lower, to]) {
          parts.add('SELECT word_id, MIN(sense_idx, 9) / 10.0 AS ex FROM gloss WHERE text = ? COLLATE NOCASE AND lang <> \'rus\'');
          args.add(g);
          parts.add('SELECT * FROM (SELECT word_id, 1 + MIN(sense_idx, 9) / 10.0 AS ex FROM gloss '
              'WHERE text >= ? COLLATE NOCASE AND text < ? COLLATE NOCASE AND lang <> \'rus\' LIMIT 5000)');
          args.addAll([g, '$g$_hi']);
        }
        final fts = ftsExpression(q);
        if (fts != null) {
          parts.add('SELECT * FROM (SELECT g.word_id, 2 AS ex FROM gloss_fts f '
              'JOIN gloss g ON g.id = f.rowid WHERE gloss_fts MATCH ? LIMIT 5000)');
          args.add(fts);
        }
      case QueryKind.cyrillic:
        // SQLite lower()/NOCASE are ASCII-only, so exactness is judged with a Dart function on
        // the (few) FTS candidates; FTS itself folds Cyrillic case.
        final lower = q.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
        db.createFunction(
            functionName: 'ulower',
            argumentCount: const AllowedArgumentCount(1),
            function: (a) => (a[0] as String).toLowerCase());
        final fts = ftsExpression(q);
        if (fts != null) {
          parts.add('SELECT * FROM (SELECT g.word_id, CASE WHEN ulower(g.text) = ? THEN MIN(g.sense_idx, 9) / 10.0 '
              'WHEN ulower(g.text) >= ? AND ulower(g.text) < ? THEN 1 + MIN(g.sense_idx, 9) / 10.0 ELSE 2 END AS ex '
              'FROM gloss_fts f JOIN gloss g ON g.id = f.rowid WHERE gloss_fts MATCH ? LIMIT 5000)');
          args.addAll([lower, lower, '$lower$_hi', fts]);
        }
        final stem = ftsStemExpression(q);
        if (stem != null) {
          parts.add('SELECT * FROM (SELECT g.word_id, 3 AS ex FROM gloss_fts f '
              'JOIN gloss g ON g.id = f.rowid WHERE gloss_fts MATCH ? LIMIT 5000)');
          args.add(stem);
        }
      case QueryKind.empty:
        return const [];
    }

    final sql = 'SELECT w.id, w.common, w.written, w.reading, w.sum_en, w.sum_de, w.sum_ru, w.jlpt '
        'FROM (${parts.join(' UNION ALL ')}) c JOIN word w ON w.id = c.word_id '
        '${levels.isEmpty ? '' : 'WHERE ${levelClause('w.jlpt', levels)} '}'
        'GROUP BY w.id ORDER BY MIN(c.ex), w.common DESC, w.id LIMIT ? OFFSET ?';
    args.addAll([limit, offset]);
    return [for (final r in db.select(sql, args)) _summary(r)];
  } finally {
    db.close();
  }
}

WordSummary _summary(Row r) => WordSummary(
      id: r['id'] as int,
      common: (r['common'] as int) == 1,
      written: r['written'] as String?,
      reading: r['reading'] as String?,
      sumEn: r['sum_en'] as String?,
      sumDe: r['sum_de'] as String?,
      sumRu: r['sum_ru'] as String?,
      jlpt: r['jlpt'] as int?,
    );

List<String> _split(Object? v) =>
    (v as String? ?? '').isEmpty ? const [] : (v as String).split(',');

WordDetail? detailSync(String dbPath, int id) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final w = db.select(
        'SELECT id, common, written, reading, sum_en, sum_de, sum_ru, jlpt FROM word WHERE id = ?', [id]);
    if (w.isEmpty) return null;

    final kanji = <WordForm>[];
    final kana = <WordForm>[];
    for (final r in db.select(
        'SELECT kind, text, common, tags, applies FROM form WHERE word_id = ? ORDER BY kind, idx', [id])) {
      final f = WordForm(
        text: r['text'] as String,
        common: (r['common'] as int) == 1,
        tags: _split(r['tags']),
        applies: r['applies'] as String? ?? '',
      );
      ((r['kind'] as int) == 0 ? kanji : kana).add(f);
    }

    final glossBySense = <int, Map<String, List<String>>>{};
    for (final r in db.select(
        'SELECT sense_idx, lang, text FROM gloss WHERE word_id = ? ORDER BY id', [id])) {
      glossBySense
          .putIfAbsent(r['sense_idx'] as int, () => {})
          .putIfAbsent(r['lang'] as String, () => [])
          .add(r['text'] as String);
    }
    final senses = [
      for (final r in db.select(
          'SELECT idx, pos, misc, field, info FROM sense WHERE word_id = ? ORDER BY idx', [id]))
        WordSense(
          pos: _split(r['pos']),
          misc: _split(r['misc']),
          field: _split(r['field']),
          info: r['info'] as String? ?? '',
          glosses: glossBySense[r['idx'] as int] ?? const {},
        ),
    ];

    final used = <String>{
      for (final s in senses) ...[...s.pos, ...s.misc, ...s.field],
      for (final f in [...kanji, ...kana]) ...f.tags,
    };
    final tags = <String, String>{};
    for (final t in used) {
      final r = db.select('SELECT descr FROM tag WHERE code = ?', [t]);
      if (r.isNotEmpty) tags[t] = r.first['descr'] as String;
    }
    final examples = [
      for (final r in db.select(
          'SELECT s.id, s.ja, s.rd, s.en, s.de, s.ru, e.surf FROM example e '
          'JOIN sentence s ON s.id = e.sentence_id WHERE e.word_id = ? ORDER BY e.rank',
          [id]))
        Example(
          id: r['id'] as int,
          ja: r['ja'] as String,
          reading: r['rd'] as String?,
          translations: {
            'eng': r['en'] as String,
            if (r['de'] != null) 'ger': r['de'] as String,
            if (r['ru'] != null) 'rus': r['ru'] as String,
          },
          surface: r['surf'] as String? ?? '',
        ),
    ];
    return WordDetail(
      examples: examples,
      summary: _summary(w.first),
      kanjiForms: kanji,
      kanaForms: kana,
      senses: senses,
      tags: tags,
    );
  } finally {
    db.close();
  }
}
