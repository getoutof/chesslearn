import 'package:dartchess/dartchess.dart' show Position;
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_pgn.dart';
import 'history_repository.dart';
import 'replay_screen.dart';
import 'similar_screen.dart';

typedef Continuation = ({HistoricalMatch match, String? san});

/// В подборке только проверенные однострочные главные линии без вариантов.
/// Для статистики достаточно прочитать запись до следующего хода.
String? _nextMove(HistoricalMatch match) {
  final pgn = match.game.pgn;
  var ply = 0;
  for (final token in pgn.substring(pgn.indexOf('\n\n') + 2).split(' ')) {
    if (token.endsWith('.')) continue;
    if (token == match.game.result) return null;
    if (ply++ == match.ply) return token;
  }
  return null;
}

List<Continuation> continuations(List<HistoricalMatch> matches) => [
  for (final m in matches) (match: m, san: _nextMove(m)),
];

final _masters = FutureProvider.autoDispose
    .family<List<Continuation>, Position>((ref, position) async {
      final repo = ref.watch(historyRepositoryProvider);
      await repo.installMasters();
      final matches = await repo.find(position, mastersOnly: true, limit: null);
      return compute(continuations, matches);
    });

class MastersButton extends StatelessWidget {
  const MastersButton(this.position, {super.key});
  final Position position;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _MastersScreen(position)),
    ),
    child: const Text('Партии мастеров'),
  );
}

class _MastersScreen extends ConsumerWidget {
  const _MastersScreen(this.position);
  final Position position;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Партии мастеров')),
    body: SafeArea(
      child: ref
          .watch(_masters(position))
          .when(
            loading: () => const Center(child: Text('Подготовка подборки…')),
            error: (_, _) => Center(
              child: TextButton(
                onPressed: () => ref.invalidate(_masters(position)),
                child: const Text('Не удалось загрузить. Повторить'),
              ),
            ),
            data: (rows) {
              final counts = <String, int>{};
              for (final row in rows) {
                final move = row.san ?? 'Конец партии';
                counts[move] = (counts[move] ?? 0) + 1;
              }
              final sorted = counts.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              return ListView.builder(
                itemCount: rows.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows.isEmpty
                                ? 'Совпадений нет'
                                : 'Так играли · ${rows.length}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Text('2021, 2023, 2024 · первые 12 ходов'),
                          TextButton.icon(
                            icon: const Icon(Icons.compare_arrows),
                            label: const Text('Похожие позиции'),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => SimilarScreen(position),
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final e in sorted)
                                Chip(label: Text('${e.key} · ${e.value}')),
                            ],
                          ),
                        ],
                      ),
                    );
                  }
                  final row = rows[i - 1];
                  final g = row.match.game;
                  return ListTile(
                    title: Text(
                      '${g.white.split(",").first} — ${g.black.split(",").first}, ${g.year}',
                    ),
                    subtitle: Text(
                      '${row.san ?? "Конец партии"} · ${g.result}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ReplayScreen(
                          title: '${g.event} · ${g.result}',
                          players: '${g.white} — ${g.black}',
                          start: gameFromPgn(g.pgn).game.goTo(row.match.ply),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
    ),
  );
}
