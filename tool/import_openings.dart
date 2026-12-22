import 'dart:convert';
import 'dart:io';

import 'package:chesslearn/src/core/position_key.dart';
import 'package:dartchess/dartchess.dart' show Chess, Position;

/// Собирает локальный индекс из пяти таблиц chess-openings.
/// Зафиксированная версия данных и команда обновления — в docs/CONFIG.md.
Future<void> main(List<String> args) async {
  final directory = Directory(args.single);
  final entries = <String, String>{};
  for (final letter in 'abcde'.split('')) {
    final file = File('${directory.path}/$letter.tsv');
    final rows = await file.readAsLines(encoding: utf8);
    if (rows.first != 'eco\tname\tpgn') throw FormatException(file.path);
    for (final row in rows.skip(1)) {
      final [code, name, pgn] = row.split('\t');
      if (!RegExp('^${letter.toUpperCase()}[0-9]{2}\$').hasMatch(code) ||
          name.isEmpty) {
        throw FormatException(row);
      }
      Position position = Chess.initial;
      for (final token in pgn.split(' ')) {
        if (token.endsWith('.')) continue;
        final move = position.parseSan(token);
        if (move == null) {
          throw FormatException('Некорректный ход $token в $row');
        }
        position = position.play(move);
      }
      final epd = positionKey(position);
      if (entries.containsKey(epd)) {
        throw FormatException('Повтор позиции $epd: $row');
      }
      entries[epd] = '$code\t$name';
    }
  }
  final output = File('assets/openings.tsv').openWrite();
  for (final entry in entries.entries) {
    output.writeln('${entry.key}\t${entry.value}');
  }
  await output.close();
  stdout.writeln('Позиций: ${entries.length}');
}
