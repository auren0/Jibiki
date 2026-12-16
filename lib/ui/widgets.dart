import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';

/// A route with the app's page transition (set in the theme, see app_theme.dart).
Route<T> appRoute<T>(WidgetBuilder builder) => MaterialPageRoute<T>(builder: builder);

/// A short confirmation at the bottom of the screen.
void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
      snackBarAnimationStyle: AnimationStyle(duration: context.dur(), reverseDuration: context.dur(Dur.fast)),
    );
}

/// Copies [text] and shows a short confirmation.
void copyText(BuildContext context, String text, {String? message}) {
  Clipboard.setData(ClipboardData(text: text));
  showToast(context, message ?? context.l10n.copied(text));
}
/// Centers content in a column of at most [maxWidth] (phones: full width) and
/// keeps it inside the bottom/side safe areas.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child, this.maxWidth = Layout.content});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
          ),
          if (trailing != null) ...[const SizedBox(width: Gap.sm), trailing!],
        ],
      ),
    );
  }
}

/// Small rounded label: tags, readings, meanings.
class AppChip extends StatelessWidget {
  const AppChip(this.label, {super.key, this.accent = false, this.style});
  final String label;
  final bool accent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent ? s.secondaryContainer : s.surfaceContainerHighest,
        borderRadius: Rad.smAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.md - 2, vertical: Gap.xs),
        child: Text(label,
            style: (style ?? Theme.of(context).textTheme.labelLarge)
                ?.copyWith(color: accent ? s.onSecondaryContainer : s.onSurface)),
      ),
    );
  }
}

/// A kanji drawn at a fixed box size; shared-element (Hero) between lists, word and kanji pages.
class KanjiGlyph extends StatelessWidget {
  const KanjiGlyph(this.literal, {super.key, required this.size, this.hero = true, this.color});
  final String literal;
  final double size;
  final bool hero;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Laid out at a fixed font size and scaled by FittedBox so flights interpolate cleanly.
    final glyph = Material(
      type: MaterialType.transparency,
      child: SizedBox.square(
        dimension: size,
        child: FittedBox(
          child: Text(literal,
              textScaler: TextScaler.noScaling,
              style: AppTheme.glyph().copyWith(height: 1, color: color ?? Theme.of(context).colorScheme.onSurface)),
        ),
      ),
    );
    return hero ? Hero(tag: 'kanji-$literal', child: glyph) : glyph;
  }
}

/// Icon in a tonal circle + title + hint: empty and error states.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.hint, this.action});
  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: Pad.xl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Disc(child: Icon(icon, size: 32, color: theme.colorScheme.onSecondaryContainer)),
            const SizedBox(height: Gap.lg),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (hint != null) ...[
              const SizedBox(height: Gap.xs),
              Text(hint!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: Gap.lg), action!],
          ],
        ),
      ),
    );
  }
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.label, this.hint, this.progress});
  final String? label;

  /// Secondary line under the label.
  final String? hint;

  /// 0..1 shows a determinate bar; null shows none.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: Pad.xl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Disc(child: const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3))),
            if (label != null) ...[
              const SizedBox(height: Gap.lg),
              Text(label!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
            if (progress != null) ...[
              const SizedBox(height: Gap.md),
              SizedBox(
                width: 240,
                child: ClipRRect(
                  borderRadius: Rad.smAll,
                  child: LinearProgressIndicator(value: progress, minHeight: 6),
                ),
              ),
            ],
            if (hint != null) ...[
              const SizedBox(height: Gap.sm),
              Text(hint!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, shape: BoxShape.circle),
        child: SizedBox.square(dimension: 72, child: Center(child: child)),
      );
}

/// Fades/slides a list row in once, when [play] is true at creation. Callers pass
/// true only for the first visible rows of a fresh result set, never while scrolling.
/// The decision is made once, so later rebuilds never swap the subtree.
class AppearIn extends StatefulWidget {
  const AppearIn({super.key, required this.index, required this.play, required this.child});
  final int index;
  final bool play;
  final Widget child;

  @override
  State<AppearIn> createState() => _AppearInState();
}

class _AppearInState extends State<AppearIn> {
  Duration? _d; // null until first build; zero = no animation

  @override
  Widget build(BuildContext context) {
    _d ??= widget.play ? context.dur(Dur.fast + Duration(milliseconds: 20 * widget.index.clamp(0, 7))) : Duration.zero;
    if (_d == Duration.zero) return widget.child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _d!,
      curve: Ease.emphasized,
      child: widget.child,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 10), child: child),
      ),
    );
  }
}

/// Swipe-to-delete backdrop.
class DismissBackground extends StatelessWidget {
  const DismissBackground({super.key, required this.alignment});
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
      alignment: alignment,
      decoration: BoxDecoration(color: s.errorContainer, borderRadius: Rad.mdAll),
      child: Icon(AppIcons.delete, color: s.onErrorContainer),
    );
  }
}

