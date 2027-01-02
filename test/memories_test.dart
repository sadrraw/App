import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/app_shell.dart';
import 'package:jazbeh/pages/memories_page.dart';
import 'package:jazbeh/widgets/bottom_nav_bar.dart';

Widget _app({VoidCallback? onHome, double textScale = 1}) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: TextDirection.rtl, child: child!),
      ),
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: MemoriesPage(onHome: onHome ?? () {}),
      ),
    );

void main() {
  testWidgets('opens page 3, one screen, no blank scroll', (tester) async {
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));
    for (final t in ['خاطره‌ها','اولین قرارمون','۱۲ اردیبهشت','کافه بهار','۰:۲۴','جابه‌جایی سریع','افزودن خاطره','صفحه ۳ از ۱۲']) {
      expect(find.textContaining(t), findsWidgets, reason: t);
    }
    expect(tester.getRect(find.text('افزودن خاطره')).bottom, greaterThan(680));
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 width large text no overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(textScale: 1.3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('افزودن خاطره'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrub rail jumps and add memory creates page', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));
    // Tap far left of scrub rail (last page in RTL book order).
    final rail = find.text('جابه‌جایی سریع');
    final r = tester.getRect(rail);
    await tester.tapAt(Offset(30, r.center.dy + 22));
    await tester.pumpAndSettle();
    expect(find.textContaining('صفحه ۱۲ از ۱۲'), findsWidgets);
    await tester.tap(find.text('افزودن خاطره'));
    await tester.pumpAndSettle();
    expect(find.text('متن'), findsWidgets);
    await tester.tap(find.text('متن').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('صفحه ۱۳ از ۱۳'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text chip edits, empty title blocked', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('متن').first);
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsWidgets);
    await tester.enterText(fields.first, '');
    await tester.tap(find.text('ثبت'));
    await tester.pumpAndSettle();
    expect(find.text('اول عنوان خاطره را بنویس'), findsOneWidget);
    await tester.enterText(fields.first, 'عنوان تازه');
    await tester.tap(find.text('ثبت'));
    await tester.pumpAndSettle();
    expect(find.text('عنوان تازه'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens from امکانات inside app, nav stays', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      builder: _rtl,
      home: AppShell(),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.descendant(of: find.byType(BottomNavBar), matching: find.text('امکانات')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خاطره‌ها').last);
    await tester.pumpAndSettle();
    expect(find.text('اولین قرارمون'), findsWidgets);
    expect(find.byType(BottomNavBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('canva edit mode drag element and exit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('ویرایش صفحه'));
    await tester.pumpAndSettle();
    expect(find.text('تمام'), findsOneWidget);
    final title = find.text('اولین قرارمون').first;
    final before = tester.getCenter(title);
    await tester.drag(title, const Offset(-40, 30));
    await tester.pumpAndSettle();
    final after = tester.getCenter(find.text('اولین قرارمون').first);
    expect((after-before).distance, greaterThan(10));
    await tester.tap(find.text('تمام'));
    await tester.pumpAndSettle();
    expect(find.text('افزودن خاطره'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _rtl(BuildContext context, Widget? child) =>
    Directionality(textDirection: TextDirection.rtl, child: child!);
