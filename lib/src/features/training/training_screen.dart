import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board/board_view.dart';
import '../engine/stockfish_engine.dart';
import '../game/game.dart';
import '../game/game_controller.dart';
import '../game/game_result_text.dart';
import '../review/review_screen.dart';
import '../game/move_history.dart';
import 'explanation_dialog.dart';
import 'explanations.dart';
import 'hints.dart';
import 'quality.dart';

final trainingProvider = NotifierProvider<GameController, Game>(
  GameController.new,
);

const _colors = [Color(0xff008657), Color(0xff2869db), Color(0xffcf4b00)];

class TrainingScreen extends ConsumerStatefulWidget {
  const TrainingScreen({super.key});

  @override
  ConsumerState<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends ConsumerState<TrainingScreen> {
  Future<StockfishEngine>? session;
  List<Hint> hints = [];
  bool always = false;
  bool busy = false;
  bool failed = false;
  int generation = 0;
  Review review = Review();
  final explanations = Explanations();
  bool reviewFailed = false;

  Widget? _marker(GameMove move) {
    final mark = review.marks[move];
    if (mark == null) return null;
    final (icon, color) = switch (mark) {
      Quality.best => (Icons.star, Colors.green),
      Quality.excellent => (Icons.check_circle, Colors.teal),
      Quality.inaccuracy => (Icons.help, Colors.amber.shade900),
      Quality.mistake => (Icons.warning, Colors.deepOrange),
      Quality.blunder => (Icons.cancel, Colors.red),
    };
    return Tooltip(
      message: mark.label,
      child: Icon(icon, size: 18, color: color),
    );
  }

  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    if (ref.read(trainingProvider).ply > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh(false);
      });
    }
    lifecycle = AppLifecycleListener(
      onPause: _close,
      onRestart: () {
        if (ModalRoute.of(context)?.isCurrent == true) _refresh(always || busy);
      },
    );
  }

  Future<void> _close() async {
    generation++;
    final previous = session;
    session = null;
    await previous?.then<void>(
      (engine) => engine.dispose(),
      onError: (Object _) {},
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    _close();
    super.dispose();
  }

  Future<void> _refresh(bool request) async {
    final game = ref.read(trainingProvider);
    final id = ++generation;
    setState(() {
      reviewFailed = false;
      hints = [];
      failed = false;
      busy = request && game.result == null;
    });
    if (!busy && game.ply == 0 && session == null) return;
    try {
      final engine = await (session ??= StockfishEngine.start());
      if (id != generation) return;
      await engine.cancel();
      if (id != generation) return;
      if (busy) {
        final result = await analyse(
          engine,
          game.position,
        ).timeout(const Duration(seconds: 10));
        if (id != generation) return;
        if (result.isNotEmpty) {
          review.remember(
            game.position,
            result.first.move,
            result.first.evaluation,
          );
        }
        setState(() {
          busy = false;
          hints = result;
          failed = result.isEmpty;
        });
      }
      await review.update(engine, game, () => id == generation);
      if (id == generation) setState(() {});
    } catch (error) {
      if (id != generation) return;
      debugPrint('Ошибка анализа: $error');
      unawaited(_close());
      setState(() {
        reviewFailed = true;
        failed = busy;
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(trainingProvider);
    final controller = ref.read(trainingProvider.notifier);
    final result = game.result;
    final mark = game.ply == 0 ? null : review.marks[game.moves[game.ply - 1]];
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Обучение'),
            if (game.ply > 0)
              Text(
                mark?.label ?? (reviewFailed ? 'Нет оценки' : 'Оценка хода…'),
                style: Theme.of(context).textTheme.labelMedium,
              ),
          ],
        ),
        actions: [
          if (hints.isNotEmpty)
            IconButton(
              tooltip: 'Почему этот ход?',
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () {
                final input = Explanation(hints, game.turn == Side.white);
                showDialog<void>(
                  context: context,
                  builder: (_) => ExplanationDialog(explanations, input),
                );
              },
            ),
          IconButton(
            tooltip: 'Отменить ход',
            icon: const Icon(Icons.undo),
            onPressed: !game.canUndo
                ? null
                : () {
                    controller.undo();
                    _refresh(always);
                  },
          ),
        ],
      ),
      bottomNavigationBar: game.moves.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: MoveList(
                game: game,
                marker: _marker,
                onGoTo: (ply) {
                  controller.goTo(ply);
                  _refresh(always);
                },
              ),
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final board = Center(
              child: BoardView(
                position: game.position,
                lastMove: game.lastMove,
                playerSide: result == null ? PlayerSide.both : PlayerSide.none,
                arrows: {
                  for (final (i, hint) in hints.indexed)
                    Arrow(
                      color: _colors[i],
                      orig: hint.move.from,
                      dest: hint.move.to,
                      scale: 0.85,
                    ),
                },
                onMove: (move) {
                  controller.play(move);
                  _refresh(always);
                },
              ),
            );
            final panel = ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                if (result != null) ...[
                  Text('${result.title} · ${result.reason}'),
                  if (game.ply > 0) ReviewButton(game, prepare: _close),
                  FilledButton(
                    onPressed: () {
                      review = Review();
                      controller.start();
                      _refresh(always);
                    },
                    child: const Text('Новая партия'),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          game.turn == Side.white ? 'Ход белых' : 'Ход чёрных',
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: busy ? null : () => _refresh(true),
                        icon: const Icon(Icons.lightbulb_outline),
                        label: Text(busy ? 'Расчёт…' : 'Подсказка'),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text('Показывать всегда'),
                    value: always,
                    onChanged: (value) {
                      always = value;
                      _refresh(value);
                    },
                  ),
                  if (failed)
                    const Text(
                      'Не удалось получить подсказку. Попробуйте ещё раз.',
                    ),
                  if (hints.isNotEmpty) ...[
                    Text(
                      'Оценка для ${game.turn == Side.white ? 'белых' : 'чёрных'}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    for (final (i, hint) in hints.indexed) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: _colors[i],
                              foregroundColor: Colors.white,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              hint.san.first,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(hint.san.skip(1).join(' '))),
                            Text(hint.score),
                          ],
                        ),
                      ),
                      if (hint.motifs.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 28, bottom: 6),
                          child: Text(
                            hint.motifs.map((m) => m.text).join(' '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ] else if (!busy && !failed)
                    const Text(
                      'Сделайте ход или запросите подсказку для текущей позиции.',
                    ),
                ],
              ],
            );
            if (size.maxWidth > size.maxHeight) {
              return Row(
                children: [
                  Expanded(child: board),
                  Expanded(child: panel),
                ],
              );
            }
            return Column(
              children: [
                Expanded(flex: 3, child: board),
                Expanded(flex: 2, child: panel),
              ],
            );
          },
        ),
      ),
    );
  }
}
