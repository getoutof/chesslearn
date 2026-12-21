import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side, Move;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board/board_view.dart';
import '../engine/stockfish_engine.dart';
import '../game/game.dart';
import '../game/game_controller.dart';
import '../game/game_result_text.dart';
import '../review/review_screen.dart';
import 'beginner.dart';

/// Собственная партия, чтобы не сбрасывать доску режима «Игра вдвоём».
final computerGameProvider = NotifierProvider<GameController, Game>(
  GameController.new,
);

class ComputerScreen extends ConsumerStatefulWidget {
  const ComputerScreen({super.key});

  @override
  ConsumerState<ComputerScreen> createState() => _ComputerScreenState();
}

class _ComputerScreenState extends ConsumerState<ComputerScreen> {
  Side side = Side.white;
  int skill = 5;
  bool beginner = false;
  bool playing = false;
  bool failed = false;
  int generation = 0;
  late final AppLifecycleListener lifecycle;

  // При быстром повторном входе ждём завершения предыдущего изолята.
  static Future<void> closing = Future.value();
  Future<StockfishEngine>? session;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onPause: _stop, onRestart: _reply);
  }

  void _stop() {
    generation++;
    final previous = session;
    session = null;
    if (previous != null) {
      closing = previous.then(
        (engine) => engine.dispose(),
        onError: (Object _) {},
      );
    }
  }

  @override
  void dispose() {
    lifecycle.dispose();
    _stop();
    super.dispose();
  }

  GameController get controller => ref.read(computerGameProvider.notifier);

  Future<void> _reply() async {
    if (!playing) return;
    final game = ref.read(computerGameProvider);
    if (game.result != null || game.turn == side) return;
    final id = ++generation;
    if (failed) setState(() => failed = false);
    try {
      final engine = await (session ??= closing.then(
        (_) => StockfishEngine.start(),
      ));
      if (!mounted || id != generation) return;
      final search = beginner
          ? beginnerMove(engine, game.position)
          : engine.playAtLevel(game.position, skill);
      final move = await search.timeout(const Duration(seconds: 10));
      if (!mounted || id != generation) return;
      if (move == null || !game.isLegal(move)) {
        throw StateError('Некорректный ход');
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted || id != generation) return;
      controller.play(move);
    } catch (error) {
      if (!mounted || id != generation) return;
      debugPrint('Ошибка расчёта Stockfish: $error');
      _stop();
      setState(() => failed = true);
    }
  }

  void _play(Move move) {
    final game = ref.read(computerGameProvider);
    if (game.turn != side || !game.isLegal(move)) return;
    controller.play(move);
    _reply();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(computerGameProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Игра с компьютером')),
      body: SafeArea(child: playing ? _board(game) : _settings(context)),
    );
  }

  Widget _settings(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Ваш цвет', style: theme.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<Side>(
          segments: const [
            ButtonSegment(value: Side.white, label: Text('Белые')),
            ButtonSegment(value: Side.black, label: Text('Чёрные')),
          ],
          selected: {side},
          onSelectionChanged: (value) => setState(() => side = value.single),
        ),
        const SizedBox(height: 32),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Для новичков'),
          value: beginner,
          onChanged: (value) => setState(() => beginner = value),
        ),
        if (beginner)
          const Text('Компьютер просчитывает меньше ходов и иногда ошибается.')
        else ...[
          Text('Уровень сложности: $skill', style: theme.titleMedium),
          Slider(
            value: skill.toDouble(),
            max: 20,
            divisions: 20,
            onChanged: (value) => setState(() => skill = value.round()),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('0 · Легче'), Text('20 · Сложнее')],
          ),
        ],
        const SizedBox(height: 32),
        FilledButton(
          onPressed: () {
            controller.start();
            setState(() {
              playing = true;
              failed = false;
            });
            _reply();
          },
          child: const Text('Начать партию'),
        ),
      ],
    );
  }

  Widget _board(Game game) {
    final result = game.result;
    final human = game.turn == side && result == null;
    return Column(
      children: [
        Text(
          beginner ? 'Stockfish · для новичков' : 'Stockfish · уровень $skill',
        ),
        const SizedBox(height: 8),
        Text(
          result != null
              ? '${result.title} · ${result.reason}'
              : failed
              ? 'Не удалось получить ход'
              : human
              ? 'Ваш ход'
              : 'Компьютер думает…',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Expanded(
          child: Center(
            child: BoardView(
              position: game.position,
              lastMove: game.lastMove,
              orientation: side,
              playerSide: !human
                  ? PlayerSide.none
                  : side == Side.white
                  ? PlayerSide.white
                  : PlayerSide.black,
              onMove: _play,
            ),
          ),
        ),
        if (result != null && game.ply > 0)
          ReviewButton(
            game,
            prepare: () {
              _stop();
              return closing;
            },
          ),
        if (failed && result == null)
          TextButton(onPressed: _reply, child: const Text('Повторить')),
        if (result == null)
          TextButton(
            onPressed: () {
              _stop();
              controller.resign(side);
            },
            child: const Text('Сдаться'),
          )
        else
          FilledButton(
            onPressed: () {
              _stop();
              setState(() => playing = false);
            },
            child: const Text('Новая партия'),
          ),
      ],
    );
  }
}
