import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/app_shell.dart';
import 'package:jazbeh/pages/dorhami_page.dart';
import 'package:jazbeh/pages/occasions_page.dart';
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

Future<void> tapNav(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(BottomNavBar), matching: find.text(label)));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('home tiles open their sections directly', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('دورهمی'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('دورهمی'));
    await tester.pump(const Duration(milliseconds: 500));
    // Dorhami itself, not the امکانات sheet.
    expect(find.byType(DorhamiPage), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home occasions tile opens occasions, back returns home',
      (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('مناسبت‌ها'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('مناسبت‌ها'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OccasionsPage), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    // System back returns to home (where it was opened from).
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('امکانات دیگر برنامه'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back from drawer returns to latest main section',
      (tester) async {
    await pumpApp(tester);
    // Open games from home via sheet, switch to shop, return to games,
    // then back must land on shop (latest), not home (stale).
    await tapNav(tester, 'امکانات');
    await tester.ensureVisible(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tapNav(tester, 'چی بخرم');
    await tapNav(tester, 'امکانات'); // list opens; choose kept games
    await tester.ensureVisible(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('بازی دونفره').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    // Shop list visible again.
    expect(find.text('چی بخرم'), findsWidgets);
    expect(find.text('امکانات دیگر برنامه'), findsNothing);
    tester.takeException();
  });

  testWidgets('relationship menu opens pet for real', (tester) async {
    await pumpApp(tester);
    await tapNav(tester, 'چت');
    // Accept a partner request to reach the chat + relationship menu.
    for (int i = 0; i < 6 && find.text('قبول').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.ensureVisible(find.text('قبول').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('قبول').first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('امکانات رابطه'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.ensureVisible(find.text('پت مشترک'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('پت مشترک'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(PetWebPage), findsOneWidget);
    expect(find.text('به‌زودی'), findsNothing);
    tester.takeException();
  });

  testWidgets('dorhami: edit own message like partner chat', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('دورهمی'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('دورهمی'));
    await tester.pump(const Duration(milliseconds: 600));
    const own = 'مرسی! پس همین هفته امتحانش می‌کنم.';
    expect(find.text(own), findsOneWidget);
    await tester.longPress(find.text(own));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ویرایش'), findsOneWidget);
    await tester.tap(find.text('ویرایش'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ویرایش پیام'), findsOneWidget);
    final field = find.byType(TextField).last;
    await tester.enterText(field, 'متن ویرایش‌شده');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('متن ویرایش‌شده'), findsOneWidget);
    expect(find.text('ویرایش شد'), findsOneWidget);
    expect(find.text(own), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
