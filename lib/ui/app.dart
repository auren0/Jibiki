import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings.dart';
import '../l10n/app_localizations.dart';
import 'app_theme.dart';
import 'tokens.dart';

/// App root: theme from [AppSettings] (live, animated), Esc = back.
class JibikiApp extends StatefulWidget {
  const JibikiApp({super.key, required this.settings, required this.home});
  final AppSettings settings;
  final Widget home;

  @override
  State<JibikiApp> createState() => _JibikiAppState();
}

class _JibikiAppState extends State<JibikiApp> with WidgetsBindingObserver {
  final _nav = GlobalKey<NavigatorState>();
  bool _reduceMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAccessibilityFeatures() {
    final r = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (r != _reduceMotion) setState(() => _reduceMotion = r);
  }

  void _back() {
    final n = _nav.currentState;
    if (n != null && n.canPop()) n.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: widget.settings,
      child: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) {
          final (light, dark, mode) = AppTheme.forMode(widget.settings.themeMode);
          return MaterialApp(
            title: 'Jibiki',
            navigatorKey: _nav,
            theme: light,
            darkTheme: dark,
            themeMode: mode,
            themeAnimationDuration: _reduceMotion ? Duration.zero : Dur.slow,
            locale: widget.settings.uiLang.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            // material_ui has its own Material/Cupertino/Widgets delegates.
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            debugShowCheckedModeBanner: false,
            builder: (context, child) => CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.escape): _back},
              child: child!,
            ),
            home: widget.home,
          );
        },
      ),
    );
  }
}
