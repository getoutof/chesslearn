import 'package:chesslearn/src/features/training/training_screen.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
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
}
