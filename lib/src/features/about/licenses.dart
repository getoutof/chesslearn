import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Добавляет на страницу лицензий то, что Flutter не собирает сам из
/// pub-пакетов: лицензию самого приложения и атрибуцию ассетов.
///
/// Список должен совпадать с THIRD_PARTY.md.
void registerLicenses() {
  LicenseRegistry.addLicense(_licenses);
}

Stream<LicenseEntry> _licenses() async* {
  yield const LicenseEntryWithLineBreaks(
    ['Знаменитые партии'],
    'Справки ChessLearn, GPL-3.0. Сверка ходов по архивам игроков PGN Mentor: https://www.pgnmentor.com/files.html',
  );
  yield const LicenseEntryWithLineBreaks(
    ['Партии мастеров'],
    'Lichess Broadcasts, турниры 2021, 2023 и 2024 годов. '
    'Выборка с индексами позиций без аннотаций и части тегов. https://database.lichess.org/#broadcasts \n'
    'CC BY-SA 4.0 — https://creativecommons.org/licenses/by-sa/4.0/',
  );
  yield const LicenseEntryWithLineBreaks(
    ['Дебюты ECO'],
    'Lichess и участники chess-openings. CC0 1.0. '
    'https://github.com/lichess-org/chess-openings/blob/master/COPYING.txt',
  );
  yield LicenseEntryWithLineBreaks([
    'ChessLearn',
  ], await rootBundle.loadString('LICENSE'));
  yield const LicenseEntryWithLineBreaks(
    ['Фигуры cburnett'],
    'Шахматные фигуры: Colin M.L. Burnett '
    '(https://en.wikipedia.org/wiki/User:Cburnett).\n\n'
    'Распространяются под лицензией GNU GPL версии 2 или более поздней '
    '(GPL-2.0-or-later), см. '
    'https://github.com/lichess-org/lila/blob/master/COPYING.md',
  );
  yield const LicenseEntryWithLineBreaks(
    ['Stockfish 19 Light'],
    'Stockfish developers. GNU GPL v3. Исходный код движка и обёртки: '
    'https://pub.dev/packages/multistockfish_light/versions/0.2.1',
  );
  yield const LicenseEntryWithLineBreaks(
    ['NNUE nn-61e7af4bb97d.nnue'],
    'Stockfish Fishtest, CC0 1.0 — https://creativecommons.org/publicdomain/zero/1.0/ '
    'https://tests.stockfishchess.org/api/nn/nn-61e7af4bb97d.nnue',
  );
}
