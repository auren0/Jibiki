import 'dart:math' as math;
import 'dart:typed_data';

/// Offline handwriting recognition by stroke matching against KanjiVG templates.
///
/// Pipeline: the user's strokes are smoothed, normalized to the character's bounding box
/// (longer side -> 0..1, centered) and resampled to [k] points each, exactly like the
/// templates built by tool/build_db.py. Each template with a stroke count within +-2 is
/// scored by an optimal assignment (Hungarian) between user and template strokes, where a
/// pair costs position (centroid) + shape (centered points, forward or reversed with a
/// penalty) + a small order penalty. Unmatched strokes cost a base penalty reduced by how well
/// the other side covers them; the best candidates are re-checked for merged / split strokes.
/// A small commonness prior breaks near-ties.

/// One recognition result.
class HwCandidate {
  const HwCandidate(this.literal, this.score, {this.jlpt});
  final String literal;

  /// Match distance incl. commonness prior; lower is better.
  final double score;
  final int? jlpt;

  @override
  String toString() => '$literal ${score.toStringAsFixed(3)}';
}

/// Tunable weights (defaults tuned with test/handwriting_accuracy_test.dart).
class HwParams {
  const HwParams({
    this.pos = 0.4,
    this.shape = 1.0,
    this.reverse = 0.06,
    this.order = 0.03,
    this.miss = 0.2,
    this.cover = 0.6,
    this.count = 0.0,
    this.prior = 0.04,
    this.refine = 60,
  });
  final double pos, shape, reverse, order, miss, cover, count, prior;

  /// How many of the best candidates are re-checked for merged / split strokes.
  final int refine;
}

/// Normalized, resampled strokes: per stroke the centroid and the centered points.
class StrokeSet {
  StrokeSet._(this.n, this.k, this.cx, this.cy, this.sh);

  /// From normalized absolute points, [k] (x, y) pairs per stroke.
  factory StrokeSet.fromPoints(Float64List p, int k) {
    final n = p.length ~/ (2 * k);
    final cx = Float64List(n), cy = Float64List(n), sh = Float64List(n * 2 * k);
    for (var s = 0; s < n; s++) {
      var sx = 0.0, sy = 0.0;
      final o = s * 2 * k;
      for (var i = 0; i < k; i++) {
        sx += p[o + 2 * i];
        sy += p[o + 2 * i + 1];
      }
      sx /= k;
      sy /= k;
      cx[s] = sx;
      cy[s] = sy;
      for (var i = 0; i < k; i++) {
        sh[o + 2 * i] = p[o + 2 * i] - sx;
        sh[o + 2 * i + 1] = p[o + 2 * i + 1] - sy;
      }
    }
    return StrokeSet._(n, k, cx, cy, sh);
  }

  final int n, k;
  final Float64List cx, cy, sh;

  double x(int s, int i) => sh[s * 2 * k + 2 * i] + cx[s];
  double y(int s, int i) => sh[s * 2 * k + 2 * i + 1] + cy[s];

  /// Absolute points of strokes [a] then [b], joined and resampled to [k] points.
  Float64List joined(int a, int b) {
    final pts = <double>[];
    for (final s in [a, b]) {
      for (var i = 0; i < k; i++) {
        pts
          ..add(x(s, i))
          ..add(y(s, i));
      }
    }
    return resampleStroke(pts, k);
  }
}

/// A template character.
class HwTemplate {
  HwTemplate(this.literal, this.set, {this.prior = 1, this.jlpt});

  /// From the DB blob: one byte per coordinate (0..255), [k] points per stroke.
  factory HwTemplate.fromBytes(String literal, Uint8List data, int k, {double prior = 1, int? jlpt}) {
    final p = Float64List(data.length);
    for (var i = 0; i < data.length; i++) {
      p[i] = data[i] / 255.0;
    }
    return HwTemplate(literal, StrokeSet.fromPoints(p, k), prior: prior, jlpt: jlpt);
  }

  final String literal;
  final StrokeSet set;
  final double prior; // 0 (very common) .. 1 (rare)
  final int? jlpt;
}

const _smallKana = 'ぁぃぅぇぉっゃゅょゎゕゖァィゥェォッャュョヮヵヶ';
const _rareKana = 'ゐゑゔゝゞヰヱヷヸヹヺヽヾ・゛゜';

