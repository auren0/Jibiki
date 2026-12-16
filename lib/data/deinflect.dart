/// Pure-Dart deinflection of Japanese verbs and i-adjectives (no I/O, isolate-safe).
///
/// Data-driven: a table of suffix rules. A candidate carries a type mask (what it may be);
/// a rule applies when the candidate ends with [DeinflectRule.from] and its mask intersects
/// [DeinflectRule.inMask]; the result gets [DeinflectRule.outMask]. The surface starts as
/// [tAny]. Callers must validate the final word's JMdict POS against [posTags] of the mask.
library;

const tV1 = 1 << 0,
    tV5U = 1 << 1,
    tV5K = 1 << 2,
    tV5KS = 1 << 3,
    tV5G = 1 << 4,
    tV5S = 1 << 5,
    tV5T = 1 << 6,
    tV5N = 1 << 7,
    tV5B = 1 << 8,
    tV5M = 1 << 9,
    tV5R = 1 << 10,
    tVS = 1 << 11,
    tVK = 1 << 12,
    tAdj = 1 << 13,
    tNoun = 1 << 14, // noun that takes する (JMdict "vs")
    // intermediate forms
    tStem = 1 << 15,
    tNeg = 1 << 16,
    tTe = 1 << 17,
    tTa = 1 << 18,
    tAny = (1 << 19) - 1;

/// JMdict part-of-speech tags accepted for each terminal type.
const Map<int, List<String>> _posOf = {
  tV1: ['v1', 'v1-s'],
  tV5U: ['v5u', 'v5u-s'],
  tV5K: ['v5k'],
  tV5KS: ['v5k-s'],
  tV5G: ['v5g'],
  tV5S: ['v5s'],
  tV5T: ['v5t'],
  tV5N: ['v5n'],
  tV5B: ['v5b'],
  tV5M: ['v5m'],
  tV5R: ['v5r', 'v5r-i', 'v5aru'],
  tVS: ['vs-i', 'vs-s', 'vs-c'],
  tVK: ['vk'],
  tAdj: ['adj-i', 'adj-ix'],
  tNoun: ['vs'],
};

/// POS tags a dictionary entry may have for a candidate with type [mask].
Set<String> posTags(int mask) => {
      for (final e in _posOf.entries)
        if (mask & e.key != 0) ...e.value,
    };

class DeinflectRule {
  const DeinflectRule(this.from, this.to, this.inMask, this.outMask, this.reason);
  final String from, to;
  final int inMask, outMask;

  /// Label shown to the user; '' = silent base conversion (stem -> dictionary form).
  final String reason;
}

class Deinflection {
  const Deinflection(this.word, this.mask, this.reasons);
  final String word;
  final int mask;

  /// Applied reasons, outermost suffix first.
  final List<String> reasons;

  /// Applied forms from the dictionary form outward, e.g. [negative, past].
  List<String> get chain {
    final r = [for (final x in reasons.reversed) if (x.isNotEmpty) x];
    return r.isEmpty ? const ['stem'] : r;
  }

  bool accepts(String pos) => posTags(mask).contains(pos);
}

// Godan rows: dictionary ending, type, i-row, a-row, e-row, o-row, te, ta, te/ta type.
const _godan = <(String, int, String, String, String, String, String, String, int)>[
  ('う', tV5U, 'い', 'わ', 'え', 'お', 'って', 'った', tV5U),
  ('く', tV5K | tV5KS, 'き', 'か', 'け', 'こ', 'いて', 'いた', tV5K),
  ('ぐ', tV5G, 'ぎ', 'が', 'げ', 'ご', 'いで', 'いだ', tV5G),
  ('す', tV5S, 'し', 'さ', 'せ', 'そ', 'して', 'した', tV5S),
  ('つ', tV5T, 'ち', 'た', 'て', 'と', 'って', 'った', tV5T),
  ('ぬ', tV5N, 'に', 'な', 'ね', 'の', 'んで', 'んだ', tV5N),
  ('ぶ', tV5B, 'び', 'ば', 'べ', 'ぼ', 'んで', 'んだ', tV5B),
  ('む', tV5M, 'み', 'ま', 'め', 'も', 'んで', 'んだ', tV5M),
  ('る', tV5R, 'り', 'ら', 'れ', 'ろ', 'って', 'った', tV5R),
];

