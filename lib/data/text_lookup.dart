import 'package:sqlite3/sqlite3.dart';

import 'deinflect.dart';
import 'models.dart';
import 'search_service.dart' show summariesSync;

const _maxSpanRunes = 12;
const _maxWords = 5;
final _stopRe = RegExp(r'[\s。、，．,.!?！？「」『』（）()\[\]【】・…:：;；"“”]');
final _kanjiChar = RegExp(r'^[㐀-䶿一-鿿豈-﫿々〆]$');

/// True for a single kanji character.
bool isKanjiChar(String ch) => _kanjiChar.hasMatch(ch);

/// The text from [index] on that a lookup may match: up to 12 characters, cut at the first
/// whitespace or punctuation.
String lookupSpan(String text, int index, {int maxRunes = _maxSpanRunes}) {
  if (index < 0 || index >= text.length) return '';
  final out = StringBuffer();
  var n = 0;
  for (final ch in text.substring(index).runes.map(String.fromCharCode)) {
    if (_stopRe.hasMatch(ch) || n >= maxRunes) break;
    out.write(ch);
    n++;
  }
  return out.toString();
}

/// One dictionary entry matched at a text position.
class TextMatchWord {
  const TextMatchWord({
    required this.summary,
    required this.surface,
    required this.dictForm,
    required this.chain,
    required this.exact,
  });
  final WordSummary summary;

  /// The matched text as written (e.g. 食べました).
  final String surface;

  /// The form that was looked up (e.g. 食べる); equals [surface] for exact matches.
  final String dictForm;

  /// Applied inflections from the dictionary form outward (empty when exact).
  final List<String> chain;
  final bool exact;

  /// "食べる + polite past", or null for exact matches.
  String? get explanation => chain.isEmpty ? null : '$dictForm + ${chain.join(' + ')}';
}

class TextMatch {
  const TextMatch(this.length, this.words);

  /// Matched length in UTF-16 code units.
  final int length;

  /// Best first.
  final List<TextMatchWord> words;
}

String _hira(String s) => String.fromCharCodes(
    s.runes.map((c) => (c >= 0x30a1 && c <= 0x30f6) ? c - 0x60 : c));

/// Longest dictionary match at the start of [span] (see [lookupSpan]), trying the exact string
/// and its deinflected candidates (validated against JMdict POS). Null when nothing matches.
TextMatch? textLookupSync(String dbPath, String span) {
  final runes = span.runes.toList();
  if (runes.isEmpty) return null;
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final byKey = db.prepare('SELECT word_id FROM lookup WHERE key = ?');
    final posStmt = db.prepare('SELECT pos FROM sense WHERE word_id = ?');
    try {
      Set<int> idsOf(String w) => {
            for (final k in {w, _hira(w)})
              for (final r in byKey.select([k])) r['word_id'] as int,
          };

      for (var n = runes.length; n >= 1; n--) {
        final t = String.fromCharCodes(runes.sublist(0, n));
        // id -> (dictForm, chain, exact); exact entries win.
        final found = <int, (String, List<String>, bool)>{};
        for (final id in idsOf(t)) {
          found[id] = (t, const [], true);
        }
        for (final c in deinflect(t)) {
          final tags = posTags(c.mask);
          for (final id in idsOf(c.word)) {
            if (found.containsKey(id)) continue;
            final ok = posStmt.select([id]).any((r) =>
                ((r['pos'] as String?) ?? '').split(',').any(tags.contains));
            if (ok) found[id] = (c.word, c.chain, false);
          }
        }
        if (found.isEmpty) continue;
        final sums = summariesSync(dbPath, found.keys.toList());
        final words = [
          for (final s in sums)
            TextMatchWord(
              summary: s,
              surface: t,
              dictForm: found[s.id]!.$1,
              chain: found[s.id]!.$2,
              exact: found[s.id]!.$3,
            ),
        ]..sort((a, b) {
            if (a.exact != b.exact) return a.exact ? -1 : 1;
            if (a.summary.common != b.summary.common) return a.summary.common ? -1 : 1;
            if (a.chain.length != b.chain.length) return a.chain.length - b.chain.length;
            return a.summary.id - b.summary.id;
          });
        return TextMatch(t.length, words.take(_maxWords).toList());
      }
      return null;
    } finally {
      byKey.close();
      posStmt.close();
    }
  } finally {
    db.close();
  }
}
