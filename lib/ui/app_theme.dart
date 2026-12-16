import 'package:material_ui/material_ui.dart';

import '../data/settings.dart';
import 'icons.dart';
import 'motion.dart';
import 'tokens.dart';

/// Font pairing. [latin] covers Latin and Cyrillic, [japanese] kana and kanji.
/// Null families mean the platform fonts. Files: assets/fonts (tool/subset_fonts.py).
enum FontChoice {
  manropeNoto('Manrope', 'NotoSansJP'),
  system(null, null);

  const FontChoice(this.latin, this.japanese);
  final String? latin, japanese;
}

/// The one switch for the app's fonts.
const appFont = FontChoice.manropeNoto;

/// Kanji must render with Japanese glyph forms on every platform.
const _jaLocale = Locale('ja', 'JP');

const _systemJapanese = [
  'Noto Sans JP',
  'Noto Sans CJK JP',
  'Yu Gothic UI',
  'Meiryo UI',
  'Meiryo',
  'Hiragino Sans',
  'Hiragino Kaku Gothic ProN',
];

extension JapaneseStyle on TextStyle {
  /// The same style with the Japanese font as primary (headwords, kanji, sentences).
  TextStyle get ja => copyWith(
        fontFamily: appFont.japanese,
        fontFamilyFallback: _systemJapanese,
        locale: _jaLocale,
        letterSpacing: 0,
      );
}

/// Material 3 themes from one seed. OLED = the dark scheme on pure black.
class AppTheme {
  static const seed = Color(0xFF3F51B5);
  static const star = Color(0xFFF2B01E);

  /// Large Japanese glyphs; [size] null = sized by the parent (FittedBox).
  static TextStyle glyph([double? size]) => TextStyle(fontSize: size ?? 100, height: 1.15, leadingDistribution: TextLeadingDistribution.even).ja;

  // Type scale: size, line height (multiple), weight, letter spacing. The heights
  // leave room for kana/kanji and Cyrillic descenders.
  static TextStyle _style(double size, double height, FontWeight weight, double spacing) => TextStyle(
        fontFamily: appFont.latin,
        fontFamilyFallback: [?appFont.japanese, ..._systemJapanese],
        locale: _jaLocale,
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: spacing,
        leadingDistribution: TextLeadingDistribution.even,
      );

  static final _textTheme = TextTheme(
    displayLarge: _style(57, 1.2, FontWeight.w400, -0.5),
    displayMedium: _style(45, 1.25, FontWeight.w400, -0.4),
    displaySmall: _style(36, 1.3, FontWeight.w400, -0.3),
    headlineLarge: _style(32, 1.3, FontWeight.w600, -0.4),
    headlineMedium: _style(28, 1.3, FontWeight.w600, -0.3),
    headlineSmall: _style(23, 1.4, FontWeight.w600, -0.2),
    titleLarge: _style(20, 1.4, FontWeight.w600, -0.2),
    titleMedium: _style(16, 1.45, FontWeight.w600, 0),
    titleSmall: _style(14, 1.45, FontWeight.w600, 0),
    bodyLarge: _style(16, 1.5, FontWeight.w400, 0),
    bodyMedium: _style(14, 1.5, FontWeight.w400, 0.1),
    bodySmall: _style(12, 1.5, FontWeight.w400, 0.2),
    labelLarge: _style(14, 1.4, FontWeight.w600, 0.1),
    labelMedium: _style(12, 1.4, FontWeight.w600, 0.2),
    labelSmall: _style(11, 1.4, FontWeight.w600, 0.3),
  );

  // Built once: a new but equal-looking ThemeData would restart the theme animation
  // on every settings change (e.g. the interface language).
  static final _light = _build(ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light));
  static final _dark = _build(_darkScheme());
  static final _oled = _buildOled();

  static ThemeData light() => _light;
  static ThemeData dark() => _dark;
  static ThemeData oled() => _oled;

  static ThemeData _buildOled() {
    final s = _darkScheme().copyWith(
      surface: Colors.black,
      surfaceDim: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: Colors.black,
      surfaceContainer: const Color(0xFF0B0B0B),
      surfaceContainerHigh: const Color(0xFF141414),
      surfaceContainerHighest: const Color(0xFF1C1C1C),
      surfaceBright: const Color(0xFF1C1C1C),
      outlineVariant: const Color(0xFF3A3A3A),
    );
    return _build(s);
  }

  static ColorScheme _darkScheme() =>
      ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

  /// Which ThemeData pair + mode the app should use for [m].
  static (ThemeData light, ThemeData dark, ThemeMode mode) forMode(AppThemeMode m) => switch (m) {
        AppThemeMode.system => (light(), dark(), ThemeMode.system),
        AppThemeMode.light => (light(), dark(), ThemeMode.light),
        AppThemeMode.dark => (light(), dark(), ThemeMode.dark),
        AppThemeMode.oled => (light(), oled(), ThemeMode.dark),
      };

  static ThemeData _build(ColorScheme s) {
    final outline = BorderSide(color: s.outlineVariant, width: Layout.outline);
    final fieldBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(Rad.pill), borderSide: BorderSide.none);
    return ThemeData(
      useMaterial3: true,
      colorScheme: s,
      scaffoldBackgroundColor: s.surface,
      fontFamily: appFont.latin,
      textTheme: _textTheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        for (final p in TargetPlatform.values) p: const SharedAxisTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: s.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.back),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: s.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Rad.lgAll, side: outline),
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: DividerThemeData(color: s.outlineVariant, thickness: Layout.outline, space: Layout.outline),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: s.primary, width: 2)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: Rad.mdAll),
      ),
      tabBarTheme: TabBarThemeData(dividerColor: s.outlineVariant),
      listTileTheme: ListTileThemeData(shape: RoundedRectangleBorder(borderRadius: Rad.mdAll)),
    );
  }
}
