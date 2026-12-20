import 'package:chesslearn/src/features/engine/stockfish_engine.dart';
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
