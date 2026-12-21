import 'dart:math';

import 'package:chesslearn/src/features/computer/beginner.dart';
import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

class _Tickets implements Random {
  _Tickets(this.values);
  final List<int> values;

  @override
  int nextInt(int max) {
    final value = values.removeAt(0);
    expect(value, inInclusiveRange(0, max - 1));
    return value;
  }

  @override
  bool nextBool() => throw UnsupportedError('nextBool');
  @override
  double nextDouble() => throw UnsupportedError('nextDouble');
}

void main() {
  const moves = ['e2e4', 'd2d4', 'c2c4', 'b2b4', 'a2a4', 'h2h4'];
  UciInfo line(int rank, int value, {bool mate = false}) => (
    depth: 3,
    rank: rank,
    score: (value: value, mate: mate, bound: null),
    moves: [Move.parse(moves[rank - 1])!],
  );
  final lines = [for (var i = 1; i <= 6; i++) line(i, i == 6 ? -201 : -i)];

  test('веса пяти лучших ходов не зависят от порядка строк', () {
    final counts = List.filled(6, 0);
    for (var ticket = 0; ticket < 100; ticket++) {
      final move = chooseBeginnerMove(lines.reversed, _Tickets([20, ticket]));
      counts[lines.indexWhere((line) => line.moves.first == move)]++;
    }
    expect(counts, [35, 25, 20, 12, 8, 0]);
  });

  test('при зевке выбираем потерю двух пешек или пропускаем мат', () {
    expect(chooseBeginnerMove(lines, _Tickets([19, 0])), Move.parse('h2h4'));
    expect(
      chooseBeginnerMove([
        line(1, 0),
        line(2, -1, mate: true),
      ], _Tickets([0, 0])),
      Move.parse('d2d4'),
    );
  });

  test('не ищем мат в два хода при наличии альтернативы', () {
    final mate = line(1, 2, mate: true);
    expect(
      chooseBeginnerMove([mate, line(2, 50)], _Tickets([0, 34])),
      Move.parse('d2d4'),
    );
    expect(chooseBeginnerMove([mate], _Tickets([0])), Move.parse('e2e4'));
    expect(chooseBeginnerMove([], _Tickets([])), isNull);
  });
}
