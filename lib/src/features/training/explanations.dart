import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:llamadart/llamadart.dart';
import 'package:path_provider/path_provider.dart';

import 'hints.dart';

/// Формулировки ограничены фактами из того же снимка подсказок.
/// Модель может выбрать стиль фраз, но не добавить свой ход.
class Explanation {
  Explanation(List<Hint> hints, this.white)
    : lines = [
        for (final hint in hints)
          {
            'ходы': hint.san,
            'оценка': hint.score,
            'мотивы': hint.motifs.map((m) => m.text).toList(),
          },
      ] {
    final first = hints.first;
    final move = first.san.first;
    final continuation = first.san.skip(1).join(' ');
    final side = white ? 'белых' : 'чёрных';
    final second = hints.elementAtOrNull(1);
    groups = [
      [
        'Stockfish рекомендует $move.',
        'Попробуйте $move.',
        'Начните с хода $move.',
      ],
      for (final motif in first.motifs) [motif.text],
      if (continuation.isNotEmpty)
        [
          'Дальше возможна линия $continuation.',
          'Разыграйте продолжение $continuation.',
        ],
      if (!first.evaluation.mate && second != null && !second.evaluation.mate)
        [
          'Для $side оценка после $move составляет ${first.score}, а после ${second.san.first} — ${second.score}.',
          'Сравните оценки для $side. Ход $move даёт ${first.score}, а ${second.san.first} даёт ${second.score}.',
        ]
      else if (!first.evaluation.mate || first.evaluation.value < 0)
        [
          'Оценка для $side — ${first.score}.',
          'Stockfish даёт ${first.score} со стороны $side.',
        ],
    ];
  }

  final List<Map<String, Object>> lines;
  final bool white;
  late final List<List<String>> groups;
  String get offline => groups.map((g) => g.first).join(' ');
  String get facts => jsonEncode({
    'сторона': white ? 'белые' : 'чёрные',
    'варианты': lines,
    'группы': groups,
  });

  // Каждая фраза выводится целиком. Даже при обрыве потока частичный
  // ответ не попадёт на экран.
  String get grammar =>
      'root ::= ${groups.map((g) => "(${g.map(jsonEncode).join(' | ')})").join(' " " ')}';
  bool accepts(String text) {
    var rest = text;
    for (final group in groups) {
      final match = group.where(rest.startsWith).firstOrNull;
      if (match == null) return false;
      rest = rest.substring(match.length).trimLeft();
    }
    return rest.isEmpty;
  }
}

class Explanations {
  final _cache = <String, String>{};
  LlamaEngine? _engine;
  bool _active = false;
  bool _cancelled = false;
  String? cached(Explanation input) => _cache[input.facts];

  Future<File> model() async =>
      File('${(await getApplicationCacheDirectory()).path}/tutor.gguf');

  Future<void> install(File source) async {
    if (_active) throw StateError('Идёт расчёт');
    final header = await source
        .openRead(0, 4)
        .expand((chunk) => chunk)
        .toList();
    if (ascii.decode(header) != 'GGUF') throw const FormatException();
    final target = await model();
    final temp = File('${target.path}.part');
    try {
      await source.copy(temp.path);
      await temp.rename(target.path);
      _cache.clear();
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  void cancel() {
    _cancelled = true;
    _engine?.cancelGeneration();
  }

  Future<String> generate(Explanation input) async {
    final key = input.facts;
    if (_cache[key] case final text?) return text;
    if (_active) throw StateError('Идёт расчёт');
    _active = true;
    _cancelled = false;
    try {
      final file = await model();
      final engine = _engine = await LlamaEngine.load(
        LlamaModel(ModelSource.path(file.path)),
        params: const ModelParams(
          contextSize: 2048,
          gpuLayers: 0,
          numberOfThreads: 2,
        ),
      );
      if (_cancelled) throw StateError('Отменено');
      final text =
          (await engine
                  .create(
                    [
                      LlamaChatMessage.fromText(
                        role: LlamaChatRole.user,
                        text:
                            'Объясни первый ход новичку. Используй только факты в вариантах и по одной фразе из каждой группы. $key',
                      ),
                    ],
                    params: GenerationParams(
                      maxTokens: 320,
                      temp: 0.3,
                      grammar: input.grammar,
                    ),
                  )
                  .text()
                  .timeout(
                    const Duration(seconds: 60),
                    onTimeout: () {
                      engine.cancelGeneration();
                      throw TimeoutException('Истекло время генерации');
                    },
                  ))
              .trim();
      if (_cancelled || !input.accepts(text)) throw const FormatException();
      if (_cache.length >= 32) _cache.remove(_cache.keys.first);
      return _cache[key] = text;
    } finally {
      final engine = _engine;
      _engine = null;
      _active = false;
      await engine?.dispose();
    }
  }
}
