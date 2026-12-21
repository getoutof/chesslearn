import 'dart:async';
import 'dart:isolate';

import 'package:dartchess/dartchess.dart';
import 'package:multistockfish/multistockfish.dart';

import 'uci.dart';

/// Один движок на приложение. Владелец сессии должен дождаться [dispose]
/// перед новым запуском. В фоне расчёт можно прервать через [cancel].
class StockfishEngine {
  StockfishEngine._();

  // Встроенная проверка пакета действует только внутри одного изолята.
  static bool _active = false;
  final _events = ReceivePort();
  final _ready = Completer<SendPort>();
  final _closed = Completer<void>();
  final _info = StreamController<UciInfo>.broadcast();
  Completer<BestMove?>? _search;
  SendPort? _commands;
  bool _stopping = false;
  bool _closing = false;
  Timer? _timer;

  Stream<UciInfo> get info => _info.stream;

  static Future<StockfishEngine> start() async {
    if (_active) throw StateError('Stockfish уже запущен');
    _active = true;
    final engine = StockfishEngine._();
    final port = engine._events.sendPort;
    engine._events.listen(engine._receive);
    try {
      await Isolate.spawn(_run, port, onError: port, onExit: port);
    } catch (_) {
      engine._finish();
      rethrow;
    }
    try {
      engine._commands = await engine._ready.future;
      return engine;
    } catch (_) {
      await engine._closed.future;
      rethrow;
    }
  }

  /// Завершается с null при отмене. В матовой или патовой позиции ответ
  /// движка имеет move == null. До bestmove предыдущего поиска новый запрещён.
  Future<BestMove?> search(
    Position position, {
    int? depth,
    Duration? moveTime,
    int multiPv = 1,
    int skill = 20,
  }) {
    if (position is! Chess) {
      throw ArgumentError('Поддерживаются только обычные шахматы');
    }
    if (_closing || _search != null) {
      throw StateError('Движок занят или закрыт');
    }
    if ((depth == null) == (moveTime == null)) {
      throw ArgumentError('Укажите либо depth, либо moveTime');
    }
    RangeError.checkValueInInterval(skill, 0, 20, 'skill');
    RangeError.checkValueInInterval(multiPv, 1, 256, 'multiPv');
    if (depth != null) RangeError.checkValueInInterval(depth, 1, 245, 'depth');
    if (moveTime != null) {
      RangeError.checkValueInInterval(
        moveTime.inMilliseconds,
        1,
        2147483647,
        'moveTime',
      );
    }
    final limit = depth != null
        ? 'depth $depth'
        : 'movetime ${moveTime!.inMilliseconds}';
    final search = _search = Completer<BestMove?>();
    _commands!
      ..send('setoption name Skill Level value $skill')
      ..send('setoption name MultiPV value $multiPv')
      ..send('position fen ${position.fen}')
      ..send('go $limit');
    return search.future;
  }

  /// Общий бюджет времени для экрана игры и проверки уровней на устройстве.
  Future<Move?> playAtLevel(Position position, int skill) async {
    final result = await search(
      position,
      skill: skill,
      moveTime: Duration(milliseconds: 100 + skill * 50),
    );
    return result?.move;
  }

  Future<void> cancel() async {
    final search = _search;
    if (search == null) return;
    if (!_stopping) {
      _stopping = true;
      _commands!.send('stop');
      _timer = Timer(const Duration(seconds: 5), () {
        _fail(TimeoutException('Stockfish не ответил на stop'));
      });
    }
    await search.future;
  }

  Future<void> dispose() {
    if (!_closing) {
      _closing = true;
      _timer?.cancel();
      _search?.complete(null);
      _search = null;
      _commands?.send(null);
    }
    return _closed.future;
  }

  void _receive(Object? event) {
    if (event == null) {
      if (!_closing) _fail(StateError('Stockfish неожиданно завершился'));
      _finish();
    } else if (event is SendPort) {
      _ready.complete(event);
    } else if (event is UciInfo) {
      if (!_stopping && _search != null) _info.add(event);
    } else if (event is BestMove) {
      _timer?.cancel();
      _search?.complete(_stopping ? null : event);
      _search = null;
      _stopping = false;
    } else {
      _fail(StateError('Ошибка Stockfish: $event'));
    }
  }

  void _fail(Object error) {
    if (!_ready.isCompleted) _ready.completeError(error);
    _search?.completeError(error);
    _search = null;
    unawaited(dispose());
  }

  void _finish() {
    _events.close();
    unawaited(_info.close());
    _active = false;
    _closed.complete();
  }
}

/// FFI и разбор потока UCI живут в отдельном изоляте. Сам расчёт
/// multistockfish выполняет в собственном нативном потоке.
Future<void> _run(SendPort events) async {
  final commands = ReceivePort();
  Stockfish? engine;
  try {
    // create отправляет uci и дожидается uciok.
    final fish = engine = await Stockfish.create(flavor: StockfishFlavor.light);
    final ready = fish.stdout.firstWhere((line) => line == 'readyok');
    fish.stdin = 'isready';
    await ready.timeout(const Duration(seconds: 5));
    fish.stdout.listen((line) {
      try {
        if (line.startsWith('bestmove ')) {
          events.send(parseBestMove(line));
        } else if (parseInfo(line) case final info?) {
          events.send(info);
        }
      } on FormatException catch (error) {
        events.send(error.toString());
        commands.close();
      }
    }, onDone: commands.close);
    events.send(commands.sendPort);
    await for (final command in commands) {
      if (command == null) break;
      fish.stdin = command as String;
    }
  } catch (error) {
    events.send(error.toString());
  } finally {
    commands.close();
    await engine?.dispose();
  }
}
