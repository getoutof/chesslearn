import 'package:dartchess/dartchess.dart';

import '../engine/uci.dart';

enum Motif { fork, pin, skewer, loose, mate, doubleCheck, discoveredCheck }

typedef Tactic = ({Motif motif, String text});

const _values = {
  Role.pawn: 1,
  Role.knight: 3,
  Role.bishop: 3,
  Role.rook: 5,
  Role.queen: 9,
  Role.king: 100,
};
const _names = {
  Role.pawn: 'пешку',
  Role.knight: 'коня',
  Role.bishop: 'слона',
  Role.rook: 'ладью',
  Role.queen: 'ферзя',
  Role.king: 'короля',
};

/// Проверяем только угрозы, которые появились после хода. Описываем
/// геометрию атаки, без обещания выигрыша материала.
List<Tactic> tactics(Position position, NormalMove move, UciScore score) {
  final before = position.board;
  final next = position.play(move);
  final board = next.board;
  final us = position.turn;
  final them = next.turn;
  final moved = board.bySide(us).diff(before.bySide(us));
  final result = <Tactic>[];
  void add(Motif motif, String text) => result.add((motif: motif, text: text));
  String target(Square s) => '${_names[board.roleAt(s)]} на ${s.name}';
  int value(Square s) => _values[board.roleAt(s)]!;
  bool loose(Square s) => board.attacksTo(s, them).isEmpty;

  if (next.isCheckmate) {
    add(Motif.mate, 'Мат в один ход.');
  } else if (score.mate && score.value > 1) {
    add(Motif.mate, 'По расчёту движка мат в ${score.value}.');
  }
  final king = board.kingOf(them)!;
  final checks = board.attacksTo(king, us);
  if (checks.moreThanOne) {
    add(
      Motif.doubleCheck,
      'Двойной шах с полей ${checks.squares.map((s) => s.name).join(' и ')}.',
    );
  } else if (checks.diff(moved).isNotEmpty) {
    add(
      Motif.discoveredCheck,
      'Открытый шах с поля ${checks.squares.first.name}.',
    );
  }
  if (before.sideAt(move.to) == them &&
      board.attacksTo(move.to, them).isEmpty) {
    add(
      Motif.loose,
      'Ход забирает ${_names[before.roleAt(move.to)]} на ${move.to.name} без ответного взятия.',
    );
  }
  if (next.isGameOver) return result;

  for (final from in board.bySide(us).squares) {
    final piece = board.pieceAt(from)!;
    final attacked = attacks(piece, from, board.occupied) & board.bySide(them);
    final old = moved.has(from)
        ? SquareSet.empty
        : attacks(piece, from, before.occupied) & before.bySide(them);
    final fresh = attacked.diff(old);
    if (fresh.isEmpty) continue;

    // Две цели под ударом одной фигуры. Защищённую цель учитываем,
    // если она дороже атакующей фигуры.
    final targets =
        attacked.squares
            .where((s) => value(s) > value(from) || loose(s))
            .toList()
          ..sort((a, b) => value(b).compareTo(value(a)));
    if (targets.length >= 2 && targets.any(fresh.has)) {
      add(
        Motif.fork,
        'Вилка с поля ${from.name} на ${target(targets.first)} и ${target(targets[1])}.',
      );
    }

    for (final front in fresh.squares) {
      if (front != king && loose(front) && targets.length < 2) {
        add(
          Motif.loose,
          'Ход атакует ${target(front)}. Эта фигура не защищена.',
        );
      }
      if (piece.role != Role.bishop &&
          piece.role != Role.rook &&
          piece.role != Role.queen) {
        continue;
      }
      // Убираем первую цель и ищем вторую на том же луче.
      final behind =
          attacks(
            piece,
            from,
            board.occupied.withoutSquare(front),
          ).diff(attacked) &
          board.bySide(them);
      for (final back in behind.squares) {
        if (value(back) > value(front)) {
          add(
            Motif.pin,
            'Связка. Фигура на ${front.name} прикрывает ${target(back)}.',
          );
        } else if (value(front) > value(back) &&
            (loose(back) || value(back) > value(from))) {
          add(
            Motif.skewer,
            'Сквозной удар. Уход фигуры с ${front.name} откроет атаку на ${target(back)}.',
          );
        }
      }
    }
  }
  return result;
}
