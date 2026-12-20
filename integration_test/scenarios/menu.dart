import 'dart:io';

import 'package:chesslearn/src/features/about/about_screen.dart';
import 'package:chesslearn/src/features/home/home_screen.dart';
import 'package:chesslearn/src/features/hotseat/hotseat_screen.dart';
import 'package:chesslearn/src/features/saved_games/saved_games_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/app.dart';

Future<void> _open(WidgetTester tester, String title) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await openFromMenu(tester, title);
  expect(find.widgetWithText(AppBar, title), findsOneWidget);
}

void menuScenarios() {
  testWidgets('разделы меню и возврат назад', (tester) async {
    await launchApp(tester);
    const sections = {
      'Игра с компьютером': 11,
      HotseatScreen.title: null,
      SavedGamesScreen.title: null,
      'Обучение': 13,
      'Знаменитые партии': 21,
      'Настройки': 41,
      AboutScreen.title: null,
    };
    for (final section in sections.entries) {
      await _open(tester, section.key);
      if (section.value case final issue?) {
        expect(find.text('Задача #$issue'), findsOneWidget);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    }
    if (Platform.isAndroid) {
      await _open(tester, HotseatScreen.title);
      // Системный запрос возврата проходит через обработчик Flutter.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    }
  });

  testWidgets('версия приложения и обе темы', (tester) async {
    final info = await PackageInfo.fromPlatform();
    final binding = IntegrationTestWidgetsFlutterBinding.instance;
    // Драйвер на хосте сверит обе части версии с pubspec.yaml.
    (binding.reportData ??= <String, dynamic>{})['appVersion'] =
        '${info.version}+${info.buildNumber}';
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await launchApp(tester);
      final context = tester.element(find.byType(HomeScreen));
      expect(Theme.of(context).brightness, brightness);
      await screenshot(tester, '43-home-${brightness.name}');
      await _open(tester, AboutScreen.title);
      expect(
        find.text('Версия ${info.version} (${info.buildNumber})'),
        findsOneWidget,
      );
      await screenshot(tester, '43-about-${brightness.name}');
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('лицензии приложения, доски и правил', (tester) async {
    await launchApp(tester);
    await _open(tester, AboutScreen.title);
    final licenses = find.text('Лицензии компонентов');
    await tester.ensureVisible(licenses);
    await tester.tap(licenses);
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    // В списке видны только строки в области прокрутки. Проверяем его источник.
    final entries = await LicenseRegistry.licenses.toList();
    final names = entries.expand((entry) => entry.packages);
    expect(names, containsAll(['ChessLearn', 'chessground', 'dartchess']));
    final app = entries.firstWhere((e) => e.packages.contains('ChessLearn'));
    final text = app.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(text, contains('Version 3'));
  });
}
