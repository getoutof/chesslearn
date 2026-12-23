# Сторонние компоненты

Список библиотек, движков и данных, используемых в ChessLearn, и их лицензии.
Обновляйте этот файл при добавлении каждой новой зависимости или ассета.

## Код

| Компонент | Назначение | Лицензия | Ссылка |
|---|---|---|---|
| Flutter | Фреймворк | BSD-3-Clause | https://github.com/flutter/flutter |
| flutter-chessground | Шахматная доска (UI) | GPL-3.0 | https://github.com/lichess-org/flutter-chessground |
| dartchess | Правила шахмат, FEN/PGN | GPL-3.0 | https://github.com/lichess-org/dartchess |
| Stockfish 19 Light (multistockfish_light 0.2.1) | Шахматный движок | GPL-3.0 | https://github.com/official-stockfish/Stockfish |
| multistockfish 0.7.1 | Обёртка Stockfish для Flutter | GPL-3.0 | https://github.com/lichess-org/dart-multistockfish |
| llamadart и llamadart_llama_cpp_flutter 0.35.0 | Запуск локальной модели | MIT | https://github.com/leehack/llamadart |
| llama.cpp | Генерация текста на телефоне | MIT | https://github.com/ggml-org/llama.cpp |
| file_selector | Выбор локальной модели | BSD-3-Clause | https://github.com/flutter/packages |
| package_info_plus | Версия приложения на экране «О программе» | BSD-3-Clause | https://github.com/fluttercommunity/plus_plugins |
| url_launcher | Открытие ссылок (исходный код, текст лицензии) в браузере | BSD-3-Clause | https://github.com/flutter/packages |
| drift, drift_flutter | База сохранённых партий | MIT | https://github.com/simolus3/drift |
| sqlite3 (Dart-пакет) | Доступ к SQLite, встраивает библиотеку SQLite в приложение | MIT | https://github.com/simolus3/sqlite3.dart |
| SQLite | Встроенная база данных | Public domain | https://sqlite.org/copyright.html |
| path_provider | Каталог базы и кэш локальной модели | BSD-3-Clause | https://github.com/flutter/packages |
| share_plus | Окно «Поделиться» для PGN партии | BSD-3-Clause | https://github.com/fluttercommunity/plus_plugins |

## Данные

| Компонент | Назначение | Лицензия | Ссылка |
|---|---|---|---|
| chess-openings (авторы проекта Lichess и участники) | Названия и позиции дебютов ECO в assets/openings.tsv | CC0-1.0 | https://github.com/lichess-org/chess-openings/tree/48a8c0e733facfdc9a3723fe882e51ec28014074 |
| Lichess Broadcasts (Lichess и организаторы турниров) | assets/masters.json.gz, assets/similar.bin.gz — выборка 2021, 2023, 2024 с индексом без аннотаций и части тегов, уточнены названия турниров | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) | https://database.lichess.org/#broadcasts |
| ChessLearn, знаменитые партии | assets/classics.json — собственные русские справки, фактические ходы сверены по архивам игроков [PGN Mentor](https://www.pgnmentor.com/files.html), без чужих комментариев | Справки под лицензией проекта GPL-3.0 | https://www.pgnmentor.com/files.html |

## Ассеты

| Ассет | Источник | Автор | Лицензия |
|---|---|---|---|
| NNUE nn-61e7af4bb97d.nnue | [Fishtest](https://tests.stockfishchess.org/api/nn/nn-61e7af4bb97d.nnue) | Stockfish | [CC0 1.0](https://github.com/official-stockfish/fishtest/blob/master/server/fishtest/templates/nn_upload.html.j2) |
| Фигуры cburnett (используем) | пакет `chessground` | [Colin M.L. Burnett](https://en.wikipedia.org/wiki/User:Cburnett) | GPL-2.0-or-later ([lila COPYING.md](https://github.com/lichess-org/lila/blob/master/COPYING.md)) |

`chessground` включает в приложение **все** свои наборы фигур (~10 МБ), в том числе наборы под
CC BY-NC-SA (california, caliente, maestro и др.). Мы их не показываем, но они лежат в сборке —
разобрать до релиза в #26.

Для каждого набора фигур, звуков, шрифтов и текстов указывайте источник, автора и лицензию
(см. #26).
