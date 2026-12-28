import 'package:dartchess/dartchess.dart';

import 'game.dart';

/// Записывает партию в PGN: все ходы, включая отменённые, — так сохраняется
/// вся партия, а не только позиция на доске.
///
/// `Result` считается по последнему ходу, `SetUp` и `FEN` пишутся, если
/// партия начата не с начальной позиции. Остальные заголовки — из
/// [headers] поверх стандартных («?»).
String gameToPgn(Game game, {PgnHeaders headers = const {}}) {
  final last = game.goTo(game.moves.length);
  final pgn = PgnGame<PgnNodeData>(
    headers: {
      ...PgnGame.defaultHeaders(),
      ...headers,
      if (game.clock case final clock?)
        'TimeControl': '${clock.initial ~/ 1000}+${clock.increment}',
      if (last.result?.end == GameEnd.timeout) 'Termination': 'time forfeit',
      'Result': Outcome.toPgnString(last.outcome),
      if (game.start.fen != kInitialFEN) ...{
        'SetUp': '1',
        'FEN': game.start.fen,
      },
    },
    moves: PgnNode(),
    comments: const [],
  );
  if (last.result?.end != GameEnd.timeout &&
      headers['Termination'] == 'time forfeit') {
    pgn.headers.remove('Termination');
  }
  var node = pgn.moves;
  for (final move in game.moves) {
    final child = PgnChildNode(PgnNodeData(san: move.san));
    node.children.add(child);
    node = child;
  }
  return pgn.makePgn();
}

/// Читает первую партию из PGN: только основную линию, варианты и
/// комментарии пропускаются. Доска стоит на последнем ходу.
///
/// Если `Result` — итог, а позиция партию не заканчивает, партия
/// закончилась без мата: победа считается сдачей проигравшего, ничья —
/// по соглашению. Так читаются и наши партии, и большинство турнирных;
/// поражение по времени PGN без заголовка `Termination` не отличить.
///
/// Бросает [FormatException], если PGN не для классических шахмат,
/// в нём некорректный FEN или нелегальный ход.
({Game game, PgnHeaders headers}) gameFromPgn(
  String pgn, {
  bool validateImport = false,
}) {
  final parsed = PgnGame.parsePgn(pgn);
  if (validateImport) _validateImport(pgn, parsed);
  if (Rule.fromPgn(parsed.headers['Variant']) != Rule.chess) {
    throw FormatException('Unsupported variant: ${parsed.headers['Variant']}');
  }
  Game game;
  try {
    game = Game(start: PgnGame.startingPosition(parsed.headers));
  } on Exception catch (e) {
    throw FormatException('Invalid FEN: $e');
  }
  for (final (index, data) in parsed.moves.mainline().indexed) {
    final move = game.position.parseSan(data.san);
    if (move == null) {
      throw FormatException('Illegal move ${index + 1}: ${data.san}');
    }
    game = game.play(move);
  }
  if (game.result == null) {
    game = switch (Outcome.fromPgn(parsed.headers['Result'])) {
      null => game,
      final outcome
          when parsed.headers['Termination'] == 'time forfeit' &&
              game.timeout().outcome == outcome =>
        game.timeout(),
      Outcome(winner: final winner?) => game.resign(winner.opposite),
      Outcome() => game.agreeDraw(),
    };
  }
  return (game: game, headers: parsed.headers);
}

/// dartchess пропускает неизвестный текст. Для вставки из буфера проверяем,
/// что основная линия целиком совпала с распознанными ходами. Варианты
/// не импортируем, но проверяем парность скобок.
void _validateImport(String input, PgnGame<PgnNodeData> parsed) {
  final moves = parsed.moves.mainline().iterator;
  final token = RegExp(
    r'\s+|\{[^}]*\}|;[^\r\n]*|^%[^\r\n]*|'
    r'\[[A-Za-z0-9_+#=:-]+\s+"(?:[^"\\\r\n]|\\.)*"\]|'
    r'\(|\)|\d+\.{1,3}|\.{3}|\$\d{1,4}|[?!]{1,2}|\*|'
    r'[^\s{}();\[\]$?!*]+',
    multiLine: true,
  );
  final moveNumber = RegExp(r'^(?:\d+\.{1,3}|\.{3})$');
  var depth = 0;
  var count = 0;
  var ended = false;
  var needsMove = false;
  var offset = input.startsWith('\uFEFF') ? 1 : 0;
  Never invalid() => throw FormatException('Invalid PGN', input, offset);
  while (offset < input.length) {
    final match = token.matchAsPrefix(input, offset);
    if (match == null) invalid();
    final value = match[0]!;
    offset = match.end;
    if (value.trim().isEmpty || '{;%'.contains(value[0])) continue;
    if (ended) invalid();
    if (value.startsWith('[')) {
      if (count > 0 || depth != 0 || needsMove) invalid();
    } else if (value == '(') {
      if (count == 0) invalid();
      depth++;
    } else if (value == ')') {
      if (--depth < 0) invalid();
    } else if (depth == 0) {
      if (const {'*', '1-0', '0-1', '1/2-1/2'}.contains(value)) {
        ended = true;
      } else if (moveNumber.hasMatch(value)) {
        needsMove = true;
      } else if (r'$?!'.contains(value[0])) {
        if (count == 0) invalid();
      } else {
        if (!moves.moveNext() ||
            moves.current.san != value.replaceAll('0', 'O')) {
          invalid();
        }
        count++;
        needsMove = false;
      }
    }
  }
  if (depth != 0 || needsMove || moves.moveNext()) invalid();
  if (count == 0 && !ended && !parsed.headers.containsKey('FEN')) invalid();
}
