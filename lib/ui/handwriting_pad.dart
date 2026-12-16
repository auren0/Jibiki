import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../recognition/recognizer.dart';
import 'app_theme.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';

typedef Recognize = Future<List<HwCandidate>?> Function(List<List<double>> strokes);

/// Handwriting input: a drawing canvas plus candidates that update after every stroke.
/// [wide]: side-panel layout (candidate grid below the square canvas); otherwise a compact
/// bottom panel with a horizontal candidate strip.
class HandwritingPad extends StatefulWidget {
  const HandwritingPad({
    super.key,
    required this.recognize,
    required this.onPick,
    required this.onClose,
    this.wide = false,
  });
  final Recognize recognize;
  final ValueChanged<String> onPick;
  final VoidCallback onClose;
  final bool wide;

  @override
  State<HandwritingPad> createState() => _HandwritingPadState();
}

class _HandwritingPadState extends State<HandwritingPad> {
  final _ink = _Ink();
  List<HwCandidate> _candidates = const [];
  bool _error = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    // Load the templates in the background while the user starts drawing.
    unawaited(widget.recognize(const []).then((_) {}, onError: (_) {}));
  }

  @override
  void dispose() {
    _ink.dispose();
    super.dispose();
  }

  Future<void> _recognize() async {
    final id = ++_request;
    final strokes = _ink.flat();
    if (strokes.isEmpty) {
      setState(() => _candidates = const []);
      return;
    }
    setState(() {}); // undo / clear enabled state
    try {
      final r = await widget.recognize(strokes);
      if (!mounted || id != _request || r == null) return;
      setState(() {
        _candidates = r;
        _error = false;
      });
    } catch (_) {
      if (mounted && id == _request) setState(() => _error = true);
    }
  }

  void _undo() {
    _ink.undo();
    _recognize();
  }

  void _clear() {
    _ink.clear();
    _recognize();
  }

  void _pick(String literal) {
    widget.onPick(literal);
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = Padding(
      padding: const EdgeInsets.only(left: Gap.lg, right: Gap.sm),
      child: Row(
        children: [
          Icon(AppIcons.handwriting, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Text(context.l10n.handwriting, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            tooltip: context.l10n.undoStroke,
            icon: const Icon(AppIcons.undo),
            onPressed: _ink.isEmpty ? null : _undo,
          ),
          const SizedBox(width: Gap.sm),
          IconButton(
            tooltip: context.l10n.clearDrawing,
            icon: const Icon(AppIcons.eraser),
            onPressed: _ink.isEmpty ? null : _clear,
          ),
          const SizedBox(width: Gap.sm),
          IconButton(tooltip: context.l10n.closeHandwriting, icon: const Icon(AppIcons.clear), onPressed: widget.onClose),
        ],
      ),
    );
    final canvas = _Canvas(key: const Key('hw-canvas'), ink: _ink, onStroke: _recognize);
    final candidates = AnimatedSwitcher(
      duration: context.dur(Dur.fast),
      child: KeyedSubtree(key: ValueKey(_request), child: _buildCandidates(theme)),
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: widget.wide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: Gap.xs),
                header,
                LayoutBuilder(
                  builder: (context, c) {
                    final side = (c.maxWidth - 2 * Gap.md).clamp(0.0, MediaQuery.sizeOf(context).height * 0.5);
                    return Center(child: SizedBox.square(dimension: side, child: canvas));
                  },
                ),
                const SizedBox(height: Gap.sm),
                Expanded(child: candidates),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: Gap.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.md),
                  child: SizedBox(
                    height: (MediaQuery.sizeOf(context).height * 0.28).clamp(150.0, 260.0),
                    child: canvas,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                SizedBox(height: _CandidateCell.size, child: candidates),
                const SizedBox(height: Gap.sm),
              ],
            ),
    );
  }

  Widget _buildCandidates(ThemeData theme) {
    final msg = _error
        ? context.l10n.handwritingMissing
        : (_candidates.isEmpty ? context.l10n.drawHint : null);
    if (msg != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
        child: Align(
          alignment: widget.wide ? Alignment.topCenter : Alignment.center,
          child: Text(
            msg,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _error ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    final cells = [
      for (final c in _candidates) _CandidateCell(candidate: c, onTap: () => _pick(c.literal)),
    ];
    if (widget.wide) {
      return GridView.extent(
        maxCrossAxisExtent: _CandidateCell.size + Gap.sm,
        padding: const EdgeInsets.fromLTRB(Gap.md, 0, Gap.md, Gap.md),
        mainAxisSpacing: Gap.sm,
        crossAxisSpacing: Gap.sm,
        children: cells,
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.md),
      itemCount: cells.length,
      separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
      itemBuilder: (_, i) => cells[i],
    );
  }
}

class _CandidateCell extends StatelessWidget {
  const _CandidateCell({required this.candidate, required this.onTap});
  static const double size = 52; // >= touch target
  final HwCandidate candidate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = candidate.jlpt;
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: Rad.smAll,
      child: InkWell(
        borderRadius: Rad.smAll,
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Padding(
            padding: Pad.xs,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(candidate.literal, style: AppTheme.glyph(GlyphSize.chip)),
                  if (level != null)
                    Text(
                      'N$level',
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, height: 1),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Strokes drawn so far; notifies on every point so only the painter repaints.
class _Ink extends ChangeNotifier {
  final strokes = <List<Offset>>[];

  bool get isEmpty => strokes.isEmpty;

  void start(Offset p) {
    strokes.add([p]);
    notifyListeners();
  }

  void add(Offset p) {
    if (strokes.isEmpty || (strokes.last.last - p).distanceSquared < 1) return;
    strokes.last.add(p);
    notifyListeners();
  }

  void undo() {
    if (strokes.isNotEmpty) strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    strokes.clear();
    notifyListeners();
  }

  List<List<double>> flat() => [
        for (final s in strokes) [for (final p in s) ...[p.dx, p.dy]],
      ];
}

class _Canvas extends StatelessWidget {
  const _Canvas({super.key, required this.ink, required this.onStroke});
  final _Ink ink;
  final VoidCallback onStroke;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.handwritingCanvas,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: Rad.mdAll,
          border: Border.all(color: scheme.outlineVariant, width: Layout.outline),
        ),
        child: ClipRRect(
          borderRadius: Rad.mdAll,
          // Claims the pointer on down, so drawing never scrolls or drags anything behind it.
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              _InkRecognizer: GestureRecognizerFactoryWithHandlers<_InkRecognizer>(
                _InkRecognizer.new,
                (r) => r
                  ..onStart = ink.start
                  ..onMove = ink.add
                  ..onEnd = onStroke,
              ),
            },
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _InkPainter(ink, scheme.onSurface, scheme.outlineVariant),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Single-pointer drag that wins the gesture arena immediately (finger, stylus, left mouse).
class _InkRecognizer extends OneSequenceGestureRecognizer {
  ValueChanged<Offset>? onStart, onMove;
  VoidCallback? onEnd;
  int? _pointer;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    if (_pointer != null) return false;
    if (event.kind == PointerDeviceKind.mouse && event.buttons != kPrimaryMouseButton) return false;
    return super.isPointerAllowed(event);
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _pointer = event.pointer;
    startTrackingPointer(event.pointer, event.transform);
    resolve(GestureDisposition.accepted);
    onStart?.call(event.localPosition);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event.pointer != _pointer) return;
    if (event is PointerMoveEvent) {
      onMove?.call(event.localPosition);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _pointer = null;
    onEnd?.call();
  }

  @override
  String get debugDescription => 'ink';
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.ink, this.color, this.guide) : super(repaint: ink);
  final _Ink ink;
  final Color color, guide;

  @override
  void paint(Canvas canvas, Size size) {
    final g = Paint()
      ..color = guide.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final c = size.center(Offset.zero);
    for (var t = 0.0; t < size.width; t += 10) {
      canvas.drawLine(Offset(t, c.dy), Offset(t + 5, c.dy), g);
    }
    for (var t = 0.0; t < size.height; t += 10) {
      canvas.drawLine(Offset(c.dx, t), Offset(c.dx, t + 5), g);
    }
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = (size.shortestSide * 0.03).clamp(3.0, 8.0);
    for (final s in ink.strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, p.strokeWidth / 2, Paint()..color = color);
        continue;
      }
      // quadratic curves through segment midpoints: smooth without lag
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (var i = 1; i < s.length - 1; i++) {
        final m = (s[i] + s[i + 1]) / 2;
        path.quadraticBezierTo(s[i].dx, s[i].dy, m.dx, m.dy);
      }
      path.lineTo(s.last.dx, s.last.dy);
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => old.ink != ink || old.color != color || old.guide != guide;
}
