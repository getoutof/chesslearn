import 'package:chesslearn/src/features/training/tactics.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

List<Tactic> analyseMove(String board, String uci, {int mate = 0}) {
  final position = Chess.fromSetup(Setup.parseFen('$board w - - 0 1'));
  final move = NormalMove.fromUci(uci);
  expect(position.isLegal(move), isTrue);
  return tactics(position, move, (mate: mate != 0, value: mate, bound: null));
}

void main() {
  test('конь нападает на ферзя и ладью', () {
    final fork = analyseMove('k2q3r/8/8/6N1/8/8/8/K7', 'g5f7').single;
    expect(fork.motif, Motif.fork);
    expect(fork.text, contains('ферзя на d8'));
    expect(fork.text, contains('ладью на h8'));
  });

  test('порядок целей различает связку и сквозной удар', () {
    final pin = analyseMove('4k3/8/2n5/8/8/8/4B3/K7', 'e2b5');
    final skewer = analyseMove('4q3/8/2k5/8/8/8/4B3/K7', 'e2b5');
    expect(pin.map((m) => m.motif), contains(Motif.pin));
    expect(skewer.map((m) => m.motif), contains(Motif.skewer));
    expect(
      analyseMove('4k3/3p4/2n5/8/8/8/4B3/K7', 'e2b5').map((m) => m.motif),
      isNot(contains(Motif.pin)),
    );
  });

  test('открытый шах и двойной шах', () {
    const board = '4k3/8/8/8/8/8/4B3/K3R3';
    expect(analyseMove(board, 'e2d3').single.motif, Motif.discoveredCheck);
    expect(analyseMove(board, 'e2b5').single.motif, Motif.doubleCheck);
  });

  test('защищённая фигура не считается висящей', () {
    expect(
      analyseMove('7k/8/2n5/8/8/8/4B3/K7', 'e2b5').single.motif,
      Motif.loose,
    );
    expect(analyseMove('7k/1p6/2n5/8/8/8/4B3/K7', 'e2b5'), isEmpty);
  });

  test('мат на доске и мат по оценке движка', () {
    const board = '7k/8/5KQ1/8/8/8/8/8';
    expect(analyseMove(board, 'g6g7').first.motif, Motif.mate);
    expect(analyseMove(board, 'g6h6', mate: 2).first.text, contains('мат в 2'));
    expect(
      analyseMove(board, 'g6h6', mate: -2).map((m) => m.motif),
      isNot(contains(Motif.mate)),
    );
  });
}
