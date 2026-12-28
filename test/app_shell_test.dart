import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/app_shell.dart';
import 'package:jazbeh/pages/games_web_page.dart';
import 'package:jazbeh/widgets/bottom_nav_bar.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(
    home: Directionality(textDirection: TextDirection.rtl, child: AppShell()),
  ));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('all main sections open, nav stays', (tester) async {
    await pumpApp(tester);
    for (final label in ['چی بخرم', 'کجا برم', 'چی بگم', 'چت']) {
      await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text(label)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(BottomNavBar), findsOneWidget, reason: label);
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('sheet closes with X and outside tap', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(195, 60));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('games state survives switching sections', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GamesWebPage), findsOneWidget);
    final gamesState = tester.element(find.byType(GamesWebPage));
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('چت')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pump(const Duration(milliseconds: 400));
    // Same page instance/state, not recreated; sheet did not reopen.
    expect(identical(tester.element(find.byType(GamesWebPage)), gamesState), isTrue);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    tester.takeException();
  });

  testWidgets('games scene extends behind nav, main stays flat',
      (tester) async {
    await pumpApp(tester);
    // Main section: body ends above the nav bar (flat strip kept).
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,
        isFalse);
    await tester.tap(find.descendant(
        of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 500));
    // Games: scene runs full height, behind the protruding centre icon.
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,
        isTrue);
    expect(tester.getBottomLeft(find.byType(GamesWebPage)).dy, 844);
    expect(find.byType(BottomNavBar), findsOneWidget);
    tester.takeException();
  });

  testWidgets('nav bar stays fixed with keyboard inset', (tester) async {
    await pumpApp(tester);
    final before = tester.getBottomLeft(find.byType(BottomNavBar)).dy;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(BottomNavBar), findsOneWidget);
    expect(tester.getBottomLeft(find.byType(BottomNavBar)).dy, before);
    expect(tester.takeException(), isNull);
  });
}
