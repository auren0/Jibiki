// Shared by the recognizer tests: synthetic handwriting from KanjiVG paths.
import 'dart:io';
import 'dart:math' as math;

import 'package:jibiki/data/svg_path.dart';
import 'package:sqlite3/sqlite3.dart';

const dbPath = 'assets/db/dictionary.db';

bool hasHwData() {
  if (!File(dbPath).existsSync()) return false;
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    return db.select("SELECT 1 FROM sqlite_master WHERE name = 'hw_template'").isNotEmpty;
  } finally {
    db.close();
  }
}

double _gauss(math.Random r) => math.sqrt(-2 * math.log(1 - r.nextDouble())) * math.cos(2 * math.pi * r.nextDouble());

/// Synthetic handwriting from KanjiVG paths (109 x 109 units): shortened strokes, occasional
/// merged / reversed / swapped strokes, per-stroke offsets, point noise, global rotation,
/// scale and shear. Returns flat (x, y) lists like the handwriting pad.
List<List<double>> synthesize(List<String> paths, math.Random r, {double amount = 1}) {
  var strokes = <List<(double, double)>>[];
  for (final d in paths) {
    final pts = <(double, double)>[];
    for (final m in parseSvgPath(d).computeMetrics()) {
      for (var t = 0.0; t <= m.length; t += 2) {
        final p = m.getTangentForOffset(t)!.position;
        pts.add((p.dx, p.dy));
      }
    }
    if (pts.isNotEmpty) strokes.add(pts);
  }
  double d2((double, double) a, (double, double) b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
  // slight shortening
  strokes = [
    for (final s in strokes)
      if (s.length >= 6 && r.nextDouble() < 0.5)
        s.sublist((s.length * r.nextDouble() * 0.08 * amount).floor(),
            s.length - (s.length * r.nextDouble() * 0.08 * amount).floor())
      else
        s,
  ];
  // merged stroke: two consecutive strokes whose end/start are close, drawn as one
  if (strokes.length >= 2 && r.nextDouble() < 0.2 * amount) {
    final idx = [for (var i = 0; i + 1 < strokes.length; i++) if (d2(strokes[i].last, strokes[i + 1].first) < 20) i];
    if (idx.isNotEmpty) {
      final i = idx[r.nextInt(idx.length)];
      strokes[i] = [...strokes[i], ...strokes.removeAt(i + 1)];
    }
  }
  if (r.nextDouble() < 0.1 * amount) {
    final i = r.nextInt(strokes.length);
    strokes[i] = strokes[i].reversed.toList();
  }
  if (strokes.length >= 2 && r.nextDouble() < 0.3 * amount) {
    final i = r.nextInt(strokes.length - 1);
    strokes.insert(i + 1, strokes.removeAt(i));
  }
  final a = (r.nextDouble() * 2 - 1) * 6 * amount * math.pi / 180;
  final sx = 1 + (r.nextDouble() * 2 - 1) * 0.15 * amount, sy = 1 + (r.nextDouble() * 2 - 1) * 0.15 * amount;
  final sh = (r.nextDouble() * 2 - 1) * 0.12 * amount;
  return [
    for (final s in strokes)
      () {
        final ox = _gauss(r) * 2.5 * amount, oy = _gauss(r) * 2.5 * amount;
        final out = <double>[];
        for (final (px, py) in s) {
          var x = px - 54.5 + ox + _gauss(r) * 0.7 * amount, y = py - 54.5 + oy + _gauss(r) * 0.7 * amount;
          x = (x + sh * y) * sx;
          y = y * sy;
          out
            ..add(x * math.cos(a) - y * math.sin(a) + 150)
            ..add(x * math.sin(a) + y * math.cos(a) + 150);
        }
        return out;
      }(),
  ];
}

