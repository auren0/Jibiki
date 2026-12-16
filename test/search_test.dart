import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/search_service.dart';

void main() {
  test('classifyQuery', () {
    expect(classifyQuery(' '), QueryKind.empty);
    expect(classifyQuery('食べる'), QueryKind.written);
    expect(classifyQuery('たべる'), QueryKind.kana);
    expect(classifyQuery('タベル'), QueryKind.kana);
    expect(classifyQuery('taberu'), QueryKind.ascii);
    expect(classifyQuery('to eat'), QueryKind.ascii);
    expect(classifyQuery('Читать'), QueryKind.cyrillic);
    expect(classifyQuery('食べる еда'), QueryKind.written);
  });

  test('romaji and fts helpers', () {
    expect(romajiToHiragana('taberu'), 'たべる');
    expect(romajiToHiragana('hello'), isNull);
    expect(ftsExpression('to eat'), '"to" "eat"*');
    expect(ftsExpression('!!'), isNull);
    expect(ftsExpression('Читать книги'), '"читать" "книги"*');
    expect(ftsStemExpression('читаю'), isNull);
    expect(ftsStemExpression('читаете'), '"читае"*');
  });

  final db = 'assets/db/dictionary.db';
  group('database', () {
    test('kanji, kana, romaji, english search', () {
      String first(String q) => searchSync(db, q, limit: 5).first.headline;
      expect(first('食べる'), '食べる');
      expect(first('たべる'), '食べる');
      expect(first('taberu'), '食べる');
      expect(searchSync(db, 'to eat', limit: 5).map((w) => w.headline), contains('食べる'));
      expect(searchSync(db, 'eat', limit: 50).any((w) => w.headline == '食べる'), isTrue);
      expect(searchSync(db, 'essen', limit: 50), isNotEmpty);
      // Russian: exact gloss first, case-insensitive, prefix and stem matching
      expect(searchSync(db, 'проигрыватель компакт-дисков', limit: 5).first.id, 1000110);
      expect(searchSync(db, 'ПРОИГРЫВАТЕЛЬ компакт', limit: 20).map((w) => w.id), contains(1000110));
      expect(searchSync(db, 'проигрывателя', limit: 50).map((w) => w.id), contains(1000110));
      expect(searchSync(db, 'плеер', limit: 5).first.sumRu, isNotNull);
      final d = detailSync(db, searchSync(db, 'taberu').first.id)!;
      expect(d.senses, isNotEmpty);
      expect(d.kanaForms.first.text, 'たべる');
    });
  }, skip: File(db).existsSync() ? false : 'run python tool/build_db.py first');
}
