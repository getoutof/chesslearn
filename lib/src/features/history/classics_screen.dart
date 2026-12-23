import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'classics.dart';
import 'replay_screen.dart';

void openClassic(BuildContext context, Moment moment) {
  final c = moment.classic;
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ReplayScreen(
        title: c.title,
        players: '${c.players} · ${c.place}',
        start: c.game.goTo(moment.ply),
        notes: c.notes,
      ),
    ),
  );
}

class ClassicsScreen extends ConsumerWidget {
  const ClassicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Знаменитые партии')),
    body: SafeArea(
      child: ref
          .watch(classicsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: TextButton(
                onPressed: () => ref.invalidate(classicsProvider),
                child: const Text('Не удалось загрузить. Повторить'),
              ),
            ),
            data: (data) => ListView(
              children: [
                for (final c in data.games)
                  ListTile(
                    title: Text(c.title),
                    subtitle: Text('${c.players}\n${c.place}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openClassic(context, (
                      classic: c,
                      ply: c.notes.keys.first,
                    )),
                  ),
              ],
            ),
          ),
    ),
  );
}
