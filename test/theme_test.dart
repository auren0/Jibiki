import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jibiki/data/settings.dart';
import 'package:jibiki/data/user_db.dart';
import 'package:jibiki/ui/app.dart';
import 'package:jibiki/ui/search_page.dart';
import 'package:jibiki/ui/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'fakes.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('theme'));
  tearDown(() => dir.deleteSync(recursive: true));

  Color scaffoldColor(WidgetTester t) =>
      Theme.of(t.element(find.byType(Scaffold).last)).scaffoldBackgroundColor;
  Brightness brightness(WidgetTester t) => Theme.of(t.element(find.byType(Scaffold).last)).brightness;
  Future<void> pick(WidgetTester t, String mode) async {
    await t.tap(find.byKey(ValueKey('theme-$mode')));
    await t.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  }

  testWidgets('switching themes applies, OLED is pure black, choice persists across restarts', (t) async {
    final path = p.join(dir.path, 'user.db');
    var db = UserDb.openAt(path);
    await t.pumpWidget(JibikiApp(
        settings: AppSettings(db), home: SearchPage(service: FakeService(), userDb: db)));
    await openSettings(t);

    expect(brightness(t), Brightness.light); // System, OS is light
    await pick(t, 'dark');
    expect(brightness(t), Brightness.dark);
    expect(scaffoldColor(t), isNot(const Color(0xFF000000)));
    await pick(t, 'oled');
    expect(brightness(t), Brightness.dark);
    expect(scaffoldColor(t), const Color(0xFF000000));
    final card = Theme.of(t.element(find.byType(Scaffold).last)).cardTheme;
    expect(card.color, const Color(0xFF000000));
    expect(card.shape, isA<RoundedRectangleBorder>()); // outlined cards
    await pick(t, 'light');
    expect(brightness(t), Brightness.light);
    await pick(t, 'oled');
    expect(db.getSetting('theme'), 'oled');

    // "Restart": reopen user.db, build the app again; first frame is already OLED.
    db.close();
    db = UserDb.openAt(path);
    final restored = AppSettings(db);
    expect(restored.themeMode, AppThemeMode.oled);
    await t.pumpWidget(JibikiApp(settings: restored, home: const SettingsPage()));
    expect(scaffoldColor(t), const Color(0xFF000000));
    db.close();
  });

  testWidgets('System follows the OS brightness live', (t) async {
    final db = UserDb.openAt(':memory:');
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: const SettingsPage()));
    expect(brightness(t), Brightness.light);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(brightness(t), Brightness.dark);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await t.pumpAndSettle();
    expect(brightness(t), Brightness.light);
  });

  testWidgets('theme change animates smoothly, and is instant with reduce motion', (t) async {
    final db = UserDb.openAt(':memory:');
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(JibikiApp(settings: AppSettings(db), home: const SettingsPage()));
    final before = scaffoldColor(t);
    await t.tap(find.byKey(const ValueKey('theme-dark')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    final mid = scaffoldColor(t);
    await t.pumpAndSettle();
    final after = scaffoldColor(t);
    expect(mid, isNot(before));
    expect(mid, isNot(after)); // in between: it is animating

    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('theme-light')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1));
    expect(scaffoldColor(t), before);
  });
}

