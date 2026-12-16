class WordSummary {
  const WordSummary({
    required this.id,
    required this.common,
    required this.written,
    required this.reading,
    required this.sumEn,
    required this.sumDe,
    this.sumRu,
    this.jlpt,
  });

  final int id;
  final bool common;
  final String? written;
  final String? reading;
  final String? sumEn;
  final String? sumDe;
  final String? sumRu;

  /// Unofficial JLPT level 5 (N5) .. 1 (N1); null = not on the lists.
  final int? jlpt;

  String get headline => written ?? reading ?? '';
}

class KanjiDetail {
  const KanjiDetail({
    required this.literal,
    required this.strokes,
    required this.grade,
    required this.jlpt,
    required this.freq,
    required this.radical,
    required this.on,
    required this.kun,
    required this.meanings,
  });
  final String literal;
  final int? strokes;
  final int? grade;
  final int? jlpt;
  final int? freq;

  /// Kangxi radical number (1-214).
  final int? radical;
  final List<String> on;
  final List<String> kun;
  final List<String> meanings;
}

class KanjiStroke {
  const KanjiStroke({required this.index, required this.path, this.type});
  final int index;
  final String path;
  final String? type;
}

class WordForm {
  const WordForm({required this.text, required this.common, required this.tags, required this.applies});
  final String text;
  final bool common;
  final List<String> tags;
  final String applies;
}

class WordSense {
  const WordSense({
    required this.pos,
    required this.misc,
    required this.field,
    required this.info,
    required this.glosses,
  });
  final List<String> pos;
  final List<String> misc;
  final List<String> field;
  final String info;

  /// language code ('eng', 'ger', 'rus') -> glosses
  final Map<String, List<String>> glosses;
}

class WordDetail {
  const WordDetail({
    required this.summary,
    required this.kanjiForms,
    required this.kanaForms,
    required this.senses,
    required this.tags,
    this.examples = const [],
  });
  final WordSummary summary;
  final List<WordForm> kanjiForms;
  final List<WordForm> kanaForms;
  final List<WordSense> senses;

  /// tag code -> description
  final Map<String, String> tags;

  /// Tatoeba example sentences, best first (max 6).
  final List<Example> examples;
}

/// A Tatoeba sentence with translations. [translations] keys: 'eng', 'ger', 'rus' (same codes as glosses).
class Example {
  const Example({required this.id, required this.ja, this.reading, required this.translations, this.surface = ''});
  final int id;
  final String ja;

  /// Kana-only reading of [ja], if Tatoeba has one.
  final String? reading;
  final Map<String, String> translations;

  /// Matched surface form of the word inside [ja] ('' = unknown, no highlight).
  final String surface;
}

/// One row of a mixed word/kanji list. [key] is stable and unique: word:ID / kanji:LITERAL.
class SearchItem {
  const SearchItem.word(WordSummary this.word) : kanji = null;
  const SearchItem.kanji(KanjiDetail this.kanji) : word = null;
  final WordSummary? word;
  final KanjiDetail? kanji;

  String get key => word != null ? 'word:${word!.id}' : 'kanji:${kanji!.literal}';
}