List<DeinflectRule> _build() {
  final r = <DeinflectRule>[];
  void add(String from, String to, int i, int o, String reason) =>
      r.add(DeinflectRule(from, to, i, o, reason));

  for (final (u, m, i, a, e, o, te, ta, tm) in _godan) {
    add(i, u, tStem, m, '');
    add(a, u, tNeg, m, '');
    add(te, u, tTe, tm, 'te-form');
    add(ta, u, tTa, tm, 'past');
    add('$oう', u, tAny, m, 'volitional');
    add(e, u, tAny, m, 'imperative');
    add('$eば', u, tAny, m, 'conditional (ば)');
    add('$eる', u, tV1, m, 'potential');
    add('$aれる', u, tV1, m, 'passive');
    add('$aせる', u, tV1, m, 'causative');
    if (u != 'す') add('$aされる', u, tV1, m, 'causative-passive');
  }
  // 行く is v5k-s: its te/ta forms are って/った.
  add('って', 'く', tTe, tV5KS, 'te-form');
  add('った', 'く', tTa, tV5KS, 'past');

  // Ichidan.
  add('', 'る', tStem | tNeg, tV1, '');
  add('て', 'る', tTe, tV1, 'te-form');
  add('た', 'る', tTa, tV1, 'past');
  add('よう', 'る', tAny, tV1, 'volitional');
  add('れば', 'る', tAny, tV1 | tV5R, 'conditional (ば)');
  add('ろ', 'る', tAny, tV1, 'imperative');
  add('よ', 'る', tAny, tV1, 'imperative');
  add('られる', 'る', tV1, tV1, 'passive/potential');
  add('れる', 'る', tV1, tV1, 'potential (colloquial)');
  add('させる', 'る', tV1, tV1, 'causative');

  // する and 来る (kana and kanji forms).
  add('し', 'する', tStem | tNeg, tVS, '');
  add('して', 'する', tTe, tVS, 'te-form');
  add('した', 'する', tTa, tVS, 'past');
  add('しよう', 'する', tAny, tVS, 'volitional');
  add('すれば', 'する', tAny, tVS, 'conditional (ば)');
  add('しろ', 'する', tAny, tVS, 'imperative');
  add('せよ', 'する', tAny, tVS, 'imperative');
  add('せず', 'する', tAny, tVS, 'negative (classical)');
  add('される', 'する', tV1, tVS, 'passive');
  add('させる', 'する', tV1, tVS, 'causative');
  add('する', '', tVS, tNoun, 'noun + する');
  for (final k in ['来', 'く']) {
    final isKanji = k == '来';
    final stem = isKanji ? '来' : 'き';
    final neg = isKanji ? '来' : 'こ';
    final d = isKanji ? '来る' : 'くる';
    add(stem, d, tStem, tVK, '');
    add(neg, d, tNeg, tVK, '');
    add('$stemて', d, tTe, tVK, 'te-form');
    add('$stemた', d, tTa, tVK, 'past');
    add('$negよう', d, tAny, tVK, 'volitional');
    add(isKanji ? '来れば' : 'くれば', d, tAny, tVK, 'conditional (ば)');
    add(isKanji ? '来い' : 'こい', d, tAny, tVK, 'imperative');
    add('$negられる', d, tV1, tVK, 'passive/potential');
    add('$negさせる', d, tV1, tVK, 'causative');
  }

  // i-adjectives and auxiliaries.
  add('くない', 'い', tAny, tAdj, 'negative');
  add('かった', 'い', tAny, tAdj, 'past');
  add('くて', 'い', tAny, tAdj, 'te-form');
  add('く', 'い', tAny, tAdj, 'adverbial');
  add('ければ', 'い', tAny, tAdj, 'conditional (ば)');
  add('かったら', 'い', tAny, tAdj, 'conditional (たら)');
  add('さ', 'い', tAny, tAdj, 'noun form');
  add('たい', '', tAdj, tStem, 'want to');
  add('ない', '', tAdj, tNeg, 'negative');
  add('ず', '', tAny, tNeg, 'negative (classical)');
  add('ずに', '', tAny, tNeg, 'without doing');
  add('ぬ', '', tAny, tNeg, 'negative (archaic)');
  add('たら', 'た', tAny, tTa, 'conditional (たら)');
  add('だら', 'だ', tAny, tTa, 'conditional (たら)');
  add('たり', 'た', tAny, tTa, 'tari');
  add('なら', '', tAny, tV1 | tV5U | tV5K | tV5KS | tV5G | tV5S | tV5T | tV5N | tV5B | tV5M | tV5R | tVS | tVK | tAdj, 'conditional (なら)');

  // Polite.
  add('ませんでした', '', tAny, tStem, 'polite past negative');
  add('ました', '', tAny, tStem, 'polite past');
  add('ません', '', tAny, tStem, 'polite negative');
  add('ましょう', '', tAny, tStem, 'polite volitional');
  add('まして', '', tAny, tStem, 'polite te-form');
  add('ます', '', tAny, tStem, 'polite');
  add('ながら', '', tAny, tStem, 'while doing');

  // Progressive, contractions and auxiliaries built on て/で.
  for (final (t, d) in const [('て', 'て'), ('で', 'で')]) {
    add('$tいる', d, tV1, tTe, 'progressive');
    add('$tる', d, tV1, tTe, 'progressive (contracted)');
    add('$tおく', d, tV5K, tTe, 'preparation');
    add('$tしまう', d, tV5U, tTe, 'completion');
  }
  add('とく', 'て', tV5K, tTe, 'preparation (contracted)');
  add('どく', 'で', tV5K, tTe, 'preparation (contracted)');
  add('ちゃう', 'て', tV5U, tTe, 'completion (contracted)');
  add('じゃう', 'で', tV5U, tTe, 'completion (contracted)');
  return r;
}

