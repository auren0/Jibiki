import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/kanji_service.dart';
import 'package:jibiki/recognition/hw_service.dart';
import 'package:jibiki/recognition/recognizer.dart';
import 'package:sqlite3/sqlite3.dart';

import 'hw_synth.dart';

/// Accuracy harness: all JLPT N5-N3 kanji + all kana. Synthetic data overestimates real-world
/// accuracy (same templates, no real handwriting quirks).
void main() {
  test('handwriting accuracy on synthetic N5-N3 kanji + kana', () {
    final rec = loadRecognizerSync(dbPath);
    // tuning: HW_PARAMS=pos,shape,reverse,order,miss,cover,prior
    if (Platform.environment['HW_PARAMS'] case final p?) {
      final v = [for (final x in p.split(',')) double.parse(x)];
      rec.params = HwParams(pos: v[0], shape: v[1], reverse: v[2], order: v[3], miss: v[4], cover: v[5], prior: v[6]);
    }
    final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
    final chars = [
      for (final r in db.select('SELECT h.literal FROM hw_template h JOIN kanji k USING(literal) '
          'WHERE k.jlpt >= 3 ORDER BY k.literal')) r['literal'] as String,
      for (final r in db.select('SELECT literal FROM hw_template ORDER BY literal'))
        if (_isKana(r['literal'] as String)) r['literal'] as String,
    ];
    db.close();
    final samples = int.tryParse(Platform.environment['HW_SAMPLES'] ?? '') ?? 1;
    final amount = double.tryParse(Platform.environment['HW_AMOUNT'] ?? '') ?? 1;
    var top1 = 0, top5 = 0, top10 = 0, total = 0;
    final sw = Stopwatch();
    final fails = <String>[];
    for (final c in chars) {
      final paths = [for (final s in kanjiStrokesSync(dbPath, c)) s.path];
      for (var s = 0; s < samples; s++) {
        final input = synthesize(paths, math.Random(c.codeUnitAt(0) * 7919 + s), amount: amount);
        sw.start();
        final res = rec.recognize(input);
        sw.stop();
        final rank = res.indexWhere((x) => x.literal == c);
        total++;
        if (rank == 0) top1++;
        if (rank >= 0 && rank < 5) top5++;
        if (rank >= 0 && rank < 10) top10++;
        if ((rank < 0 || rank >= 5) && fails.length < 40) {
          fails.add('$c(${paths.length}/${input.length})->${res.take(3).map((x) => x.literal).join()}');
        }
      }
    }
    String pct(int v) => '${(100 * v / total).toStringAsFixed(1)}%';
    // ignore: avoid_print
    print('handwriting n=$total top1 ${pct(top1)} top5 ${pct(top5)} top10 ${pct(top10)} '
        'avg ${(sw.elapsedMicroseconds / total / 1000).toStringAsFixed(1)} ms (synthetic, overestimates real use)');
    if (Platform.environment['HW_VERBOSE'] != null) {
      // ignore: avoid_print
      print(fails.join(' '));
    }
    expect(top5 / total, greaterThanOrEqualTo(0.90));
  }, skip: hasHwData() ? false : 'run python tool/build_db.py first', timeout: const Timeout(Duration(minutes: 5)));
}

bool _isKana(String c) {
  final o = c.codeUnitAt(0);
  return (o >= 0x3041 && o <= 0x3096) || (o >= 0x30a1 && o <= 0x30fa) || o == 0x30fc;
}
