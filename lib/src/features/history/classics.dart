import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/position_key.dart';
import '../game/game.dart';
import '../game/game_pgn.dart';

typedef Classic = ({
  String title,
  String players,
  String place,
  Game game,
  Map<int, String> notes,
});
typedef Moment = ({Classic classic, int ply});
typedef Collection = ({List<Classic> games, Map<String, Moment> index});

Collection parseClassics(String text) {
  final games = <Classic>[];
  final index = <String, Moment>{};
  for (final item in (jsonDecode(text) as List).cast<Map<String, dynamic>>()) {
    final game = gameFromPgn(item['pgn'] as String, validateImport: true).game;
    final Classic classic = (
      title: item['title'] as String,
      players: item['players'] as String,
      place: item['place'] as String,
      game: game,
      notes: (item['notes'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(int.parse(k), v as String),
      ),
    );
    games.add(classic);
    for (final ply in classic.notes.keys) {
      final key = positionKey(game.moves[ply - 1].position);
      if (index.containsKey(key)) throw FormatException('Повтор позиции: $key');
      index[key] = (classic: classic, ply: ply);
    }
  }
  return (games: games, index: index);
}

final classicsProvider = FutureProvider<Collection>((ref) async {
  final text = await rootBundle.loadString('assets/classics.json');
  return compute(parseClassics, text);
});
