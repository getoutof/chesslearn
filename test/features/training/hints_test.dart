import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:chesslearn/src/features/training/hints.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('незаконченная глубина не заменяет полную тройку', () {
    final hints = makeHints(Chess.initial, [
      parseInfo('info depth 3 multipv 2 score cp 10 pv d2d4')!,
      parseInfo('info depth 3 multipv 1 score cp 80 pv e2e4 e7e5 g1f3')!,
      parseInfo('info depth 3 multipv 3 score cp -5 pv g1f3')!,
      parseInfo('info depth 4 multipv 1 score cp 90 pv c2c4')!,
    ]);
    expect(hints.map((h) => h.score), ['+0.80', '+0.10', '-0.05']);
    expect(hints.first.san, ['e4', 'e5', 'Nf3']);
    expect(hints.first.move, Move.parse('e2e4'));
  });

  test('единственный ход и мат соперника', () {
    final hints = makeHints(
      Chess.fromSetup(Setup.parseFen('7k/8/5K2/8/8/8/8/7R b - - 0 1')),
      [parseInfo('info depth 4 score mate -2 pv h8g8')!],
    );
    expect(hints.single.san, ['Kg8']);
    expect(hints.single.score, 'Мат нам в 2');
  });
}
