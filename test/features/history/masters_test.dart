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
      await repo.installMasters();
      await repo.installMasters();
      final all = await repo.find(const Game().start, limit: 500);
      expect(all.length, 190);
      expect(all.last.game.id, id);
      final games = all.take(189).map((m) => m.game);
      expect(games.map((g) => g.pgn.split('\n\n').last).toSet().length, 189);
      expect(games.every((g) => g.year == 2024 && g.result != '*'), isTrue);
      final entries = await db.select(db.positionEntries).get();
      expect(entries.every((e) => e.ply <= 24), isTrue);
      final position = gameFromPgn('1. e4 c5 *').game.position;
      final hits = await repo.find(position, limit: 500);
      final rows = continuations(hits);
      expect(rows.where((r) => r.san == 'Nf3').length, 14);
      expect(rows.where((r) => r.san == 'c3').length, 1);
      expect(
        await repo.find(const Game().start, mastersOnly: true, limit: null),
        hasLength(189),
      );
    },
  );
}
