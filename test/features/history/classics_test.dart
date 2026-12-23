import 'dart:io';

import 'package:chesslearn/src/core/position_key.dart';
import 'package:chesslearn/src/features/game/game.dart';
import 'package:chesslearn/src/features/history/classics.dart';
import 'package:chesslearn/src/features/openings/opening_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final data = parseClassics(File('assets/classics.json').readAsStringSync());

  test('100 разных позиций и справки из десяти партий', () {
    expect(data.index, hasLength(100));
    expect(data.games, hasLength(10));
    for (final c in data.games) {
      expect(c.notes, hasLength(10));
      for (final entry in c.notes.entries) {
        expect(entry.value.trim(), isNotEmpty);
        final pos = c.game.goTo(entry.key).position;
        expect(data.index[positionKey(pos)]?.ply, entry.key);
      }
    }
  });

  testWidgets('карточка по позиции из FEN открывает нужный ход', (
    tester,
  ) async {
    final c = data.games.first;
    final game = Game.fromFen(c.game.goTo(43).fen);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [classicsProvider.overrideWith((_) async => data)],
        child: MaterialApp(home: Scaffold(body: OpeningLabel(game))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(c.title));
    await tester.pumpAndSettle();
    expect(find.textContaining(c.notes[43]!), findsOneWidget);
    await tester.tap(find.text('Смотреть партию'));
    await tester.pumpAndSettle();
    expect(find.text(c.notes[43]!), findsOneWidget);
    await tester.tap(find.byTooltip('К последнему ходу'));
    await tester.pumpAndSettle();
    expect(find.text(c.notes[45]!), findsOneWidget);
  });
}
