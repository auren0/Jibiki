import 'package:material_ui/material_ui.dart';

/// Design tokens: the only place for raw spacing, radii, durations and glyph sizes.

/// Spacing scale, used for all paddings and gaps.
class Gap {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32;
}

class Pad {
  static const xs = EdgeInsets.all(Gap.xs);
  static const sm = EdgeInsets.all(Gap.sm);
  static const md = EdgeInsets.all(Gap.md);
  static const lg = EdgeInsets.all(Gap.lg);
  static const xl = EdgeInsets.all(Gap.xl);
  static const rowH = EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md);
}

/// Corner radii.
class Rad {
  static const double sm = 8, md = 12, lg = 16, pill = 28;
  static final smAll = BorderRadius.circular(sm);
  static final mdAll = BorderRadius.circular(md);
  static final lgAll = BorderRadius.circular(lg);
}

/// Motion durations. Read them through [MotionX.dur] or [Motion.of] so
/// "reduce motion" is respected.
class Dur {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 350);
}

/// Motion curves.
class Ease {
  /// Emphasized ease-out (Material 3 "emphasized decelerate").
  static const emphasized = Cubic(0.05, 0.7, 0.1, 1);
}

/// For places without a BuildContext.
class Motion {
  static bool get reduced =>
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
  static Duration of(Duration d) => reduced ? Duration.zero : d;
}

/// Layout constants and breakpoints.
class Layout {
  static const double compact = 600; // below: phone layout
  static const double wide = 900; // from: desktop layout
  static const double content = 720; // centered column max width
  static const double contentWide = 1100; // component search
  static const double touch = 44; // min touch target on phones
  static const double outline = 1; // outline width for cards and fields

  static bool isCompact(BuildContext c) => MediaQuery.sizeOf(c).width < compact;
}

/// Glyph sizes for Japanese text (the rest uses the theme's text roles).
class GlyphSize {
  static const double hero = 112; // kanji page
  static const double headword = 36; // word page
  static const double card = 40; // kanji card in lists
  static const double chip = 28; // kanji chips
  static const double cell = 24; // component cells
}

extension MotionX on BuildContext {
  /// [d], or zero when the OS asks to reduce motion.
  Duration dur([Duration d = Dur.normal]) => MediaQuery.disableAnimationsOf(this) ? Duration.zero : d;
}
