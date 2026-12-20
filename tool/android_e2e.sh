#!/usr/bin/env bash
# Выполняется внутри android-emulator-runner на Ubuntu, пока доступен adb.
set -euo pipefail

app=io.github.getoutof.chesslearn.dev
diagnostics=android-diagnostics
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

collect_diagnostics() {
  local dir="$diagnostics/attempt-$1"
  mkdir -p "$dir"
  # Не публикуем полный вывод драйвера с адресом и ключом VM Service.
  grep -E 'VMServiceFlutterDriver:|Connecting to the VM Service is taking|Still attempting|Exception attempting to connect|This was attempt' "$log" |
    sed -E 's#(https?|wss?)://[^ ]+#<адрес скрыт>#g' > "$dir/connection.log" || true
  timeout 5 adb devices -l > "$dir/devices.log" 2>&1 || true
  timeout 5 adb forward --list > "$dir/forward.log" 2>&1 || true
  timeout 5 adb shell pidof "$app" > "$dir/pid.log" 2>&1 || true
  timeout 10 adb logcat -d -t 500 AndroidRuntime:E ActivityManager:W DEBUG:E flutter:E '*:S' \
    > "$dir/logcat.log" 2>&1 || true
}

connected_driver() {
  grep -Eq 'VMServiceFlutterDriver: Connected to Flutter application|[0-9]+:[0-9]+ \+[0-9]+:|All tests passed|Some tests failed' "$log"
}

stop_drive() {
  # Отдельная группа процессов позволяет остановить и дочерние процессы Flutter.
  kill -TERM -- "-$pid" 2>/dev/null || true
  sleep 1
  kill -KILL -- "-$pid" 2>/dev/null || true
  wait "$pid" || true
}

for attempt in 1 2; do
  log="$tmp/drive-$attempt.log"
  setsid flutter drive --flavor dev --driver=test_driver/integration_test.dart \
    --target=integration_test/app_test.dart > "$log" 2>&1 &
  pid=$!
  tail --pid="$pid" -n +1 -f "$log" &
  viewer=$!
  deadline=0
  # Отсчёт начинается с предупреждения Flutter или начала подключения драйвера. Сборка APK в лимит не входит.
  while kill -0 "$pid" 2>/dev/null && ! connected_driver; do
    if (( deadline == 0 )) && grep -Eq 'Connecting to the VM Service is taking longer|VMServiceFlutterDriver: Connecting to Flutter application' "$log"; then
      deadline=$((SECONDS + ${VM_SERVICE_WAIT_SECONDS:-90}))
    fi
    if (( deadline > 0 && SECONDS >= deadline )); then
      collect_diagnostics "$attempt"
      # За время сбора логов драйвер мог подключиться или завершиться.
      if connected_driver || ! kill -0 "$pid" 2>/dev/null; then
        break
      fi
      stop_drive
      wait "$viewer" || true
      dir="$diagnostics/attempt-$attempt"
      if (( attempt == 1 )) && grep -Eq '^[0-9]+' "$dir/pid.log" &&
        grep -Eq 'Exception attempting to connect to the VM Service: .*Connection refused|VMServiceFlutterDriver: It is taking an unusually long time to connect to the VM' "$log" &&
        ! grep -Eq 'FATAL EXCEPTION|Fatal signal|ANR in' "$dir/logcat.log"; then
        echo '::warning::Нет подключения к VM Service. Повторяем запуск приложения один раз.'
        timeout 10 adb shell am force-stop "$app"
        continue 2
      fi
      echo '::error::Истекло время подключения к VM Service.'
      exit 124
    fi
    sleep 1
  done
  result=0
  wait "$pid" || result=$?
  wait "$viewer" || true
  if (( result != 0 )); then
    collect_diagnostics "$attempt"
  fi
  exit "$result"
done
