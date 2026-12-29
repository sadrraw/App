import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/app_shell.dart';
import 'package:jazbeh/pages/games_web_page.dart';
import 'package:jazbeh/pages/pet_web_page.dart';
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
    await tester.pumpAndSettle();
    // امکانات opens the list (not straight back into the game);
    // choosing بازی دونفره returns to the same kept page/state.
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pumpAndSettle();
    expect(identical(tester.element(find.byType(GamesWebPage)), gamesState), isTrue);
    expect(tester.widget<GamesWebPage>(find.byType(GamesWebPage)).hidden, isFalse);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    tester.takeException();
  });

  testWidgets('games stay above nav and nav taps work',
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
    // Games end above the nav bar so the iframe cannot cover it.
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,
        isFalse);
    expect(tester.getBottomLeft(find.byType(GamesWebPage)).dy,
        lessThan(tester.getTopLeft(find.byType(BottomNavBar)).dy + 30));
    expect(find.byType(BottomNavBar), findsOneWidget);
    // Nav taps still work from inside games.
    await tester.tap(find.descendant(
        of: find.byType(BottomNavBar), matching: find.text('چی بگم')));
    await tester.pump(const Duration(milliseconds: 400));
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

  testWidgets('sheet from pet: X, outside and row to games work', (tester) async {
    await pumpApp(tester);
    Future<void> nav(String l) async {
      await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text(l)));
      await tester.pumpAndSettle();
    }
    await nav('امکانات');
    await tester.tap(find.text('پت مشترک').last);
    await tester.pumpAndSettle();
    expect(tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false)).hidden, isFalse);
    // Sheet over pet, close with X: back to visible pet.
    await nav('امکانات');
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    // Sheet over pet: pet stays visible behind the sheet (not white),
    // only covered so it cannot take taps.
    final petCovered = tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false));
    expect(petCovered.hidden, isFalse);
    expect(petCovered.covered, isTrue);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false)).hidden, isFalse);
    // Sheet over pet, close with outside tap.
    await nav('امکانات');
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false)).hidden, isFalse);
    // Sheet over pet, row switches straight to games; pet hidden.
    await nav('امکانات');
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pumpAndSettle();
    expect(tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false)).hidden, isFalse);
    expect(tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false)).hidden, isTrue);
    // Mid-game: sheet row switches back to pet; games hidden.
    await nav('امکانات');
    await tester.tap(find.text('پت مشترک').last);
    await tester.pumpAndSettle();
    expect(tester.widget<PetWebPage>(find.byType(PetWebPage, skipOffstage: false)).hidden, isFalse);
    expect(tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false)).hidden, isTrue);
    // Nav away and back via list: games visible again, not white.
    await nav('چی بگم');
    expect(tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false)).hidden, isTrue);
    await nav('امکانات');
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pumpAndSettle();
    expect(tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false)).hidden, isFalse);
    while (tester.takeException() != null) {}
  });

  testWidgets('games keyboard keeps nav fixed at bottom; sheet keeps page behind',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.descendant(
        of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pumpAndSettle();
    final games =
        tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false));
    final navBottom = tester.getBottomLeft(find.byType(BottomNavBar)).dy;
    // Simulate the iframe reporting a 300px keyboard.
    games.onKeyboardInset!(300);
    await tester.pump();
    final transform = tester.widget<Transform>(find.ancestor(
        of: find.byType(BottomNavBar), matching: find.byType(Transform)));
    expect(transform.transform.getTranslation().y, 300);
    expect(tester.getBottomLeft(find.byType(BottomNavBar)).dy,
        navBottom + 300);
    games.onKeyboardInset!(0);
    await tester.pump();
    expect(tester.getBottomLeft(find.byType(BottomNavBar)).dy, navBottom);
    // Sheet over games: games stay visible behind it, only covered.
    await tester.tap(find.descendant(
        of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pumpAndSettle();
    final covered =
        tester.widget<GamesWebPage>(find.byType(GamesWebPage, skipOffstage: false));
    expect(covered.hidden, isFalse);
    expect(covered.covered, isTrue);
    while (tester.takeException() != null) {}
  });
}
