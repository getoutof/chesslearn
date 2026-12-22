import 'package:chesslearn/src/features/training/hint_row.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

/// Проверяем реальные подписи и цвета, чтобы совпадение с ходом в истории
/// или в соседней строке не маскировало ошибку.
Future<void> checkHints(
  WidgetTester tester,
  Position position, {
  int count = 3,
}) async {
  final timer = Stopwatch()..start();
  const limit = Duration(seconds: 10);
  while (board(tester).shapes.isEmpty && timer.elapsed < limit) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(timer.elapsed, lessThan(limit));
  await tester.pumpAndSettle();
  final arrows = board(tester).shapes.cast<Arrow>();
  expect(arrows, hasLength(count));
  expect(arrows.map((a) => a.color).toSet(), hasLength(count));
  final rows = find.byType(HintRow, skipOffstage: false);
  expect(rows, findsNWidgets(count));
  for (var i = 0; i < count; i++) {
    final row = rows.at(i);
    final badge = tester.widget<CircleAvatar>(
      find.descendant(
        of: row,
        matching: find.byType(CircleAvatar, skipOffstage: false),
        skipOffstage: false,
      ),
    );
    final arrow = arrows.singleWhere((a) => a.color == badge.backgroundColor);
    final move = NormalMove(from: arrow.orig, to: arrow.dest);
    expect(position.isLegal(move), isTrue);
    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: row,
            matching: find.byType(Text, skipOffstage: false),
            skipOffstage: false,
          ),
        )
        .map((t) => t.data);
    expect(labels.first, '${i + 1}');
    expect(labels, contains(position.makeSan(move).$2));
    expect(
      labels.last,
      matches(RegExp(r'^(?:[+-]?\d+\.\d{2}|Мат (?:нам )?в \d+)$')),
    );
  }
}
