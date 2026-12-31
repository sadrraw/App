import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/daily_question_page.dart';

void main() {
  testWidgets('daily question flow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var back = false;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: DailyQuestionPage(onHome: () => back = true)),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('سؤال روزانه'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.textContaining('دوست دارم این را'), findsNothing);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(DailyQuestionPage),
        matchesGoldenFile('goldens/daily_question_locked.png'));
    // empty submit
    await tester.ensureVisible(find.text('ثبت جواب'));
    await tester.tap(find.text('ثبت جواب'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('اول جوابت را بنویس'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // answer + reveal
    await tester.enterText(find.byType(TextField), 'جواب تست من');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('ثبت جواب'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('جواب تست من'), findsOneWidget);
    expect(find.textContaining('دوست دارم این را'), findsOneWidget);
    expect(find.textContaining('۸'), findsWidgets);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(DailyQuestionPage),
        matchesGoldenFile('goldens/daily_question_revealed.png'));
    // edit keeps streak
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('ویرایش جواب'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'جواب ویرایش‌شده');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('ثبت جواب'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('جواب ویرایش‌شده'), findsOneWidget);
    expect(find.textContaining('۹ روز'), findsNothing);
    // narrow width no overflow
    tester.view.physicalSize = const Size(320, 700);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    // back
    tester.view.physicalSize = const Size(390, 844);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 900));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    expect(back, isTrue);
  });
}
