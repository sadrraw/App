import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/pet_page.dart';

Widget app() => MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PetPage(onBack: () {})),
      ),
    );

Future<void> toMain(WidgetTester tester) async {
  await tester.pumpWidget(app());
  await tester.pump();
  await tester.tap(find.text('گلدن رتریور'));
  await tester.pump();
  await tester.tap(find.textContaining('انتخاب این پت'));
  await tester.pump();
  await tester.enterText(find.byType(TextField), 'بادی');
  await tester.tap(find.text('شروع مراقبت'));
  await tester.pump();
}

void main() {
  testWidgets('selection -> naming -> main with hearts in top pill',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await toMain(tester);
    expect(find.text('بادی'), findsWidgets);
    expect(find.byKey(const Key('hearts')), findsOneWidget);
    expect(find.text('۲۴۰'), findsOneWidget);
    // No stat labels anywhere.
    expect(find.textContaining('گرسنگی'), findsNothing);
    expect(find.textContaining('انرژی'), findsNothing);
    expect(find.textContaining('شادی'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('locked premium breed opens sheet, not selectable',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.tap(find.text('چاوچاو خرسی'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('خرید ویژه'), findsOneWidget);
    expect(find.textContaining('انتخاب این پت'), findsNothing);
  });

  testWidgets('feeding fills hunger bar live and spends hearts',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await toMain(tester);
    String bar() =>
        (tester.widget<Text>(find.byKey(const Key('bar0')))).data!;
    final before = bar();
    await tester.tap(find.text('غذا'));
    await tester.pump();
    await tester.tap(find.text('غذای خشک'));
    await tester.pump(const Duration(seconds: 2));
    final mid = bar();
    await tester.pump(const Duration(seconds: 2));
    expect(mid, isNot(before));
    // 240 - 10 + 5 earned = 235
    expect(find.text('۲۳۵'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clothes preview and buy with hearts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await toMain(tester);
    await tester.tap(find.text('لباس'));
    await tester.pump();
    await tester.tap(find.text('هودی'));
    await tester.pump();
    await tester.tap(find.textContaining('خرید و پوشیدن'));
    await tester.pump();
    // 240 - 85 = 155
    expect(find.text('۱۵۵'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sleep shows wake button and wakes', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await toMain(tester);
    await tester.tap(find.text('خواب'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('بیدار کردن'), findsOneWidget);
    await tester.tap(find.textContaining('بیدار کردن'));
    await tester.pump();
    expect(find.textContaining('بیدار کردن'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
