import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/kanji_service.dart';
import 'package:jibiki/data/svg_path.dart';

void main() {
  test('parseSvgPath handles relative, absolute, smooth and implicit commands', () {
    final p = parseSvgPath('M10,10 l10,0 0,10 H5 V0 c1,1 2,2 3,3 S9,9 10,10 Z');
    expect(p.computeMetrics().length, 1);
    expect(p.getBounds().left, 5);
    expect(p.getBounds().top, 0);
    final line = parseSvgPath('M0 0L10 0');
    expect(line.computeMetrics().first.length, closeTo(10, 1e-6));
    expect(() => parseSvgPath('10,10'), throwsFormatException);
  });

  test('isSingleKanji', () {
    expect(isSingleKanji('食'), isTrue);
    expect(isSingleKanji('食べ'), isFalse);
    expect(isSingleKanji('た'), isFalse);
  });

  final db = 'assets/db/dictionary.db';
  group('database', () {
    test('kanji lookup, strokes parse, word -> kanji list', () {
      final k = kanjiSync(db, '食')!;
      expect(k.strokes, 9);
      expect(k.on, contains('ショク'));
      expect(k.kun, contains('た.べる'));
      expect(k.meanings, contains('eat'));
      expect(kanjiSync(db, 'x'), isNull);

      final strokes = kanjiStrokesSync(db, '食');
      expect(strokes.length, 9);
      for (final s in strokes) {
        expect(parseSvgPath(s.path).computeMetrics(), isNotEmpty);
      }

      final words = wordsWithKanjiSync(db, '食');
      expect(words.length, 20);
      expect(words.first.common, isTrue);
      expect(words.every((w) => w.written!.contains('食')), isTrue);
    });
  }, skip: File(db).existsSync() ? false : 'run python tool/build_db.py first');
}
