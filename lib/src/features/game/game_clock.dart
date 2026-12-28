import 'dart:convert';

import 'package:dartchess/dartchess.dart';

/// Контроль Фишера. Время в миллисекундах, по паре значений на позицию.
class GameClock {
  GameClock(int minutes, this.increment)
    : initial = minutes * 60000,
      _times = [minutes * 60000, minutes * 60000];
  GameClock._(this.initial, this.increment, this._times);

  final int initial;
  final int increment;
  final List<int> _times;

  int left(int ply, Side side) => _times[2 * ply + side.index];

  GameClock spend(int ply, Side side, int ms, {bool moved = false}) {
    RangeError.checkNotNegative(ms);
    final times = moved
        ? [
            ..._times.take(2 * ply + 2),
            left(ply, Side.white),
            left(ply, Side.black),
          ]
        : [..._times];
    times[2 * (moved ? ply + 1 : ply) + side.index] =
        (left(ply, side) - ms).clamp(0, left(ply, side)) +
        (moved ? increment * 1000 : 0);
    return GameClock._(initial, increment, times);
  }

  String encode(int moves) =>
      jsonEncode([initial, increment, ..._times.take(2 * moves + 2)]);

  factory GameClock.decode(String json) {
    final values = (jsonDecode(json) as List).cast<int>();
    return GameClock._(values[0], values[1], values.sublist(2));
  }
}
