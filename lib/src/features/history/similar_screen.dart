import 'package:dartchess/dartchess.dart' show Position;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_pgn.dart';
import 'history_repository.dart';
import 'replay_screen.dart';
import 'similarity.dart';

final _similar = FutureProvider.autoDispose
    .family<List<({HistoricalMatch match, Analogue difference})>, Position>(
      (ref, position) => ref.watch(historyRepositoryProvider).similar(position),
    );

/// Открывается из уже загруженной подборки мастеров.
class SimilarScreen extends ConsumerWidget {
  const SimilarScreen(this.position, {super.key});
  final Position position;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Похожие позиции')),
    body: SafeArea(
      child: ref
          .watch(_similar(position))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: TextButton(
                onPressed: () => ref.invalidate(_similar(position)),
                child: const Text('Поиск не удался. Повторить'),
              ),
            ),
            data: (rows) => ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Тот же состав фигур и очередь хода. Сравните планы сторон — тактика может отличаться.',
                  ),
                ),
                if (rows.isEmpty)
                  const Center(child: Text('Близких позиций нет')),
                for (final row in rows) _Example(row.match, row.difference),
              ],
            ),
          ),
    ),
  );
}

class _Example extends StatelessWidget {
  const _Example(this.match, this.diff);
  final HistoricalMatch match;
  final Analogue diff;

  @override
  Widget build(BuildContext context) {
    final g = match.game;
    final description = [
      if (diff.pawns == 0)
        'Пешки на тех же полях'
      else if (diff.files == 0)
        'Те же пешечные вертикали'
      else
        'Пешек на других полях: ${diff.pawns}',
      if (diff.kings == 0)
        'короли на месте'
      else
        'смещение королей: ${diff.kings}',
    ];
    return ListTile(
      title: Text(
        '${g.white.split(",").first} — ${g.black.split(",").first}, ${g.year}',
      ),
      subtitle: Text('Ход ${match.ply ~/ 2 + 1} · ${description.join(", ")}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ReplayScreen(
            title: g.event,
            players: '${g.white} — ${g.black}',
            start: gameFromPgn(g.pgn).game.goTo(match.ply),
          ),
        ),
      ),
    );
  }
}
