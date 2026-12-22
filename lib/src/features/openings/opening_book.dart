import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/position_key.dart';
import '../game/game.dart';

typedef Opening = ({String code, String name});

final openingBookProvider = FutureProvider<OpeningBook>((ref) async {
  final text = await rootBundle.loadString('assets/openings.tsv');
  final index = await compute(parseOpenings, text);
  return OpeningBook(index);
});

Map<String, Opening> parseOpenings(String text) {
  final index = <String, Opening>{};
  for (final row in const LineSplitter().convert(text)) {
    final [epd, code, name] = row.split('\t');
    index[epd] = (code: code, name: name);
  }
  return index;
}

class OpeningBook {
  OpeningBook(this._index);
  final Map<String, Opening> _index;

  /// Позиции неизменяемы. Не собираем FEN заново на каждом кадре
  /// и не удерживаем в памяти позиции закрытой партии.
  final _keys = Expando<String>();

  Opening? at(Position position) {
    final key = _keys[position] ??= positionKey(position);
    return _index[key];
  }

  /// При выходе из теории сохраняем название последней известной позиции.
  /// Отменённые ходы не участвуют даже при наличии продолжения в истории.
  ({Opening opening, int ply})? find(Game game) {
    for (var i = game.ply; i >= 0; i--) {
      final match = at(i == 0 ? game.start : game.moves[i - 1].position);
      if (match != null) return (opening: match, ply: i);
    }
    return null;
  }
}
