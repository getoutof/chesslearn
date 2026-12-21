import 'package:dartchess/dartchess.dart';

import '../engine/stockfish_engine.dart';
import '../engine/uci.dart';
import 'tactics.dart';

typedef Hint = ({
  NormalMove move,
  UciScore evaluation,
  String score,
  List<String> san,
  List<Tactic> motifs,
});

String _score(UciScore score) {
  final n = score.value;
  if (score.mate) return n > 0 ? 'Мат в $n' : 'Мат нам в ${-n}';
  return '${n > 0 ? '+' : ''}${(n / 100).toStringAsFixed(2)}';
}

/// При остановке по времени последняя глубина может содержать только
/// первый вариант. Выбираем последнюю полную группу, не смешивая глубины.
List<Hint> makeHints(Position position, Iterable<UciInfo> lines) {
  final groups = <int, Map<int, UciInfo>>{};
  for (final line in lines) {
    if (line.rank > 3 || line.score.bound != null) continue;
    (groups[line.depth] ??= {})[line.rank] = line;
  }
  if (groups.isEmpty) return [];
  final group = groups.values.reduce((a, b) => b.length >= a.length ? b : a);
  final hints = <Hint>[];
  for (final rank in [1, 2, 3]) {
    final line = group[rank];
    if (line == null || line.moves.first is! NormalMove) continue;
    var current = position;
    final san = <String>[];
    for (final move in line.moves.take(5)) {
      if (!current.isLegal(move)) break;
      final normalized = move is NormalMove
          ? current.normalizeMove(move)
          : move;
      final (next, text) = current.makeSan(normalized);
      san.add(text);
      current = next;
    }
    if (san.isNotEmpty) {
      hints.add((
        move: line.moves.first as NormalMove,
        score: _score(line.score),
        evaluation: line.score,
        motifs: tactics(position, line.moves.first as NormalMove, line.score),
        san: san,
      ));
    }
  }
  return hints;
}

Future<List<Hint>> analyse(StockfishEngine engine, Position position) async {
  final lines = <UciInfo>[];
  final subscription = engine.info.listen(lines.add);
  try {
    final result = await engine.search(
      position,
      multiPv: 3,
      moveTime: const Duration(seconds: 1),
    );
    if (result == null) return [];
    return makeHints(position, lines);
  } finally {
    await subscription.cancel();
  }
}
