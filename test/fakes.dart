import 'package:jibiki/data/component_service.dart';
import 'package:jibiki/data/models.dart';
import 'package:jibiki/data/search_service.dart';
import 'package:jibiki/data/text_lookup.dart';
import 'package:jibiki/recognition/recognizer.dart';

WordSummary fakeWord(int id, {bool common = true}) => WordSummary(
      id: id,
      common: common,
      written: '食べる$id',
      reading: 'たべる',
      sumEn: 'to eat; to live on (e.g. a salary); to subsist on a very long explanation that goes on '
          'and on so that it needs more than two lines of text at narrow widths',
      sumDe: 'essen; leben von',
      sumRu: 'есть; питаться',
      jlpt: id % 2 == 0 ? 5 : null,
    );

const fakeKanji = KanjiDetail(
  literal: '食',
  strokes: 9,
  grade: 2,
  jlpt: 4,
  freq: 330,
  radical: 184,
  on: ['ショク', 'ジキ'],
  kun: ['く.う', 'く.らう', 'た.べる', 'は.む'],
  meanings: ['eat', 'food', 'meal', 'a long meaning to wrap around the line', 'another one'],
);

final fakeExamples = [
  const Example(
      id: 1,
      ja: '羊は草を食べる。',
      reading: 'ひつじはくさをたべる。',
      surface: '食べる',
      translations: {'eng': 'Sheep eat grass.', 'ger': 'Schafe fressen Gras.', 'rus': 'Овцы едят траву.'}),
  Example(
      id: 2,
      ja: '私は毎朝朝ごはんを食べる。',
      reading: 'わたしはまいあさあさごはんをたべる。',
      surface: '食べる',
      translations: {
        'eng': 'Every morning I eat breakfast.',
        'ger': 'Jeden Morgen frühstücke ich.',
      }),
  const Example(id: 3, ja: '彼はたくさん食べる。', translations: {'eng': 'He eats a lot.'}),
  const Example(id: 4, ja: 'もう食べたくない。', surface: '食べ', translations: {'eng': 'I do not want to eat any more.', 'rus': 'Я не хочу больше есть.'}),
  const Example(id: 5, ja: 'りんごを食べています。', surface: 'x-not-in-text', translations: {'eng': 'We are eating apples.'}),
];

/// In-memory stand-in for the SQLite-backed service.
class FakeService extends SearchService {
  FakeService() : super('unused');

  @override
  Future<List<WordSummary>> search(String query,
          {int limit = 30, int offset = 0, Set<int> levels = const {}}) async =>
      [for (var i = offset; i < offset + limit && i < 70; i++) fakeWord(i + 1)];

  @override
  Future<List<SearchItem>> browse(Set<int> levels, {int limit = 30, int offset = 0}) async => [
        for (var i = offset; i < offset + limit && i < 70; i++)
          i == 0 ? const SearchItem.kanji(fakeKanji) : SearchItem.word(fakeWord(i + 1)),
      ];

  @override
  Future<KanjiDetail?> kanji(String literal) async => literal == '食' ? fakeKanji : null;

  @override
  Future<List<KanjiStroke>> strokes(String literal) async => [
        const KanjiStroke(index: 1, path: 'M20,30 C40,25 60,25 90,30'),
        const KanjiStroke(index: 2, path: 'M55,10 L55,95'),
        const KanjiStroke(index: 3, path: 'M25,60 L85,80'),
      ];

  @override
  Future<List<WordSummary>> wordsWithKanji(String literal, {int limit = 20}) async =>
      [for (var i = 1; i <= 5; i++) fakeWord(i)];

  @override
  Future<List<WordSummary>> summaries(List<int> ids) async => [for (final i in ids) fakeWord(i)];

  @override
  Future<WordDetail?> detail(int id) async => WordDetail(
        summary: fakeWord(id),
        examples: fakeExamples,
        kanjiForms: const [
          WordForm(text: '食べる', common: true, tags: ['ateji'], applies: ''),
          WordForm(text: '喰べる', common: false, tags: ['rK'], applies: ''),
        ],
        kanaForms: const [WordForm(text: 'たべる', common: true, tags: [], applies: '')],
        senses: [
          WordSense(pos: const ['v1'], misc: const ['uk'], field: const [], info: 'a long note ' * 6, glosses: {
            'eng': ['to eat', 'to live on a very long explanation of a salary or similar income source'],
            'ger': ['essen', 'leben von'],
    'rus': ['есть', 'питаться'],
          }),
        ],
        tags: const {'v1': 'Ichidan verb', 'uk': 'usually written using kana alone', 'ateji': 'ateji'},
      );

  /// Text lookups seen so far (tests assert on this).
  final textLookups = <String>[];

  @override
  Future<TextMatch?> textLookup(String span) async {
    textLookups.add(span);
    if (span.startsWith('食べました')) {
      return TextMatch(5, [
        TextMatchWord(summary: fakeWord(1), surface: '食べました', dictForm: '食べる', chain: const ['polite', 'past'], exact: false),
        TextMatchWord(summary: fakeWord(2), surface: '食べました', dictForm: '食べる', chain: const ['polite', 'past'], exact: false),
      ]);
    }
    if (span.startsWith('食')) {
      return TextMatch(1, [TextMatchWord(summary: fakeWord(1), surface: '食', dictForm: '食', chain: const [], exact: true)]);
    }
    return null;
  }

  @override
  Future<List<HwCandidate>?> recognize(List<List<double>> strokes) async => strokes.isEmpty
      ? const []
      : [
          for (final (i, c) in '日目白田旧申由甲'.split('').indexed) HwCandidate(c, 0.1 + i / 100, jlpt: i < 3 ? 5 : null),
        ];

  @override
  Future<List<Component>> components() async => [
        for (var i = 0; i < 120; i++) Component('c$i', 1 + i ~/ 12, String.fromCharCode(0x4E00 + i * 7)),
      ];

  @override
  Future<ComponentResult> byComponents(List<String> selected, {int? minStrokes, int? maxStrokes, Set<int> levels = const {}}) async =>
      ComponentResult(
        2,
        const [ComponentKanji('食', 9, true), ComponentKanji('飲', 12, false)],
        {for (var i = 0; i < 60; i++) 'c$i'},
      );
}
