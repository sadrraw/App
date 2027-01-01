import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/app_shell.dart';
import 'package:jazbeh/pages/day_counter_page.dart';
import 'package:jazbeh/widgets/bottom_nav_bar.dart';

Widget _app({VoidCallback? onHome, double textScale = 1}) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: TextDirection.rtl, child: child!),
      ),
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: DayCounterPage(onHome: onHome ?? () {}),
      ),
    );

void main() {
  testWidgets('seed values, one screen, no blank scroll', (tester) async {
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));

    for (final text in [
      'شمارش روزهای رابطه',
      '۲۴۸',
      'روز با هم',
      'یعنی ۸ ماه و ۳ روز با هم',
      'از ۸ اردیبهشت',
      '۸',
      'ماه',
      '۳۵',
      'هفته',
      '۵٬۹۵۲',
      'ساعت',
      'سالگرد بعدی',
      '۱۱۷ روز مانده',
      '۲۴۸ روز از ۳۶۵ روز',
      'تغییر تاریخ شروع',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    final scroll = tester.state<ScrollableState>(find
        .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable))
        .first);
    expect(scroll.position.maxScrollExtent, 0);
    expect(tester.getRect(find.text('تغییر تاریخ شروع')).bottom,
        greaterThan(700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 width and large text do not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(textScale: 1.3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تغییر تاریخ شروع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picker cancel keeps date, confirm updates everything',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('تغییر تاریخ شروع'));
    await tester.pumpAndSettle();
    expect(find.text('تاریخ شروع رابطه'), findsOneWidget);
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(find.text('۲۴۸'), findsOneWidget);

    await tester.tap(find.text('تغییر تاریخ شروع'));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('۷').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت تاریخ'));
    await tester.pumpAndSettle();
    expect(find.text('۲۴۹'), findsOneWidget);
    expect(find.text('از ۷ اردیبهشت'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('future date cannot be confirmed', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('تغییر تاریخ شروع'));
    await tester.pumpAndSettle();
    // Month: اردیبهشت -> دی (today is ۱۱ دی ۱۴۰۵), then day ۱۲ = future.
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownButton).at(1));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('دی', skipOffstage: false).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('دی', skipOffstage: false).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownButton).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('۱۲', skipOffstage: false).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('۱۲', skipOffstage: false).last);
    await tester.pumpAndSettle();
    expect(find.text('تاریخ شروع نمی‌تواند در آینده باشد'), findsOneWidget);
    await tester.tap(find.text('ثبت تاریخ'));
    await tester.pumpAndSettle();
    expect(find.text('تاریخ شروع رابطه'), findsOneWidget);
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(find.text('۲۴۸'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back calls onHome', (tester) async {
    var backed = false;
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(onHome: () => backed = true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    expect(backed, isTrue);
  });

  testWidgets('opens from امکانات inside shell, nav stays', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: AppShell()),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.descendant(
        of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('شمارش روزهای رابطه').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('شمارش روزهای رابطه').last);
    await tester.pumpAndSettle();
    expect(find.byType(DayCounterPage), findsOneWidget);
    expect(find.text('۲۴۸'), findsOneWidget);
    expect(find.byType(BottomNavBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both partner profiles and years 1406/1407 in picker',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'پروفایل شما'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'پروفایل سارا'), findsOneWidget);
    await tester.tap(find.text('تغییر تاریخ شروع'));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownButton).at(2));
    await tester.pumpAndSettle();
    expect(find.text('۱۴۰۷'), findsWidgets);
    expect(find.text('۱۴۰۶'), findsWidgets);
    await tester.tap(find.text('۱۴۰۷').last);
    await tester.pumpAndSettle();
    // 1407 is in the future today: exact date, still blocked as a start.
    expect(find.text('تاریخ شروع نمی‌تواند در آینده باشد'), findsOneWidget);
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
