import 'package:chesslearn/src/features/computer/computer_screen.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app.dart';

void computerScenarios() {
  testWidgets('игра с компьютером за оба цвета и выход во время расчёта', (
    tester,
  ) async {
    final container = await launchApp(tester);
    final controller = container.read(computerGameProvider.notifier);
    Future<void> tap(String title) async {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    Future<void> reply(int ply) async {
      final timer = Stopwatch()..start();
      while (container.read(computerGameProvider).ply < ply &&
          timer.elapsed < const Duration(seconds: 12)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final game = container.read(computerGameProvider);
      expect(game.ply, ply);
      expect(game.undo().isLegal(game.lastMove!), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Ваш ход'), findsOneWidget);
    }

    await openFromMenu(tester, 'Игра с компьютером');
    await screenshot(tester, 'computer-settings');
    await tap('Начать партию');
    await playMoves(tester, ['e2e4']);
    await reply(2);
    await screenshot(tester, 'computer-game');
    await tap('Сдаться');
    await tap('Новая партия');
    await tap('Чёрные');
    await tap('Для новичков');
    await screenshot(tester, 'computer-beginner');
    await tap('Начать партию');
    expect(board(tester).orientation, Side.black);
    await reply(1);
    expect(find.text('Stockfish · для новичков'), findsOneWidget);
    await tap('Сдаться');
    await tap('Новая партия');
    await tester.tap(find.text('Начать партию'));
    await tester.pump();
    expect(find.text('Компьютер думает…'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await controller.saved;
    expect(find.text('Начать партию'), findsNothing);
  });
}
