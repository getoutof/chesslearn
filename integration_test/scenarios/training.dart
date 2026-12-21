import 'package:chesslearn/src/features/training/training_screen.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/material.dart' show ChoiceChip;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app.dart';

void trainingScenarios() {
  testWidgets('подсказки по запросу и после смены позиции', (tester) async {
    final container = await launchApp(tester);
    await openFromMenu(tester, 'Обучение');
    Future<void> checkArrows() async {
      final timer = Stopwatch()..start();
      while (board(tester).shapes.isEmpty &&
          timer.elapsed < const Duration(seconds: 10)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      final arrows = board(tester).shapes.cast<Arrow>();
      expect(arrows.map((a) => a.color).toSet(), hasLength(3));
      final position = container.read(trainingProvider).position;
      for (final arrow in arrows) {
        final move = NormalMove(from: arrow.orig, to: arrow.dest);
        expect(position.isLegal(move), isTrue);
        expect(
          find.text(position.makeSan(move).$2, skipOffstage: false),
          findsWidgets,
        );
      }
    }

    await tester.tap(find.text('Подсказка'));
    await checkArrows();
    await screenshot(tester, 'training-hints');
    await tester.tap(find.byTooltip('Почему этот ход?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Stockfish рекомендует'), findsOneWidget);
    await screenshot(tester, 'training-explanation');
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();
    await playMoves(tester, ['e2e4']);
    expect(board(tester).shapes, isEmpty);
    await tester.tap(find.text('Показывать всегда'));
    await checkArrows();
    await playMoves(tester, ['e7e5']);
    await checkArrows();
    await container.read(trainingProvider.notifier).saved;
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('зевок, мат и переход к оценённому ходу', (tester) async {
    final container = await launchApp(tester);
    await openFromMenu(tester, 'Обучение');
    Future<void> waitFor(String label) async {
      final timer = Stopwatch()..start();
      while (find.text(label).evaluate().isEmpty &&
          timer.elapsed < const Duration(seconds: 12)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
      expect(find.byTooltip(label), findsWidgets);
    }

    await playMoves(tester, ['f2f3', 'e7e5', 'g2g4']);
    await waitFor('Зевок');
    await screenshot(tester, 'training-blunder');
    await tester.tap(find.text('Подсказка'));
    final hintTimer = Stopwatch()..start();
    final mate = find.textContaining('Мат в один ход.');
    while (mate.evaluate().isEmpty &&
        hintTimer.elapsed < const Duration(seconds: 10)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(mate, findsOneWidget);
    expect(find.text('Qh4#'), findsOneWidget);
    await tester.pumpAndSettle();
    await screenshot(tester, 'training-tactics');
    await playMoves(tester, ['d8h4']);
    await waitFor('Лучший ход');
    final original = container.read(trainingProvider);
    await tester.tap(find.text('Разбор партии'));
    final timer = Stopwatch()..start();
    while (find.text('2. g4').evaluate().isEmpty &&
        timer.elapsed < const Duration(seconds: 15)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.text('Шансы белых на победу'), findsOneWidget);
    await screenshot(tester, 'game-review');
    await tester.tap(find.text('2. g4'));
    await tester.pumpAndSettle();
    expect(board(tester).shapes, isEmpty);
    await playMoves(tester, ['g2g4']);
    expect(find.textContaining('Попробуйте ещё раз'), findsOneWidget);
    await tester.tap(find.text('Показать лучший ход'));
    await tester.pumpAndSettle();
    final arrow = board(tester).shapes.single as Arrow;
    final best = NormalMove(from: arrow.orig, to: arrow.dest);
    expect(original.goTo(2).isLegal(best), isTrue);
    await screenshot(tester, 'game-practice');
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    await playMoves(tester, [best.uci]);
    expect(find.textContaining('Верно!'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(container.read(trainingProvider), same(original));
    await tester.tap(find.widgetWithText(ChoiceChip, 'g4'));
    await tester.pumpAndSettle();
    await waitFor('Зевок');
    await container.read(trainingProvider.notifier).saved;
    await tester.pageBack();
    await tester.pumpAndSettle();
  });
}