/// Commonness prior 0..1 from KANJIDIC2 frequency rank and JLPT level.
double hwPrior(String literal, int? freq, int? jlpt) {
  final c = literal.codeUnitAt(0);
  if (c >= 0x3041 && c <= 0x30ff) {
    if (_smallKana.contains(literal)) return 0.35;
    return _rareKana.contains(literal) ? 0.7 : 0.1;
  }
  if (freq != null) return 0.15 + 0.45 * freq.clamp(1, 2500) / 2500;
  return jlpt != null ? 0.55 : 1.0;
}

/// [k] points equally spaced along the polyline [p] (flat x, y).
Float64List resampleStroke(List<double> p, int k) {
  final m = p.length ~/ 2;
  final out = Float64List(2 * k);
  if (m == 0) return out;
  final cum = Float64List(m);
  for (var i = 1; i < m; i++) {
    final dx = p[2 * i] - p[2 * i - 2], dy = p[2 * i + 1] - p[2 * i - 1];
    cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy);
  }
  final total = cum[m - 1];
  if (m == 1 || total <= 0) {
    for (var s = 0; s < k; s++) {
      out[2 * s] = p[0];
      out[2 * s + 1] = p[1];
    }
    return out;
  }
  var j = 0;
  for (var s = 0; s < k; s++) {
    final t = total * s / (k - 1);
    while (j < m - 2 && cum[j + 1] < t) {
      j++;
    }
    final seg = cum[j + 1] - cum[j];
    final f = seg <= 0 ? 0.0 : math.min(1.0, (t - cum[j]) / seg);
    out[2 * s] = p[2 * j] + f * (p[2 * j + 2] - p[2 * j]);
    out[2 * s + 1] = p[2 * j + 1] + f * (p[2 * j + 3] - p[2 * j + 1]);
  }
  return out;
}

/// User strokes (flat x, y lists in any coordinate system, y down) -> [StrokeSet], or null
/// when there is nothing to recognize.
StrokeSet? prepareInput(List<List<double>> raw, int k) {
  final strokes = [for (final s in raw) if (s.length >= 2) s];
  if (strokes.isEmpty) return null;
  var x0 = double.infinity, y0 = double.infinity, x1 = -double.infinity, y1 = -double.infinity;
  for (final s in strokes) {
    for (var i = 0; i + 1 < s.length; i += 2) {
      x0 = math.min(x0, s[i]);
      x1 = math.max(x1, s[i]);
      y0 = math.min(y0, s[i + 1]);
      y1 = math.max(y1, s[i + 1]);
    }
  }
  final w = x1 - x0, h = y1 - y0;
  var sc = math.max(w, h);
  if (sc <= 1e-9) sc = 1;
  final ox = (sc - w) / 2, oy = (sc - h) / 2;
  final all = Float64List(strokes.length * 2 * k);
  for (var si = 0; si < strokes.length; si++) {
    final s = strokes[si];
    final m = s.length ~/ 2;
    // normalize + light smoothing (1-2-1 kernel, endpoints kept)
    final p = List<double>.filled(2 * m, 0);
    for (var i = 0; i < m; i++) {
      for (var d = 0; d < 2; d++) {
        final v = s[2 * i + d];
        final sm = (i == 0 || i == m - 1) ? v : (s[2 * i - 2 + d] + 2 * v + s[2 * i + 2 + d]) / 4;
        p[2 * i + d] = (sm - (d == 0 ? x0 - ox : y0 - oy)) / sc;
      }
    }
    all.setRange(si * 2 * k, (si + 1) * 2 * k, resampleStroke(p, k));
  }
  return StrokeSet.fromPoints(all, k);
}

class Recognizer {
  Recognizer(List<HwTemplate> templates, {this.k = 8, this.params = const HwParams()}) {
    for (final t in templates) {
      (_byCount[t.set.n] ??= []).add(t);
    }
  }

  final int k;
  HwParams params;
  final _byCount = <int, List<HwTemplate>>{};

  int get templateCount => _byCount.values.fold(0, (a, l) => a + l.length);

  List<HwCandidate> recognize(List<List<double>> raw, {int top = 20}) {
    final u = prepareInput(raw, k);
    if (u == null) return const [];
    return recognizePrepared(u, top: top);
  }

