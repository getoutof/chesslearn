import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:flutter/material.dart';

import '../board/board_view.dart';
import '../engine/stockfish_engine.dart';
import '../game/game.dart';
import '../training/quality.dart';
import '../training/tactics.dart';

class ReviewButton extends StatelessWidget {
  const ReviewButton(this.game, {super.key, this.prepare});

  final Game game;
  final Future<void> Function()? prepare;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.insights),
    label: const Text('Разбор партии'),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _ReviewScreen(game, prepare)),
    ),
  );
}

class _ReviewScreen extends StatefulWidget {
  const _ReviewScreen(this.game, this.prepare);
  final Game game;
  final Future<void> Function()? prepare;

  @override
  State<_ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<_ReviewScreen> {
  final review = Review();
  List<double> values = [];
  int done = 0;
  bool failed = false;
  StockfishEngine? engine;
  Game get game => widget.game;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    unawaited(engine?.dispose());
    super.dispose();
  }

  Future<void> _run() async {
    try {
      await widget.prepare?.call();
      if (!mounted) return;
      final fish = engine = await StockfishEngine.start();
      if (!mounted) return;
      values = await review.fullGame(
        fish,
        game,
        () => mounted,
        (ply) => setState(() => done = ply),
      );
    } catch (error) {
      debugPrint('Ошибка разбора: $error');
      failed = true;
    } finally {
      await engine?.dispose();
      engine = null;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = game.moves.take(game.ply).indexed.where((pair) {
      final mark = review.marks[pair.$2];
      return mark != null && mark != Quality.best && mark != Quality.excellent;
    });
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Разбор партии')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (failed) ...[
              const Text('Не удалось завершить разбор.'),
              TextButton(
                onPressed: () {
                  setState(() => failed = false);
                  _run();
                },
                child: const Text('Повторить'),
              ),
            ] else if (values.isEmpty) ...[
              Text('Анализ ходов: $done из ${game.ply}'),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: done / game.ply),
            ] else ...[
              Text('Шансы белых на победу', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(
                    height: 130,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('100%'), Text('50%'), Text('0%')],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomPaint(
                      size: const Size.fromHeight(118),
                      painter: _Chart(values, theme.colorScheme.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                errors.isEmpty ? 'Ошибок не найдено' : 'Найдите ход сильнее',
                style: theme.textTheme.titleMedium,
              ),
              for (final (index, move) in errors)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${game.goTo(index).position.fullmoves}${game.goTo(index).turn == Side.white ? '.' : '…'} ${move.san}',
                  ),
                  subtitle: Text(review.marks[move]!.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final node = game.goTo(index);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _Practice(node, review.evaluationAt(node.position)),
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chart extends CustomPainter {
  const _Chart(this.values, this.color);
  final List<double> values;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = color.withAlpha(70);
    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = fraction * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    final path = Path();
    for (final (i, value) in values.indexed) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * (1 - value);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      pen
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_Chart old) => old.values != values || old.color != color;
}

class _Practice extends StatefulWidget {
  const _Practice(this.game, this.evaluation);
  final Game game;
  final Evaluation evaluation;
  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  bool reveal = false;
  bool solved = false;
  int tries = 0;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final best = widget.evaluation.best;
    final motifs = reveal
        ? tactics(game.position, best, widget.evaluation.score)
        : <Tactic>[];
    final san = game.position.makeSan(game.position.normalizeMove(best)).$2;
    return Scaffold(
      appBar: AppBar(title: const Text('Найдите ход сильнее')),
      body: SafeArea(
        child: Column(
          children: [
            Text(game.turn == Side.white ? 'Ход белых' : 'Ход чёрных'),
            Expanded(
              child: Center(
                child: BoardView(
                  key: ValueKey(tries),
                  position: game.position,
                  orientation: game.turn,
                  playerSide: reveal ? PlayerSide.none : PlayerSide.both,
                  arrows: {
                    if (reveal)
                      Arrow(
                        color: const Color(0xff008657),
                        orig: best.from,
                        dest: best.to,
                      ),
                  },
                  onMove: (move) => setState(() {
                    tries++;
                    solved =
                        move is NormalMove &&
                        game.position.normalizeMove(move) ==
                            game.position.normalizeMove(best);
                    reveal = solved;
                  }),
                ),
              ),
            ),
            if (reveal) ...[
              Text('${solved ? "Верно!" : "Лучший ход:"} $san'),
              if (motifs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    motifs.map((m) => m.text).join(' '),
                    textAlign: TextAlign.center,
                  ),
                ),
            ] else if (tries > 0)
              const Text('Есть ход сильнее. Попробуйте ещё раз.'),
            TextButton(
              onPressed: () => setState(() {
                if (reveal) {
                  tries = 0;
                  solved = false;
                }
                reveal = !reveal;
              }),
              child: Text(reveal ? 'Повторить' : 'Показать лучший ход'),
            ),
          ],
        ),
      ),
    );
  }
}
