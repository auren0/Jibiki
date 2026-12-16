import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/icons.dart';
import 'package:jibiki/ui/search_page.dart';
import 'package:jibiki/ui/word_page.dart';
import 'package:jibiki/ui/word_row.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

UserDb _db() => UserDb.openAt(':memory:');

Widget _app(UserDb db, Widget home) => JibikiApp(settings: AppSettings(db), home: home);

void main() {
  test('capitalizeFirst / formatGlosses', () {
    expect(capitalizeFirst('to eat'), 'To eat');
    expect(capitalizeFirst('iPhone'), 'IPhone');
    expect(capitalizeFirst(''), '');
    expect(formatGlosses(['to eat; Live on;\nx']), 'To eat; Live on; X');
  });

  test('gloss language selection, order and fallback', () {
    const en = {GlossLang.en}, de = {GlossLang.de}, ru = {GlossLang.ru};
    expect(pickSummaries('a', 'b', 'c', en), ['a']);
    expect(pickSummaries('a', 'b', 'c', de), ['b']);
    expect(pickSummaries('a', 'b', 'c', ru), ['c']);
    // fixed display order EN, DE, RU whatever the set order
    expect(pickSummaries('a', 'b', 'c', {GlossLang.ru, GlossLang.en}), ['a', 'c']);
    expect(pickSummaries('a', 'b', 'c', {GlossLang.ru, GlossLang.de, GlossLang.en}), ['a', 'b', 'c']);
    // missing selected language: skipped; none available: English, then any
    expect(pickSummaries('a', null, 'c', {GlossLang.en, GlossLang.de}), ['a']);
    expect(pickSummaries('a', 'b', null, ru), ['a']);
    expect(pickSummaries(null, 'b', 'c', ru), ['c']);
    expect(pickSummaries(null, 'b', null, ru), ['b']);
    expect(pickSummaries(null, null, 'c', en), ['c']);
    expect(pickSummaries(null, ' ', null, en), isEmpty);
    final g = {'eng': ['eat'], 'ger': ['essen'], 'rus': ['есть']};
    expect(pickGlosses(g, ru).keys, ['rus']);
    expect(pickGlosses(g, {GlossLang.ru, GlossLang.en}).keys, ['eng', 'rus']);
    expect(pickGlosses({'eng': ['eat']}, ru).keys, ['eng']);
    expect(pickGlosses({'ger': ['essen'], 'rus': ['есть']}, en).keys, ['ger']);
    expect(pickGlosses({'rus': ['есть']}, en).keys, ['rus']);
    final w = fakeWord(1);
    expect(summaryText(w, de), 'Essen; Leben von');
    expect(summaryText(w, {GlossLang.en, GlossLang.de, GlossLang.ru}).split('\n').last, 'Есть; Питаться');
  });

  test('glossLangs setting persists, default EN+DE, one always stays selected', () {
    final db = _db();
    expect(AppSettings(db).glossLangs, {GlossLang.en, GlossLang.de});
    final s = AppSettings(db)..toggleGloss(GlossLang.ru);
    expect(AppSettings(db).glossLangs, {GlossLang.en, GlossLang.de, GlossLang.ru});
    s.toggleGloss(GlossLang.en);
    s.toggleGloss(GlossLang.de);
    s.toggleGloss(GlossLang.ru); // last one: ignored
    expect(AppSettings(db).glossLangs, {GlossLang.ru});
    expect(db.getSetting('gloss_langs'), 'ru');
  });

  testWidgets('search rows follow the meaning language', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = _db();
    final settings = AppSettings(db)..toggleGloss(GlossLang.en);
    await t.pumpWidget(JibikiApp(settings: settings, home: SearchPage(service: FakeService(), userDb: db)));
    await t.enterText(find.byType(TextField), 'eat');
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('Essen; Leben von'), findsWidgets);
    expect(find.textContaining('To eat'), findsNothing);
    settings
      ..toggleGloss(GlossLang.en)
      ..toggleGloss(GlossLang.de);
    await t.pumpAndSettle();
    expect(find.text('Essen; Leben von'), findsNothing);
    expect(find.textContaining('To eat'), findsWidgets);
  });

  for (final size in const [Size(360, 800), Size(1280, 800)]) {
    testWidgets('handwriting candidates append to the search field (${size.width.toInt()} px)', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(_db(), SearchPage(service: FakeService(), userDb: _db())));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Handwriting'));
      await t.pumpAndSettle();
      final canvas = find.byKey(const Key('hw-canvas'));
      expect(canvas, findsOneWidget);
      final field = t.widget<TextField>(find.byType(TextField)).controller!;
      await t.drag(canvas, const Offset(50, 30));
      await t.pumpAndSettle();
      await t.tap(find.text('日'));
      await t.pumpAndSettle();
      expect(field.text, '日');
      expect(find.text('目'), findsNothing, reason: 'canvas and candidates cleared after a pick');
      await t.drag(canvas, const Offset(-40, 40));
      await t.pumpAndSettle();
      await t.tap(find.text('目'));
      await t.pumpAndSettle();
      expect(field.text, '日目');
      expect(find.byType(WordRow), findsWidgets);
      await t.tap(find.byTooltip('Close handwriting').first);
      await t.pumpAndSettle();
      expect(canvas, findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('history list with several entries has unique keys and survives search switching', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    t.view.physicalSize = const Size(975, 645);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = _db();
    for (var i = 1; i <= 6; i++) {
      db.addHistory(EntryType.word, '$i', 'w$i');
    }
    db.addHistory(EntryType.kanji, '1', 'k');
    await t.pumpWidget(_app(db, SearchPage(service: FakeService(), userDb: db)));
    expect(find.text('w3'), findsOneWidget);
    await t.drag(find.text('w3'), const Offset(-900, 0));
    await t.pumpAndSettle();
    expect(find.text('w3'), findsNothing);
    expect(t.takeException(), isNull);

    for (final q in ['eat', 'e', 'eat', '', 'taberu', '']) {
      await t.enterText(find.byType(TextField), q);
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.enterText(find.byType(TextField), 'eat');
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 50));
    await t.fling(find.byType(ListView).first, const Offset(0, -3000), 5000);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(AppIcons.clear));
    await t.pumpAndSettle();
    expect(find.text('w4'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('desktop shortcuts: / and Ctrl+K focus search, Esc goes back', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = _db();
    await t.pumpWidget(_app(db, SearchPage(service: FakeService(), userDb: db)));
    await t.pumpAndSettle();
    bool focused() => t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

    expect(focused(), isTrue); // autofocus on wide screens
    await t.tapAt(const Offset(60, 400)); // outside the field, in the blank margin
    await t.pump();
    expect(focused(), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.slash);
    await t.pump();
    expect(focused(), isTrue);

    await t.tapAt(const Offset(60, 400)); // outside the field, in the blank margin
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyK);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pump();
    expect(focused(), isTrue);

    await t.enterText(find.byType(TextField), 'eat');
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.byType(WordRow).first);
    await t.pumpAndSettle();
    expect(find.byType(WordPage), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(WordPage), findsNothing);
    expect(find.byType(SearchPage), findsOneWidget);
  });
}

