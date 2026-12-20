import 'package:dartchess/dartchess.dart';

/// Оценка с точки зрения стороны, которая ходит. Для мата значение в ходах,
/// иначе в сотых долях пешки. Знак минус означает преимущество соперника.
typedef UciScore = ({int value, bool mate, String? bound});

/// Основная линия на данной глубине. Нумерация MultiPV начинается с единицы.
typedef UciInfo = ({int depth, int rank, UciScore score, List<Move> moves});

typedef BestMove = ({Move? move, Move? ponder});

/// Пропускаем служебные сообщения и незавершённые строки без варианта.
UciInfo? parseInfo(String line) {
  if (!line.startsWith('info ') || line.startsWith('info string ')) return null;
  final parts = line.trim().split(RegExp(r'\s+'));
  int? number(String field) {
    final i = parts.indexOf(field);
    return i < 0 ? null : int.tryParse(parts.elementAtOrNull(i + 1) ?? '');
  }

  final depth = number('depth');
  final rank = number('multipv') ?? 1;
  final i = parts.indexOf('score');
  final pv = parts.indexOf('pv');
  if (depth == null ||
      rank < 1 ||
      i < 0 ||
      pv <= i + 2 ||
      pv + 1 >= parts.length) {
    return null;
  }
  final unit = parts[i + 1];
  final value = int.tryParse(parts[i + 2]);
  if (value == null || (unit != 'mate' && unit != 'cp')) return null;
  final bound = parts[i + 3];
  final moves = <Move>[];
  for (final text in parts.skip(pv + 1)) {
    final move = Move.parse(text);
    if (move == null) return null;
    moves.add(move);
  }
  return (
    depth: depth,
    rank: rank,
    score: (
      mate: unit == 'mate',
      value: value,
      bound: bound == 'lowerbound' || bound == 'upperbound' ? bound : null,
    ),
    moves: List<Move>.unmodifiable(moves),
  );
}

BestMove parseBestMove(String line) {
  final fields = line.trim().split(RegExp(r'\s+'));
  Move move(String text) =>
      Move.parse(text) ?? (throw FormatException('Некорректный ход', text));
  return switch (fields) {
    ['bestmove', '(none)' || '0000'] => (move: null, ponder: null),
    ['bestmove', final first] => (move: move(first), ponder: null),
    ['bestmove', final first, 'ponder', final second] => (
      move: move(first),
      ponder: move(second),
    ),
    _ => throw FormatException('Некорректный ответ Stockfish', line),
  };
}
