import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'database.g.dart';

/// Сохранённые партии. Партия хранится в PGN; остальные поля — чтобы
/// показывать список, не разбирая PGN каждой партии.
class SavedGames extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get pgn => text()();

  /// Заголовки PGN (JSON): у импортированных партий — имена игроков,
  /// турнир и т.п. При пересохранении партии они не теряются.
  TextColumn get headers => text().map(const _HeadersConverter())();

  /// Время сторон по полуходам, если партия играется с часами.
  TextColumn get clock => text().nullable()();

  /// На каком ходу стоит доска — чтобы продолжить с того же места.
  IntColumn get ply => integer()();
  IntColumn get moveCount => integer()();

  /// Результат как в PGN: `1-0`, `0-1`, `1/2-1/2` или `*` — не закончена.
  TextColumn get result => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Порядок записи внутри базы. Ноль оставляем партиям из старой схемы.
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
}

class _HeadersConverter extends TypeConverter<Map<String, String>, String> {
  const _HeadersConverter();

  @override
  Map<String, String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as Map<String, Object?>).cast<String, String>();

  @override
  String toSql(Map<String, String> value) => jsonEncode(value);
}

/// Партии справочника храним отдельно от пользовательских сохранений.
class HistoricalGames extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get white => text()();
  TextColumn get black => text()();
  IntColumn get year => integer().nullable()();
  TextColumn get event => text()();
  TextColumn get result => text()();
  TextColumn get pgn => text()();
}

/// Составной ключ позволяет искать по префиксу EPD без второго индекса.
/// При повторении позиции запоминаем первое вхождение в партию.
class PositionEntries extends Table {
  TextColumn get epd => text()();
  IntColumn get gameId =>
      integer().references(HistoricalGames, #id, onDelete: KeyAction.cascade)();
  IntColumn get ply => integer()();

  @override
  Set<Column> get primaryKey => {epd, gameId};

  @override
  bool get withoutRowId => true;
}

enum PlayerColor { white, black, random }

/// Единственная строка с настройками приложения.
@DataClassName('Preferences')
class UserPreferences extends Table {
  @override
  List<String> get customConstraints => const [
    'CHECK (id = 1 AND skill BETWEEN 0 AND 20)',
  ];

  IntColumn get id => integer()();
  TextColumn get theme => textEnum<ThemeMode>()();
  TextColumn get color => textEnum<PlayerColor>()();
  IntColumn get skill => integer()();
  BoolColumn get beginner => boolean()();
  BoolColumn get rotate => boolean()();
  BoolColumn get hints => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [SavedGames, HistoricalGames, PositionEntries, UserPreferences],
)
class AppDatabase extends _$AppDatabase {
  /// [executor] — для тестов (база в памяти); по умолчанию — файл
  /// `chesslearn.sqlite` в папке приложения.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'chesslearn'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(savedGames, savedGames.revision);
      if (from < 3) {
        await m.createTable(historicalGames);
        await m.createTable(positionEntries);
      }
      if (from < 4) await m.createTable(userPreferences);
      if (from < 5) await m.addColumn(savedGames, savedGames.clock);
    },
  );
}

/// База приложения. Открывается при первом запросе.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
