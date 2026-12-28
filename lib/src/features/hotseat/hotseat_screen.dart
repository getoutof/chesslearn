import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, Side, kInitialFEN;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../board/board_view.dart';
import '../game/game.dart';
import '../game/game_clock.dart';
import '../game/game_controller.dart';
import '../game/game_result_text.dart';
import '../openings/opening_label.dart';
import '../review/review_screen.dart';
import '../game/move_history.dart';
import '../settings/settings.dart';
import 'board_orientation.dart';
import 'clock_panel.dart';

/// Игра вдвоём на одном телефоне: обе стороны ходят по очереди.
///
/// Над доской — чей ход или итог партии, под доской — ходы, кнопки
/// отмены, «Сдаться» и «Ничья». Когда партия заканчивается — ходом,
/// сдачей или ничьей по соглашению, — показывается окно результата. Партия живёт в [gameProvider], поэтому после возврата в меню
/// её можно продолжить.
class HotseatScreen extends ConsumerStatefulWidget {
  const HotseatScreen({super.key});

  static const title = 'Игра вдвоём';

  @override
  ConsumerState<HotseatScreen> createState() => _HotseatState();
}

class _HotseatState extends ConsumerState<HotseatScreen> {
  final watch = Stopwatch();
  final elapsed = ValueNotifier(0);
  Timer? timer;
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onInactive: _pause);
  }

  @override
  void dispose() {
    lifecycle.dispose();
    timer?.cancel();
    elapsed.dispose();
    super.dispose();
  }

  void _stop() {
    timer?.cancel();
    watch
      ..stop()
      ..reset();
    elapsed.value = 0;
  }

  void _resume() {
    setState(watch.start);
    // Таймер только обновляет экран. Время хода измеряет секундомер.
    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final game = ref.read(gameProvider);
      final ms = watch.elapsedMilliseconds;
      if (game.clock == null) {
        _stop();
        return;
      }
      final left = game.clock!.left(game.ply, game.turn);
      if (ms >= left) {
        _pause();
        if (ModalRoute.of(context)?.isCurrent == true) {
          _showResult(context, ref);
        }
      } else if ((left - ms + 999) ~/ 1000 !=
          (left - elapsed.value + 999) ~/ 1000) {
        elapsed.value = ms;
      }
    });
  }

  void _pause() {
    if (!watch.isRunning) return;
    final ms = watch.elapsedMilliseconds;
    _stop();
    ref.read(gameProvider.notifier).spend(ms);
  }

  void _newGame(GameClock? clock) {
    _stop();
    ref.read(gameProvider.notifier).start(Game(clock: clock));
    if (clock != null) _resume();
  }

  void _goTo(int ply) {
    _pause();
    if (ply <= ref.read(gameProvider).moves.length) {
      ref.read(gameProvider.notifier).goTo(ply);
    }
  }

  Future<void> _loadFen(BuildContext context, WidgetRef ref) async {
    _pause();
    final fen = await showDialog<String>(
      context: context,
      builder: (context) => const _FenDialog(),
    );
    if (fen == null || !context.mounted) return;
    try {
      ref.read(gameProvider.notifier).start(Game.fromFen(fen.trim()));
    } on Exception {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Некорректный FEN')));
    }
  }

  /// Делает ход и, если он закончил партию, показывает окно результата.
  /// Окно — только после хода: при переходах по истории к концу партии
  /// итог виден над доской.
  Future<void> _play(BuildContext context, WidgetRef ref, Move move) async {
    final game = ref.read(gameProvider);
    if (game.result != null || (game.clock != null && !watch.isRunning)) return;
    final ms = watch.elapsedMilliseconds;
    watch.reset();
    elapsed.value = 0;
    ref.read(gameProvider.notifier).play(move, elapsedMs: ms);
    if (ref.read(gameProvider).result != null) _stop();
    await _showResult(context, ref);
  }

  /// Сдаётся сторона, чей ход, — после подтверждения.
  Future<void> _resign(BuildContext context, WidgetRef ref) async {
    _pause();
    if (ref.read(gameProvider).result != null) return;
    final side = ref.read(gameProvider).turn;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _ResignDialog(side),
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(gameProvider.notifier).resign(side);
    await _showResult(context, ref);
  }

  /// Сторона, чей ход, предлагает ничью; решает соперник.
  Future<void> _offerDraw(BuildContext context, WidgetRef ref) async {
    _pause();
    if (ref.read(gameProvider).result != null) return;
    final side = ref.read(gameProvider).turn;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => _DrawOfferDialog(side),
    );
    if (accepted != true || !context.mounted) return;
    ref.read(gameProvider.notifier).agreeDraw();
    await _showResult(context, ref);
  }

  /// Окно результата, если партия закончилась.
  Future<void> _showResult(BuildContext context, WidgetRef ref) async {
    final clock = ref.read(gameProvider).clock;
    final result = ref.read(gameProvider).result;
    if (result == null) return;
    final action = await showDialog<_ResultAction>(
      context: context,
      builder: (context) => _ResultDialog(result),
    );
    if (!context.mounted) return;
    switch (action) {
      case _ResultAction.newGame:
        _newGame(
          clock == null
              ? null
              : GameClock(clock.initial ~/ 60000, clock.increment),
        );
      case _ResultAction.menu:
        Navigator.of(context).popUntil((route) => route.isFirst);
      case null:
        break;
    }
  }

  Future<void> _share(WidgetRef ref) async {
    final pgn = await ref.read(gameProvider.notifier).pgn();
    await SharePlus.instance.share(
      ShareParams(text: pgn, subject: 'Партия ChessLearn'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final autoRotate = ref.watch(autoRotateProvider);
    final flipped = ref.watch(boardFlippedProvider);
    final screen = Scaffold(
      // Поле FEN находится в диалоге, который сам учитывает клавиатуру.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(HotseatScreen.title),
        actions: [
          IconButton(
            tooltip: 'Перевернуть доску',
            icon: const Icon(Icons.swap_vert),
            onPressed: ref.read(boardFlippedProvider.notifier).toggle,
          ),
          IconButton(
            tooltip: 'Позиция из FEN',
            icon: const Icon(Icons.edit_note),
            onPressed: () => _loadFen(context, ref),
          ),
          IconButton(
            tooltip: 'Начальная позиция',
            icon: const Icon(Icons.restart_alt),
            onPressed: () => _newGame(null),
          ),
          PopupMenuButton<void>(
            onOpened: _pause,
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                checked: autoRotate,
                onTap: ref.read(settingsProvider.notifier).toggleRotation,
                child: const Text('Поворачивать доску после хода'),
              ),
              PopupMenuItem(
                onTap: () => chooseClock(context, _newGame),
                child: const Text('Шахматные часы'),
              ),
              PopupMenuItem(
                onTap: () => _share(ref),
                child: const Text('Поделиться PGN'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.all(game.clock == null ? 16 : 4),
              child: _GameStatus(game),
            ),
            if (game.clock != null)
              ClockPanel(
                game,
                elapsed,
                watch.isRunning,
                watch.isRunning ? _pause : _resume,
              ),
            OpeningLabel(game),
            ValueListenableBuilder<bool>(
              valueListenable: controller.saveFailed,
              builder: (context, failed, _) => failed
                  ? TextButton.icon(
                      onPressed: controller.retrySaving,
                      icon: const Icon(Icons.warning_amber),
                      label: const Text('Не удалось сохранить. Повторить'),
                    )
                  : const SizedBox.shrink(),
            ),
            // Доска — квадрат по меньшей из сторон оставшегося места.
            Flexible(
              child: AspectRatio(
                aspectRatio: 1,
                child: BoardView(
                  position: game.position,
                  lastMove: game.lastMove,
                  orientation: boardOrientation(
                    turn: game.turn,
                    autoRotate: autoRotate,
                    flipped: flipped,
                  ),
                  playerSide:
                      game.outcome == null &&
                          (game.clock == null || watch.isRunning)
                      ? PlayerSide.both
                      : PlayerSide.none,
                  onMove: (move) => _play(context, ref, move),
                ),
              ),
            ),
            const SizedBox(height: 8),
            MoveList(game: game, onGoTo: _goTo),
            HistoryButtons(game: game, onGoTo: _goTo),
            if (game.result != null && game.ply > 0) ReviewButton(game),
            _EndButtons(
              enabled: game.result == null,
              onResign: () => _resign(context, ref),
              onOfferDraw: () => _offerDraw(context, ref),
            ),
          ],
        ),
      ),
    );
    return PopScope(
      onPopInvokedWithResult: (popped, _) {
        if (popped) _pause();
      },
      child: screen,
    );
  }
}

