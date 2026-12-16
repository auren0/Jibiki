import 'package:flutter/widgets.dart';

import 'user_db.dart';

enum AppThemeMode { system, light, dark, oled }

/// Gloss language shown for meanings (display-time only). Declaration order = display order.
enum GlossLang {
  en('eng', 'en', 'English'),
  de('ger', 'de', 'Deutsch'),
  ru('rus', 'ru', 'Русский');

  const GlossLang(this.code, this.key, this.label);

  /// JMdict language code.
  final String code;

  /// Short key stored in user.db.
  final String key;
  final String label;

  /// Parses 'en,ru' (unknown parts ignored); null/empty/invalid -> {en, de}.
  static Set<GlossLang> parse(String? s) {
    final keys = (s ?? '').split(',');
    final r = {for (final l in values) if (keys.contains(l.key)) l};
    return r.isEmpty ? {en, de} : r;
  }

  static String encode(Set<GlossLang> s) => [for (final l in values) if (s.contains(l)) l.key].join(',');
}

/// Language of the user interface (independent of the meaning languages).
/// [label] is the language's own name, so it is not translated.
enum UiLang {
  en('English'),
  ru('Русский'),
  de('Deutsch');

  const UiLang(this.label);
  final String label;
  Locale get locale => Locale(name);
}

/// App settings persisted in user.db (settings table). Listen to rebuild on change.
class AppSettings extends ChangeNotifier {
  /// Set by the boot page; null where the dictionary can't be reinstalled.
  VoidCallback? reinstallDictionary;

  AppSettings(this._db)
      : _theme = AppThemeMode.values.asNameMap()[_db.getSetting(_themeKey)] ?? AppThemeMode.system,
        _gloss = GlossLang.parse(_db.getSetting(_glossKey)),
        _exReadings = _db.getSetting(_exKey) != '0',
        _uiLang = UiLang.values.asNameMap()[_db.getSetting(_uiKey)] ?? UiLang.en;

  static const _themeKey = 'theme';
  static const _glossKey = 'gloss_langs';
  static const _exKey = 'ex_readings';
  static const _uiKey = 'ui_lang';
  UiLang _uiLang;
  final UserDb _db;
  bool _exReadings;
  AppThemeMode _theme;
  Set<GlossLang> _gloss;

  Set<GlossLang> get glossLangs => _gloss;

  /// Toggles [l]; at least one language always stays selected.
  void toggleGloss(GlossLang l) {
    final n = {..._gloss};
    if (!n.remove(l)) n.add(l);
    if (n.isEmpty) return;
    _gloss = n;
    _db.setSetting(_glossKey, GlossLang.encode(n));
    notifyListeners();
  }

  /// Show the kana reading under example sentences (default on).
  bool get showExampleReadings => _exReadings;

  set showExampleReadings(bool v) {
    if (v == _exReadings) return;
    _exReadings = v;
    _db.setSetting(_exKey, v ? '1' : '0');
    notifyListeners();
  }

  UiLang get uiLang => _uiLang;

  set uiLang(UiLang l) {
    if (l == _uiLang) return;
    _uiLang = l;
    _db.setSetting(_uiKey, l.name);
    notifyListeners();
  }

  AppThemeMode get themeMode => _theme;

  set themeMode(AppThemeMode m) {
    if (m == _theme) return;
    _theme = m;
    _db.setSetting(_themeKey, m.name);
    notifyListeners();
  }
}

/// Provides [AppSettings] below the app root.
class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({super.key, required AppSettings settings, required super.child})
      : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}
