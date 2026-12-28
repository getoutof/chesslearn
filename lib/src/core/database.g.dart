// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SavedGamesTable extends SavedGames
    with TableInfo<$SavedGamesTable, SavedGame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedGamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pgnMeta = const VerificationMeta('pgn');
  @override
  late final GeneratedColumn<String> pgn = GeneratedColumn<String>(
    'pgn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, String>, String>
  headers = GeneratedColumn<String>(
    'headers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, String>>($SavedGamesTable.$converterheaders);
  static const VerificationMeta _clockMeta = const VerificationMeta('clock');
  @override
  late final GeneratedColumn<String> clock = GeneratedColumn<String>(
    'clock',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moveCountMeta = const VerificationMeta(
    'moveCount',
  );
  @override
  late final GeneratedColumn<int> moveCount = GeneratedColumn<int>(
    'move_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pgn,
    headers,
    clock,
    ply,
    moveCount,
    result,
    createdAt,
    revision,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_games';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedGame> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pgn')) {
      context.handle(
        _pgnMeta,
        pgn.isAcceptableOrUnknown(data['pgn']!, _pgnMeta),
      );
    } else if (isInserting) {
      context.missing(_pgnMeta);
    }
    if (data.containsKey('clock')) {
      context.handle(
        _clockMeta,
        clock.isAcceptableOrUnknown(data['clock']!, _clockMeta),
      );
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    if (data.containsKey('move_count')) {
      context.handle(
        _moveCountMeta,
        moveCount.isAcceptableOrUnknown(data['move_count']!, _moveCountMeta),
      );
    } else if (isInserting) {
      context.missing(_moveCountMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedGame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedGame(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pgn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pgn'],
      )!,
      headers: $SavedGamesTable.$converterheaders.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}headers'],
        )!,
      ),
      clock: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clock'],
      ),
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
      moveCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}move_count'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavedGamesTable createAlias(String alias) {
    return $SavedGamesTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, String>, String> $converterheaders =
      const _HeadersConverter();
}

class SavedGame extends DataClass implements Insertable<SavedGame> {
  final int id;
  final String pgn;

  /// Заголовки PGN (JSON): у импортированных партий — имена игроков,
  /// турнир и т.п. При пересохранении партии они не теряются.
  final Map<String, String> headers;

  /// Время сторон по полуходам, если партия играется с часами.
  final String? clock;

  /// На каком ходу стоит доска — чтобы продолжить с того же места.
  final int ply;
  final int moveCount;

  /// Результат как в PGN: `1-0`, `0-1`, `1/2-1/2` или `*` — не закончена.
  final String result;
  final DateTime createdAt;

