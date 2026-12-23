import 'dart:convert';
import 'dart:io';

import 'package:chesslearn/src/features/about/about_screen.dart';
import 'package:chesslearn/src/features/home/home_screen.dart';
import 'package:chesslearn/src/features/hotseat/hotseat_screen.dart';
import 'package:chesslearn/src/features/saved_games/saved_games_screen.dart';
import 'package:chesslearn/src/features/settings/settings.dart';
import 'package:chesslearn/src/features/training/training_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/app.dart';
import '../helpers/hints.dart';

Future<void> _open(WidgetTester tester, String title) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await openFromMenu(tester, title);
  expect(find.widgetWithText(AppBar, title), findsOneWidget);
}

// В тестовой привязке Flutter метод initLicenses пуст. Читаем тот же архив,
// что и ServicesBinding в приложении, без подстановки имён пакетов.
Stream<LicenseEntry> _bundledLicenses() async* {
  final bytes = await rootBundle.load('NOTICES.Z');
  final notices = utf8.decode(gzip.decode(Uint8List.sublistView(bytes)));
  for (final section in notices.split('\n${'-' * 80}\n')) {
    final split = section.indexOf('\n\n');
    if (split < 0) continue;
    yield LicenseEntryWithLineBreaks(
      section.substring(0, split).split('\n'),
      section.substring(split + 2),
    );
  }
}

void menuScenarios() {
  testWidgets('справка и история знаменитой партии', (tester) async {
    await launchApp(tester);
    await _open(tester, 'Знаменитые партии');
    await tester.pumpAndSettle();
    await screenshot(tester, 'classics');
    await tester.tap(find.text('Бессмертная партия'));
    await tester.pumpAndSettle();
    expect(find.textContaining('В королевском гамбите'), findsOneWidget);
    await tester.tap(find.byTooltip('Вернуть ход'));
    await tester.pumpAndSettle();
    expect(find.textContaining('В королевском гамбите'), findsNothing);
    await tester.tap(find.byTooltip('Отменить ход'));
    await tester.pumpAndSettle();
    expect(find.textContaining('В королевском гамбите'), findsOneWidget);
    await screenshot(tester, 'immortal');
  });

  testWidgets('разделы меню и возврат назад', (tester) async {
    await launchApp(tester);
    for (final section in const [
      'Игра с компьютером',
      HotseatScreen.title,
      SavedGamesScreen.title,
      'Обучение',
      'Знаменитые партии',
      'Настройки',
      AboutScreen.title,
    ]) {
      await _open(tester, section);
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

  testWidgets('настройки после перезапуска и подсказки на первом ходу', (
    tester,
  ) async {
    await launchApp(tester);
    await _open(tester, 'Настройки');
    for (final text in [
      'Тёмная',
      'Поворачивать доску после хода',
      'Показывать подсказки сразу',
      'Чёрные',
      'Для новичков',
    ]) {
      final option = find.text(text);
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
    }
    final container = await launchApp(tester, clearSaved: false);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(container.read(settingsProvider).value.rotate, isTrue);
    await _open(tester, 'Настройки');
    await screenshot(tester, 'settings-dark');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _open(tester, 'Игра с компьютером');
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Чёрные'))
          .selected,
      isTrue,
    );
    expect(find.byType(Slider), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _open(tester, 'Обучение');
    await checkHints(tester, container.read(trainingProvider).position);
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
    final entries = await LicenseRegistry.licenses.toList();
    if (!entries.any((entry) => entry.packages.contains('dartchess'))) {
      final bundled = await _bundledLicenses().toList();
      LicenseRegistry.addLicense(() => Stream.fromIterable(bundled));
    }
    final licenses = find.text('Лицензии компонентов');
    await tester.ensureVisible(licenses);
    await tester.tap(licenses);
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    for (final name in ['ChessLearn', 'chessground', 'dartchess']) {
      final tile = find.widgetWithText(ListTile, name);
      await tester.scrollUntilVisible(
        tile,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tile, findsOneWidget);
    }
    final app = entries.firstWhere((e) => e.packages.contains('ChessLearn'));
    final text = app.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(text, contains('Version 3'));
  });
}
