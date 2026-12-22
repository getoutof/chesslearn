import 'dart:io';

import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/openings/names.dart';
import 'package:chesslearn/src/features/openings/opening_book.dart';
import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';

Game play(String moves) => moves
    .split(' ')
    .fold(const Game(), (game, uci) => game.play(Move.parse(uci)!));

void main() {
  final entries = parseOpenings(File('assets/openings.tsv').readAsStringSync());
  final book = OpeningBook(entries);
  test('в индексе все пять разделов ECO', () {
    expect(entries, hasLength(3865));
    expect(entries.values.map((o) => o.code[0]).toSet(), {
      'A',
      'B',
      'C',
      'D',
      'E',
    });
    expect(book.find(const Game()), isNull);
  });
  test('сицилианская защита, уход из теории и отмена', () {
    final game = play('e2e4 c7c5 h2h3');
    final match = book.find(game)!;
    expect(match.ply, 2);
    expect(match.opening.code, 'B20');
    expect(openingName(match.opening.name), 'Сицилианская защита');
    expect(book.find(game.goTo(1))!.opening.code, 'B00');
    expect(book.find(game.goTo(0)), isNull);
  });
  test('транспозиция и счётчики не меняют название', () {
    final first = play('g1f3 d7d5 c2c4');
    final second = play('c2c4 d7d5 g1f3');
    expect(book.at(first.position)!.code, 'A09');
    expect(book.at(second.position), book.at(first.position));
    final fen = first.fen.split(' ').take(4).join(' ');
    expect(book.find(Game.fromFen('$fen 7 11'))!.opening.code, 'A09');
    expect(
      book.find(Game.fromFen('${fen.replaceFirst("KQkq", "-")} 7 11')),
      isNull,
    );
  });
  test('уточнение варианта и неизвестные имена сохраняются', () {
    expect(
      openingName('Sicilian Defense: Dragon Variation'),
      'Сицилианская защита: Dragon Variation',
    );
    expect(openingName('Amar Opening'), 'Amar Opening');
  });
}
