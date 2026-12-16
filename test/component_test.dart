import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/component_service.dart';

void main() {
  const db = 'assets/db/dictionary.db';
  // RADKFILE stand-in ids: 汁 = 氵 (water). RADKFILE has no 毎 component; 海 = 氵 + 母.
  group('components', () {
    final comps = componentsSync(db);
    String idOf(String display) => comps.firstWhere((c) => c.display == display).id;

    test('氵 + 母 contains 海; results sorted by strokes', () {
      final r = byComponentsSync(db, [idOf('氵'), idOf('母')]);
      expect(r.kanji.map((k) => k.literal), contains('海'));
      final s = [for (final k in r.kanji) k.strokes ?? 99];
      expect(s, orderedEquals([...s]..sort()));
      expect(r.total, r.kanji.length);
    });

    test('dead ends are disabled: enabled == exactly the components with >=1 result', () {
      final sel = [idOf('氵'), idOf('母')];
      final r = byComponentsSync(db, sel);
      expect(r.enabled, containsAll(sel));
      final all = comps.map((c) => c.id).toSet();
      expect(r.enabled!.length, lessThan(all.length)); // something is greyed out
      for (final c in all.difference(sel.toSet()).take(60)) {
        final n = byComponentsSync(db, [...sel, c]).total;
        expect(n > 0, r.enabled!.contains(c), reason: 'component $c gives $n results');
      }
    });

    test('stroke filter: exact, range, and enabled follows the filter', () {
      final w = idOf('氵');
      final exact = byComponentsSync(db, [w], minStrokes: 9, maxStrokes: 9);
      expect(exact.kanji, isNotEmpty);
      expect(exact.kanji.every((k) => k.strokes == 9), isTrue);
      expect(exact.kanji.map((k) => k.literal), contains('海'));
      final range = byComponentsSync(db, [w], minStrokes: 4, maxStrokes: 5);
      expect(range.kanji.every((k) => k.strokes! >= 4 && k.strokes! <= 5), isTrue);
      expect(range.total, lessThan(byComponentsSync(db, [w]).total));
      // stroke filter alone, no component selected
      final only = byComponentsSync(db, [], minStrokes: 20);
      expect(only.total, greaterThan(0));
      expect(only.enabled!.length, lessThan(comps.length));
      expect(byComponentsSync(db, []).total, 0);
    });
  }, skip: File(db).existsSync() ? false : 'run python tool/build_db.py first');
}

