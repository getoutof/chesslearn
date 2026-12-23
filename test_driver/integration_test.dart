import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Драйвер для `flutter drive`: запускает тесты из integration_test/ на
/// устройстве и сохраняет скриншоты в screenshots/<имя>.png.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final source = await File('pubspec.yaml').readAsString();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(source)?.group(1);
    if (version == null || version != data?['appVersion']) {
      throw StateError(
        'Версия на устройстве ${data?['appVersion']}, ожидалась $version',
      );
    }
    final timing = data?['historyTiming'];
    if (timing != null) {
      final file = File('screenshots/history-timing.json');
      await file.create(recursive: true);
      await file.writeAsString(jsonEncode(timing));
    }
    await writeResponseData(data);
  },
  onScreenshot: (name, bytes, [args]) async {
    final file = File('screenshots/$name.png');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
);
