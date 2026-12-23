# Карта конфигурации

Что за файлы лежат в проекте, кто ими управляет и можно ли их менять.
Обновляйте этот документ в том же PR, в котором меняете конфиг.

**Кто управляет:**

- **мы** — файл наш, меняем осознанно, каждое изменение — в ревью;
- **Flutter** — создан `flutter create`, обновляется через `flutter upgrade` / `flutter create .`; вручную не правим;
- **генерируется** — появляется при сборке, в git не хранится.

**dev/prod** — отличается ли значение между тестовой и боевой сборкой.

## Проект (Dart / Flutter)

| Файл | Зачем | Кто управляет | Менять? | dev/prod |
|---|---|---|---|---|
| `pubspec.yaml` | Имя, версия приложения (`version: X.Y.Z+N`), **версия Flutter** (`environment.flutter`), `default-flavor`, зависимости, ассеты (в том числе `LICENSE` — текст GPL для экрана «О программе») | мы | да | нет |
| `pubspec.lock` | Точные версии зависимостей | генерируется `flutter pub get`, **хранится в git** | только через `flutter pub` | нет |
| `lib/**/*.g.dart` | Код drift (таблицы, запросы), сгенерированный из наших исходников | генерируется `dart run build_runner build`, **хранится в git**: приложение собирается без запуска генератора | только перегенерацией; CI проверяет, что он актуален | нет |
| `analysis_options.yaml` | Правила анализатора и линтера: `flutter_lints` + `strict-casts`, `strict-raw-types` и доп. правила | мы | да | нет |
| `.metadata` | Ревизия Flutter, из которой создан проект; нужна `flutter migrate` | Flutter | **нет** | нет |
| `.gitignore` | Что не попадает в git | мы (основа от Flutter) | да | нет |
| `.github/workflows/ci.yml` | CI: проверки (актуальность сгенерированного кода, формат, анализ, тесты, язык комментариев), сборка Android (dev) и iOS (dev, prod), интеграционные тесты на Android-эмуляторе и iOS-симуляторе (скриншоты — в артефактах). Имена jobs — обязательные проверки для `main`: переименовали job — обновите защиту ветки | мы | да | собирает оба |
| `integration_test/` | Интеграционные тесты: запускаются на эмуляторе или устройстве, а не на хосте, как `test/` | мы | да | dev |
| `test_driver/integration_test.dart` | Драйвер для `flutter drive`: запускает `integration_test/`, сверяет версию на устройстве с `pubspec.yaml` и сохраняет скриншоты в `screenshots/` (не в git) | мы | редко | нет |
| `tool/android_e2e.sh`, `tool/test_android_e2e.sh` | Запуск Android E2E на Linux, ограничение ожидания VM Service и тесты сценариев сбоя | мы | да | dev |
| `.githooks/`, `tool/setup.sh` | Локальные проверки Git через `core.hooksPath` в конфигурации клона. Установка по желанию, инструкции в [CONTRIBUTING.md](../CONTRIBUTING.md#локальные-проверки) | мы | да | нет |
| `tool/check.sh`, `tool/test_hooks.sh` | Общие проверки и тесты хуков во временном репозитории. Тесты хуков входят в CI | мы | да | нет |
| `tool/check_comments.dart` | Проверка, что комментарии в нашем коде на русском; списки проверяемых путей (`ownPaths`, `mixedPaths`) — в нём | мы | да | нет |
| `tool/remote_guard.sh`, `tool/remote.exclude` | Перед синхронизацией проверяют каталог и исключают ключи, настройки и результаты сборки из копирования и удаления. Проверка без SSH — `tool/test_remote.sh` | мы | да | нет |
| `tool/remote.env.example` | Пример настроек подключения к билд-машине | мы | да | нет |
| `tool/remote.env` | Ваши настройки подключения к билд-машине | мы, **не в git** | да | — |

## Интеграционные тесты

Тесты в `integration_test/` работают в настоящем приложении на эмуляторе или телефоне: с нативными
плагинами, движком, клавиатурой. Запуск — через `flutter drive`, чтобы драйвер сохранил скриншоты:

```bash
flutter devices                              # id эмулятора или телефона
flutter drive -d <id> \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart   # flavor dev; скриншоты — в screenshots/
```

Все тесты запускаются одним файлом `integration_test/app_test.dart`: `flutter drive` собирает и ставит
приложение заново на каждый `--target`, а сборка занимает большую часть времени. Сценарии лежат в
`integration_test/scenarios/` (по файлу на задачу), общие действия — в `integration_test/helpers/app.dart`.
Каждый сценарий запускает приложение через `launchApp`, а она **стирает сохранённые партии и настройки на устройстве**,
чтобы сценарии не зависели друг от друга. На своём телефоне с нужными партиями тесты не запускайте.

В CI это делают jobs `Integration test (Android emulator)` и `Integration test (iOS simulator)`; скриншоты
лежат в артефактах `screenshots-android` и `screenshots-ios` запуска CI.

Там же в `history-timing.json` сохраняются замеры поиска партий мастеров.
Для повторяемости тест очищает только встроенную часть исторического индекса.
Поле `firstOpenMs` учитывает переход на экран, распаковку и показ списка.
После перезапуска `lookupUs` измеряет в микросекундах запрос SQLite и чтение
всех 434 совпадений после 1. e4 c5 без отрисовки. Лимит в 2 секунды
выбран для обнаружения заметных задержек в отладочной сборке на эмуляторе.

В ci.yml для эмулятора Android выделено 4096 МиБ оперативной памяти с запасом
для передачи отчёта со скриншотами. Настройка касается только CI.
На Android скрипт `tool/android_e2e.sh` запускается на Ubuntu внутри шага android-emulator-runner.
Скрипт ждёт до 90 секунд с первого предупреждения Flutter о долгом подключении
к Dart VM Service или сообщения драйвера о начале подключения. Таймер отключается
после подтверждения подключения или начала тестов. Сборка APK и сами тесты в этот интервал не входят. Общий лимит задания
остаётся 45 минут. Если тесты ещё не начались, приложение живо, есть отказ
соединения или предупреждение драйвера о долгом подключении, и в собранных логах нет признаков падения или ANR, скрипт один раз
останавливает приложение и повторяет запуск. Ошибки сборки и тестов возвращаются сразу.

При сбое проверьте `attempt-1` и, если повтор тоже не удался,
`attempt-2` в артефакте `android-diagnostics` (14 дней). Там есть сообщения подключения,
список устройств и перенаправленных портов ADB, PID приложения и ошибки из logcat.
После успешного повтора первая диагностика сохраняется. Проверка сценариев без
эмулятора на Linux — `tool/test_android_e2e.sh` (в CI входит в Analyze & test).

Перед тестами iOS раннер запрашивает настройки Xcode для схемы `dev` и конфигурации
`Debug-dev` на выбранном симуляторе. Это даёт Xcode до пяти минут на первый запрос.
При ошибке подготовки настроек тесты всё равно запускаются. Результат `flutter drive`
обязателен. При сбое ищите версию Xcode и сообщения об ошибках в артефакте
`ios-diagnostics` (14 дней). Полный подробный лог остаётся на временном раннере.

Локально нужен запущенный эмулятор (Android — только при включённой виртуализации, `/dev/kvm`), iOS-симулятор
(только macOS) или подключённый телефон. `flutter test integration_test` тоже работает, но без скриншотов:
`takeScreenshot` требует драйвера.

## Android (`android/`)

| Файл | Зачем | Кто управляет | Менять? | dev/prod |
|---|---|---|---|---|
| `app/build.gradle.kts` | **Главный файл Android:** `applicationId`, версии SDK, **flavors dev/prod**, название, подпись | мы | да, внимательно | **да**: id, название, подпись |
| `build.gradle.kts` | Репозитории, общая папка сборки `build/` | Flutter | редко | нет |
| `settings.gradle.kts` | Версии Android Gradle Plugin и Kotlin, подключение Flutter SDK | Flutter | при обновлении Flutter | нет |
| `gradle.properties` | Память для Gradle (`-Xmx8G`), AndroidX, флаги совместимости | мы | да | нет |
| `gradle/wrapper/gradle-wrapper.properties` | Версия Gradle | Flutter | при обновлении Flutter | нет |
| `app/src/main/AndroidManifest.xml` | Разрешения, главная Activity, ориентация; название — `@string/app_name` из flavor | мы | да | нет |
| `app/src/debug/AndroidManifest.xml`, `profile/…` | Разрешение `INTERNET` для hot reload — **только** в debug/profile | Flutter | нет | нет |
| `app/src/main/res/values*/styles.xml`, `drawable*/launch_background.xml` | Тема и фон при запуске | мы | да (сплэш) | нет |
| `app/src/main/res/mipmap-*/ic_launcher.png` | Иконка | мы | да (иконка) | можно |
| `app/src/main/kotlin/…/MainActivity.kt` | Точка входа Android | Flutter | только для нативного кода | нет |
| `local.properties` | Путь к Flutter SDK и Android SDK на машине | генерируется | — | — |
| `key.properties`, `*.jks`, `*.keystore` | Ключ подписи релиза | мы, **никогда не в git** | — | только prod |

## iOS (`ios/`)

| Файл | Зачем | Кто управляет | Менять? | dev/prod |
|---|---|---|---|---|
| `Runner.xcodeproj/project.pbxproj` | **Главный файл iOS:** конфигурации `Debug/Release/Profile-{dev,prod}`, bundle id и `APP_DISPLAY_NAME` для каждой, минимальная iOS, устройства, подпись | мы (через Xcode) | да, внимательно | **да**: bundle id, название, подпись |
| `Runner/Info.plist` | Ориентации экрана, разрешения; название — `$(APP_DISPLAY_NAME)` из конфигурации | мы | да | нет |
| `Runner.xcodeproj/xcshareddata/xcschemes/*.xcscheme` | Схемы сборки: `dev`, `prod` (их использует `--flavor`), `Runner` (от шаблона) | мы (через Xcode) | при добавлении flavors | да |
| `Flutter/Debug.xcconfig`, `Flutter/Release.xcconfig` | Подключают сгенерированный `Generated.xcconfig` | Flutter | нет | нет |
| `Flutter/AppFrameworkInfo.plist` | Метаданные Flutter-фреймворка | Flutter | нет | нет |
| `Runner.xcworkspace/*`, `*/xcshareddata/*.plist`, `*.xcsettings` | Служебные файлы Xcode | Flutter / Xcode | нет | нет |
| `Runner/AppDelegate.swift`, `SceneDelegate.swift`, `Runner-Bridging-Header.h` | Точка входа iOS | Flutter | только для нативного кода | нет |
| `Runner/Base.lproj/*.storyboard` | Экран запуска и главный экран | Flutter | экран запуска — да | нет |
| `Runner/Assets.xcassets/*` | Иконка и картинка запуска | мы | да (иконка) | можно |
| `RunnerTests/RunnerTests.swift` | Нативные iOS-тесты | мы | при необходимости | нет |
| `Flutter/Generated.xcconfig`, `Podfile.lock`, `Pods/` | Сгенерировано Flutter / CocoaPods | генерируется | — | — |

## Flavors: dev и prod

| | dev | prod |
|---|---|---|
| Назначение | Разработка, тестовые сборки | Сторы |
| Android `applicationId` | `io.github.getoutof.chesslearn.dev` | `io.github.getoutof.chesslearn` |
| iOS bundle id | `io.github.getoutof.chesslearn.dev` | `io.github.getoutof.chesslearn` |
| Название | ChessLearn Dev | ChessLearn |
| Подпись Android | debug-ключ (и для release) | release-ключ из `android/key.properties` |
| Подпись iOS | автоматическая (Xcode) | автоматическая (Xcode), команда разработчика — #23 |

Разные id — dev и prod ставятся на один телефон рядом.

```bash
flutter run                              # dev (default-flavor в pubspec.yaml)
flutter build apk --release              # dev, подписан debug-ключом
flutter build apk --release --flavor prod
flutter build appbundle --flavor prod    # для Google Play
flutter build ipa --flavor prod          # для App Store (нужен Mac)
```

Во время работы приложения flavor доступен как `appFlavor` (`package:flutter/services.dart`).

**Где задаётся:**

- Android — `productFlavors` в `android/app/build.gradle.kts`;
- iOS — конфигурации `*-dev` / `*-prod` в `project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME`) и схемы `dev.xcscheme` / `prod.xcscheme`;
- конфигурации без суффикса (`Debug`/`Release`/`Profile`) и схема `Runner` остались от шаблона: используются только при сборке из Xcode без flavor.

