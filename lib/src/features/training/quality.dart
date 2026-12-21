import 'dart:math';

import 'package:dartchess/dartchess.dart';

import '../engine/stockfish_engine.dart';
import '../engine/uci.dart';
import '../game/game.dart';

enum Quality {
  best('Лучший ход'),
  excellent('Отличный ход'),
  inaccuracy('Неточность'),
  mistake('Ошибка'),
  blunder('Зевок');

  const Quality(this.label);
  final String label;
}

// Перевод сотых долей пешки в вероятность победы по формуле Lichess.
// https://lichess.org/page/accuracy
double _chance(int cp) => 1 / (1 + exp(-0.00368208 * cp));

double _value(UciScore score) =>
    score.mate ? (score.value > 0 ? 1 : 0) : _chance(score.value);

/// Обе оценки получены для стороны, которой предстоит ходить.
/// После хода смотрим на позицию глазами соперника. Порогам соответствуют
/// потери 0,3, 1 и 3 пешек из равной позиции.
Quality classify(UciScore before, UciScore after) {
  final loss = _value(before) - (1 - _value(after));
  bool exceeds(int cp) => loss > _chance(cp) - 0.5 + 1e-10;
  if (exceeds(300)) return Quality.blunder;
  if (exceeds(100)) return Quality.mistake;
  if (exceeds(30)) return Quality.inaccuracy;
  return Quality.excellent;
}

typedef Evaluation = ({Move? best, UciScore score});

/// Сохраняем оценки на время учебной партии. Повторно используем позицию
/// после предыдущего хода при оценке следующего.
class Review {
  final marks = <GameMove, Quality>{};
  final _positions = <String, Evaluation>{};

  void remember(Position position, NormalMove move, UciScore score) {
    _positions[position.fen] = (
      best: position.normalizeMove(move),
      score: score,
    );
  }

  Future<Evaluation?> _evaluate(
    StockfishEngine engine,
    Position position,
  ) async {
    final cached = _positions[position.fen];
    if (cached != null) return cached;
    UciScore? score;
    final sub = engine.info.listen((line) {
      if (line.rank == 1 && line.score.bound == null) score = line.score;
    });
    try {
      final result = await engine
          .search(position, moveTime: const Duration(milliseconds: 350))
          .timeout(const Duration(seconds: 10));
      if (result == null) return null;
      final move = result.move;
      if (move is! NormalMove || score == null) {
        throw StateError('Нет оценки позиции');
      }
      remember(position, move, score!);
      return _positions[position.fen];
    } finally {
      await sub.cancel();
    }
  }

  Future<void> update(
    StockfishEngine engine,
    Game game,
    bool Function() current,
  ) async {
    // Сначала последний ход, затем пропущенные при быстрой игре.
    for (var i = game.ply; i > 0 && current(); i--) {
      final played = game.moves[i - 1];
      if (marks.containsKey(played)) continue;
      final before = await _evaluate(
        engine,
        i == 1 ? game.start : game.moves[i - 2].position,
      );
      if (!current() || before == null) return;
      final outcome = game.goTo(i).outcome;
      if (outcome?.winner != null ||
          (before.best == played.move && outcome == null)) {
        marks[played] = Quality.best;
        continue;
      }
      final after = outcome == null
          ? (await _evaluate(engine, played.position))?.score
          : (value: 0, mate: false, bound: null);
      if (!current() || after == null) return;
      final quality = classify(before.score, after);
      marks[played] = before.best == played.move && quality == Quality.excellent
          ? Quality.best
          : quality;
    }
  }
}
