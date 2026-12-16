import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/svg_path.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';

const _viewBox = 109.0;
const _baseStrokeMs = 700;

class _ParsedStroke {
  _ParsedStroke(this.path)
      : metrics = path.computeMetrics().toList(),
        start = path.computeMetrics().first.getTangentForOffset(0)?.position ?? Offset.zero,
        startDir = path.computeMetrics().first.getTangentForOffset(0)?.vector ?? const Offset(1, 0) {
    length = metrics.fold(0.0, (s, m) => s + m.length);
  }
  final Path path;
  final List<ui.PathMetric> metrics;
  final Offset start;
  final Offset startDir;
  late final double length;

  /// The first [fraction] (0..1) of the stroke.
  Path partial(double fraction) {
    final out = Path();
    var left = length * fraction;
    for (final m in metrics) {
      if (left <= 0) break;
      out.addPath(m.extractPath(0, left < m.length ? left : m.length), Offset.zero);
      left -= m.length;
    }
    return out;
  }
}

/// Animated stroke order. The animation value counts strokes: 2.5 means two
/// strokes done and the third half drawn. Frames only repaint the canvas.
class StrokeOrderView extends StatefulWidget {
  const StrokeOrderView({super.key, required this.strokes});
  final List<KanjiStroke> strokes;

  @override
  State<StrokeOrderView> createState() => _StrokeOrderViewState();
}

class _StrokeOrderViewState extends State<StrokeOrderView> with SingleTickerProviderStateMixin {
  late final List<_ParsedStroke> _parsed;
  late final AnimationController _c;
  double _speed = 1;

  int get _n => _parsed.length;

