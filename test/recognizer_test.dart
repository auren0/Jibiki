import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/kanji_service.dart';
import 'package:jibiki/recognition/hw_service.dart';
import 'package:jibiki/recognition/recognizer.dart';

import 'hw_synth.dart';

/// Template from strokes given as (x0, y0, x1, y1) lines in 0..1 (k points per stroke).
HwTemplate _tpl(String lit, List<List<double>> lines, {int k = 8}) {
  final p = Float64List(lines.length * 2 * k);
  for (var s = 0; s < lines.length; s++) {
    final l = lines[s];
    for (var i = 0; i < k; i++) {
      final f = i / (k - 1);
      p[s * 2 * k + 2 * i] = l[0] + f * (l[2] - l[0]);
      p[s * 2 * k + 2 * i + 1] = l[1] + f * (l[3] - l[1]);
    }
  }
  return HwTemplate(lit, StrokeSet.fromPoints(p, k), prior: 0.5);
}

List<double> _line(double x0, double y0, double x1, double y1) =>
    [for (var i = 0; i <= 10; i++) ...[x0 + (x1 - x0) * i / 10, y0 + (y1 - y0) * i / 10]];

void main() {
  group('synthetic templates (no DB)', () {
    final rec = Recognizer([
      _tpl('一', [[0, 0.5, 1, 0.5]]),
      _tpl('丨', [[0.5, 0, 0.5, 1]]),
      _tpl('二', [[0.15, 0.2, 0.85, 0.2], [0, 0.8, 1, 0.8]]),
      _tpl('十', [[0, 0.5, 1, 0.5], [0.5, 0, 0.5, 1]]),
      _tpl('ハ', [[0.35, 0, 0, 1], [0.65, 0, 1, 1]]),
      _tpl('三', [[0.1, 0, 0.9, 0], [0.2, 0.5, 0.8, 0.5], [0, 1, 1, 1]]),
    ]);

    test('single strokes and empty input', () {
      expect(rec.recognize([_line(10, 50, 200, 52)]).first.literal, '一');
      expect(rec.recognize([_line(100, 0, 98, 180)]).first.literal, '丨');
      expect(rec.recognize(const []), isEmpty);
      expect(rec.recognize([<double>[]]), isEmpty);
    });

    test('tolerates wrong stroke order and direction', () {
      // 十 drawn vertical first, horizontal right-to-left
      final r = rec.recognize([_line(100, 0, 100, 200), _line(200, 100, 0, 100)]);
      expect(r.first.literal, '十');
      // 三 bottom-up
      final r3 = rec.recognize([_line(0, 200, 200, 200), _line(40, 100, 160, 100), _line(20, 0, 180, 0)]);
      expect(r3.first.literal, '三');
    });

    test('stroke count +-2 prefilter, missing stroke still finds the character', () {
      final r = rec.recognize([_line(30, 40, 170, 40), _line(0, 160, 200, 160)]);
      expect(r.first.literal, '二');
      expect(r.map((c) => c.literal), contains('三')); // 3 strokes, within +-2
      expect(r.length, lessThanOrEqualTo(20));
    });

    test('resample keeps endpoints and spacing', () {
      final p = resampleStroke([0, 0, 10, 0, 10, 10], 5);
      expect(p.sublist(0, 2), [0, 0]);
      expect(p.sublist(8, 10), [10, 10]);
      expect(p[4], closeTo(10, 1e-9)); // midpoint at the corner
    });

    test('prior: common kanji and kana < rare', () {
      expect(hwPrior('あ', null, null), lessThan(hwPrior('ゑ', null, null)));
      expect(hwPrior('日', 1, 5), lessThan(hwPrior('鬱', null, null)));
    });
  });

  group('KanjiVG templates', () {
    late Recognizer rec;
    setUpAll(() => rec = loadRecognizerSync(dbPath));

    List<String> top(String c, int seed, {double amount = 1}) {
      final paths = [for (final s in kanjiStrokesSync(dbPath, c)) s.path];
      return [for (final x in rec.recognize(synthesize(paths, math.Random(seed), amount: amount))) x.literal];
    }

    test('known characters at top-1 / top-5 with distortions', () {
      for (final c in ['日', '木', '食', '語', 'あ', 'カ', 'ね']) {
        expect(top(c, 1).take(5), contains(c), reason: c);
      }
      for (final c in ['水', '書', '国', 'さ']) {
        expect(top(c, 2).first, c, reason: c);
      }
    });

    test('strong distortion still in top 10; 20 results max; fast', () {
      for (final c in ['東', '話', 'の', 'ア']) {
        expect(top(c, 3, amount: 1.5).take(10), contains(c), reason: c);
      }
      final sw = Stopwatch()..start();
      final r = top('議', 4);
      expect(r.length, 20);
      expect(sw.elapsedMilliseconds, lessThan(1000)); // debug JIT; release is far faster
    });
  }, skip: hasHwData() ? false : 'run python tool/build_db.py first');
}
