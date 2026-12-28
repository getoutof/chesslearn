import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/material.dart';

import '../game/game.dart';
import '../game/game_clock.dart';

/// Выбор контроля всегда начинает отдельную партию.
Future<void> chooseClock(
  BuildContext context,
  ValueChanged<GameClock?> start,
) async {
  var mode = '5+0';
  var minutes = 10;
  var increment = 5;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        scrollable: true,
        title: const Text('Новая партия'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Минуты на партию + секунды за ход'),
            Wrap(
              spacing: 8,
              children: [
                for (final option in ['Без часов', '5+0', '10+5', 'Свой'])
                  ChoiceChip(
                    label: Text(option),
                    selected: mode == option,
                    onSelected: (_) => update(() => mode = option),
                  ),
              ],
            ),
            if (mode == 'Свой') ...[
              Text('Минуты: $minutes'),
              Slider(
                min: 1,
                max: 120,
                divisions: 119,
                value: minutes.toDouble(),
                onChanged: (v) => update(() => minutes = v.round()),
              ),
              Text('Добавление: $increment с'),
              Slider(
                max: 60,
                divisions: 60,
                value: increment.toDouble(),
                onChanged: (v) => update(() => increment = v.round()),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Начать партию'),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true || !context.mounted) return;
  start(switch (mode) {
    'Без часов' => null,
    '5+0' => GameClock(5, 0),
    '10+5' => GameClock(10, 5),
    _ => GameClock(minutes, increment),
  });
}

class ClockPanel extends StatelessWidget {
  const ClockPanel(
    this.game,
    this.elapsed,
    this.running,
    this.toggle, {
    super.key,
  });
  final Game game;
  final ValueNotifier<int> elapsed;
  final bool running;
  final VoidCallback toggle;

  Widget _time(BuildContext context, Side side, int ms) {
    final active = game.turn == side && game.result == null;
    final left = game.clock!.left(game.ply, side) - (active ? ms : 0);
    final seconds = (left + 999) ~/ 1000;
    final text =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: active
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${side == Side.white ? "Белые" : "Чёрные"} $text',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: active && seconds <= 10 ? colors.error : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: elapsed,
    builder: (context, ms, _) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          _time(context, Side.white, ms),
          IconButton(
            tooltip: running ? 'Пауза' : 'Продолжить',
            onPressed: game.result == null ? toggle : null,
            icon: Icon(running ? Icons.pause : Icons.play_arrow),
          ),
          _time(context, Side.black, ms),
        ],
      ),
    ),
  );
}
