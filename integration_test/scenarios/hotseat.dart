import 'package:chesslearn/src/core/database.dart';
import 'package:chesslearn/src/features/history/history_repository.dart';
import 'package:chesslearn/src/features/hotseat/hotseat_screen.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../helpers/app.dart';

/// E2E: партия вдвоём на одном телефоне (#44).
void hotseatScenarios() {
  group('игра вдвоём', () {
    Future<void> start(WidgetTester tester) async {
      await launchApp(tester);
      await openFromMenu(tester, HotseatScreen.title);
    }

    testWidgets('Партия с часами и паузой', (tester) async {
      await start(tester);
      await tester.tap(find.byType(PopupMenuButton<void>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Шахматные часы'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10+5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Начать партию'));
      await tester.pumpAndSettle();
      await playMoves(tester, ['e2e4']);
      await tester.tap(find.byTooltip('Пауза'));
      await tester.pumpAndSettle();
      final clock = currentGame().clock!;
      expect(clock.increment, 5);
      expect(currentGame().ply, 1);
      await screenshot(tester, 'clock');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await openFromMenu(tester, HotseatScreen.title);
      expect(find.byTooltip('Продолжить'), findsOneWidget);
      expect(currentGame().clock!.encode(1), clock.encode(1));
    });

    testWidgets('дебют из встроенной базы и возврат по истории', (
      tester,
    ) async {
      // Имитируем первый доступ даже при повторном прогоне на устройстве.
      // Сначала убираем позиции, чтобы не сканировать их для каждой партии.
      final container = await launchApp(tester);
      final db = container.read(databaseProvider);
      await db.transaction(() async {
        final entries = db.delete(db.positionEntries);
        await (entries..where((row) => row.gameId.isSmallerThanValue(0))).go();
        final games = db.delete(db.historicalGames);
        await (games..where((game) => game.id.isSmallerThanValue(0))).go();
      });
      await openFromMenu(tester, HotseatScreen.title);
      await playMoves(tester, ['e2e4', 'c7c5']);
      final sicilian = currentGame().position;
      final label = find.text('B20 · Сицилианская защита');
      final timer = Stopwatch()..start();
      while (label.evaluate().isEmpty &&
          timer.elapsed < const Duration(seconds: 5)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(label, findsOneWidget);
      await screenshot(tester, 'opening-sicilian');
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sicilian Defense'), findsOneWidget);
      timer.reset();
      await tester.tap(find.text('Партии мастеров'));
      await tester.pump();
      expect(
        find.text('Подготовка подборки…', skipOffstage: false),
        findsOneWidget,
      );
      await _waitForMasters(tester);
      final firstOpenMs = timer.elapsedMilliseconds;
      expect(find.text('Так играли · 434'), findsOneWidget);
      expect(find.text('Nf3 · 355'), findsOneWidget);
      expect(find.text('c3 · 30'), findsOneWidget);
      await screenshot(tester, 'masters');
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Вернуть ход'));
      await tester.pumpAndSettle();
      await screenshot(tester, 'masters-replay');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Закрыть'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Отменить ход'));
      await tester.pumpAndSettle();
      expect(find.textContaining('B00 ·'), findsOneWidget);

      // После закрытия базы индекс должен сохраниться без новой распаковки.
      final restarted = await launchApp(tester, clearSaved: false);
      final repo = restarted.read(historyRepositoryProvider);
      timer.reset();
      final matches = await repo.find(sicilian, mastersOnly: true, limit: null);
      timer.stop();
      expect(matches, hasLength(434));
      expect(
        timer.elapsed,
        lessThan(const Duration(seconds: 2)),
        reason:
            'Поиск 434 партий после перезапуска занял ${timer.elapsedMilliseconds} мс',
      );
      final binding = IntegrationTestWidgetsFlutterBinding.instance;
      (binding.reportData ??= <String, dynamic>{})['historyTiming'] = {
        'firstOpenMs': firstOpenMs,
        'lookupUs': timer.elapsedMicroseconds,
        'matches': matches.length,
      };
    });

    testWidgets('для редкой позиции нет партий и продолжений', (tester) async {
      await start(tester);
      await _loadFen(tester, '8/P6k/8/8/8/8/8/K7 w - - 0 1');
      await tester.tap(find.text('Партии мастеров'));
      await _waitForMasters(tester);
      expect(find.text('Совпадений нет'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.byType(Chip), findsNothing);
      await screenshot(tester, 'masters-empty');
    });

    testWidgets('похожие позиции отдельно от точной статистики', (
      tester,
    ) async {
      await start(tester);
      await _loadFen(
        tester,
        'r2r2k1/pb2qp1p/1bn1pp2/1p6/8/PP1N1NP1/1Q2PPBP/R4RK1 w - - 0 18',
      );
      await tester.tap(find.text('Партии мастеров'));
      await _waitForMasters(tester);
      expect(find.text('Совпадений нет'), findsOneWidget);
      await tester.tap(find.text('Похожие позиции'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sevian'), findsWidgets);
      await screenshot(tester, 'similar');
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sevian'), findsOneWidget);
      await screenshot(tester, 'similar-replay');
    });

    testWidgets('карточка Бессмертной партии после 2.f4', (tester) async {
      await start(tester);
      await playMoves(tester, ['e2e4', 'e7e5', 'f2f4']);
      final title = find.text('Бессмертная партия');
      final timer = Stopwatch()..start();
      while (title.evaluate().isEmpty &&
          timer.elapsed < const Duration(seconds: 10)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(find.textContaining('В королевском гамбите'), findsOneWidget);
      await screenshot(tester, 'classic-match');
    });

    Finder inDialog(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(text),
    );

    testWidgets('ход касаниями и перетаскиванием', (tester) async {
      await start(tester);
      await playMoves(tester, ['e2e4']);
      await dragPiece(tester, 'e7', 'e5');

      expect(sanMoves(), ['e4', 'e5']);
      expect(board(tester).controller.lastMove, Move.parse('e7e5'));
      await screenshot(tester, '44-01-moves');
    });

    testWidgets('нелегальный ход не проходит', (tester) async {
      await start(tester);
      await playMoves(tester, ['e2e5']);
      await dragPiece(tester, 'g1', 'g3');

      expect(currentGame().fen, kInitialFEN);
      expect(find.text('Ход белых'), findsOneWidget);
    });

    testWidgets('взятие на проходе и рокировка', (tester) async {
      await start(tester);
      await playMoves(tester, [
        'e2e4', 'a7a6', 'e4e5', 'd7d5', 'e5d6', //
        'a6a5', 'g1f3', 'a5a4', 'f1c4', 'a4a3', 'e1g1',
      ]);

      expect(sanMoves(), containsAllInOrder(['exd6', 'O-O']));
      await screenshot(tester, '44-02-castling');
    });

    testWidgets('превращение пешки — выбор фигуры', (tester) async {
      await start(tester);
      await _loadFen(tester, '8/P6k/8/8/8/8/8/K7 w - - 0 1');
      await playMoves(tester, ['a7a8']);
      await screenshot(tester, '44-03-promotion');

      await tester.tap(
        find.byWidgetPredicate(
          (w) =>
              w is PieceWidget &&
              w.piece.promoted &&
              w.piece.role == Role.knight,
        ),
      );
      await tester.pumpAndSettle();
      expect(sanMoves(), ['a8=N']);
      expect(currentGame().position.board.roleAt(Square.a8), Role.knight);
    });

    testWidgets('детский мат — итог, доска не принимает ходы', (tester) async {
      await start(tester);
      await playMoves(tester, [
        'e2e4', 'e7e5', 'f1c4', 'b8c6', 'd1h5', 'g8f6', 'h5f7', //
      ]);

      expect(inDialog('Победили белые'), findsOneWidget);
      expect(inDialog('Мат'), findsOneWidget);
      await screenshot(tester, '44-04-mate');

      await tester.tap(find.text('К позиции'));
      await tester.pumpAndSettle();
      expect(find.text('Победили белые. Мат'), findsOneWidget);
      expect(board(tester).controller.interactive, isFalse);
    });

    testWidgets('позиция из FEN: ошибка, затем пат', (tester) async {
      await start(tester);
      await _loadFen(tester, 'not a fen');
      expect(find.text('Некорректный FEN'), findsOneWidget);
      expect(currentGame().fen, kInitialFEN);

      await _loadFen(tester, '7k/8/6Q1/8/8/8/8/K7 w - - 0 1');
      await playMoves(tester, ['g6f7']);
      expect(inDialog('Ничья'), findsOneWidget);
      expect(inDialog('Пат'), findsOneWidget);
      await screenshot(tester, '44-05-stalemate');
    });

    testWidgets('ничья троекратным повторением', (tester) async {
      await start(tester);
      const shuffle = ['g1f3', 'g8f6', 'f3g1', 'f6g8'];
      await playMoves(tester, [...shuffle, ...shuffle]);

      expect(inDialog('Ничья'), findsOneWidget);
      expect(inDialog('Троекратное повторение позиции'), findsOneWidget);
    });

    testWidgets('выход в меню и возврат — партия продолжается', (tester) async {
      await start(tester);
      await playMoves(tester, ['e2e4', 'e7e5']);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HotseatScreen), findsNothing);

      await openFromMenu(tester, HotseatScreen.title);
      expect(sanMoves(), ['e4', 'e5']);
      expect(board(tester).controller.lastMove, Move.parse('e7e5'));
      expect(find.text('Ход белых'), findsOneWidget);
    });
  });
}

/// Вводит FEN в окне «Позиция из FEN».
Future<void> _loadFen(WidgetTester tester, String fen) async {
  await tester.tap(find.byTooltip('Позиция из FEN'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), fen);
  await tester.tap(find.text('Показать'));
  await tester.pumpAndSettle();
}

Future<void> _waitForMasters(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final timeout = Stopwatch()..start();
  while (find.text('Подготовка подборки…').evaluate().isNotEmpty &&
      timeout.elapsed < const Duration(seconds: 45)) {
    await tester.pump(const Duration(milliseconds: 150));
  }
  await tester.pumpAndSettle();
  expect(find.text('Подготовка подборки…'), findsNothing);
}