final List<DeinflectRule> deinflectRules = _build();

final Map<String, List<DeinflectRule>> _byLastChar = () {
  final m = <String, List<DeinflectRule>>{};
  for (final r in deinflectRules) {
    m.putIfAbsent(r.from.isEmpty ? '' : r.from[r.from.length - 1], () => []).add(r);
  }
  return m;
}();

/// All deinflected candidates of [s] (at least one rule applied), shortest chains first.
List<Deinflection> deinflect(String s, {int maxDepth = 8}) {
  if (s.isEmpty) return const [];
  final out = <Deinflection>[];
  final seen = <String>{'$s|$tAny'};
  var level = [Deinflection(s, tAny, const [])];
  for (var depth = 0; depth < maxDepth && level.isNotEmpty; depth++) {
    final next = <Deinflection>[];
    for (final c in level) {
      for (final rules in [_byLastChar[c.word[c.word.length - 1]], _byLastChar['']]) {
        for (final r in rules ?? const <DeinflectRule>[]) {
          if (c.mask & r.inMask == 0 || !c.word.endsWith(r.from)) continue;
          final w = c.word.substring(0, c.word.length - r.from.length) + r.to;
          if (w.isEmpty || !seen.add('$w|${r.outMask}')) continue;
          final d = Deinflection(w, r.outMask, [...c.reasons, r.reason]);
          next.add(d);
          out.add(d);
        }
      }
    }
    level = next;
  }
  return out;
}
