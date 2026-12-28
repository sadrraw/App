import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazbeh/pages/games_page.dart';

Future<void> pumpGames(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: GamesPage(onBack: () {}),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  final games = [
    'جرئت یا حقیقت',
    'چقدر می‌شناسیم؟',
    'این یا اون؟',
    'بولینگ دونفره',
    'مار و پله',
    'فوتبال پنالتی',
  ];
  testWidgets('hub shows all games', (tester) async {
    await pumpGames(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('بازی دونفره'), findsWidgets);
    await expectLater(
        find.byType(GamesPage), matchesGoldenFile('goldens/games-hub.png'));
  });
  for (var i = 0; i < games.length; i++) {
    testWidgets('game ${i + 1} ${games[i]} opens', (tester) async {
      await pumpGames(tester);
      final finder = find.text(games[i]).first;
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(GamesPage),
          matchesGoldenFile('goldens/games-${i + 1}.png'));
    });
  }
}
