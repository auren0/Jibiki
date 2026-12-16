import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/models.dart';
import 'package:jibiki/l10n/app_localizations.dart';
import 'package:jibiki/ui/icons.dart';
import 'package:jibiki/ui/stroke_order.dart';
import 'package:material_ui/material_ui.dart';

const _strokes = [
  KanjiStroke(index: 0, path: 'M10,10 L90,10'),
  KanjiStroke(index: 1, path: 'M10,20 L90,90'),
  KanjiStroke(index: 2, path: 'M50,5 L50,100'),
];

Future<void> _pump(WidgetTester t) => t.pumpWidget(const MaterialApp(
    localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    home: Scaffold(body: StrokeOrderView(strokes: _strokes))));

double _progress(WidgetTester t) {
  final cp = t.widget<CustomPaint>(find.descendant(
      of: find.byType(StrokeOrderView), matching: find.byType(CustomPaint)).first);
  return (cp.painter as dynamic).progress.value as double;
}

bool _hasIcon(IconData i) => find.byIcon(i).evaluate().isNotEmpty;

void main() {
  testWidgets('pause freezes progress and flips icon; resume continues', (t) async {
    await _pump(t);
    expect(_hasIcon(AppIcons.pause), isTrue);
    await t.pump(const Duration(milliseconds: 800));
    await t.tap(find.byIcon(AppIcons.pause));
    await t.pump();
    expect(_hasIcon(AppIcons.play), isTrue);
    final frozen = _progress(t);
    expect(frozen, greaterThan(0));
    await t.pump(const Duration(milliseconds: 500));
    expect(_progress(t), frozen);

    await t.tap(find.byIcon(AppIcons.play));
    await t.pump();
    expect(_hasIcon(AppIcons.pause), isTrue);
    await t.pump(const Duration(milliseconds: 300));
    expect(_progress(t), greaterThan(frozen));
  });

  testWidgets('after completion shows replay and restarts from start', (t) async {
    await _pump(t);
    await t.pump(const Duration(seconds: 5));
    await t.pump();
    expect(_progress(t), 3);
    expect(_hasIcon(AppIcons.pause), isFalse);
    // Two replay icons: the dedicated button and the play button.
    expect(find.byIcon(AppIcons.replay), findsNWidgets(2));
    await t.tap(find.byIcon(AppIcons.replay).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(_progress(t), lessThan(1));
    expect(_hasIcon(AppIcons.pause), isTrue);
  });

  testWidgets('step pauses and updates icon', (t) async {
    await _pump(t);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byIcon(AppIcons.stepForward));
    await t.pump();
    expect(_hasIcon(AppIcons.play), isTrue);
    expect(_progress(t), 1);
    await t.pump(const Duration(milliseconds: 300));
    expect(_progress(t), 1);
  });

  testWidgets('speed change keeps progress', (t) async {
    await _pump(t);
    await t.pump(const Duration(milliseconds: 700));
    final before = _progress(t);
    final slider = t.widget<Slider>(find.byType(Slider));
    slider.onChanged!(3);
    await t.pump();
    expect(_progress(t), closeTo(before, 0.01));
    expect(_hasIcon(AppIcons.pause), isTrue);
  });
}