  List<HwCandidate> recognizePrepared(StrokeSet u, {int top = 20}) {
    final n = u.n;
    final scored = <_Scored>[];
    final h = _Hungarian(n + 3);
    for (var m = math.max(1, n - 2); m <= n + 2; m++) {
      for (final t in _byCount[m] ?? const <HwTemplate>[]) {
        scored.add(_score(u, t, h));
      }
    }
    scored.sort((a, b) => a.score.compareTo(b.score));
    final refine = math.min(params.refine, scored.length);
    for (var i = 0; i < refine; i++) {
      _refine(u, scored[i]);
    }
    scored.sort((a, b) => a.score.compareTo(b.score));
    return [
      for (final s in scored.take(top)) HwCandidate(s.t.literal, s.score, jlpt: s.t.jlpt),
    ];
  }

  // --- scoring ---

  static double _ord(StrokeSet u, int i, StrokeSet t, int j) =>
      ((u.n > 1 ? i / (u.n - 1) : 0.0) - (t.n > 1 ? j / (t.n - 1) : 0.0)).abs();

  double _pairCost(StrokeSet u, int i, StrokeSet t, int j) => _cost(
      u.cx[i], u.cy[i], u.sh, i * 2 * k, t.cx[j], t.cy[j], t.sh, j * 2 * k, _ord(u, i, t, j));

  /// Cost of one stroke pair given centroids, centered points (+ offsets) and order distance.
  double _cost(double ucx, double ucy, Float64List us, int uo, double tcx, double tcy, Float64List ts,
      int to, double ord) {
    final p = params;
    final kk = k;
    final dx = ucx - tcx, dy = ucy - tcy;
    final pos = math.sqrt(dx * dx + dy * dy);
    var f = 0.0, r = 0.0;
    for (var q = 0; q < kk; q++) {
      final ux = us[uo + 2 * q], uy = us[uo + 2 * q + 1];
      var ax = ux - ts[to + 2 * q], ay = uy - ts[to + 2 * q + 1];
      f += math.sqrt(ax * ax + ay * ay);
      final rq = kk - 1 - q;
      ax = ux - ts[to + 2 * rq];
      ay = uy - ts[to + 2 * rq + 1];
      r += math.sqrt(ax * ax + ay * ay);
    }
    final shape = math.min(f, r + p.reverse * kk) / kk;
    return p.pos * pos + p.shape * shape + p.order * ord;
  }

  /// Mean distance from the points of stroke [s] of [a] to the nearest point of [b].
  double _coverage(StrokeSet a, int s, StrokeSet b) {
    var sum = 0.0;
    for (var q = 0; q < k; q++) {
      final x = a.x(s, q), y = a.y(s, q);
      var best = double.infinity;
      for (var bs = 0; bs < b.n; bs++) {
        for (var bq = 0; bq < k; bq++) {
          final dx = b.x(bs, bq) - x, dy = b.y(bs, bq) - y;
          final d = dx * dx + dy * dy;
          if (d < best) best = d;
        }
      }
      sum += math.sqrt(best);
    }
    return sum / k;
  }

  double _unmatched(StrokeSet a, int s, StrokeSet b) => params.miss + params.cover * _coverage(a, s, b);

