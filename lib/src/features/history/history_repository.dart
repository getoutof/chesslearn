import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart' show Position;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database.dart';
import '../../core/position_key.dart';
import '../game/game_pgn.dart';
import 'similarity.dart';

final historyRepositoryProvider = Provider(
  (ref) => HistoryRepository(ref.watch(databaseProvider)),
);

typedef HistoricalMatch = ({HistoricalGame game, int ply});

class HistoryRepository {
  HistoryRepository(this._db);
  final AppDatabase _db;

  /// Индексируем основную линию одной партии. Ограничение касается только
  /// индекса, чтобы всю партию можно было воспроизвести по исходному PGN.
  Future<int> add(String pgn, {int? maxPly}) async {
    if (maxPly != null) RangeError.checkNotNegative(maxPly, 'maxPly');
    final data = _prepare(pgn, maxPly);
    return _db.transaction(() async {
      final id = await _db.into(_db.historicalGames).insert(data.game);
      await _db.batch((batch) => _index(batch, id, data.positions));
      return id;
    });
  }

  void _index(Batch batch, int id, Map<String, int> positions) {
    for (final entry in positions.entries) {
      batch.insert(
        _db.positionEntries,
        PositionEntriesCompanion.insert(
          epd: entry.key,
          gameId: id,
          ply: entry.value,
        ),
      );
    }
  }

  // Новая подборка получает свой диапазон отрицательных номеров.
  static const _first = -2000000;

  Future<void> installMasters() async {
    final games = _db.historicalGames;
    final check = _db.selectOnly(games)
      ..addColumns([games.id])
      ..where(games.id.equals(_first));
    if (await check.getSingleOrNull() != null) return;
    final data = await rootBundle.load('assets/masters.json.gz');
    final json = await compute(_unpack, data);
    await _db.transaction(() async {
      final entries = _db.positionEntries;
      await (_db.delete(
        entries,
      )..where((e) => e.gameId.isSmallerThanValue(0))).go();
      await (_db.delete(games)..where((g) => g.id.isSmallerThanValue(0))).go();
      // Формат строки задаёт tool/pack_masters.dart. SQLite получает данные
      // параметром и индексирует всю подборку за два запроса.
      await _db.customStatement(
        r'''
        INSERT INTO historical_games (id, white, black, year, event, result, pgn)
        SELECT ? + key, json_extract(value, '$[0]'), json_extract(value, '$[1]'),
          json_extract(value, '$[2]'), json_extract(value, '$[3]'),
          json_extract(value, '$[4]'), json_extract(value, '$[5]')
        FROM json_each(?)
      ''',
        [_first, json],
      );
      await _db.customStatement(
        r'''
        INSERT INTO position_entries (epd, game_id, ply)
        SELECT pos.value, ? + game.key, min(pos.key)
        FROM json_each(?) AS game, json_each(game.value, '$[6]') AS pos
        GROUP BY pos.value, game.key
      ''',
        [_first, json],
      );
    });
  }

  /// Порядок в обоих архивах задаёт один и тот же упаковщик.
  Future<List<({HistoricalMatch match, Analogue difference})>> similar(
    Position position,
  ) async {
    final archive = await rootBundle.load('assets/similar.bin.gz');
    final hits = await compute(similarPositions, (
      position: position,
      archive: archive,
    ));
    if (hits.isEmpty) return [];
    final games = _db.historicalGames;
    final query = _db.select(games)
      ..where((g) => g.id.isIn(hits.map((h) => _first + h.game)));
    final rows = {for (final g in await query.get()) g.id: g};
    return [
      for (final h in hits)
        (match: (game: rows[_first + h.game]!, ply: h.ply), difference: h),
    ];
  }

  /// Номер полухода отсчитывается от исходной позиции конкретной партии.
  Future<List<HistoricalMatch>> find(
    Position position, {
    int? limit = 20,
    int offset = 0,
    bool mastersOnly = false,
  }) async {
    if (limit != null) RangeError.checkNotNegative(limit, 'limit');
    RangeError.checkNotNegative(offset, 'offset');
    final entries = _db.positionEntries;
    final games = _db.historicalGames;
    final query =
        _db.select(entries).join([
            innerJoin(games, games.id.equalsExp(entries.gameId)),
          ])
          ..where(entries.epd.equals(positionKey(position)))
          ..orderBy([OrderingTerm.asc(entries.gameId)])
          ..limit(limit ?? -1, offset: offset);
    if (mastersOnly) query.where(entries.gameId.isSmallerThanValue(0));
    return query
        .map(
          (row) =>
              (game: row.readTable(games), ply: row.readTable(entries).ply),
        )
        .get();
  }
}

typedef _Prepared = ({
  HistoricalGamesCompanion game,
  Map<String, int> positions,
});

String _unpack(ByteData bytes) =>
    utf8.decode(gzip.decode(Uint8List.sublistView(bytes)));

_Prepared _prepare(String pgn, int? maxPly) {
  final (:game, :headers) = gameFromPgn(pgn, validateImport: true);
  final year = headers['Date']?.split('.').first;
  final positions = {positionKey(game.start): 0};
  for (final (i, move) in game.moves.indexed) {
    if (maxPly != null && i >= maxPly) break;
    positions.putIfAbsent(positionKey(move.position), () => i + 1);
  }
  return (
    positions: positions,
    game: HistoricalGamesCompanion.insert(
      white: headers['White'] ?? '?',
      black: headers['Black'] ?? '?',
      year: Value(year?.length == 4 ? int.tryParse(year!) : null),
      event: headers['Event'] ?? '?',
      result: headers['Result'] ?? '*',
      pgn: pgn,
    ),
  );
}