  /// Порядок записи внутри базы. Ноль оставляем партиям из старой схемы.
  final int revision;
  final DateTime updatedAt;
  const SavedGame({
    required this.id,
    required this.pgn,
    required this.headers,
    this.clock,
    required this.ply,
    required this.moveCount,
    required this.result,
    required this.createdAt,
    required this.revision,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pgn'] = Variable<String>(pgn);
    {
      map['headers'] = Variable<String>(
        $SavedGamesTable.$converterheaders.toSql(headers),
      );
    }
    if (!nullToAbsent || clock != null) {
      map['clock'] = Variable<String>(clock);
    }
    map['ply'] = Variable<int>(ply);
    map['move_count'] = Variable<int>(moveCount);
    map['result'] = Variable<String>(result);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['revision'] = Variable<int>(revision);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedGamesCompanion toCompanion(bool nullToAbsent) {
    return SavedGamesCompanion(
      id: Value(id),
      pgn: Value(pgn),
      headers: Value(headers),
      clock: clock == null && nullToAbsent
          ? const Value.absent()
          : Value(clock),
      ply: Value(ply),
      moveCount: Value(moveCount),
      result: Value(result),
      createdAt: Value(createdAt),
      revision: Value(revision),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedGame.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedGame(
      id: serializer.fromJson<int>(json['id']),
      pgn: serializer.fromJson<String>(json['pgn']),
      headers: serializer.fromJson<Map<String, String>>(json['headers']),
      clock: serializer.fromJson<String?>(json['clock']),
      ply: serializer.fromJson<int>(json['ply']),
      moveCount: serializer.fromJson<int>(json['moveCount']),
      result: serializer.fromJson<String>(json['result']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      revision: serializer.fromJson<int>(json['revision']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pgn': serializer.toJson<String>(pgn),
      'headers': serializer.toJson<Map<String, String>>(headers),
      'clock': serializer.toJson<String?>(clock),
      'ply': serializer.toJson<int>(ply),
      'moveCount': serializer.toJson<int>(moveCount),
      'result': serializer.toJson<String>(result),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'revision': serializer.toJson<int>(revision),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedGame copyWith({
    int? id,
    String? pgn,
    Map<String, String>? headers,
    Value<String?> clock = const Value.absent(),
    int? ply,
    int? moveCount,
    String? result,
    DateTime? createdAt,
    int? revision,
    DateTime? updatedAt,
  }) => SavedGame(
    id: id ?? this.id,
    pgn: pgn ?? this.pgn,
    headers: headers ?? this.headers,
    clock: clock.present ? clock.value : this.clock,
    ply: ply ?? this.ply,
    moveCount: moveCount ?? this.moveCount,
    result: result ?? this.result,
    createdAt: createdAt ?? this.createdAt,
    revision: revision ?? this.revision,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavedGame copyWithCompanion(SavedGamesCompanion data) {
    return SavedGame(
      id: data.id.present ? data.id.value : this.id,
      pgn: data.pgn.present ? data.pgn.value : this.pgn,
      headers: data.headers.present ? data.headers.value : this.headers,
      clock: data.clock.present ? data.clock.value : this.clock,
      ply: data.ply.present ? data.ply.value : this.ply,
      moveCount: data.moveCount.present ? data.moveCount.value : this.moveCount,
      result: data.result.present ? data.result.value : this.result,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      revision: data.revision.present ? data.revision.value : this.revision,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedGame(')
          ..write('id: $id, ')
          ..write('pgn: $pgn, ')
          ..write('headers: $headers, ')
          ..write('clock: $clock, ')
          ..write('ply: $ply, ')
          ..write('moveCount: $moveCount, ')
          ..write('result: $result, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pgn,
    headers,
    clock,
    ply,
    moveCount,
    result,
    createdAt,
    revision,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedGame &&
          other.id == this.id &&
          other.pgn == this.pgn &&
          other.headers == this.headers &&
          other.clock == this.clock &&
          other.ply == this.ply &&
          other.moveCount == this.moveCount &&
          other.result == this.result &&
          other.createdAt == this.createdAt &&
          other.revision == this.revision &&
          other.updatedAt == this.updatedAt);
}

class SavedGamesCompanion extends UpdateCompanion<SavedGame> {
  final Value<int> id;
  final Value<String> pgn;
  final Value<Map<String, String>> headers;
  final Value<String?> clock;
  final Value<int> ply;
  final Value<int> moveCount;
  final Value<String> result;
  final Value<DateTime> createdAt;
  final Value<int> revision;
  final Value<DateTime> updatedAt;
  const SavedGamesCompanion({
    this.id = const Value.absent(),
    this.pgn = const Value.absent(),
    this.headers = const Value.absent(),
    this.clock = const Value.absent(),
    this.ply = const Value.absent(),
    this.moveCount = const Value.absent(),
    this.result = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavedGamesCompanion.insert({
    this.id = const Value.absent(),
    required String pgn,
    required Map<String, String> headers,
    this.clock = const Value.absent(),
    required int ply,
    required int moveCount,
    required String result,
    required DateTime createdAt,
    this.revision = const Value.absent(),
    required DateTime updatedAt,
  }) : pgn = Value(pgn),
       headers = Value(headers),
       ply = Value(ply),
       moveCount = Value(moveCount),
       result = Value(result),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SavedGame> custom({
    Expression<int>? id,
    Expression<String>? pgn,
    Expression<String>? headers,
    Expression<String>? clock,
    Expression<int>? ply,
    Expression<int>? moveCount,
    Expression<String>? result,
    Expression<DateTime>? createdAt,
    Expression<int>? revision,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pgn != null) 'pgn': pgn,
      if (headers != null) 'headers': headers,
      if (clock != null) 'clock': clock,
      if (ply != null) 'ply': ply,
      if (moveCount != null) 'move_count': moveCount,
      if (result != null) 'result': result,
      if (createdAt != null) 'created_at': createdAt,
      if (revision != null) 'revision': revision,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavedGamesCompanion copyWith({
    Value<int>? id,
    Value<String>? pgn,
    Value<Map<String, String>>? headers,
    Value<String?>? clock,
    Value<int>? ply,
    Value<int>? moveCount,
    Value<String>? result,
    Value<DateTime>? createdAt,
    Value<int>? revision,
    Value<DateTime>? updatedAt,
  }) {
    return SavedGamesCompanion(
      id: id ?? this.id,
      pgn: pgn ?? this.pgn,
      headers: headers ?? this.headers,
      clock: clock ?? this.clock,
      ply: ply ?? this.ply,
      moveCount: moveCount ?? this.moveCount,
      result: result ?? this.result,
      createdAt: createdAt ?? this.createdAt,
      revision: revision ?? this.revision,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pgn.present) {
      map['pgn'] = Variable<String>(pgn.value);
    }
    if (headers.present) {
      map['headers'] = Variable<String>(
        $SavedGamesTable.$converterheaders.toSql(headers.value),
      );
    }
    if (clock.present) {
      map['clock'] = Variable<String>(clock.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    if (moveCount.present) {
      map['move_count'] = Variable<int>(moveCount.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedGamesCompanion(')
          ..write('id: $id, ')
          ..write('pgn: $pgn, ')
          ..write('headers: $headers, ')
          ..write('clock: $clock, ')
          ..write('ply: $ply, ')
          ..write('moveCount: $moveCount, ')
          ..write('result: $result, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HistoricalGamesTable extends HistoricalGames
    with TableInfo<$HistoricalGamesTable, HistoricalGame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoricalGamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _whiteMeta = const VerificationMeta('white');
  @override
  late final GeneratedColumn<String> white = GeneratedColumn<String>(
    'white',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blackMeta = const VerificationMeta('black');
  @override
  late final GeneratedColumn<String> black = GeneratedColumn<String>(
    'black',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  @override
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pgnMeta = const VerificationMeta('pgn');
  @override
  late final GeneratedColumn<String> pgn = GeneratedColumn<String>(
    'pgn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    white,
    black,
    year,
    event,
    result,
    pgn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historical_games';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoricalGame> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('white')) {
      context.handle(
        _whiteMeta,
        white.isAcceptableOrUnknown(data['white']!, _whiteMeta),
      );
    } else if (isInserting) {
      context.missing(_whiteMeta);
    }
    if (data.containsKey('black')) {
      context.handle(
        _blackMeta,
        black.isAcceptableOrUnknown(data['black']!, _blackMeta),
      );
    } else if (isInserting) {
      context.missing(_blackMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('pgn')) {
      context.handle(
        _pgnMeta,
        pgn.isAcceptableOrUnknown(data['pgn']!, _pgnMeta),
      );
    } else if (isInserting) {
      context.missing(_pgnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoricalGame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoricalGame(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      white: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}white'],
      )!,
      black: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}black'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      pgn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pgn'],
      )!,
    );
  }

  @override
  $HistoricalGamesTable createAlias(String alias) {
    return $HistoricalGamesTable(attachedDatabase, alias);
  }
}

class HistoricalGame extends DataClass implements Insertable<HistoricalGame> {
  final int id;
  final String white;
  final String black;
  final int? year;
  final String event;
  final String result;
  final String pgn;
  const HistoricalGame({
    required this.id,
    required this.white,
    required this.black,
    this.year,
    required this.event,
    required this.result,
    required this.pgn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['white'] = Variable<String>(white);
    map['black'] = Variable<String>(black);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['event'] = Variable<String>(event);
    map['result'] = Variable<String>(result);
    map['pgn'] = Variable<String>(pgn);
    return map;
  }

  HistoricalGamesCompanion toCompanion(bool nullToAbsent) {
    return HistoricalGamesCompanion(
      id: Value(id),
      white: Value(white),
      black: Value(black),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      event: Value(event),
      result: Value(result),
      pgn: Value(pgn),
    );
  }

  factory HistoricalGame.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoricalGame(
      id: serializer.fromJson<int>(json['id']),
      white: serializer.fromJson<String>(json['white']),
      black: serializer.fromJson<String>(json['black']),
      year: serializer.fromJson<int?>(json['year']),
      event: serializer.fromJson<String>(json['event']),
      result: serializer.fromJson<String>(json['result']),
      pgn: serializer.fromJson<String>(json['pgn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'white': serializer.toJson<String>(white),
      'black': serializer.toJson<String>(black),
      'year': serializer.toJson<int?>(year),
      'event': serializer.toJson<String>(event),
      'result': serializer.toJson<String>(result),
      'pgn': serializer.toJson<String>(pgn),
    };
  }

  HistoricalGame copyWith({
    int? id,
    String? white,
    String? black,
    Value<int?> year = const Value.absent(),
    String? event,
    String? result,
    String? pgn,
  }) => HistoricalGame(
    id: id ?? this.id,
    white: white ?? this.white,
    black: black ?? this.black,
    year: year.present ? year.value : this.year,
    event: event ?? this.event,
    result: result ?? this.result,
    pgn: pgn ?? this.pgn,
  );
  HistoricalGame copyWithCompanion(HistoricalGamesCompanion data) {
    return HistoricalGame(
      id: data.id.present ? data.id.value : this.id,
      white: data.white.present ? data.white.value : this.white,
      black: data.black.present ? data.black.value : this.black,
      year: data.year.present ? data.year.value : this.year,
      event: data.event.present ? data.event.value : this.event,
      result: data.result.present ? data.result.value : this.result,
      pgn: data.pgn.present ? data.pgn.value : this.pgn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoricalGame(')
          ..write('id: $id, ')
          ..write('white: $white, ')
          ..write('black: $black, ')
          ..write('year: $year, ')
          ..write('event: $event, ')
          ..write('result: $result, ')
          ..write('pgn: $pgn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, white, black, year, event, result, pgn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoricalGame &&
          other.id == this.id &&
          other.white == this.white &&
          other.black == this.black &&
          other.year == this.year &&
          other.event == this.event &&
          other.result == this.result &&
          other.pgn == this.pgn);
}

class HistoricalGamesCompanion extends UpdateCompanion<HistoricalGame> {
  final Value<int> id;
  final Value<String> white;
  final Value<String> black;
  final Value<int?> year;
  final Value<String> event;
  final Value<String> result;
  final Value<String> pgn;
  const HistoricalGamesCompanion({
    this.id = const Value.absent(),
    this.white = const Value.absent(),
    this.black = const Value.absent(),
    this.year = const Value.absent(),
    this.event = const Value.absent(),
    this.result = const Value.absent(),
    this.pgn = const Value.absent(),
  });
  HistoricalGamesCompanion.insert({
    this.id = const Value.absent(),
    required String white,
    required String black,
    this.year = const Value.absent(),
    required String event,
    required String result,
    required String pgn,
  }) : white = Value(white),
       black = Value(black),
       event = Value(event),
       result = Value(result),
       pgn = Value(pgn);
  static Insertable<HistoricalGame> custom({
    Expression<int>? id,
    Expression<String>? white,
    Expression<String>? black,
    Expression<int>? year,
    Expression<String>? event,
    Expression<String>? result,
    Expression<String>? pgn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (white != null) 'white': white,
      if (black != null) 'black': black,
      if (year != null) 'year': year,
      if (event != null) 'event': event,
      if (result != null) 'result': result,
      if (pgn != null) 'pgn': pgn,
    });
  }

  HistoricalGamesCompanion copyWith({
    Value<int>? id,
    Value<String>? white,
    Value<String>? black,
    Value<int?>? year,
    Value<String>? event,
    Value<String>? result,
    Value<String>? pgn,
  }) {
    return HistoricalGamesCompanion(
      id: id ?? this.id,
      white: white ?? this.white,
      black: black ?? this.black,
      year: year ?? this.year,
      event: event ?? this.event,
      result: result ?? this.result,
      pgn: pgn ?? this.pgn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (white.present) {
      map['white'] = Variable<String>(white.value);
    }
    if (black.present) {
      map['black'] = Variable<String>(black.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (pgn.present) {
      map['pgn'] = Variable<String>(pgn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoricalGamesCompanion(')
          ..write('id: $id, ')
          ..write('white: $white, ')
          ..write('black: $black, ')
          ..write('year: $year, ')
          ..write('event: $event, ')
          ..write('result: $result, ')
          ..write('pgn: $pgn')
          ..write(')'))
        .toString();
  }
}

class $PositionEntriesTable extends PositionEntries
    with TableInfo<$PositionEntriesTable, PositionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _epdMeta = const VerificationMeta('epd');
  @override
  late final GeneratedColumn<String> epd = GeneratedColumn<String>(
    'epd',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES historical_games (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [epd, gameId, ply];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('epd')) {
      context.handle(
        _epdMeta,
        epd.isAcceptableOrUnknown(data['epd']!, _epdMeta),
      );
    } else if (isInserting) {
      context.missing(_epdMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {epd, gameId};
  @override
  PositionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionEntry(
      epd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epd'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      )!,
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
    );
  }

  @override
  $PositionEntriesTable createAlias(String alias) {
    return $PositionEntriesTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class PositionEntry extends DataClass implements Insertable<PositionEntry> {
  final String epd;
  final int gameId;
  final int ply;
  const PositionEntry({
    required this.epd,
    required this.gameId,
    required this.ply,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['epd'] = Variable<String>(epd);
    map['game_id'] = Variable<int>(gameId);
    map['ply'] = Variable<int>(ply);
    return map;
  }

  PositionEntriesCompanion toCompanion(bool nullToAbsent) {
    return PositionEntriesCompanion(
      epd: Value(epd),
      gameId: Value(gameId),
      ply: Value(ply),
    );
  }

  factory PositionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionEntry(
      epd: serializer.fromJson<String>(json['epd']),
      gameId: serializer.fromJson<int>(json['gameId']),
      ply: serializer.fromJson<int>(json['ply']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'epd': serializer.toJson<String>(epd),
      'gameId': serializer.toJson<int>(gameId),
      'ply': serializer.toJson<int>(ply),
    };
  }

  PositionEntry copyWith({String? epd, int? gameId, int? ply}) => PositionEntry(
    epd: epd ?? this.epd,
    gameId: gameId ?? this.gameId,
    ply: ply ?? this.ply,
  );
  PositionEntry copyWithCompanion(PositionEntriesCompanion data) {
    return PositionEntry(
      epd: data.epd.present ? data.epd.value : this.epd,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      ply: data.ply.present ? data.ply.value : this.ply,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionEntry(')
          ..write('epd: $epd, ')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(epd, gameId, ply);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionEntry &&
          other.epd == this.epd &&
          other.gameId == this.gameId &&
          other.ply == this.ply);
}

class PositionEntriesCompanion extends UpdateCompanion<PositionEntry> {
  final Value<String> epd;
  final Value<int> gameId;
  final Value<int> ply;
  const PositionEntriesCompanion({
    this.epd = const Value.absent(),
    this.gameId = const Value.absent(),
    this.ply = const Value.absent(),
  });
  PositionEntriesCompanion.insert({
    required String epd,
    required int gameId,
    required int ply,
  }) : epd = Value(epd),
       gameId = Value(gameId),
       ply = Value(ply);
  static Insertable<PositionEntry> custom({
    Expression<String>? epd,
    Expression<int>? gameId,
    Expression<int>? ply,
  }) {
    return RawValuesInsertable({
      if (epd != null) 'epd': epd,
      if (gameId != null) 'game_id': gameId,
      if (ply != null) 'ply': ply,
    });
  }

  PositionEntriesCompanion copyWith({
    Value<String>? epd,
    Value<int>? gameId,
    Value<int>? ply,
  }) {
    return PositionEntriesCompanion(
      epd: epd ?? this.epd,
      gameId: gameId ?? this.gameId,
      ply: ply ?? this.ply,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (epd.present) {
      map['epd'] = Variable<String>(epd.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionEntriesCompanion(')
          ..write('epd: $epd, ')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, Preferences> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeMode, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThemeMode>($UserPreferencesTable.$convertertheme);
  @override
  late final GeneratedColumnWithTypeConverter<PlayerColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlayerColor>($UserPreferencesTable.$convertercolor);
  static const VerificationMeta _skillMeta = const VerificationMeta('skill');
  @override
  late final GeneratedColumn<int> skill = GeneratedColumn<int>(
    'skill',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beginnerMeta = const VerificationMeta(
    'beginner',
  );
  @override
  late final GeneratedColumn<bool> beginner = GeneratedColumn<bool>(
    'beginner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("beginner" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rotateMeta = const VerificationMeta('rotate');
  @override
  late final GeneratedColumn<bool> rotate = GeneratedColumn<bool>(
    'rotate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rotate" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hintsMeta = const VerificationMeta('hints');
  @override
  late final GeneratedColumn<bool> hints = GeneratedColumn<bool>(
    'hints',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hints" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    theme,
    color,
    skill,
    beginner,
    rotate,
    hints,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preferences> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('skill')) {
      context.handle(
        _skillMeta,
        skill.isAcceptableOrUnknown(data['skill']!, _skillMeta),
      );
    } else if (isInserting) {
      context.missing(_skillMeta);
    }
    if (data.containsKey('beginner')) {
      context.handle(
        _beginnerMeta,
        beginner.isAcceptableOrUnknown(data['beginner']!, _beginnerMeta),
      );
    } else if (isInserting) {
      context.missing(_beginnerMeta);
    }
    if (data.containsKey('rotate')) {
      context.handle(
        _rotateMeta,
        rotate.isAcceptableOrUnknown(data['rotate']!, _rotateMeta),
      );
    } else if (isInserting) {
      context.missing(_rotateMeta);
    }
    if (data.containsKey('hints')) {
      context.handle(
        _hintsMeta,
        hints.isAcceptableOrUnknown(data['hints']!, _hintsMeta),
      );
    } else if (isInserting) {
      context.missing(_hintsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preferences map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preferences(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      theme: $UserPreferencesTable.$convertertheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        )!,
      ),
      color: $UserPreferencesTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      skill: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skill'],
      )!,
      beginner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}beginner'],
      )!,
      rotate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rotate'],
      )!,
      hints: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hints'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThemeMode, String, String> $convertertheme =
      const EnumNameConverter<ThemeMode>(ThemeMode.values);
  static JsonTypeConverter2<PlayerColor, String, String> $convertercolor =
      const EnumNameConverter<PlayerColor>(PlayerColor.values);
}

class Preferences extends DataClass implements Insertable<Preferences> {
  final int id;
  final ThemeMode theme;
  final PlayerColor color;
  final int skill;
  final bool beginner;
  final bool rotate;
  final bool hints;
  const Preferences({
    required this.id,
    required this.theme,
    required this.color,
    required this.skill,
    required this.beginner,
    required this.rotate,
    required this.hints,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['theme'] = Variable<String>(
        $UserPreferencesTable.$convertertheme.toSql(theme),
      );
    }
    {
      map['color'] = Variable<String>(
        $UserPreferencesTable.$convertercolor.toSql(color),
      );
    }
    map['skill'] = Variable<int>(skill);
    map['beginner'] = Variable<bool>(beginner);
    map['rotate'] = Variable<bool>(rotate);
    map['hints'] = Variable<bool>(hints);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      id: Value(id),
      theme: Value(theme),
      color: Value(color),
      skill: Value(skill),
      beginner: Value(beginner),
      rotate: Value(rotate),
      hints: Value(hints),
    );
  }

  factory Preferences.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preferences(
      id: serializer.fromJson<int>(json['id']),
      theme: $UserPreferencesTable.$convertertheme.fromJson(
        serializer.fromJson<String>(json['theme']),
      ),
      color: $UserPreferencesTable.$convertercolor.fromJson(
        serializer.fromJson<String>(json['color']),
      ),
      skill: serializer.fromJson<int>(json['skill']),
      beginner: serializer.fromJson<bool>(json['beginner']),
      rotate: serializer.fromJson<bool>(json['rotate']),
      hints: serializer.fromJson<bool>(json['hints']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'theme': serializer.toJson<String>(
        $UserPreferencesTable.$convertertheme.toJson(theme),
      ),
      'color': serializer.toJson<String>(
        $UserPreferencesTable.$convertercolor.toJson(color),
      ),
      'skill': serializer.toJson<int>(skill),
      'beginner': serializer.toJson<bool>(beginner),
      'rotate': serializer.toJson<bool>(rotate),
      'hints': serializer.toJson<bool>(hints),
    };
  }

  Preferences copyWith({
    int? id,
    ThemeMode? theme,
    PlayerColor? color,
    int? skill,
    bool? beginner,
    bool? rotate,
    bool? hints,
  }) => Preferences(
    id: id ?? this.id,
    theme: theme ?? this.theme,
    color: color ?? this.color,
    skill: skill ?? this.skill,
    beginner: beginner ?? this.beginner,
    rotate: rotate ?? this.rotate,
    hints: hints ?? this.hints,
  );
  Preferences copyWithCompanion(UserPreferencesCompanion data) {
    return Preferences(
      id: data.id.present ? data.id.value : this.id,
      theme: data.theme.present ? data.theme.value : this.theme,
      color: data.color.present ? data.color.value : this.color,
      skill: data.skill.present ? data.skill.value : this.skill,
      beginner: data.beginner.present ? data.beginner.value : this.beginner,
      rotate: data.rotate.present ? data.rotate.value : this.rotate,
      hints: data.hints.present ? data.hints.value : this.hints,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preferences(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('color: $color, ')
          ..write('skill: $skill, ')
          ..write('beginner: $beginner, ')
          ..write('rotate: $rotate, ')
          ..write('hints: $hints')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, theme, color, skill, beginner, rotate, hints);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preferences &&
          other.id == this.id &&
          other.theme == this.theme &&
          other.color == this.color &&
          other.skill == this.skill &&
          other.beginner == this.beginner &&
          other.rotate == this.rotate &&
          other.hints == this.hints);
}

class UserPreferencesCompanion extends UpdateCompanion<Preferences> {
  final Value<int> id;
  final Value<ThemeMode> theme;
  final Value<PlayerColor> color;
  final Value<int> skill;
  final Value<bool> beginner;
  final Value<bool> rotate;
  final Value<bool> hints;
  const UserPreferencesCompanion({
    this.id = const Value.absent(),
    this.theme = const Value.absent(),
    this.color = const Value.absent(),
    this.skill = const Value.absent(),
    this.beginner = const Value.absent(),
    this.rotate = const Value.absent(),
    this.hints = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    this.id = const Value.absent(),
    required ThemeMode theme,
    required PlayerColor color,
    required int skill,
    required bool beginner,
    required bool rotate,
    required bool hints,
  }) : theme = Value(theme),
       color = Value(color),
       skill = Value(skill),
       beginner = Value(beginner),
       rotate = Value(rotate),
       hints = Value(hints);
  static Insertable<Preferences> custom({
    Expression<int>? id,
    Expression<String>? theme,
    Expression<String>? color,
    Expression<int>? skill,
    Expression<bool>? beginner,
    Expression<bool>? rotate,
    Expression<bool>? hints,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (theme != null) 'theme': theme,
      if (color != null) 'color': color,
      if (skill != null) 'skill': skill,
      if (beginner != null) 'beginner': beginner,
      if (rotate != null) 'rotate': rotate,
      if (hints != null) 'hints': hints,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<int>? id,
    Value<ThemeMode>? theme,
    Value<PlayerColor>? color,
    Value<int>? skill,
    Value<bool>? beginner,
    Value<bool>? rotate,
    Value<bool>? hints,
  }) {
    return UserPreferencesCompanion(
      id: id ?? this.id,
      theme: theme ?? this.theme,
      color: color ?? this.color,
      skill: skill ?? this.skill,
      beginner: beginner ?? this.beginner,
      rotate: rotate ?? this.rotate,
      hints: hints ?? this.hints,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $UserPreferencesTable.$convertertheme.toSql(theme.value),
      );
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $UserPreferencesTable.$convertercolor.toSql(color.value),
      );
    }
    if (skill.present) {
      map['skill'] = Variable<int>(skill.value);
    }
    if (beginner.present) {
      map['beginner'] = Variable<bool>(beginner.value);
    }
    if (rotate.present) {
      map['rotate'] = Variable<bool>(rotate.value);
    }
    if (hints.present) {
      map['hints'] = Variable<bool>(hints.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('color: $color, ')
          ..write('skill: $skill, ')
          ..write('beginner: $beginner, ')
          ..write('rotate: $rotate, ')
          ..write('hints: $hints')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedGamesTable savedGames = $SavedGamesTable(this);
  late final $HistoricalGamesTable historicalGames = $HistoricalGamesTable(
    this,
  );
  late final $PositionEntriesTable positionEntries = $PositionEntriesTable(
    this,
  );
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedGames,
    historicalGames,
    positionEntries,
    userPreferences,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'historical_games',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('position_entries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SavedGamesTableCreateCompanionBuilder = SavedGamesCompanion Function({
  Value<int> id,
  required String pgn,
  required Map<String, String> headers,
  Value<String?> clock,
  required int ply,
  required int moveCount,
  required String result,
  required DateTime createdAt,
  Value<int> revision,
  required DateTime updatedAt,
});
typedef $$SavedGamesTableUpdateCompanionBuilder = SavedGamesCompanion Function({
  Value<int> id,
  Value<String> pgn,
  Value<Map<String, String>> headers,
  Value<String?> clock,
  Value<int> ply,
  Value<int> moveCount,
  Value<String> result,
  Value<DateTime> createdAt,
  Value<int> revision,
  Value<DateTime> updatedAt,
});

class $$SavedGamesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedGamesTable> {
  $$SavedGamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, String>,
    Map<String, String>,
    String
  >
  get headers => $composableBuilder(
    column: $table.headers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get clock => $composableBuilder(
    column: $table.clock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moveCount => $composableBuilder(
    column: $table.moveCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedGamesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedGamesTable> {
  $$SavedGamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headers => $composableBuilder(
    column: $table.headers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clock => $composableBuilder(
    column: $table.clock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moveCount => $composableBuilder(
    column: $table.moveCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedGamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedGamesTable> {
  $$SavedGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pgn =>
      $composableBuilder(column: $table.pgn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, String>, String> get headers =>
      $composableBuilder(column: $table.headers, builder: (column) => column);

  GeneratedColumn<String> get clock =>
      $composableBuilder(column: $table.clock, builder: (column) => column);

  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  GeneratedColumn<int> get moveCount =>
      $composableBuilder(column: $table.moveCount, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedGamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedGamesTable,
          SavedGame,
          $$SavedGamesTableFilterComposer,
          $$SavedGamesTableOrderingComposer,
          $$SavedGamesTableAnnotationComposer,
          $$SavedGamesTableCreateCompanionBuilder,
          $$SavedGamesTableUpdateCompanionBuilder,
          (
            SavedGame,
            BaseReferences<_$AppDatabase, $SavedGamesTable, SavedGame>,
          ),
          SavedGame,
          PrefetchHooks Function()
        > {
  $$SavedGamesTableTableManager(_$AppDatabase db, $SavedGamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pgn = const Value.absent(),
                Value<Map<String, String>> headers = const Value.absent(),
                Value<String?> clock = const Value.absent(),
                Value<int> ply = const Value.absent(),
                Value<int> moveCount = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SavedGamesCompanion(
                id: id,
                pgn: pgn,
                headers: headers,
                clock: clock,
                ply: ply,
                moveCount: moveCount,
                result: result,
                createdAt: createdAt,
                revision: revision,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String pgn,
                required Map<String, String> headers,
                Value<String?> clock = const Value.absent(),
                required int ply,
                required int moveCount,
                required String result,
                required DateTime createdAt,
                Value<int> revision = const Value.absent(),
                required DateTime updatedAt,
              }) => SavedGamesCompanion.insert(
                id: id,
                pgn: pgn,
                headers: headers,
                clock: clock,
                ply: ply,
                moveCount: moveCount,
                result: result,
                createdAt: createdAt,
                revision: revision,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedGamesTable, SavedGame>(table),
                  BaseReferences<_$AppDatabase, $SavedGamesTable, SavedGame>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedGamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedGamesTable,
      SavedGame,
      $$SavedGamesTableFilterComposer,
      $$SavedGamesTableOrderingComposer,
      $$SavedGamesTableAnnotationComposer,
      $$SavedGamesTableCreateCompanionBuilder,
      $$SavedGamesTableUpdateCompanionBuilder,
      (SavedGame, BaseReferences<_$AppDatabase, $SavedGamesTable, SavedGame>),
      SavedGame,
      PrefetchHooks Function()
    >;
typedef $$HistoricalGamesTableCreateCompanionBuilder =
    HistoricalGamesCompanion Function({
      Value<int> id,
      required String white,
      required String black,
      Value<int?> year,
      required String event,
      required String result,
      required String pgn,
    });
typedef $$HistoricalGamesTableUpdateCompanionBuilder =
    HistoricalGamesCompanion Function({
      Value<int> id,
      Value<String> white,
      Value<String> black,
      Value<int?> year,
      Value<String> event,
      Value<String> result,
      Value<String> pgn,
    });

final class $$HistoricalGamesTableReferences
    extends
        BaseReferences<_$AppDatabase, $HistoricalGamesTable, HistoricalGame> {
  $$HistoricalGamesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PositionEntriesTable, List<PositionEntry>>
  _positionEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.positionEntries,
    aliasName: 'historical_games__id__position_entries__game_id',
  );

  $$PositionEntriesTableProcessedTableManager get positionEntriesRefs {
    final manager = $$PositionEntriesTableTableManager(
      $_db,
      $_db.positionEntries,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _positionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HistoricalGamesTableFilterComposer
    extends Composer<_$AppDatabase, $HistoricalGamesTable> {
  $$HistoricalGamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get white => $composableBuilder(
    column: $table.white,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get black => $composableBuilder(
    column: $table.black,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> positionEntriesRefs(
    Expression<bool> Function($$PositionEntriesTableFilterComposer f) f,
  ) {
    final $$PositionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionEntries,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.positionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HistoricalGamesTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoricalGamesTable> {
  $$HistoricalGamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get white => $composableBuilder(
    column: $table.white,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get black => $composableBuilder(
    column: $table.black,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoricalGamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoricalGamesTable> {
  $$HistoricalGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get white =>
      $composableBuilder(column: $table.white, builder: (column) => column);

  GeneratedColumn<String> get black =>
      $composableBuilder(column: $table.black, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get pgn =>
      $composableBuilder(column: $table.pgn, builder: (column) => column);

  Expression<T> positionEntriesRefs<T extends Object>(
    Expression<T> Function($$PositionEntriesTableAnnotationComposer a) f,
  ) {
    final $$PositionEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionEntries,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.positionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HistoricalGamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoricalGamesTable,
          HistoricalGame,
          $$HistoricalGamesTableFilterComposer,
          $$HistoricalGamesTableOrderingComposer,
          $$HistoricalGamesTableAnnotationComposer,
          $$HistoricalGamesTableCreateCompanionBuilder,
          $$HistoricalGamesTableUpdateCompanionBuilder,
          (HistoricalGame, $$HistoricalGamesTableReferences),
          HistoricalGame,
          PrefetchHooks Function({bool positionEntriesRefs})
        > {
  $$HistoricalGamesTableTableManager(
    _$AppDatabase db,
    $HistoricalGamesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoricalGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoricalGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoricalGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> white = const Value.absent(),
                Value<String> black = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> event = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String> pgn = const Value.absent(),
              }) => HistoricalGamesCompanion(
                id: id,
                white: white,
                black: black,
                year: year,
                event: event,
                result: result,
                pgn: pgn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String white,
                required String black,
                Value<int?> year = const Value.absent(),
                required String event,
                required String result,
                required String pgn,
              }) => HistoricalGamesCompanion.insert(
                id: id,
                white: white,
                black: black,
                year: year,
                event: event,
                result: result,
                pgn: pgn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoricalGamesTable, HistoricalGame>(table),
                  $$HistoricalGamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({positionEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (positionEntriesRefs) db.positionEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (positionEntriesRefs)
                    await $_getPrefetchedData<
                      HistoricalGame,
                      $HistoricalGamesTable,
                      PositionEntry
                    >(
                      currentTable: table,
                      referencedTable: $$HistoricalGamesTableReferences
                          ._positionEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HistoricalGamesTableReferences(
                            db,
                            table,
                            p0,
                          ).positionEntriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.gameId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HistoricalGamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoricalGamesTable,
      HistoricalGame,
      $$HistoricalGamesTableFilterComposer,
      $$HistoricalGamesTableOrderingComposer,
      $$HistoricalGamesTableAnnotationComposer,
      $$HistoricalGamesTableCreateCompanionBuilder,
      $$HistoricalGamesTableUpdateCompanionBuilder,
      (HistoricalGame, $$HistoricalGamesTableReferences),
      HistoricalGame,
      PrefetchHooks Function({bool positionEntriesRefs})
    >;
typedef $$PositionEntriesTableCreateCompanionBuilder =
    PositionEntriesCompanion Function({
      required String epd,
      required int gameId,
      required int ply,
    });
typedef $$PositionEntriesTableUpdateCompanionBuilder =
    PositionEntriesCompanion Function({
      Value<String> epd,
      Value<int> gameId,
      Value<int> ply,
    });

final class $$PositionEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PositionEntriesTable, PositionEntry> {
  $$PositionEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HistoricalGamesTable _gameIdTable(_$AppDatabase db) => db
      .historicalGames
      .createAlias('position_entries__game_id__historical_games__id');

  $$HistoricalGamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<int>('game_id')!;

    final manager = $$HistoricalGamesTableTableManager(
      $_db,
      $_db.historicalGames,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PositionEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PositionEntriesTable> {
  $$PositionEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get epd => $composableBuilder(
    column: $table.epd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  $$HistoricalGamesTableFilterComposer get gameId {
    final $$HistoricalGamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.historicalGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoricalGamesTableFilterComposer(
            $db: $db,
            $table: $db.historicalGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionEntriesTable> {
  $$PositionEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get epd => $composableBuilder(
    column: $table.epd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  $$HistoricalGamesTableOrderingComposer get gameId {
    final $$HistoricalGamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.historicalGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoricalGamesTableOrderingComposer(
            $db: $db,
            $table: $db.historicalGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionEntriesTable> {
  $$PositionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get epd =>
      $composableBuilder(column: $table.epd, builder: (column) => column);

  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  $$HistoricalGamesTableAnnotationComposer get gameId {
    final $$HistoricalGamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.historicalGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoricalGamesTableAnnotationComposer(
            $db: $db,
            $table: $db.historicalGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionEntriesTable,
          PositionEntry,
          $$PositionEntriesTableFilterComposer,
          $$PositionEntriesTableOrderingComposer,
          $$PositionEntriesTableAnnotationComposer,
          $$PositionEntriesTableCreateCompanionBuilder,
          $$PositionEntriesTableUpdateCompanionBuilder,
          (PositionEntry, $$PositionEntriesTableReferences),
          PositionEntry,
          PrefetchHooks Function({bool gameId})
        > {
  $$PositionEntriesTableTableManager(
    _$AppDatabase db,
    $PositionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> epd = const Value.absent(),
            Value<int> gameId = const Value.absent(),
            Value<int> ply = const Value.absent(),
          }) => PositionEntriesCompanion(epd: epd, gameId: gameId, ply: ply),
          createCompanionCallback:
              ({required String epd, required int gameId, required int ply}) =>
                  PositionEntriesCompanion.insert(
                    epd: epd,
                    gameId: gameId,
                    ply: ply,
                  ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionEntriesTable, PositionEntry>(table),
                  $$PositionEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameId,
                        referencedTable: $$PositionEntriesTableReferences
                            ._gameIdTable(db),
                        referencedColumn: $$PositionEntriesTableReferences
                            ._gameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PositionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionEntriesTable,
      PositionEntry,
      $$PositionEntriesTableFilterComposer,
      $$PositionEntriesTableOrderingComposer,
      $$PositionEntriesTableAnnotationComposer,
      $$PositionEntriesTableCreateCompanionBuilder,
      $$PositionEntriesTableUpdateCompanionBuilder,
      (PositionEntry, $$PositionEntriesTableReferences),
      PositionEntry,
      PrefetchHooks Function({bool gameId})
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> id,
      required ThemeMode theme,
      required PlayerColor color,
      required int skill,
      required bool beginner,
      required bool rotate,
      required bool hints,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> id,
      Value<ThemeMode> theme,
      Value<PlayerColor> color,
      Value<int> skill,
      Value<bool> beginner,
      Value<bool> rotate,
      Value<bool> hints,
    });

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeMode, ThemeMode, String> get theme =>
      $composableBuilder(
        column: $table.theme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PlayerColor, PlayerColor, String> get color =>
      $composableBuilder(
        column: $table.color,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get beginner => $composableBuilder(
    column: $table.beginner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rotate => $composableBuilder(
    column: $table.rotate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hints => $composableBuilder(
    column: $table.hints,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get beginner => $composableBuilder(
    column: $table.beginner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rotate => $composableBuilder(
    column: $table.rotate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hints => $composableBuilder(
    column: $table.hints,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ThemeMode, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlayerColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get skill =>
      $composableBuilder(column: $table.skill, builder: (column) => column);

  GeneratedColumn<bool> get beginner =>
      $composableBuilder(column: $table.beginner, builder: (column) => column);

  GeneratedColumn<bool> get rotate =>
      $composableBuilder(column: $table.rotate, builder: (column) => column);

  GeneratedColumn<bool> get hints =>
      $composableBuilder(column: $table.hints, builder: (column) => column);
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          Preferences,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (
            Preferences,
            BaseReferences<_$AppDatabase, $UserPreferencesTable, Preferences>,
          ),
          Preferences,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ThemeMode> theme = const Value.absent(),
                Value<PlayerColor> color = const Value.absent(),
                Value<int> skill = const Value.absent(),
                Value<bool> beginner = const Value.absent(),
                Value<bool> rotate = const Value.absent(),
                Value<bool> hints = const Value.absent(),
              }) => UserPreferencesCompanion(
                id: id,
                theme: theme,
                color: color,
                skill: skill,
                beginner: beginner,
                rotate: rotate,
                hints: hints,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ThemeMode theme,
                required PlayerColor color,
                required int skill,
                required bool beginner,
                required bool rotate,
                required bool hints,
              }) => UserPreferencesCompanion.insert(
                id: id,
                theme: theme,
                color: color,
                skill: skill,
                beginner: beginner,
                rotate: rotate,
                hints: hints,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserPreferencesTable, Preferences>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserPreferencesTable,
                    Preferences
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      Preferences,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (
        Preferences,
        BaseReferences<_$AppDatabase, $UserPreferencesTable, Preferences>,
      ),
      Preferences,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedGamesTableTableManager get savedGames =>
      $$SavedGamesTableTableManager(_db, _db.savedGames);
  $$HistoricalGamesTableTableManager get historicalGames =>
      $$HistoricalGamesTableTableManager(_db, _db.historicalGames);
  $$PositionEntriesTableTableManager get positionEntries =>
      $$PositionEntriesTableTableManager(_db, _db.positionEntries);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
}
