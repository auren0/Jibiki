import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/deinflect.dart';

/// (surface, dictionary form, JMdict pos, expected chain from dictionary form outward)
const _yes = <(String, String, String, List<String>?)>[
  ('食べました', '食べる', 'v1', ['polite past']),
  ('食べませんでした', '食べる', 'v1', ['polite past negative']),
  ('食べません', '食べる', 'v1', ['polite negative']),
  ('食べましょう', '食べる', 'v1', ['polite volitional']),
  ('食べます', '食べる', 'v1', ['polite']),
  ('行かなかった', '行く', 'v5k-s', ['negative', 'past']),
  ('行った', '行く', 'v5k-s', ['past']),
  ('書いた', '書く', 'v5k', ['past']),
  ('泳いで', '泳ぐ', 'v5g', ['te-form']),
  ('話した', '話す', 'v5s', null),
  ('待って', '待つ', 'v5t', null),
  ('買った', '買う', 'v5u', null),
  ('帰った', '帰る', 'v5r', null),
  ('死んだ', '死ぬ', 'v5n', null),
  ('遊んで', '遊ぶ', 'v5b', null),
  ('飲んだ', '飲む', 'v5m', ['past']),
  ('高くなかった', '高い', 'adj-i', ['negative', 'past']),
  ('高くて', '高い', 'adj-i', ['te-form']),
  ('高く', '高い', 'adj-i', ['adverbial']),
  ('高さ', '高い', 'adj-i', ['noun form']),
  ('高ければ', '高い', 'adj-i', ['conditional (ば)']),
  ('読んでいる', '読む', 'v5m', ['te-form', 'progressive']),
  ('読んでる', '読む', 'v5m', null),
  ('食べていた', '食べる', 'v1', null),
  ('食べておく', '食べる', 'v1', null),
  ('食べてしまう', '食べる', 'v1', null),
  ('食べちゃう', '食べる', 'v1', null),
  ('読んじゃった', '読む', 'v5m', null),
  ('来た', '来る', 'vk', ['past']),
  ('来ない', '来る', 'vk', null),
  ('きます', 'くる', 'vk', null),
  ('こない', 'くる', 'vk', null),
  ('した', 'する', 'vs-i', ['past']),
  ('しない', 'する', 'vs-i', null),
  ('勉強している', '勉強', 'vs', null),
  ('勉強した', '勉強', 'vs', null),
  ('食べられる', '食べる', 'v1', ['passive/potential']),
  ('書かれる', '書く', 'v5k', ['passive']),
  ('書かせる', '書く', 'v5k', ['causative']),
  ('食べさせる', '食べる', 'v1', ['causative']),
  ('食べさせられた', '食べる', 'v1', null),
  ('される', 'する', 'vs-i', ['passive']),
  ('書ける', '書く', 'v5k', ['potential']),
  ('食べよう', '食べる', 'v1', ['volitional']),
  ('書こう', '書く', 'v5k', ['volitional']),
  ('食べろ', '食べる', 'v1', ['imperative']),
  ('書け', '書く', 'v5k', ['imperative']),
  ('食べれば', '食べる', 'v1', ['conditional (ば)']),
  ('書けば', '書く', 'v5k', ['conditional (ば)']),
  ('食べたら', '食べる', 'v1', null),
  ('食べるなら', '食べる', 'v1', ['conditional (なら)']),
  ('飲みたくない', '飲む', 'v5m', ['want to', 'negative']),
  ('食べたかった', '食べる', 'v1', ['want to', 'past']),
  ('食べなくて', '食べる', 'v1', null),
  ('食べず', '食べる', 'v1', ['negative (classical)']),
  ('せず', 'する', 'vs-i', null),
];

/// Candidates that must NOT be produced: (surface, word, pos).
const _no = <(String, String, String)>[
  ('食べた', '食べく', 'v5k'),
  ('食べた', '食べぐ', 'v5g'),
  ('書いた', '書う', 'v5u'),
  ('書いた', '書く', 'v5k-s'), // 行く-style forms are って/った only
  ('行った', '行く', 'v5k'), // って/った of く is only v5k-s
  ('飲んだ', '飲く', 'v5k'),
  ('食べられる', '食べる', 'vs-i'),
  ('食べない', '食べる', 'vk'),
  ('高くない', '高い', 'v1'),
  ('話した', '話つ', 'v5t'),
  ('ある', 'あ', 'v1'), // nothing applied to a dictionary form
];

void main() {
  for (final (s, dict, pos, chain) in _yes) {
    test('deinflect $s -> $dict ($pos)', () {
      final hits = deinflect(s).where((d) => d.word == dict && d.accepts(pos)).toList();
      expect(hits, isNotEmpty, reason: '$s should reach $dict as $pos');
      if (chain != null) {
        expect(hits.any((d) => d.chain.join('|') == chain.join('|')), isTrue,
            reason: 'chains: ${hits.map((d) => d.chain)}');
      }
    });
  }

  for (final (s, dict, pos) in _no) {
    test('no candidate $s -> $dict ($pos)', () {
      expect(deinflect(s).where((d) => d.word == dict && d.accepts(pos)), isEmpty);
    });
  }

  test('dictionary forms and unrelated text produce no accepted self-candidate', () {
    expect(deinflect('').isEmpty, isTrue);
    expect(deinflect('ABC').every((d) => d.word != 'ABC'), isTrue);
  });

  test('rule table is data: every rule has a non-empty type mask', () {
    expect(deinflectRules.length, greaterThan(150));
    expect(deinflectRules.every((r) => r.inMask != 0 && r.outMask != 0), isTrue);
  });
}
