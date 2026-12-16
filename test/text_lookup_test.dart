import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/search_service.dart';
import 'package:jibiki/data/text_lookup.dart';

void main() {
  const path = 'assets/db/dictionary.db';
  final skip = File(path).existsSync() ? false : 'no db';
  final s = SearchService(path);

  Future<TextMatch?> at(String text, [int i = 0]) => s.textLookup(lookupSpan(text, i));

  test('lookupSpan cuts at punctuation, whitespace and 12 characters', () {
    expect(lookupSpan('食べた。次', 0), '食べた');
    expect(lookupSpan('a b', 0), 'a');
    expect(lookupSpan('一二三四五六七八九十一二三四', 0).length, 12);
    expect(lookupSpan('食べた', 5), '');
  });

  test('longest match, deinflection and ranking on the real DB', () async {
    var m = await at('食べませんでした。');
    expect(m!.length, 8);
    expect(m.words.first.summary.written, '食べる');
    expect(m.words.first.chain, ['polite past negative']);

    m = await at('行かなかったよ');
    expect(m!.length, 6);
    expect(m.words.first.dictForm, '行く');

    m = await at('高くなかったです');
    expect(m!.length, 6);
    expect(m.words.first.dictForm, '高い');

    m = await at('読んでいる本');
    expect(m!.length, 5);
    expect(m.words.first.dictForm, '読む');

    m = await at('来ました');
    expect(m!.length, 4);
    expect(m.words.first.dictForm, '来る');

    m = await at('勉強しています');
    expect(m!.length, 7);
    expect(m.words.first.summary.written, '勉強');

    // Exact beats deinflected, and the longest exact word wins over a shorter one.
    m = await at('日本語を話す');
    expect(m!.length, 3);
    expect(m.words.first.exact, isTrue);
  }, skip: skip);

  test('no match', () async {
    expect(await at('。'), isNull);
    expect(await at('zzzqq'), isNull);
  }, skip: skip);

  test('lookup works while the handwriting worker is running', () async {
    await s.recognize([
      [0.1, 0.5, 0.9, 0.5],
      [0.5, 0.1, 0.5, 0.9],
    ]);
    expect((await at('食べました'))!.words.first.dictForm, '食べる');
    expect(await s.search('taberu'), isNotEmpty);
  }, skip: skip);
}
