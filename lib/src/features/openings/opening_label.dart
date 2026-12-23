import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/position_key.dart';
import '../game/game.dart';
import '../history/classics.dart';
import '../history/classics_screen.dart';
import '../history/masters_screen.dart';
import 'names.dart';
import 'opening_book.dart';

class OpeningLabel extends ConsumerWidget {
  const OpeningLabel(this.game, {super.key});
  final Game game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opening = _opening(context, ref);
    final moment = ref
        .watch(classicsProvider)
        .value
        ?.index[positionKey(game.position)];
    if (moment == null) return opening;
    final c = moment.classic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        opening,
        TextButton.icon(
          icon: const Icon(Icons.history_edu),
          label: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialog) => AlertDialog(
              scrollable: true,
              title: Text(c.title),
              content: Text(
                '${c.players} · ${c.place}\n\n${c.notes[moment.ply]}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialog),
                  child: const Text('Закрыть'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialog);
                    openClassic(context, moment);
                  },
                  child: const Text('Смотреть партию'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _opening(BuildContext context, WidgetRef ref) {
    final match = ref.watch(openingBookProvider).value?.find(game);
    if (match == null) return MastersButton(game.position);
    final opening = match.opening;
    final exact = match.ply == game.ply;
    final name = openingName(opening.name);
    final label = '${opening.code} · $name';
    final details = [name, if (name != opening.name) opening.name].join('\n');
    return InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Дебют ECO ${opening.code}'),
          content: Text(
            exact
                ? details
                : '$details\n\nТекущей позиции нет в базе. Показан последний распознанный дебют партии.',
          ),
          actions: [
            MastersButton(game.position),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Text(
          exact ? label : 'Дебют партии: $label',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