  @override
  void initState() {
    super.initState();
    _parsed = [
      for (final s in widget.strokes)
        ?_tryParse(s.path),
    ];
    _c = AnimationController(vsync: this, lowerBound: 0, upperBound: _n < 1 ? 1.0 : _n.toDouble())
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed || s == AnimationStatus.dismissed) _sync();
      });
    if (_n > 0) _play();
  }

  static _ParsedStroke? _tryParse(String d) {
    try {
      final p = parseSvgPath(d);
      return p.computeMetrics().isEmpty ? null : _ParsedStroke(p);
    } on FormatException {
      return null;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _playing.dispose();
    super.dispose();
  }

  // Single source of truth for the button; AnimationController.stop() does not
  // notify status listeners, so it is synced explicitly.
  final _playing = ValueNotifier<bool>(false);
  void _sync() => _playing.value = _c.isAnimating;

  void _play({bool fromStart = false}) {
    if (_n == 0) return;
    if (fromStart || _c.value >= _n) _c.value = 0;
    final remaining = _n - _c.value;
    _c.animateTo(_n.toDouble(),
        duration: Duration(milliseconds: (remaining * _baseStrokeMs / _speed).round()),
        curve: Curves.linear);
    _sync();
  }

  void _pause() {
    _c.stop();
    _sync();
  }

  void _step(int delta) {
    _c.stop();
    final v = _c.value;
    final target = delta > 0 ? v.floor() + 1 : v.ceil() - 1;
    _c.value = target.clamp(0, _n).toDouble();
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    if (_n == 0) return Center(child: Text(context.l10n.noStrokeData));
    final l = context.l10n;
    final label = Theme.of(context).textTheme.labelSmall!;
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      // The canvas follows the available width, up to 400.
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: Rad.mdAll,
            ),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _StrokePainter(
                  strokes: _parsed,
                  progress: _c,
                  faint: scheme.onSurface.withValues(alpha: 0.12),
                  done: scheme.onSurface,
                  active: scheme.primary,
                  grid: scheme.outlineVariant.withValues(alpha: 0.5),
                  labelBg: scheme.tertiaryContainer,
                  labelFg: scheme.onTertiaryContainer,
                  labelRing: scheme.onSurface,
                  labelStyle: label,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: l.previousStroke,
              icon: const Icon(AppIcons.stepBack),
              onPressed: () => _step(-1),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _playing,
              builder: (context, playing, _) {
                final done = !playing && _c.value >= _n;
                return IconButton.filled(
                  tooltip: playing ? l.pause : (done ? l.replay : l.play),
                  icon: Icon(playing
                      ? AppIcons.pause
                      : (done ? AppIcons.replay : AppIcons.play)),
                  onPressed: playing ? _pause : _play,
                );
              },
            ),
            IconButton(
              tooltip: l.nextStroke,
              icon: const Icon(AppIcons.stepForward),
              onPressed: () => _step(1),
            ),
            IconButton(
              tooltip: l.replay,
              icon: const Icon(AppIcons.replay),
              onPressed: () => _play(fromStart: true),
            ),
          ],
        ),
        Row(
          children: [
            Icon(AppIcons.speed, size: 20, semanticLabel: l.speed),
            const SizedBox(width: Gap.xs),
            Expanded(
              child: Slider(
                min: 0.25,
                max: 3,
                divisions: 11,
                value: _speed,
                label: '${_speed.toStringAsFixed(2)}×',
                onChanged: (v) {
                  setState(() => _speed = v);
                  if (_c.isAnimating) _play(); // re-time from the current position
                },
              ),
            ),
            const SizedBox(width: Gap.sm),
            SizedBox(width: 56, child: Text('${_speed.toStringAsFixed(2)}×')),
          ],
        ),
      ],
    ));
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter({
    required this.strokes,
    required this.progress,
    required this.faint,
    required this.done,
    required this.active,
    required this.grid,
    required this.labelBg,
    required this.labelFg,
    required this.labelRing,
    required this.labelStyle,
  }) : super(repaint: progress);

  final List<_ParsedStroke> strokes;
  final Animation<double> progress;
  final Color faint, done, active, grid, labelBg, labelFg, labelRing;
  final TextStyle labelStyle;

  Paint _paint(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _viewBox;
    canvas.save();
    canvas.scale(scale, size.height / _viewBox);

    final gridPaint = _paint(grid, 0.4);
    canvas.drawLine(const Offset(_viewBox / 2, 0), const Offset(_viewBox / 2, _viewBox), gridPaint);
    canvas.drawLine(const Offset(0, _viewBox / 2), const Offset(_viewBox, _viewBox / 2), gridPaint);

    final v = progress.value.clamp(0.0, strokes.length.toDouble());
    final full = v.floor().clamp(0, strokes.length);
    final frac = v - full;

    final faintPaint = _paint(faint, 4);
    for (final s in strokes) {
      canvas.drawPath(s.path, faintPaint);
    }
    final donePaint = _paint(done, 4);
    for (var i = 0; i < full; i++) {
      canvas.drawPath(strokes[i].path, donePaint);
    }
    if (full < strokes.length && frac > 0) {
      canvas.drawPath(strokes[full].partial(frac), _paint(active, 4.5));
    }
    canvas.restore();

    // Stroke numbers: drawn last, in pixel space, on a contrasting halo disc,
    // pushed back from the stroke start so the stroke does not cover them.
    final labelCount = (full + (frac > 0 ? 1 : 0)).clamp(0, strokes.length);
    final r = (size.width * 0.045).clamp(8.0, 16.0);
    final fill = Paint()..color = labelBg;
    final ring = Paint()
      ..color = labelRing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < labelCount; i++) {
      final s = strokes[i];
      final len = s.startDir.distance;
      final dir = len == 0 ? const Offset(1, 0) : s.startDir / len;
      var c = s.start * scale - dir * (r + 2.5 * scale);
      c = Offset(c.dx.clamp(r, size.width - r), c.dy.clamp(r, size.height - r));
      canvas.drawCircle(c, r, fill);
      canvas.drawCircle(c, r, ring);
      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: labelStyle.copyWith(color: labelFg, fontSize: r * 1.1, fontWeight: FontWeight.w700, height: 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) =>
      old.strokes != strokes ||
      old.faint != faint ||
      old.done != done ||
      old.active != active ||
      old.grid != grid ||
      old.labelBg != labelBg ||
      old.labelFg != labelFg ||
      old.labelRing != labelRing ||
      old.labelStyle != labelStyle;
}
