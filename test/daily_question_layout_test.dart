import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/daily_question_page.dart';

Widget _app() => MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: DailyQuestionPage(onHome: () {})),
      ),
    );

void main() {
  testWidgets('fits one screen above the nav bar, no blank scroll space',
      (tester) async {
    // 844 phone height minus the shell bottom bar (~92).
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));

    final scroll = tester.state<ScrollableState>(find
        .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable))
        .first);
    expect(scroll.position.maxScrollExtent, 0,
        reason: 'normal state must not need scrolling');
    final button = tester.getRect(find.text('ثبت جواب'));
    expect(button.bottom, lessThanOrEqualTo(752));
    expect(find.text('سؤال جدید'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard padding is exactly keyboard + 12', (tester) async {
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump(const Duration(milliseconds: 400));
    final view = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
    expect((view.padding! as EdgeInsets).bottom, 312);
    expect(tester.takeException(), isNull);

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump(const Duration(milliseconds: 400));
    final closed = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
    expect((closed.padding! as EdgeInsets).bottom, 16);
  });

  testWidgets('no empty band above keyboard; scrolling keeps keyboard open',
      (tester) async {
    tester.view.physicalSize = const Size(390, 752);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(milliseconds: 200));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump(const Duration(milliseconds: 400));

    // Keyboard top is at 752 - 300 = 452; button must sit right above it.
    final button = tester.getRect(find.text('ثبت جواب'));
    expect(button.bottom, greaterThan(410),
        reason: 'no empty background band above the keyboard');
    expect(button.bottom, lessThanOrEqualTo(452));

    // Dragging to scroll up to the question must not close the keyboard.
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, 180));
    await tester.pump(const Duration(milliseconds: 400));
    final editable =
        tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue,
        reason: 'scrolling while keyboard open must not dismiss it');
    expect(tester.takeException(), isNull);
  });

  testWidgets('answered pill shows after reveal', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField), 'جواب من');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('ثبت جواب'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('جواب دادید'), findsOneWidget);
    expect(find.text('جواب من'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
