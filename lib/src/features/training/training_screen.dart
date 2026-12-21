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
import 'hints.dart';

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
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onPause: _close,
      onRestart: () => _refresh(always || busy),
    );
  }

  void _close() {
    generation++;
    session?.then((engine) => engine.dispose(), onError: (Object _) {});
    session = null;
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
      hints = [];
      failed = false;
      busy = request && game.result == null;
    });
    if (!busy && session == null) return;
    try {
      final engine = await (session ??= StockfishEngine.start());
      if (id != generation) return;
      await engine.cancel();
      if (id != generation || !busy) return;
      final result = await analyse(
        engine,
        game.position,
      ).timeout(const Duration(seconds: 10));
      if (id != generation) return;
      setState(() {
        busy = false;
        hints = result;
        failed = result.isEmpty;
      });
    } catch (error) {
      if (id != generation) return;
      debugPrint('Ошибка подсказки: $error');
      _close();
      setState(() {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Обучение'),
        actions: [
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
                  FilledButton(
                    onPressed: () {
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
                    for (final (i, hint) in hints.indexed)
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
