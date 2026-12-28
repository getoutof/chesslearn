import 'package:chesslearn/src/core/database.dart';
import 'package:chesslearn/src/features/computer/computer_screen.dart';
import 'package:chesslearn/src/features/settings/settings.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_container.dart';

void main() {
  test('переход с версии 3 и восстановление последнего выбора', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            "CREATE TABLE saved_games (id INTEGER PRIMARY KEY, pgn TEXT); INSERT INTO saved_games VALUES (1,'1. e4 *'); PRAGMA user_version=3;",
          );
        },
      ),
    );
    addTearDown(db.close);
    ProviderContainer open() =>
        ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    final first = open();
    final settings = first.read(settingsProvider.notifier);
    await settings.restore();
    expect(first.read(settingsProvider).value, defaults);
    for (var i = 0; i <= 20; i++) {
      settings.save(
        defaults.copyWith(
          skill: i,
          theme: ThemeMode.dark,
          color: PlayerColor.random,
          beginner: true,
        ),
      );
    }
    settings.toggleRotation();
    settings.setHints(true);
    await settings.saved;
    first.dispose();
    final next = open();
    addTearDown(next.dispose);
    await next.read(settingsProvider.notifier).restore();
    expect(
      next.read(settingsProvider).value,
      defaults.copyWith(
        skill: 20,
        theme: ThemeMode.dark,
        color: PlayerColor.random,
        beginner: true,
        rotate: true,
        hints: true,
      ),
    );
    expect(
      (await db.customSelect('SELECT pgn FROM saved_games').getSingle())
          .read<String>('pgn'),
      '1. e4 *',
    );
  });

  test('ошибка записи видна, после повтора сохраняется выбор', () async {
    final c = createTestContainer();
    final db = c.read(databaseProvider);
    final settings = c.read(settingsProvider.notifier);
    await db.customStatement(
      "CREATE TRIGGER broken BEFORE INSERT ON user_preferences BEGIN SELECT RAISE(FAIL, 'test'); END",
    );
    settings.toggleRotation();
    await settings.saved;
    expect(c.read(settingsProvider).error, SettingsError.write);
    await db.customStatement('DROP TRIGGER broken');
    settings.save(c.read(settingsProvider).value);
    await settings.saved;
    expect(c.read(settingsProvider).error, isNull);
    expect((await db.select(db.userPreferences).getSingle()).rotate, isTrue);
  });

  testWidgets('выбор перед партией не меняет цвет и уровень по умолчанию', (
    tester,
  ) async {
    final c = createTestContainer();
    final settings = c.read(settingsProvider.notifier);
    await tester.runAsync(() async {
      settings.save(defaults.copyWith(skill: 17, color: PlayerColor.random));
      await settings.saved;
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: ComputerScreen()),
      ),
    );
    expect(find.text('Уровень сложности: 17'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Случайно'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Белые'));
    await tester.tap(find.text('Для новичков'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    expect(c.read(settingsProvider).value.color, PlayerColor.random);
    expect(c.read(settingsProvider).value.beginner, isFalse);
  });
}
