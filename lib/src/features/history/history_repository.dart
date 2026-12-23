import 'package:dartchess/dartchess.dart' show Position;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database.dart';
import '../../core/position_key.dart';
import '../game/game_pgn.dart';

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
  static const _first = -1000000;

  Future<void> installMasters() async {
    final games = _db.historicalGames;
    final check = _db.selectOnly(games)
      ..addColumns([games.id])
      ..where(games.id.equals(_first));
    if (await check.getSingleOrNull() != null) return;
    final text = await rootBundle.loadString('assets/masters.pgn');
    final rows = await compute(_prepareMasters, text);
    await _db.transaction(() async {
      await (_db.delete(games)..where((g) => g.id.isSmallerThanValue(0))).go();
      await _db.batch((batch) {
        for (final (i, row) in rows.indexed) {
          final id = _first + i;
          batch.insert(games, row.game.copyWith(id: Value(id)));
          _index(batch, id, row.positions);
        }
      });
    });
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

List<_Prepared> _prepareMasters(String text) => [
  for (final pgn in text.trim().split('\n\n\n')) _prepare(pgn, 24),
];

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
