import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/text_page.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  final reader = find.byKey(const Key('text-reader'));

  Future<FakeService> pump(WidgetTester t, {Size size = const Size(360, 800), double scale = 1}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    resetTextPageMemory();
    final svc = FakeService();
    final d = UserDb.openAt(':memory:');
    await t.pumpWidget(JibikiApp(settings: AppSettings(d), home: TextPage(service: svc, userDb: d)));
    await t.pumpAndSettle();
    return svc;
  }

  void mockClipboard(WidgetTester t, String? text) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return text == null ? null : {'text': text};
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  testWidgets('paste button reads the clipboard only on tap and shows the text', (t) async {
    mockClipboard(t, '食べました。\n食べる');
    await pump(t);
    expect(reader, findsNothing);
    await t.tap(find.text('Paste'));
    await t.pumpAndSettle();
    expect(reader, findsOneWidget);
  });

  testWidgets('empty clipboard shows a hint and stays in the editor', (t) async {
    mockClipboard(t, null);
    await pump(t);
    await t.tap(find.text('Paste'));
    await t.pumpAndSettle();
    expect(find.text('Clipboard is empty'), findsOneWidget);
    expect(reader, findsNothing);
  });

  testWidgets('tap -> popup with word, explanation, kanji chip; close; no match', (t) async {
    mockClipboard(t, '食べました。あ');
    final svc = await pump(t);
    await t.tap(find.text('Paste'));
    await t.pumpAndSettle();
    await t.tapAt(t.getTopLeft(reader) + const Offset(4, 10));
    await t.pumpAndSettle();
    expect(svc.textLookups.single, '食べました');
    expect(find.text('食べる1'), findsWidgets);
    expect(find.textContaining('食べました = 食べる + polite + past'), findsOneWidget);
    expect(find.text('Kanji 食'), findsOneWidget);
    expect(find.text('Full entry'), findsOneWidget);
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
    expect(find.byTooltip('Copy'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(2)); // two matches

    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('Full entry'), findsNothing);

    // Last character: no match.
    final box = t.getSize(reader);
    await t.tapAt(t.getTopLeft(reader) + Offset(box.width - 2, box.height - 10));
    await t.pumpAndSettle();
    expect(find.text('No match'), findsOneWidget);
  });

  testWidgets('text is remembered while the app runs', (t) async {
    mockClipboard(t, '食べる');
    await pump(t);
    await t.tap(find.text('Paste'));
    await t.pumpAndSettle();
    final d = UserDb.openAt(':memory:');
    await t.pumpWidget(JibikiApp(settings: AppSettings(d), home: TextPage(service: FakeService(), userDb: d)));
    await t.pumpAndSettle();
    expect(reader, findsOneWidget);
  });

  for (final size in const [Size(360, 800), Size(1280, 800)]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('no overflow ${size.width.toInt()}x${size.height.toInt()} @$scale (long text, line breaks, popup)',
          (t) async {
        mockClipboard(t, '${List.filled(60, '食べました。\n食べる').join('\n\n')}\n${'あ' * 400}');
        await pump(t, size: size, scale: scale);
        expect(t.takeException(), isNull);
        await t.tap(find.text('Paste'));
        await t.pumpAndSettle();
        await t.tapAt(t.getTopLeft(reader) + const Offset(4, 10));
        await t.pumpAndSettle();
        expect(find.text('Full entry'), findsOneWidget);
        expect(t.takeException(), isNull);
        // Touch targets of the interactive popup controls.
        for (final f in [find.byTooltip('Close'), find.byTooltip('Copy'), find.text('Full entry')]) {
          final h = t.getSize(f.first).shortestSide;
          expect(h, greaterThanOrEqualTo(f == find.byTooltip('Close') ? 40 : 14));
        }
      });
    }
  }
}
