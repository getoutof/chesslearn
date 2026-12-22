import 'package:dartchess/dartchess.dart' show Position;
import 'package:drift/drift.dart';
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
    final (:game, :headers) = gameFromPgn(pgn, validateImport: true);
    final year = headers['Date']?.split('.').first;
    final positions = {positionKey(game.start): 0};
    for (final (i, move) in game.moves.indexed) {
      if (maxPly != null && i >= maxPly) break;
      positions.putIfAbsent(positionKey(move.position), () => i + 1);
    }
    return _db.transaction(() async {
      final id = await _db
          .into(_db.historicalGames)
          .insert(
            HistoricalGamesCompanion.insert(
              white: headers['White'] ?? '?',
              black: headers['Black'] ?? '?',
              year: Value(year?.length == 4 ? int.tryParse(year!) : null),
              event: headers['Event'] ?? '?',
              result: headers['Result'] ?? '*',
              pgn: pgn,
            ),
          );
      await _db.batch((batch) {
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
      });
      return id;
    });
  }

  /// Номер полухода отсчитывается от исходной позиции конкретной партии.
  Future<List<HistoricalMatch>> find(
    Position position, {
    int limit = 20,
    int offset = 0,
  }) async {
    RangeError.checkNotNegative(limit, 'limit');
    RangeError.checkNotNegative(offset, 'offset');
    final entries = _db.positionEntries;
    final games = _db.historicalGames;
    final query =
        _db.select(entries).join([
            innerJoin(games, games.id.equalsExp(entries.gameId)),
          ])
          ..where(entries.epd.equals(positionKey(position)))
          ..orderBy([OrderingTerm.asc(entries.gameId)])
          ..limit(limit, offset: offset);
    return query
        .map(
          (row) =>
              (game: row.readTable(games), ply: row.readTable(entries).ply),
        )
        .get();
  }
}
