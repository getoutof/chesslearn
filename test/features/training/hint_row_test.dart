import 'package:chesslearn/src/features/board/board_view.dart';
import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:chesslearn/src/features/training/hint_row.dart';
import 'package:chesslearn/src/features/training/hints.dart';
import 'package:dartchess/dartchess.dart' show Chess;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/helpers/hints.dart';

void main() {
  testWidgets('у каждой стрелки есть строка того же цвета с ходом и оценкой', (
    tester,
  ) async {
    final hints = makeHints(Chess.initial, [
      parseInfo('info depth 3 multipv 1 score cp 80 pv e2e4 e7e5')!,
      parseInfo('info depth 3 multipv 2 score cp 10 pv d2d4')!,
      parseInfo('info depth 3 multipv 3 score cp -5 pv g1f3')!,
    ]);
    for (final count in [1, 3]) {
      final lines = hints.take(count).toList();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: BoardView(
                      position: Chess.initial,
                      arrows: hintArrows(lines),
                    ),
                  ),
                ),
                for (final (i, hint) in lines.indexed) HintRow(hint, i),
              ],
            ),
          ),
        ),
      );
      await checkHints(tester, Chess.initial, count: count);
    }
  });
}
