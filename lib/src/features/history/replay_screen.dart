import 'package:chessground/chessground.dart' show PlayerSide;
import 'package:flutter/material.dart';

import '../board/board_view.dart';
import '../game/game.dart';
import '../game/move_history.dart';

class ReplayScreen extends StatefulWidget {
  const ReplayScreen({
    super.key,
    required this.title,
    required this.players,
    required this.start,
    this.notes = const {},
  });
  final String title;
  final String players;
  final Game start;
  final Map<int, String> notes;

  @override
  State<ReplayScreen> createState() => _ReplayState();
}

class _ReplayState extends State<ReplayScreen> {
  late Game game = widget.start;
  void goTo(int ply) => setState(() => game = game.goTo(ply));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        if (widget.notes.isNotEmpty)
          PopupMenuButton<int>(
            tooltip: 'Ключевые позиции',
            onSelected: goTo,
            itemBuilder: (_) => [
              for (final ply in widget.notes.keys)
                PopupMenuItem(
                  value: ply,
                  child: Text(
                    '${(ply + 1) ~/ 2}${ply.isOdd ? "." : "…"} ${game.moves[ply - 1].san}',
                  ),
                ),
            ],
          ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Text(
            widget.players,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Expanded(
            child: Center(
              child: BoardView(
                position: game.position,
                lastMove: game.lastMove,
                playerSide: PlayerSide.none,
              ),
            ),
          ),
          if (widget.notes.isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.18,
              ),
              child: SingleChildScrollView(
                key: ValueKey(game.ply),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  widget.notes[game.ply] ??
                      'Выберите ключевую позицию в меню ⋮',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          MoveList(game: game, onGoTo: goTo),
          HistoryButtons(game: game, onGoTo: goTo),
        ],
      ),
    ),
  );
}