  _Scored _score(StrokeSet u, HwTemplate tpl, _Hungarian h) {
    final t = tpl.set;
    final n = u.n, m = t.n, size = math.max(n, m);
    final pair = Float64List(n * m);
    h.reset(size);
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        double c;
        if (i < n && j < m) {
          c = pair[i * m + j] = _pairCost(u, i, t, j);
        } else if (i < n) {
          c = j == m ? _unmatched(u, i, t) : h.get(i, m); // same cost for every dummy column
        } else if (j < m) {
          c = i == n ? _unmatched(t, j, u) : h.get(n, j);
        } else {
          c = 0;
        }
        h.set(i, j, c);
      }
    }
    final rowOf = h.solve(); // rowOf[j] = row assigned to column j
    var total = 0.0;
    for (var j = 0; j < size; j++) {
      total += h.get(rowOf[j], j);
    }
    final s = _Scored(tpl, rowOf, pair);
    s.match = total / size + params.count * (n - m).abs();
    s.score = s.match + params.prior * tpl.prior;
    return s;
  }

  /// Merged strokes (user drew two template strokes as one) and split strokes (one template
  /// stroke drawn as two): compare against the joined neighbor and keep it when cheaper.
  void _refine(StrokeSet u, _Scored s) {
    final t = s.t.set;
    final n = u.n, m = t.n, size = math.max(n, m);
    if (n == m) return;
    var total = s.match * size;
    final userOf = List<int>.filled(m, -1), tplOf = List<int>.filled(n, -1);
    for (var j = 0; j < size; j++) {
      final i = s.rowOf[j];
      if (i < n && j < m) {
        userOf[j] = i;
        tplOf[i] = j;
      }
    }
    final used = <int>{};
    if (n < m) {
      for (var j = 0; j < m; j++) {
        if (userOf[j] >= 0) continue;
        for (final jn in [j - 1, j + 1]) {
          if (jn < 0 || jn >= m || userOf[jn] < 0 || !used.add(jn)) continue;
          final i = userOf[jn];
          final js = StrokeSet.fromPoints(t.joined(math.min(j, jn), math.max(j, jn)), k);
          final c = _cost(u.cx[i], u.cy[i], u.sh, i * 2 * k, js.cx[0], js.cy[0], js.sh, 0, _ord(u, i, t, jn));
          final old = s.pair[i * m + jn] + _unmatched(t, j, u);
          if (c < old) total -= old - c;
          break;
        }
      }
    } else {
      for (var i = 0; i < n; i++) {
        if (tplOf[i] >= 0) continue;
        for (final ni in [i - 1, i + 1]) {
          if (ni < 0 || ni >= n || tplOf[ni] < 0 || !used.add(ni)) continue;
          final j = tplOf[ni];
          final js = StrokeSet.fromPoints(u.joined(math.min(i, ni), math.max(i, ni)), k);
          final c = _cost(js.cx[0], js.cy[0], js.sh, 0, t.cx[j], t.cy[j], t.sh, j * 2 * k, _ord(u, ni, t, j));
          final old = s.pair[ni * m + j] + _unmatched(u, i, t);
          if (c < old) total -= old - c;
          break;
        }
      }
    }
    s.match = total / size + params.count * (n - m).abs();
    s.score = s.match + params.prior * s.t.prior;
  }

}

class _Scored {
  _Scored(this.t, this.rowOf, this.pair);
  final HwTemplate t;
  final List<int> rowOf;
  final Float64List pair;
  double match = 0, score = 0;
}

/// Min-cost perfect assignment on a square matrix, O(n^3) (shortest augmenting paths).
class _Hungarian {
  _Hungarian(int cap)
      : _a = Float64List((cap + 1) * (cap + 1)),
        _u = Float64List(cap + 1),
        _v = Float64List(cap + 1),
        _minv = Float64List(cap + 1),
        _p = Int32List(cap + 1),
        _way = Int32List(cap + 1),
        _used = List<bool>.filled(cap + 1, false),
        _cap = cap;

  final int _cap;
  int _n = 0;
  final Float64List _a, _u, _v, _minv;
  final Int32List _p, _way;
  final List<bool> _used;

  void reset(int n) {
    assert(n <= _cap);
    _n = n;
  }

  void set(int i, int j, double c) => _a[(i + 1) * (_cap + 1) + j + 1] = c;
  double get(int i, int j) => _a[(i + 1) * (_cap + 1) + j + 1];

  List<int> solve() {
    final n = _n, w = _cap + 1;
    for (var j = 0; j <= n; j++) {
      _u[j] = 0;
      _v[j] = 0;
      _p[j] = 0;
      _way[j] = 0;
    }
    for (var i = 1; i <= n; i++) {
      _p[0] = i;
      var j0 = 0;
      for (var j = 0; j <= n; j++) {
        _minv[j] = double.infinity;
        _used[j] = false;
      }
      do {
        _used[j0] = true;
        final i0 = _p[j0];
        var delta = double.infinity;
        var j1 = 0;
        for (var j = 1; j <= n; j++) {
          if (_used[j]) continue;
          final cur = _a[i0 * w + j] - _u[i0] - _v[j];
          if (cur < _minv[j]) {
            _minv[j] = cur;
            _way[j] = j0;
          }
          if (_minv[j] < delta) {
            delta = _minv[j];
            j1 = j;
          }
        }
        for (var j = 0; j <= n; j++) {
          if (_used[j]) {
            _u[_p[j]] += delta;
            _v[j] -= delta;
          } else {
            _minv[j] -= delta;
          }
        }
        j0 = j1;
      } while (_p[j0] != 0);
      do {
        final j1 = _way[j0];
        _p[j0] = _p[j1];
        j0 = j1;
      } while (j0 != 0);
    }
    return [for (var j = 1; j <= n; j++) _p[j] - 1];
  }
}
