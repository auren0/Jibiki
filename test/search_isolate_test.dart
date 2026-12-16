import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/search_service.dart';

void main() {
  const path = 'assets/db/dictionary.db';
  test('isolate methods work after handwriting worker started', () async {
    final s = SearchService(path);
    // Starts the real HandwritingService worker (stores a Future in the service).
    await s.recognize([
      [0.1, 0.5, 0.9, 0.5],
      [0.5, 0.1, 0.5, 0.9],
    ]);
    expect(await s.search('taberu'), isNotEmpty);
    expect(await s.browse({5}), isNotEmpty);
    expect(await s.components(), isNotEmpty);
    expect(await s.kanji('食'), isNotNull);
    expect(await s.strokes('食'), isNotEmpty);
    final w = await s.search('食べる');
    expect(w, isNotEmpty);
    expect(await s.detail(w.first.id), isNotNull);
    expect(await s.summaries([w.first.id]), isNotEmpty);
    expect(await s.wordsWithKanji('食'), isNotEmpty);
    expect(await s.byComponents(['日']), isNotNull);
  }, skip: File(path).existsSync() ? false : 'no db');
}