/// Строка над доской: чей ход (и шах) или итог партии.
class _GameStatus extends StatelessWidget {
  const _GameStatus(this.game);

  final Game game;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    final result = game.result;
    if (result != null) {
      return Text('${result.title}. ${result.reason}', style: style);
    }
    final side = game.turn == Side.white ? 'белых' : 'чёрных';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SideMark(game.turn),
        const SizedBox(width: 8),
        Text(game.isCheck ? 'Ход $side — шах!' : 'Ход $side', style: style),
      ],
    );
  }
}

/// Кружок цвета стороны, которая ходит.
class _SideMark extends StatelessWidget {
  const _SideMark(this.side);

  final Side side;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: side == Side.white ? Colors.white : Colors.black,
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
    );
  }
}

/// «Сдаться» и «Ничья». Неактивны, когда партия закончилась.
class _EndButtons extends StatelessWidget {
  const _EndButtons({
    required this.enabled,
    required this.onResign,
    required this.onOfferDraw,
  });

  final bool enabled;
  final VoidCallback onResign;
  final VoidCallback onOfferDraw;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Сдаться'),
          onPressed: enabled ? onResign : null,
        ),
        const SizedBox(width: 16),
        TextButton.icon(
          icon: const Icon(Icons.handshake_outlined),
          label: const Text('Ничья'),
          onPressed: enabled ? onOfferDraw : null,
        ),
      ],
    );
  }
}

