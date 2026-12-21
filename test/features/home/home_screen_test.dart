import 'package:chesslearn/src/features/about/about_screen.dart';
import 'package:chesslearn/src/features/home/home_screen.dart';
import 'package:chesslearn/src/features/hotseat/hotseat_screen.dart';
import 'package:chesslearn/src/features/placeholder/placeholder_screen.dart';
import 'package:chesslearn/src/features/saved_games/saved_games_screen.dart';
import 'package:chessground/chessground.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  const ProviderScope(child: MaterialApp(home: HomeScreen())),
);

Future<void> _open(WidgetTester tester, String item) async {
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('выбор цвета и сложности компьютера', (tester) async {
    await _pump(tester);
    await _open(tester, 'Игра с компьютером');
    await tester.tap(find.text('Чёрные'));
    await tester.pumpAndSettle();
    expect(find.text('Начать партию'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).divisions, 20);
    await _open(tester, 'Для новичков');
    expect(find.byType(Slider), findsNothing);
    await _open(tester, 'Для новичков');
    expect(tester.widget<Slider>(find.byType(Slider)).value, 5);
  });
  testWidgets('«Игра вдвоём» открывает доску, «назад» возвращает в меню', (
    tester,
  ) async {
    await _pump(tester);

    await _open(tester, HotseatScreen.title);
    expect(find.byType(HotseatScreen), findsOneWidget);
    expect(find.byType(Chessboard), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(Chessboard), findsNothing);
  });

  testWidgets('«Сохранённые партии» открывает список', (tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: createTestContainer(),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await _open(tester, SavedGamesScreen.title);

    expect(find.byType(SavedGamesScreen), findsOneWidget);
  });

  testWidgets('«О программе» открывает экран с лицензиями', (tester) async {
    await _pump(tester);

    await _open(tester, AboutScreen.title);

    expect(find.byType(AboutScreen), findsOneWidget);
  });

  for (final (item, issue) in [
    ('Обучение', 13),
    ('Знаменитые партии', 21),
    ('Настройки', 41),
  ]) {
    testWidgets('«$item» — заглушка со ссылкой на #$issue', (tester) async {
      await _pump(tester);

      await _open(tester, item);

      final screen = tester.widget<PlaceholderScreen>(
        find.byType(PlaceholderScreen),
      );
      expect(screen.title, item);
      expect(screen.issue, issue);
      expect(find.text('Задача #$issue'), findsOneWidget);
    });
  }
}
