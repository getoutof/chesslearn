import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/engine/stockfish_engine.dart';
import 'package:chesslearn/src/features/training/hints.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> checkEngine() async {
  final engine = await StockfishEngine.start();
  try {
    await expectLater(StockfishEngine.start(), throwsStateError);
    final second = engine.info.firstWhere((info) => info.rank == 2);
    final pending = engine.search(Chess.initial, depth: 40, multiPv: 2);
    expect(() => engine.search(Chess.initial, depth: 2), throwsStateError);
    final line = await second.timeout(const Duration(seconds: 15));
    expect(Chess.initial.isLegal(line.moves.first), isTrue);
    await engine.cancel();
    expect(await pending, isNull);

    final black = Chess.initial.play(Move.parse('e2e4')!);
    final reply = await engine.search(
      black,
      moveTime: const Duration(milliseconds: 150),
    );
    expect(black.isLegal(reply!.move!), isTrue);
    final mate = Chess.fromSetup(
      Setup.parseFen('7k/6Q1/6K1/8/8/8/8/8 b - - 0 1'),
    );
    expect((await engine.search(mate, depth: 1))!.move, isNull);
    final forced = Chess.fromSetup(
      Setup.parseFen('7k/8/5K2/8/8/8/8/7R b - - 0 1'),
    );
    expect((await analyse(engine, forced)).single.move, Move.parse('h8g8'));
    final winning = Chess.fromSetup(
      Setup.parseFen('7k/8/5KQ1/8/8/8/8/8 w - - 0 1'),
    );
    expect((await analyse(engine, winning)).first.score, 'Мат в 1');
    await _levels(engine);
    await _playToEnd(engine);
  } finally {
    await engine.dispose();
  }
  final restarted = await StockfishEngine.start();
  try {
    final result = await restarted.search(Chess.initial, depth: 3);
    expect(Chess.initial.isLegal(result!.move!), isTrue);
  } finally {
    await restarted.dispose();
  }
}

Future<Move> _move(StockfishEngine engine, Game game, int skill) async {
  final move = await engine
      .playAtLevel(game.position, skill)
      .timeout(const Duration(seconds: 10));
  expect(move, isNotNull, reason: 'Уровень $skill, позиция ${game.fen}');
  expect(game.isLegal(move!), isTrue, reason: 'Уровень $skill, ход $move');
  return move;
}

Future<void> _levels(StockfishEngine engine) async {
  final times = <int>[];
  for (var skill = 0; skill <= 20; skill++) {
    final timer = Stopwatch()..start();
    await _move(engine, const Game(), skill);
    times.add(timer.elapsedMilliseconds);
  }
  // Нагрузка эмулятора меняется. Сравниваем медианы крайних групп,
  // чтобы отдельная пауза планировщика не ломала проверку.
  int median(int offset) => (times.sublist(offset, offset + 5)..sort())[2];
  expect(median(0), lessThan(median(16)), reason: 'Время в мс: $times');
}

Future<void> _playToEnd(StockfishEngine engine) async {
  var game = const Game();
  // Обе стороны играют на быстром уровне. Ограничиваем зависший сценарий,
  // не привязываясь к конкретному дебюту или победителю.
  while (game.result == null && game.ply < 600) {
    game = game.play(await _move(engine, game, 0));
  }
  expect(game.result, isNotNull, reason: 'Партия не завершена: ${game.fen}');
}
