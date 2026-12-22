import 'package:chesslearn/src/core/database.dart';
import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/game/game_pgn.dart';
import 'package:chesslearn/src/features/history/history_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

void main() {
  const first = '''[White "Ada"]
[Black "Bob"]
[Date "1985.??.??"]
[Event "Final"]
[Result "1-0"]

1. Nf3 d5 2. g3 1-0''';
  const second = '1. g3 d5 2. Nf3 *';
  final start = const Game().start;
  final target = gameFromPgn(second).game.position;
  late AppDatabase db;
  late HistoryRepository repo;
  setUp(() {
    db = createTestDatabase();
    repo = HistoryRepository(db);
  });

  test('транспозиция находит обе партии с разными счётчиками', () async {
    expect(gameFromPgn(first).game.position.fen, isNot(target.fen));
    await repo.add(first);
    final id = await repo.add(second);
    final matches = await repo.find(target);
    expect(matches.map((m) => m.ply), [3, 3]);
    final game = matches.first.game;
    expect(
      (game.white, game.black, game.event, game.year, game.result, game.pgn),
      ('Ada', 'Bob', 'Final', 1985, '1-0', first),
    );
    final page = await repo.find(target, limit: 1, offset: 1);
    expect(page.single.game.id, id);
    expect(page.single.game.year, isNull);
    expect(await db.select(db.savedGames).get(), isEmpty);
  });

  test('повтор позиции учитывается один раз, с первого полухода', () async {
    await repo.add('1. Nf3 Nf6 2. Ng1 Ng8 *');
    expect((await repo.find(start)).single.ply, 0);
  });

  test('ограничение глубины не обрезает PGN', () async {
    await repo.add(second, maxPly: 2);
    expect(await repo.find(target), isEmpty);
    final match = (await repo.find(gameFromPgn(second).game.undo().position))
        .single;
    expect(match.ply, 2);
    expect(match.game.pgn, second);
  });

  test('права рокировки отличают старт из FEN от начальной позиции', () async {
    final fen = start.fen.replaceFirst('KQkq', '-');
    final pgn = '[SetUp "1"]\n[FEN "$fen"]\n\n1. e4 *';
    await repo.add(pgn);
    expect(await repo.find(start), isEmpty);
    expect((await repo.find(gameFromPgn(pgn).game.start)).single.ply, 0);
  });

  test('ошибка записи индекса откатывает и партию', () async {
    await db.customStatement("""
      CREATE TRIGGER reject_move BEFORE INSERT ON position_entries
      WHEN NEW.ply = 1 BEGIN SELECT RAISE(ABORT, 'test'); END
    """);
    await expectLater(repo.add(first), throwsA(isA<Exception>()));
    expect(await db.select(db.historicalGames).get(), isEmpty);
    expect(await repo.find(start), isEmpty);
  });

  test('миграция со второй версии добавляет поиск, сохраняя данные', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute("""
        CREATE TABLE saved_games (
          id INTEGER PRIMARY KEY AUTOINCREMENT, pgn TEXT NOT NULL,
          headers TEXT NOT NULL, ply INTEGER NOT NULL, move_count INTEGER NOT NULL,
          result TEXT NOT NULL, created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL, revision INTEGER NOT NULL DEFAULT 0
        );
        INSERT INTO saved_games VALUES (1, '1. e4 *', '{}', 1, 1, '*', 1, 1, 4);
        PRAGMA user_version = 2;
      """);
        },
      ),
    );
    addTearDown(old.close);
    final history = HistoryRepository(old);
    await history.add(first);
    expect((await history.find(target)).single.game.pgn, first);
    final saved = await old.select(old.savedGames).getSingle();
    expect((saved.pgn, saved.revision), ('1. e4 *', 4));
  });
}
