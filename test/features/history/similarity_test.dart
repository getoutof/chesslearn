import 'dart:io';
import 'dart:typed_data';

import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/game/game_pgn.dart';
import 'package:chesslearn/src/features/history/history_repository.dart';
import 'package:chesslearn/src/features/history/similarity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('состав фигур, шах, очередь хода и повтор расстановки', () {
    final query = Game.fromFen('6rk/8/8/8/3P4/8/8/KR6 w - - 0 1').position;
    final bytes = BytesBuilder();
    for (final board in [
      '6rk/8/8/8/3P4/8/8/KR6',
      '6rk/8/8/8/3P4/8/8/KQ6',
      '6rk/8/8/8/3P4/8/8/5KR1',
      '6rk/8/8/8/2P5/8/8/KR6',
      '6rk/8/8/8/8/3P4/8/KR6',
      '6rk/8/8/8/3P4/8/8/K1R5',
      '6rk/8/8/8/3P4/8/8/K1R5',
      '6rk/8/8/8/3P4/8/8/1KR5',
      'r6k/8/8/8/3P4/8/8/KR6',
    ]) {
      bytes.add([0, 1]);
      bytes.add(describePosition(Game.fromFen('$board w - - 0 1').position));
    }
    final archive = ByteData.sublistView(
      Uint8List.fromList(gzip.encode(bytes.takeBytes())),
    );
    final hits = similarPositions((position: query, archive: archive));
    expect(hits.map((h) => h.game), [5, 4, 7, 3]);
    expect(hits.last.files, 1);
    expect(hits[2].kings, 1);
    for (final fen in [
      '6rk/8/8/8/3P4/8/8/KR6 b - - 0 1',
      '8/8/8/8/3P4/8/2k5/KR6 w - - 0 1',
    ]) {
      expect(
        similarPositions((
          position: Game.fromFen(fen).position,
          archive: archive,
        )),
        isEmpty,
      );
    }
  });

  test('после дебюта открывается пример из другой партии за пределами 24 полуходов', () async {
    final repo = HistoryRepository(createTestDatabase());
    await repo.installMasters();
    final position = Game.fromFen(
      'r2r2k1/pb2qp1p/1bn1pp2/1p6/8/PP1N1NP1/1Q2PPBP/R4RK1 w - - 0 18',
    ).position;
    expect(await repo.find(position), isEmpty);
    final rows = await repo.similar(position);
    final best = rows.first.match;
    expect(best.game.white, contains('Sevian'));
    expect(best.ply, 38);
    expect(rows.first.difference.files, 0);
    final boards = <String>{};
    for (final row in rows) {
      final game = gameFromPgn(row.match.game.pgn).game.goTo(row.match.ply);
      expect(game.position.turn, position.turn);
      expect(game.canRedo, isTrue);
      expect(boards.add(game.fen.split(' ').first), isTrue);
    }
  });
}
