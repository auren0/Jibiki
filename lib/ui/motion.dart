import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Shared animation widgets. Durations and curves come from [Dur] and [Ease];
/// every one of them is instant when the OS asks to reduce motion.

/// Same page transition on every platform: shared axis (horizontal). The new page
/// comes from the reading direction's end, the old one leaves towards its start;
/// back plays it in reverse.
class SharedAxisTransitionsBuilder extends PageTransitionsBuilder {
  const SharedAxisTransitionsBuilder();

  static const _shift = 32.0;

  @override
  Duration get transitionDuration => Motion.of(Dur.normal);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    Widget layer(Animation<double> a, double from, Interval fade, Widget child, {bool out = false}) =>
        AnimatedBuilder(
          animation: a,
          child: child,
          builder: (_, child) {
            final t = Ease.emphasized.transform(a.value);
            final o = fade.transform(a.value);
            return Opacity(
              opacity: out ? 1 - o : o,
              child: Transform.translate(offset: Offset((out ? -t : 1 - t) * from * dir, 0), child: child),
            );
          },
        );
    final surface = Theme.of(context).colorScheme.surface;
    // The fill behind the new page fades in too, so the old one is seen leaving.
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) => ColoredBox(
        color: surface.withValues(alpha: const Interval(0, 0.35).transform(animation.value)),
        child: child,
      ),
      child: layer(
        secondaryAnimation,
        _shift,
        const Interval(0, 0.35),
        layer(animation, _shift, const Interval(0.15, 0.7), child),
        out: true,
      ),
    );
  }
}

/// Shows or hides [child] (null = hidden) by growing and fading along [axis].
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.axis = Axis.vertical});
  final Widget? child;

  /// Vertical: grows from the bottom edge. Horizontal: from the end edge.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final d = context.dur(Dur.normal);
    final vertical = axis == Axis.vertical;
    return AnimatedSwitcher(
      duration: d,
      switchInCurve: Ease.emphasized,
      switchOutCurve: Ease.emphasized.flipped,
      layoutBuilder: (current, previous) => Stack(
        alignment: vertical ? Alignment.bottomCenter : AlignmentDirectional.centerEnd,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, a) => SizeTransition(
        sizeFactor: a,
        axis: axis,
        alignment: vertical ? Alignment.topCenter : Alignment.centerLeft,
        child: FadeTransition(opacity: a, child: child),
      ),
      child: child == null
          ? SizedBox(key: const ValueKey(false), width: vertical ? double.infinity : 0, height: vertical ? 0 : double.infinity)
          : KeyedSubtree(
              key: const ValueKey(true),
              child: AnimatedSize(
                duration: d,
                curve: Ease.emphasized,
                alignment: vertical ? Alignment.bottomCenter : Alignment.centerLeft,
                child: child,
              ),
            ),
    );
  }
}

/// Fades its child in once, when it first appears.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: context.dur(Dur.normal),
        curve: Curves.easeOut,
        child: child,
        builder: (_, v, child) => Opacity(opacity: v, child: child),
      );
}

/// A list row that grows in when [appear] is true at creation, and can shrink
/// away before its data is removed (call the function given to [builder]).
class AnimatedRow extends StatefulWidget {
  const AnimatedRow({super.key, this.appear = false, required this.builder});
  final bool appear;
  final Widget Function(void Function(VoidCallback then) remove) builder;

  @override
  State<AnimatedRow> createState() => _AnimatedRowState();
}

class _AnimatedRowState extends State<AnimatedRow> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: widget.appear ? 0 : 1);
  late final _curve = CurvedAnimation(parent: _c, curve: Ease.emphasized);
  bool _removing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = context.dur(Dur.normal);
    if (!_removing) _c.forward();
  }

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  void _remove(VoidCallback then) {
    if (_removing) return;
    _removing = true;
    _c.reverse().then((_) {
      if (mounted) then();
    });
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
        sizeFactor: _curve,
        child: FadeTransition(opacity: _curve, child: widget.builder(_remove)),
      );
}
