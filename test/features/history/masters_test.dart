import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/game/game_pgn.dart';
import 'package:chesslearn/src/features/history/history_repository.dart';
import 'package:chesslearn/src/features/history/masters_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'подборка устанавливается один раз и сохраняет личные импорты',
    () async {
      final db = createTestDatabase();
      final repo = HistoryRepository(db);
      final id = await repo.add('1. h4 *');
      await db.customStatement(
        "INSERT INTO historical_games (id,white,black,event,result,pgn) VALUES (-1000000,'a','b','old','*','*')",
      );
      await db.customStatement(
        "INSERT INTO position_entries VALUES ('old', -1000000, 0)",
      );
      await repo.installMasters();
      await repo.installMasters();
      final all = await repo.find(const Game().start, limit: null);
      expect(all.length, 2736);
      expect(all.last.game.id, id);
      final games = all.take(2735).map((m) => m.game);
      expect(games.map((g) => g.pgn.split('\n\n').last).toSet().length, 2735);
      expect(
        games.every(
          (g) => {2021, 2023, 2024}.contains(g.year) && g.result != '*',
        ),
        isTrue,
      );
      final entries = await db.select(db.positionEntries).get();
      expect(entries.any((e) => e.epd == 'old'), isFalse);
      expect(entries.every((e) => e.ply <= 24), isTrue);
      final position = gameFromPgn('1. e4 c5 *').game.position;
      final hits = await repo.find(position, limit: null);
      final rows = continuations(hits);
      expect(hits, hasLength(434));
      expect(
        games.where((g) => g.event.contains('World Championship Match')),
        hasLength(43),
      );
      expect(
        games.where((g) => g.pgn.contains('Kasparov, Garry')),
        hasLength(17),
      );
      for (final g in games) {
        final game = gameFromPgn(g.pgn, validateImport: true).game;
        final ply = game.moves.length;
        final end = continuations([
          (game: g, ply: ply - 1),
          (game: g, ply: ply),
        ]);
        expect(end.first.san, game.moves.last.san);
        expect(end.last.san, isNull);
      }
      expect(rows.where((r) => r.san == 'Nf3').length, 355);
      expect(rows.where((r) => r.san == 'c3').length, 30);
      expect(
        await repo.find(const Game().start, mastersOnly: true, limit: null),
        hasLength(2735),
      );
    },
  );
}
