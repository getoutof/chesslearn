import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:chesslearn/src/features/training/quality.dart';
import 'package:flutter_test/flutter_test.dart';

UciScore cp(int value) => (value: value, mate: false, bound: null);

void main() {
  test('строгие пороги потери шансов из равной позиции', () {
    expect(classify(cp(0), cp(30)), Quality.excellent);
    expect(classify(cp(0), cp(31)), Quality.inaccuracy);
    expect(classify(cp(0), cp(100)), Quality.inaccuracy);
    expect(classify(cp(0), cp(101)), Quality.mistake);
    expect(classify(cp(0), cp(300)), Quality.mistake);
    expect(classify(cp(0), cp(301)), Quality.blunder);
  });

  test('знак меняется вместе с очередью хода', () {
    expect(classify(cp(200), cp(-200)), Quality.excellent);
    expect(classify(cp(-200), cp(200)), Quality.excellent);
    expect(classify(cp(200), cp(200)), Quality.blunder);
    expect(classify(cp(1500), cp(-1100)), Quality.excellent);
  });

  test('мат за нас и против нас', () {
    const win = (value: 1, mate: true, bound: null);
    const loss = (value: -2, mate: true, bound: null);
    expect(classify(cp(0), win), Quality.blunder);
    expect(classify(win, loss), Quality.excellent);
    expect(classify(win, cp(0)), Quality.blunder);
  });
}
