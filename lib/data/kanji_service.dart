import 'dart:convert';
import 'dart:io' show zlib;

import 'package:sqlite3/sqlite3.dart';

import 'models.dart';

final _singleKanjiRe = RegExp(r'^[㐀-䶿一-鿿豈-﫿々〆]$');

/// True if [q] (trimmed) is exactly one kanji character.
bool isSingleKanji(String q) => _singleKanjiRe.hasMatch(q.trim());

List<String> _jsonList(Object? v) {
  if (v is! String || v.isEmpty) return const [];
  return [for (final e in jsonDecode(v) as List) e.toString()];
}

KanjiDetail? kanjiSync(String dbPath, String literal) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final r = db.select(
        'SELECT $kanjiColumns FROM kanji WHERE literal = ?',
        [literal]);
    if (r.isEmpty) return null;
    return kanjiFromRow(r.first);
  } finally {
    db.close();
  }
}

const kanjiColumns = 'literal, strokes, grade, jlpt, freq, radical, on_readings, kun_readings, meanings';

KanjiDetail kanjiFromRow(Row k) => KanjiDetail(
      literal: k['literal'] as String,
      strokes: k['strokes'] as int?,
      grade: k['grade'] as int?,
      jlpt: k['jlpt'] as int?,
      freq: k['freq'] as int?,
      radical: k['radical'] as int?,
      on: _jsonList(k['on_readings']),
      kun: _jsonList(k['kun_readings']),
      meanings: _jsonList(k['meanings']),
    );

/// SVG path data per stroke, in drawing order.
List<KanjiStroke> kanjiStrokesSync(String dbPath, String literal) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final rows = db.select('SELECT data FROM kanji_stroke WHERE literal = ?', [literal]);
    if (rows.isEmpty) return const [];
    // zlib of "type<TAB>path" lines, in drawing order (see tool/build_db.py)
    final lines = utf8.decode(zlib.decode(rows.first['data'] as List<int>)).split('\n');
    return [
      for (var i = 0; i < lines.length; i++)
        KanjiStroke(
          index: i,
          path: lines[i].substring(lines[i].indexOf('\t') + 1),
          type: lines[i].startsWith('\t') ? null : lines[i].substring(0, lines[i].indexOf('\t')),
        ),
    ];
  } finally {
    db.close();
  }
}

/// Words whose written form contains [literal]; common first.
List<WordSummary> wordsWithKanjiSync(String dbPath, String literal, {int limit = 20}) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    return [
      for (final r in db.select(
          'SELECT id, common, written, reading, sum_en, sum_de, sum_ru, jlpt FROM word '
          'WHERE written IS NOT NULL AND instr(written, ?) > 0 '
          'ORDER BY common DESC, id LIMIT ?',
          [literal, limit]))
        WordSummary(
          id: r['id'] as int,
          common: (r['common'] as int) == 1,
          written: r['written'] as String?,
          reading: r['reading'] as String?,
          sumEn: r['sum_en'] as String?,
          sumDe: r['sum_de'] as String?,
      sumRu: r['sum_ru'] as String?,
          jlpt: r['jlpt'] as int?,
        ),
    ];
  } finally {
    db.close();
  }
}
