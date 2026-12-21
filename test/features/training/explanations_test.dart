import 'dart:io';

import 'package:chesslearn/src/features/engine/uci.dart';
import 'package:chesslearn/src/features/training/explanation_dialog.dart';
import 'package:chesslearn/src/features/training/explanations.dart';
import 'package:chesslearn/src/features/training/hints.dart';
import 'package:dartchess/dartchess.dart' show Chess;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Local extends Explanations {
  _Local(this.file);
  final File file;
  @override
  Future<File> model() async => file;
}

void main() {
  final input = Explanation(
    makeHints(Chess.initial, [
      parseInfo('info depth 3 multipv 1 score cp 80 pv e2e4 e7e5')!,
      parseInfo('info depth 3 multipv 2 score cp 10 pv d2d4')!,
    ]),
    true,
  );

  test('сохраняем факты, отклоняем добавления и подмену оценок', () {
    expect(input.accepts(input.offline), isTrue);
    expect(input.accepts(input.groups.map((g) => g.last).join(' ')), isTrue);
    expect(input.accepts('${input.offline} Мат в два хода.'), isFalse);
    expect(input.accepts(input.offline.replaceAll('+0.80', '-2.00')), isFalse);
    expect(input.accepts(input.offline.replaceAll('e4', 'f4')), isFalse);
    expect(input.accepts(input.groups.first.first), isFalse);
  });

  test('неверный файл не заменяет сохранённую модель', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final target = await File('${dir.path}/old').writeAsString('GGUF');
    final bad = await File('${dir.path}/bad').writeAsString('text');
    await expectLater(_Local(target).install(bad), throwsFormatException);
    expect(await target.readAsString(), 'GGUF');
  });

  testWidgets('доступно базовое объяснение без модели', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExplanationDialog(Explanations(), input)),
    );
    expect(find.text(input.offline), findsOneWidget);
    expect(find.text('Выбрать GGUF'), findsOneWidget);
  });

  const path = String.fromEnvironment('TEST_GGUF');
  if (path.isNotEmpty) {
    test('локальная генерация и кэш', () async {
      final service = _Local(File(path));
      final text = await service.generate(input);
      expect(input.accepts(text), isTrue);
      expect(service.cached(input), text);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
