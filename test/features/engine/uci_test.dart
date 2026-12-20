import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('читаем оценку и вариант MultiPV', () {
    final info = parseInfo(
      'info depth 12 seldepth 18 multipv 2 score cp -31 lowerbound nodes 800 pv e2e4 e7e5',
    )!;
    expect(info.depth, 12);
    expect(info.rank, 2);
    expect(info.score, (mate: false, value: -31, bound: 'lowerbound'));
    expect(info.moves, [Move.parse('e2e4'), Move.parse('e7e5')]);
  });
  test('мат и превращение пешки', () {
    final info = parseInfo('info depth 4 score mate 1 pv a7a8q')!;
    expect(info.rank, 1);
    expect(info.score, (mate: true, value: 1, bound: null));
    expect(info.moves.single, Move.parse('a7a8q'));
  });
  test('пропускаем неполные и служебные строки', () {
    expect(parseInfo('info string depth 2 score cp 1 pv e2e4'), isNull);
    expect(parseInfo('info depth 1 score cp 10 pv'), isNull);
    expect(parseInfo('info depth 2 score cp 1 pv xyz'), isNull);
  });
  test('лучший ход, предполагаемый ответ и конец игры', () {
    expect(parseBestMove('bestmove e2e4 ponder e7e5'), (
      move: Move.parse('e2e4'),
      ponder: Move.parse('e7e5'),
    ));
    expect(parseBestMove('bestmove e2e4').ponder, isNull);
    expect(parseBestMove('bestmove (none)').move, isNull);
    expect(parseBestMove('bestmove 0000').move, isNull);
    expect(() => parseBestMove('bestmove xyz'), throwsFormatException);
  });
}
