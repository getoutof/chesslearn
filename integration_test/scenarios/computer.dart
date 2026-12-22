import 'package:chessground/chessground.dart' show Arrow;
import 'package:chesslearn/src/features/computer/computer_screen.dart';
import 'package:chesslearn/src/features/engine/stockfish_engine.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app.dart';
import '../helpers/hints.dart';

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
    await tapSquare(tester, 'e2');
    await tester.tapAt(squareCenter(tester, 'e4'));
    await tester.pump();
    expect(find.text('Компьютер думает…'), findsOneWidget);
    await tester.tap(find.text('Подсказка'));
    await tester.pump();
    expect(find.text('После ответа'), findsOneWidget);
    await reply(2);
    final game = container.read(computerGameProvider);
    await checkHints(tester, game.position);
    expect(container.read(computerGameProvider), same(game));
    await screenshot(tester, 'computer-game');
    final arrow = board(tester).shapes.first as Arrow;
    await playMoves(tester, [NormalMove(from: arrow.orig, to: arrow.dest).uci]);
    await reply(4);
    expect(board(tester).shapes, isEmpty);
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
    // Передаём полную последовательность событий Flutter. Пока кадры
    // отключены, ждём по реальным часам дольше задержки показа хода.
    final lifecycle = tester.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(container.read(computerGameProvider).ply, 0);
    } finally {
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
    }
    await reply(1);
    await tap('Сдаться');
    await tap('Новая партия');
    await tester.tap(find.text('Начать партию'));
    await tester.pump();
    expect(find.text('Компьютер думает…'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await controller.saved;
    expect(find.byType(ComputerScreen), findsNothing);
    // В приложении допускается один движок. Новый запуск после выхода
    // подтверждает, что предыдущая сессия освободилась.
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(computerGameProvider).ply, 0);
    final engine = await StockfishEngine.start();
    await engine.dispose().timeout(const Duration(seconds: 5));
  });
}
