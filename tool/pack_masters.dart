import 'dart:convert';
import 'dart:io';

import 'package:chesslearn/src/core/position_key.dart';
import 'package:dartchess/dartchess.dart' hide File;

/// Проверяем основную линию целиком, на устройство передаём уже готовые
/// ключи первых 24 полуходов. Исходный PGN нужен для просмотра до конца.
List<Object> pack(String pgn) {
  final parsed = PgnGame.parsePgn(pgn);
  final h = parsed.headers;
  Position position = Chess.initial;
  final keys = [positionKey(position)];
  final moves = pgn
      .split('\n\n')
      .last
      .split(' ')
      .where((s) => !s.endsWith('.'))
      .toList();
  var ply = 0;
  for (final node in parsed.moves.mainline()) {
    if (moves[ply] != node.san) throw FormatException(pgn);
    final move = position.parseSan(node.san);
    if (move == null) throw FormatException(pgn);
    position = position.play(move);
    if (++ply <= 24) keys.add(positionKey(position));
  }
  if (moves.length != ply + 1 || moves.last != h['Result']) {
    throw FormatException(pgn);
  }
  return [
    h['White']!,
    h['Black']!,
    int.parse(h['Date']!.substring(0, 4)),
    h['Event']!,
    h['Result']!,
    pgn,
    keys,
  ];
}

void main(List<String> args) {
  final input = File(args.single).readAsStringSync().trim().split('\n\n\n');
  final output = input.map(pack).toList();
  File('assets/masters.json.gz')
      .writeAsBytesSync(gzip.encode(utf8.encode(jsonEncode(output))));
  stdout.writeln(output.length);
}
