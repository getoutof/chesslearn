import 'dart:math';

import 'package:dartchess/dartchess.dart';

import '../engine/stockfish_engine.dart';
import '../engine/uci.dart';

/// Запрашиваем все варианты, чтобы видеть и слабые ходы. Небольшая глубина
/// ограничивает расчёт тремя полуходами. Учитываем последний набор оценок
/// одной глубины, так как при углублении порядок вариантов меняется.
Future<Move?> beginnerMove(StockfishEngine engine, Position position) async {
  final lines = <int, UciInfo>{};
  var depth = 0;
  final subscription = engine.info.listen((line) {
    if (line.depth > depth) {
      depth = line.depth;
      lines.clear();
    }
    if (line.depth == depth) lines[line.rank] = line;
  });
  try {
    final result = await engine.search(position, depth: 3, multiPv: 256);
    if (result?.move == null) return null;
    return chooseBeginnerMove(lines.values, Random()) ?? result!.move;
  } finally {
    await subscription.cancel();
  }
}

/// Разыгрываем один билет из ста. Если есть альтернатива, не выбираем
/// форсированный мат длиннее одного хода, даже если движок его заметил.
Move? chooseBeginnerMove(Iterable<UciInfo> lines, Random random) {
  final ranked = lines.toList()..sort((a, b) => a.rank.compareTo(b.rank));
  if (ranked.isEmpty) return null;
  final pool = ranked
      .where((line) => !line.score.mate || line.score.value <= 1)
      .toList();
  if (pool.isEmpty) return ranked[random.nextInt(ranked.length)].moves.first;

  // В одной партии вероятность применяется независимо на каждом ходу.
  // Зевок — потеря хотя бы двух пешек по оценке или допущенный мат.
  if (random.nextInt(100) < 20) {
    final best = pool.first.score;
    final mistakes = pool.skip(1).where((line) {
      final score = line.score;
      if (score.mate) return score.value < 0 && !(best.mate && best.value < 0);
      return best.mate ? best.value > 0 : best.value - score.value >= 200;
    }).toList();
    if (mistakes.isNotEmpty) {
      return mistakes[random.nextInt(mistakes.length)].moves.first;
    }
  }

  final weights = [35, 25, 20, 12, 8].take(pool.length);
  var ticket = random.nextInt(weights.reduce((a, b) => a + b));
  for (final (index, weight) in weights.indexed) {
    ticket -= weight;
    if (ticket < 0) return pool[index].moves.first;
  }
  throw StateError('Ошибка распределения весов');
}
