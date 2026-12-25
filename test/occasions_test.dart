import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/occasions_page.dart';

String fa(int n) => n.toString().replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m.group(0)!)],
    );

Future<void> pumpPage(WidgetTester tester,
    {Size size = const Size(390, 844), VoidCallback? onHome}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: OccasionsPage(onHome: onHome ?? () {}),
  ));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('list: nearest first, countdown correct, back top-right',
      (tester) async {
    var back = false;
    await pumpPage(tester, size: const Size(390, 1600), onHome: () => back = true);
    expect(tester.takeException(), isNull);
    expect(find.text('مناسبت‌ها'), findsOneWidget);
    expect(find.text('فهرست'), findsOneWidget);
    expect(find.text('تقویم سال'), findsOneWidget);
    // Nearest upcoming from 4 Dey 1405 is Valentine 25 Bahman = 51 days.
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final valentine = DateTime.utc(2026, 3, 21)
        .add(const Duration(days: 31 * 6 + 30 * 4 + 24));
    final days = valentine.difference(today).inDays;
    expect(find.text('ولنتاین'), findsWidgets);
    expect(find.text('${fa(days)} روز مانده'), findsWidgets);
    // Order: Valentine above Women's Day.
    expect(tester.getTopLeft(find.text('ولنتاین').first).dy,
        lessThan(tester.getTopLeft(find.text('روز جهانی زن').first).dy));
    // No unrelated occasions anywhere in list.
    for (final bad in ['سپندارمذگان', 'چهارشنبه‌سوری', 'عید فطر']) {
      expect(find.textContaining(bad), findsNothing);
    }
    // Back arrow on the right side, tappable.
    final arrow = find.byIcon(Icons.arrow_forward_rounded);
    expect(tester.getCenter(arrow).dx, greaterThan(300));
    await tester.tap(arrow);
    expect(back, isTrue);
  });

  testWidgets('calendar: months, year switch, marked day tap', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);
    await tester.tap(find.text('تقویم سال'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('۱۴۰۵'), findsOneWidget);
    expect(find.text('۱۴۰۶'), findsOneWidget);
    expect(find.text('فروردین'), findsOneWidget);
    expect(find.text('اردیبهشت'), findsOneWidget);
    // Scroll to Bahman and tap its heart-marked day (25 Bahman).
    await tester.scrollUntilVisible(find.text('بهمن'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 500));
    final bahmanY = tester.getCenter(find.text('بهمن')).dy;
    Offset? heartAt;
    var best = 1e9;
    for (final e in find.byIcon(Icons.favorite_rounded).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final c = box.localToGlobal(box.size.center(Offset.zero));
      final d = (c.dy - bahmanY).abs();
      if (c.dy > bahmanY && c.dx > 195 && d < best) {
        best = d;
        heartAt = c;
      }
    }
    expect(heartAt, isNotNull);
    await tester.tapAt(heartAt!);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('۲۵ بهمن ۱۴۰۵'), findsOneWidget);
    expect(find.text('ولنتاین'), findsWidgets);
    // Close sheet, switch year.
    await tester.tapAt(const Offset(195, 80));
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 6 && find.text('۱۴۰۶').evaluate().isEmpty; i++) {
      await tester.dragFrom(const Offset(195, 300), const Offset(0, 500));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.tap(find.text('۱۴۰۶').first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('فروردین'), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('add personal occasion, sorted first, then delete',
      (tester) async {
    await pumpPage(tester);
    await tester.scrollUntilVisible(find.text('افزودن مناسبت'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('افزودن مناسبت'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.enterText(find.byType(TextField), 'سالگرد ما');
    await tester.ensureVisible(find.text('ثبت مناسبت'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('ثبت مناسبت'));
    await tester.pump(const Duration(milliseconds: 800));
    // Default date = today, so it is nearest and shows امروز.
    await tester.scrollUntilVisible(find.text('سالگرد ما'), -300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('سالگرد ما'), findsWidgets);
    expect(find.textContaining('امروز'), findsWidgets);
    // Delete it.
    await tester.tap(find.byTooltip('حذف مناسبت').first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('این مناسبت حذف شود؟'), findsOneWidget);
    await tester.tap(find.text('حذف'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('سالگرد ما'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add sheet: Esfand day list capped at 29', (tester) async {
    await pumpPage(tester);
    await tester.scrollUntilVisible(find.text('افزودن مناسبت'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('افزودن مناسبت'));
    await tester.pump(const Duration(milliseconds: 600));
    // Set day 31, then month Esfand: day must clamp to 29.
    tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(0))
        .onChanged!(31);
    await tester.pump(const Duration(milliseconds: 300));
    tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(1))
        .onChanged!(12);
    await tester.pump(const Duration(milliseconds: 300));
    final dayDropdown = tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(0));
    expect(dayDropdown.items!.length, 29);
    expect(dayDropdown.items!.last.value, 29);
    expect(dayDropdown.value, 29);
  });

  testWidgets('no overflow at 320 width, list and calendar', (tester) async {
    await pumpPage(tester, size: const Size(320, 700));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('تقویم سال'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}
