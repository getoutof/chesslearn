import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart';

/// У каждой партии два байта длины, затем запись перед каждым полуходом.
/// 8 байт на состав фигур и шах, 2 на королей, по полбайта на поле.
const _stride = 42;

Uint8List describePosition(Position position) {
  final bytes = Uint8List(_stride);
  var material = position.isCheck ? 1 << 48 : 0;
  for (final (square, piece) in position.board.pieces) {
    final code = piece.role.index * 2 + piece.color.index;
    material += 1 << (code * 4);
    if (piece.role == Role.king) bytes[8 + piece.color.index] = square;
    bytes[10 + square ~/ 2] |= (code + 1) << (square.isOdd ? 4 : 0);
  }
  ByteData.sublistView(bytes).setUint64(0, material);
  return bytes;
}

typedef Analogue = ({
  int game,
  int ply,
  int pawns,
  int files,
  int kings,
  int pieces,
});

int _distance(int a, int b) =>
    max(((a & 7) - (b & 7)).abs(), ((a >> 3) - (b >> 3)).abs());
int _score(Analogue a) => 2 * a.pawns + 4 * a.files + 2 * a.kings + a.pieces;

List<Analogue> similarPositions(({Position position, ByteData archive}) input) {
  final target = input.position;
  if (target.isGameOver) return [];
  final query = describePosition(target);
  final material = ByteData.sublistView(query).getUint64(0);
  final raw = gzip.decode(Uint8List.sublistView(input.archive));
  final data = ByteData.sublistView(
    raw is Uint8List ? raw : Uint8List.fromList(raw),
  );
  final squares = target.board.occupied.squares.toList();
  final found = <Analogue>[];
  final boards = <(int, int, int, int)>{};
  final counts = List<int>.filled(16, 0);
  for (final (sq, piece) in target.board.pieces) {
    if (piece.role == Role.pawn) counts[piece.color.index * 8 + sq % 8]++;
  }
  final remaining = List<int>.filled(16, 0);
  var offset = 0;
  for (var game = 0; offset < data.lengthInBytes; game++) {
    final length = data.getUint16(offset);
    offset += 2;
    Analogue? best;
    for (var ply = target.turn == Side.white ? 0 : 1; ply < length; ply += 2) {
      final base = offset + ply * _stride;
      if (data.getUint64(base) != material) continue;
      final kings =
          _distance(query[8], data.getUint8(base + 8)) +
          _distance(query[9], data.getUint8(base + 9));
      if (kings > 2) continue;
      var pawns = 0, pieces = 0;
      for (final square in squares) {
        final i = 10 + square ~/ 2;
        final shift = square.isOdd ? 4 : 0;
        final code = (query[i] >> shift) & 15;
        if (code == ((data.getUint8(base + i) >> shift) & 15)) continue;
        final role = Role.values[(code - 1) ~/ 2];
        if (role == Role.pawn) {
          pawns++;
        } else if (role != Role.king) {
          pieces++;
        }
      }
      // Если в партии есть сама расстановка, не подменяем её соседним ходом.
      if (pawns + kings + pieces == 0) {
        best = null;
        break;
      }
      // Считаем пешки по вертикалям для каждого цвета отдельно.
      // Две сдвоенные пешки на одной линии учитываются обе.
      remaining.setAll(0, counts);
      var files = 0;
      for (var sq = 0; sq < 64; sq++) {
        final code =
            (data.getUint8(base + 10 + sq ~/ 2) >> (sq.isOdd ? 4 : 0)) & 15;
        if (code == 1 || code == 2) {
          if (--remaining[(code - 1) * 8 + sq % 8] < 0) files++;
        }
      }
      final candidate = (
        files: files,
        game: game,
        ply: ply,
        pawns: pawns,
        kings: kings,
        pieces: pieces,
      );
      if (pawns > 6 || files > 2 || _score(candidate) > 22) continue;
      if (best == null || _score(candidate) < _score(best)) best = candidate;
    }
    if (best != null) {
      // Одну расстановку из разных партий достаточно показать один раз.
      final start = offset + best.ply * _stride + 10;
      final board = (
        data.getUint64(start),
        data.getUint64(start + 8),
        data.getUint64(start + 16),
        data.getUint64(start + 24),
      );
      if (boards.add(board)) found.add(best);
    }
    offset += length * _stride;
  }
  found.sort((a, b) {
    final order = _score(a).compareTo(_score(b));
    return order == 0 ? a.game.compareTo(b.game) : order;
  });
  return found.take(10).toList();
}
