import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/pet_page.dart';

void main() {
  testWidgets('golden main scene shows photo asset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PetPage(onBack: () {})),
      ),
    ));
    await tester.pump();
    await tester.tap(find.byKey(const Key('breed-golden')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('choose')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'بادی');
    await tester.tap(find.byKey(const Key('start')));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byType(Image), findsWidgets);
    expect(find.byKey(const Key('hearts')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
