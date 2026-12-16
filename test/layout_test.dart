import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/about_page.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/component_search_page.dart';
import 'package:jibiki/ui/favorites_page.dart';
import 'package:jibiki/ui/kanji_page.dart';
import 'package:jibiki/ui/search_page.dart';
import 'package:jibiki/ui/icons.dart';
import 'package:jibiki/ui/settings_page.dart';
import 'package:jibiki/ui/text_page.dart';
import 'package:jibiki/ui/word_page.dart';
import 'package:jibiki/ui/word_row.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'fonts.dart';

/// Every screen in every interface language (German and Russian are the longest), at phone and
/// desktop sizes and two text scales, with the bundled fonts: no overflow, no exceptions.
void main() {
  setUpAll(loadAppFonts);
  final service = FakeService();

  UserDb db() {
    final d = UserDb.openAt(':memory:');
    for (var i = 1; i <= 4; i++) {
      d.addHistory(EntryType.word, '$i', '食べる$i');
    }
    d.addHistory(EntryType.kanji, '食', '食');
    d.toggleFavorite(EntryType.word, '1');
    d.toggleFavorite(EntryType.word, '2');
    d.toggleFavorite(EntryType.kanji, '食');
    return d;
  }

  // name -> (page, extra steps)
  final screens = <String, (Widget Function(UserDb), Future<void> Function(WidgetTester)?)>{
    'search (history)': ((d) => SearchPage(service: service, userDb: d), null),
    'search (results)': (
      (d) => SearchPage(service: service, userDb: d),
      (t) async {
        await t.enterText(find.byType(TextField), 'eat');
        await t.pump(const Duration(milliseconds: 300));
        await t.pump(const Duration(milliseconds: 50));
        expect(find.byType(WordRow), findsWidgets);
      },
    ),
    'search (handwriting)': (
      (d) => SearchPage(service: service, userDb: d),
      (t) async {
        await t.tap(find.byIcon(AppIcons.handwriting).first);
        await t.pumpAndSettle();
        await t.drag(find.byKey(const Key('hw-canvas')), const Offset(60, 40));
        await t.pumpAndSettle();
        expect(find.text('目'), findsOneWidget);
      },
    ),
    'word': ((d) => WordPage(service: service, userDb: d, summary: fakeWord(1)), null),
    'kanji': ((d) => KanjiPage(service: service, userDb: d, literal: '食'), null),
    'components': (
      (d) => ComponentSearchPage(service: service, userDb: d),
      (t) async {
        await t.tap(find.text(String.fromCharCode(0x4E00 + 3 * 7)));
        await t.pumpAndSettle();
      },
    ),
    'favorites': (
      (d) => FavoritesPage(service: service, userDb: d),
      (t) async {
        await t.tap(find.byType(Tab).last);
        await t.pumpAndSettle();
      },
    ),
    'settings': ((d) => const SettingsPage(), null),
    'about': ((d) => const AboutPage(), null),
    'text lookup': (
      (d) => TextPage(service: service, userDb: d),
      (t) async {
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
            (call) async => call.method == 'Clipboard.getData' ? {'text': '食べました。\n食べる'} : null);
        addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
        await t.tap(find.byIcon(AppIcons.paste));
        await t.pumpAndSettle();
        await t.tapAt(t.getTopLeft(find.byKey(const Key('text-reader'))) + const Offset(8, 20));
        await t.pumpAndSettle();
        expect(find.byType(ChoiceChip), findsNWidgets(2));
      },
    ),
  };

  for (final (lang, size) in [
    for (final l in UiLang.values) ...[(l, const Size(360, 800)), (l, const Size(1280, 800))]
  ]) {
    for (final scale in const [1.0, 1.3]) {
      for (final e in screens.entries) {
        testWidgets('no overflow: ${lang.name} ${e.key} ${size.width.toInt()}x${size.height.toInt()} @$scale', (t) async {
          resetTextPageMemory();
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearAllTestValues);
          final d = db();
          final settings = AppSettings(d)
            ..uiLang = lang
            ..toggleGloss(GlossLang.ru);
          await t.pumpWidget(JibikiApp(settings: settings, home: e.value.$1(d)));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await e.value.$2?.call(t);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('phone touch targets are >= 44 px (icon buttons, component cells)', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final d = db();
    await t.pumpWidget(JibikiApp(settings: AppSettings(d), home: ComponentSearchPage(service: service, userDb: d)));
    await t.pumpAndSettle();
    var smallest = double.infinity;
    void measure(Finder f) {
      for (final e in f.evaluate()) {
        final s = (e.renderObject! as RenderBox).size.shortestSide;
        if (s < smallest) smallest = s;
      }
    }

    // Component cells = the InkWell around each glyph; plus every icon button.
    measure(find.ancestor(of: find.text(String.fromCharCode(0x4E00 + 3 * 7)), matching: find.byType(InkWell)));
    measure(find.ancestor(of: find.text(String.fromCharCode(0x4E00 + 100 * 7)), matching: find.byType(InkWell)));
    measure(find.byType(IconButton));    expect(smallest, greaterThanOrEqualTo(44));
  });

  testWidgets('phone touch targets: handwriting pad buttons and candidates >= 44 px', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final d = db();
    await t.pumpWidget(JibikiApp(settings: AppSettings(d), home: SearchPage(service: service, userDb: d)));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Handwriting'));
    await t.pumpAndSettle();
    await t.drag(find.byKey(const Key('hw-canvas')), const Offset(60, 40));
    await t.pumpAndSettle();
    for (final f in [find.byType(IconButton), find.ancestor(of: find.text('日'), matching: find.byType(InkWell))]) {
      for (final e in f.evaluate()) {
        expect((e.renderObject! as RenderBox).size.shortestSide, greaterThanOrEqualTo(44));
      }
    }
  });
}


