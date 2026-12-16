import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _Probe extends StatefulWidget {
  const _Probe();
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final text = TextEditingController();
  final scroll = ScrollController();

  @override
  void dispose() {
    text.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Text(context.l10n.settings),
          TextField(controller: text),
          Expanded(
            child: ListView(
              controller: scroll,
              children: [for (var i = 0; i < 100; i++) SizedBox(height: 40, child: Text('$i'))],
            ),
          ),
        ]),
      );
}

void main() {
  testWidgets('language switch: one frame, no fade, state and theme untouched', (t) async {
    final settings = AppSettings(UserDb.openAt(':memory:'));
    await t.pumpWidget(JibikiApp(settings: settings, home: const _Probe()));
    await t.pumpAndSettle();
    final state = t.state<_ProbeState>(find.byType(_Probe));
    state.text.text = 'abc';
    state.scroll.jumpTo(500);
    await t.pump();
    final theme = Theme.of(state.context);

    void expectUncovered() {
      final probe = find.byType(_Probe);
      for (final f in t.widgetList<FadeTransition>(find.ancestor(of: probe, matching: find.byType(FadeTransition)))) {
        expect(f.opacity.value, 1);
      }
      for (final o in t.widgetList<Opacity>(find.ancestor(of: probe, matching: find.byType(Opacity)))) {
        expect(o.opacity, 1);
      }
    }

    for (final (lang, title) in [(UiLang.ru, 'Настройки'), (UiLang.de, 'Einstellungen'), (UiLang.en, 'Settings')]) {
      settings.uiLang = lang;
      for (var frame = 0; frame < 20; frame++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(find.text(title), findsOneWidget, reason: '$lang frame $frame');
        expectUncovered();
        expect(identical(Theme.of(state.context).textTheme, theme.textTheme), isTrue, reason: 'no theme animation');
      }
      expect(t.state<_ProbeState>(find.byType(_Probe)), same(state));
      expect(state.text.text, 'abc');
      expect(state.scroll.offset, 500);
    }
  });
}