**SQLite** (база партий, drift) в приложение встраивает пакет `sqlite3` через
[hooks](https://dart.dev/tools/hooks): при сборке он скачивает готовую библиотеку SQLite из
[релизов sqlite3.dart](https://github.com/simolus3/sqlite3.dart/releases) и сверяет её sha256 с
суммами, зашитыми в пакет. Настроек в проекте для этого нет (используются значения по умолчанию;
их можно задать в `pubspec.yaml` → `hooks.user_defines.sqlite3`). Сборке нужен доступ к GitHub.

> Когда появятся плагины с нативным кодом (например, Stockfish), Flutter создаст `ios/Podfile`. В нём нужно сопоставить
> конфигурации `Debug-*` → `:debug`, `Profile-*`/`Release-*` → `:release`.

### Ключ подписи Android (prod)

Сборка `prod` в release **падает**, если нет `android/key.properties`, — чтобы боевая сборка никогда не ушла с debug-ключом.

`android/key.properties` (в `.gitignore`, в git не хранится):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/абсолютный/путь/к/upload-keystore.jks
```

Keystore и пароли хранятся вне репозитория, с резервной копией: потеря ключа — потеря возможности обновлять приложение
(с Play App Signing upload-ключ можно сбросить через поддержку Google).

## Ключевые значения

| Параметр | Значение | Где |
|---|---|---|
| Android `applicationId` / `namespace` | `io.github.getoutof.chesslearn` (+ `.dev` для dev) | `android/app/build.gradle.kts` |
| iOS bundle id | `io.github.getoutof.chesslearn` (+ `.dev` для dev) | `project.pbxproj` → `PRODUCT_BUNDLE_IDENTIFIER` |
| Flutter | 3.47.7 | `pubspec.yaml` → `environment.flutter` |
| Устройства iOS | только iPhone | `TARGETED_DEVICE_FAMILY = 1` |
| Ориентация | только портрет | `AndroidManifest.xml` → `screenOrientation`, `Info.plist` → `UISupportedInterfaceOrientations` |
| Версия | из `pubspec.yaml` (`version`) → `versionName`/`versionCode`, `CFBundleShortVersionString`/`CFBundleVersion` | |
| Android minSdk / targetSdk / compileSdk | 24 / 36 / 36 (берутся из Flutter) | `flutter.minSdkVersion` и т.д. |
| Android NDK | 28.2.13676358 (из Flutter) | `flutter.ndkVersion` |
| iOS минимальная версия | 16.4 (требование llama.cpp) | `IPHONEOS_DEPLOYMENT_TARGET` |
| Java / Kotlin JVM target | 17 | `android/app/build.gradle.kts` |
| AGP / Kotlin / Gradle | 9.1.0 / 2.4.0 / 9.3.1 | `settings.gradle.kts`, `gradle-wrapper.properties` |

> **Важно:** `applicationId` и bundle id после публикации в сторах менять **нельзя** — это будет другое приложение.

## Результаты аудита заготовки

Что было сразу после `flutter create` (Flutter 3.47.7) и что сделано.

| # | Проблема | Риск | Статус |
|---|---|---|---|
| 1 | Release подписывается **debug-ключом** | Google Play не примет; обновление другим ключом не встанет | ✅ prod — только release-ключ, без него сборка падает. Сам ключ — #28 |
| 2 | Название: Android `chesslearn`, iOS `Chesslearn` | Разные имена на платформах | ✅ ChessLearn / ChessLearn Dev |
| 3 | Нет разделения dev/prod | Тестовую и боевую сборки нельзя поставить рядом | ✅ flavors dev/prod |
| 4 | Разрешены все ориентации | Интерфейс рассчитан на портрет | ✅ только портрет |
| 5 | iOS для iPhone и iPad | Скриншоты и вёрстка под iPad | ✅ только iPhone |
| 6 | Версия Flutter не зафиксирована | Разные машины соберут разными версиями | ✅ `environment.flutter` в `pubspec.yaml` |
| 7 | В release-манифесте нет `INTERNET` | Понадобится для онлайн-функций | ⏳ добавить вместе с первой онлайн-функцией (#20, #17) |
| 8 | Gradle просит 8 ГБ памяти (`-Xmx8G`) | Не соберётся на слабой машине | ⏳ оставлено: билд-машина и CI справляются |

## Stockfish

В pubspec.yaml закреплён multistockfish 0.7.1. Используем StockfishFlavor.light
из multistockfish_light 0.2.1 с небольшой встроенной сетью NNUE (~1,1 МБ).
На Android CMake загружает сеть при сборке и проверяет SHA-256, для iOS файл
входит в пакет. Для расчёта ходов доступ в интернет не требуется.

При обновлении сверить сеть с [Fishtest](https://tests.stockfishchess.org/api/nn/nn-61e7af4bb97d.nnue)
(SHA-256 `61e7af4bb97d51eeeb25d322916f86513b5cd3a827ce189c98c6e31946f99e5b`),
обновить THIRD_PARTY.md и экран лицензий. Сценарий integration_test/scenarios/engine.dart
запускает реальную библиотеку в общем наборе E2E.

## Локальные пояснения

В pubspec.yaml подключены llamadart и его пакет SwiftPM одной версии.
Для Android выбран процессорный вариант llama.cpp, без LiteRT-LM.
На iOS используется XCFramework с минимальной версией 16.4. Для сборки
нужен доступ к релизам нативных библиотек на GitHub.

В «Обучении» запросите подсказку и нажмите «Почему этот ход?».
Без модели доступен базовый текст. Выберите локальную инструктивную модель
в одном файле GGUF из доверенного источника. Для первого запуска подходит
[SmolLM2-135M-Instruct Q4_K_M](https://huggingface.co/unsloth/SmolLM2-135M-Instruct-GGUF).
Веса не входят в приложение. Учитывайте лицензию выбранной модели.
Копия хранится в кэше приложения, система может её удалить. Нужна свободная
память под файл и контекст. Никаких запросов к сервисам генерации нет.

Модель выбирает русские формулировки в пределах грамматики из проверенных
фактов Stockfish. Последние 32 ответа хранятся в памяти экрана обучения.

## Справочник дебютов ECO

В pubspec.yaml зарегистрирован assets/openings.tsv. Индекс собирается один
раз из таблиц [chess-openings](https://github.com/lichess-org/chess-openings)
и работает без сети. Строка содержит позицию EPD, код ECO и исходное имя
дебюта, разделённые табуляцией. Ключ включает очередь хода, права рокировки
и поле легального взятия на проходе. Счётчики не учитываются.

Воспроизведение из корня проекта после flutter pub get

```bash
git clone https://github.com/lichess-org/chess-openings.git ../chess-openings
git -C ../chess-openings checkout 48a8c0e733facfdc9a3723fe882e51ec28014074
dart tool/import_openings.dart ../chess-openings
```

При обновлении проверьте лицензию, обновите ревизию здесь и в THIRD_PARTY.md,
сверьте число записей в тесте. Импорт отклоняет нелегальные ходы и дубли.

### Партии мастеров

Оба варианта приложения через pubspec.yaml получают assets/masters.json.gz.
Это 2735 партий из [архивов трансляций Lichess](https://database.lichess.org/#broadcasts)
по лицензии CC BY-SA 4.0. Ссылки на отдельные партии сохранены в GameURL.

| Месяцы архива | Турниры | Партий |
| --- | --- | ---: |
| 2021-11, 2021-12, 2023-04, 2024-11, 2024-12 | Матчи за мировую корону, включая тай-брейк 2023 | 43 |
| 2021-07 | Croatia Rapid & Blitz | 131 |
| 2021-07 | Кубок мира, открытый и женский | 850 |
| 2021-12 | Чемпионат мира по рапиду, открытый и женский | 1522 |
| 2024-01 | Tata Steel Masters и Challengers | 189 |

Вне матчей подборка выборочная. Для новых партий оставлены завершённые
уникальные главные линии от 12 полуходов из начальной позиции. Убраны
аннотации, часы и лишние теги, уточнены названия турниров по рапиду.

Чтобы получить текущий исходный PGN для обновления и пересобрать архив:

```sh
gzip -dc assets/masters.json.gz | jq -r 'map(.[5]) | join("\n\n\n")' > /tmp/masters.pgn
dart run tool/pack_masters.dart /tmp/masters.pgn
```

Разделяйте партии двумя пустыми строками. После заголовков и пустой
строки идёт одна строка ходов SAN с пробелами между номерами, ходами
и результатом. Упаковщик проверяет ходы и добавляет ключи первых
24 полуходов. SQLite импортирует архив при первом обращении.
При обновлении смените отрицательный диапазон в HistoryRepository
(константа _first), чтобы пересобрать индекс без потери личных импортов.

### Знаменитые партии

В обоих вариантах pubspec.yaml включает assets/classics.json для офлайн-просмотра.
В каждой записи pgn содержит полную основную линию, а ключ notes обозначает номер
полухода **после** хода белых или чёрных, начиная с 1. Индекс EPD собирается
из этих позиций. При правке проверьте уникальность ключей и соответствие
справок ходам тестом test/features/history/classics_test.dart.

### Похожие позиции

Упаковщик партий мастеров дополнительно создаёт assets/similar.bin.gz
для обоих вариантов приложения. Оба архива нужно собирать и обновлять
вместе, порядок партий в них одинаковый. Индекс занимает около 1,4 МиБ,
содержит позиции перед каждым ходом, загружается только по запросу.
Поиск идёт в отдельном изоляте без подключения к сети.

Сравниваем только позиции с той же очередью хода, наличием шаха и
одинаковым числом фигур каждого типа у каждой стороны. За пешку на другом
поле начисляем 2 штрафных балла, за изменение распределения пешек по
вертикалям ещё 4, за каждый шаг короля 2, за другую фигуру на ином поле 1.
Пределы — 6 перемещённых пешек, 2 несовпадения по вертикалям, 2 шага
королей суммарно и 22 балла. В выдаче до десяти разных расстановок,
по одной на партию. Права рокировки и взятие на проходе не сравниваются.
Это ориентир для изучения игры, тактическая оценка не выполняется.
