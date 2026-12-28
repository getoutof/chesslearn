import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/game/game_clock.dart';
import 'package:chesslearn/src/features/game/game_pgn.dart';
import 'package:chesslearn/src/features/saved_games/saved_games_repository.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

void main() {
  final e4 = Move.parse('e2e4')!;
  test('Пауза, добавление, отмена и новая ветка', () {
    final start = Game(clock: GameClock(10, 5)).spend(300);
    final white = start.play(e4, elapsedMs: 2000);
    final black = white.play(Move.parse('e7e5')!, elapsedMs: 8000);
    expect(black.clock!.left(2, Side.white), 602700);
    expect(black.clock!.left(2, Side.black), 597000);
    expect(black.undo().clock!.left(1, Side.black), 600000);
    final branch = black.goTo(0).play(Move.parse('d2d4')!, elapsedMs: 1000);
    expect(branch.clock!.left(1, Side.white), 603700);
    expect(branch.clock!.left(1, Side.black), 600000);
  });
  test('Ход на границе времени не засчитывается даже с добавлением', () {
    final game = Game(clock: GameClock(1, 5)).play(e4, elapsedMs: 60000);
    expect(game.ply, 0);
    expect(game.outcome?.winner, Side.black);
    expect(gameFromPgn(gameToPgn(game)).game.result?.end, GameEnd.timeout);
  });
  test('Против одинокого короля просрочка даёт ничью', () {
    final game = Game.fromFen('7k/8/8/8/8/8/P7/K7 w - - 0 1')
        .withClock(GameClock(5, 0))
        .spend(300001);
    expect(game.outcome, Outcome.draw);
  });
  test('В базе сохраняются оба времени и результат по времени', () async {
    final repo = SavedGamesRepository(createTestDatabase());
    final game = Game(clock: GameClock(5, 0))
        .play(e4, elapsedMs: 1234)
        .spend(4321);
    final id = await repo.create(game);
    final restored = await repo.load(id);
    expect(restored.clock!.left(1, Side.white), 298766);
    expect(restored.clock!.left(1, Side.black), 295679);
    await repo.update(id, restored.spend(295679));
    final end = await repo.load(id);
    expect(end.result?.end, GameEnd.timeout);
    expect(end.outcome?.winner, Side.white);
    expect(end.clock!.left(1, Side.black), 0);
  });
}