/// «Белые» или «Чёрные».
String _sideName(Side side) => side == Side.white ? 'Белые' : 'Чёрные';

/// Подтверждение сдачи, чтобы не сдаться случайным нажатием.
class _ResignDialog extends StatelessWidget {
  const _ResignDialog(this.side);

  final Side side;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${_sideName(side)} сдаются?'),
      content: Text(
        'Партия закончится победой ${side == Side.white ? 'чёрных' : 'белых'}.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Сдаться'),
        ),
      ],
    );
  }
}

/// Предложение ничьи: отвечает соперник. Закрыть окно — отклонить.
class _DrawOfferDialog extends StatelessWidget {
  const _DrawOfferDialog(this.side);

  final Side side;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${_sideName(side)} предлагают ничью'),
      content: Text(
        side == Side.white ? 'Ответ за чёрными.' : 'Ответ за белыми.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Отклонить'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Принять'),
        ),
      ],
    );
  }
}

enum _ResultAction { newGame, menu }

/// Окно результата: итог партии и что делать дальше. Закрыть окно —
/// остаться смотреть финальную позицию.
class _ResultDialog extends StatelessWidget {
  const _ResultDialog(this.result);

  final GameResult result;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(result.title),
      content: Text(result.reason),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('К позиции'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _ResultAction.menu),
          child: const Text('В меню'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ResultAction.newGame),
          child: const Text('Новая партия'),
        ),
      ],
    );
  }
}

class _FenDialog extends StatefulWidget {
  const _FenDialog();

  @override
  State<_FenDialog> createState() => _FenDialogState();
}

class _FenDialogState extends State<_FenDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Позиция из FEN'),
      content: TextField(
        controller: _text,
        autofocus: true,
        decoration: const InputDecoration(hintText: kInitialFEN),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _text.text),
          child: const Text('Показать'),
        ),
      ],
    );
  }
}
