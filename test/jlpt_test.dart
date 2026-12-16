import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/component_service.dart';
import 'package:jibiki/data/kanji_service.dart';
import 'package:jibiki/data/search_service.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/component_search_page.dart';
import 'package:jibiki/ui/level_filter.dart';
import 'package:jibiki/ui/search_page.dart';
import 'package:jibiki/ui/word_row.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  const db = 'assets/db/dictionary.db';

  group('JLPT data', () {
    test('known N5 word and kanji get level 5, unknown entries null', () {
      final eat = searchSync(db, '食べる', limit: 20).firstWhere((w) => w.written == '食べる');
      expect(eat.jlpt, 5);
      expect(kanjiSync(db, '食')!.jlpt, 5);
      expect(kanjiSync(db, '麤')!.jlpt, isNull); // not on the lists
      final unknown = searchSync(db, 'ブラウニー', limit: 5);
      expect(unknown, isNotEmpty);
      expect(unknown.every((w) => w.jlpt == null), isTrue);
    });

    test('filter returns only the selected levels', () {
      final r = searchSync(db, 'する', limit: 60, levels: {4, 5});
      expect(r, isNotEmpty);
      expect(r.every((w) => w.jlpt == 4 || w.jlpt == 5), isTrue);
      expect(searchSync(db, 'eat', limit: 60, levels: {1}).every((w) => w.jlpt == 1), isTrue);

      final b = browseSync(db, {5}, limit: 40);
      expect(b.length, 40);
      expect(b.every((i) => (i.kanji?.jlpt ?? i.word!.jlpt) == 5), isTrue);
      expect(b.first.kanji, isNotNull); // kanji first
      expect(b.map((i) => i.key).toSet().length, b.length); // unique keys

      final c = byComponentsSync(db, [], levels: {5});
      expect(c.total, greaterThan(50));
      expect(byComponentsSync(db, [], levels: {5, 4}).total, greaterThan(c.total));
      for (final k in c.kanji.take(30)) {
        expect(kanjiSync(db, k.literal)!.jlpt, 5);
      }
    });

    test('level filter does not slow search noticeably', () {
      searchSync(db, 'eat', limit: 30); // warm up
      final sw = Stopwatch()..start();
      searchSync(db, 'eat', limit: 30, levels: {5, 4});
      browseSync(db, {5, 4, 3}, limit: 30, offset: 3000);
      expect(sw.elapsedMilliseconds, lessThan(400));
    });
  }, skip: File(db).existsSync() ? false : 'run python tool/build_db.py first');

  group('filter chips layout', () {
    for (final size in const [Size(360, 800), Size(1280, 800)]) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('no overflow ${size.width.toInt()}x${size.height.toInt()} @$scale', (t) async {
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearAllTestValues);
          final d = UserDb.openAt(':memory:');
          final service = FakeService();

          // Search screen: pick levels, empty query browses.
          await t.pumpWidget(JibikiApp(settings: AppSettings(d), home: SearchPage(service: service, userDb: d)));
          await t.pumpAndSettle();
          expect(find.byType(FilterChip), findsNWidgets(6));
          for (final label in ['N5', 'N3']) {
            await t.ensureVisible(find.widgetWithText(FilterChip, label));
            await t.tap(find.widgetWithText(FilterChip, label));
            await t.pumpAndSettle();
          }
          expect(find.byType(WordRow), findsWidgets);
          expect(find.byType(KanjiRow), findsOneWidget);
          for (final c in t.widgetList<FilterChip>(find.byType(FilterChip))) {
            expect(t.getSize(find.byWidget(c)).height, greaterThanOrEqualTo(44));
          }
          await t.ensureVisible(find.widgetWithText(FilterChip, 'All'));
          await t.tap(find.widgetWithText(FilterChip, 'All'));
          await t.pumpAndSettle();
          expect(find.byType(KanjiRow), findsNothing);
          expect(t.takeException(), isNull);

          // Component search screen.
          await t.pumpWidget(
              JibikiApp(settings: AppSettings(d), home: ComponentSearchPage(service: service, userDb: d)));
          await t.pumpAndSettle();
          await t.ensureVisible(find.widgetWithText(FilterChip, 'N1'));
          await t.tap(find.widgetWithText(FilterChip, 'N1'));
          await t.pumpAndSettle();
          expect(find.byType(LevelFilter), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
