#!/usr/bin/env bash
# Проверяем таймаут и коды возврата без устройства на Linux.
set -euo pipefail
runner="$(cd "$(dirname "$0")" && pwd)/android_e2e.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export PATH="$tmp:$PATH" VM_SERVICE_WAIT_SECONDS=1

echo '#!/usr/bin/env bash' > flutter
cat >> flutter <<'MOCK'
echo start >> starts
case "$scenario" in
  build) exit 42 ;;
  driver)
    echo 'VMServiceFlutterDriver: Connecting to Flutter application at http://127.0.0.1:1234/secret/'
    echo 'VMServiceFlutterDriver: It is taking an unusually long time to connect to the VM...'
    sleep 30
    exit 0
    ;;
  retry) if [[ -f stopped ]]; then exit 0; fi ;;
esac
echo 'Connecting to the VM Service is taking longer than expected...'
echo 'Exception attempting to connect to the VM Service: SocketException: Connection refused'
if [[ "$scenario" == test ]]; then
  echo 'VMServiceFlutterDriver: Connected to Flutter application.'
  sleep 3
  exit 7
fi
sleep 30
MOCK

echo '#!/usr/bin/env bash' > adb
cat >> adb <<'MOCK'
case "$*" in
  'shell pidof '*) echo 123 ;;
  'shell am force-stop '*) touch stopped ;;
  logcat*) if [[ "$scenario" == crash ]]; then echo 'FATAL EXCEPTION'; fi ;;
esac
MOCK
chmod +x flutter adb

check_case() (
  export scenario="$1"
  mkdir "$scenario"
  cd "$scenario"
  result=0
  timeout --preserve-status 20 "$runner" > run.log 2>&1 || result=$?
  echo "$scenario: $result"
  if [[ "$result" != "$2" ]]; then
    sed 's/^/  /' run.log
    exit 1
  fi
  test "$(wc -l < starts)" -eq "$3"
  test -f android-diagnostics/attempt-1/logcat.log
  if [[ "$3" == 1 ]]; then test ! -f stopped; fi
)

check_case build 42 1
check_case test 7 1
check_case crash 124 1
check_case retry 0 2
check_case timeout 124 2
test -f timeout/android-diagnostics/attempt-2/forward.log

check_case driver 124 2
log=driver/android-diagnostics/attempt-1/connection.log
grep -q 'unusually long' "$log"
if grep -q secret "$log"; then exit 1; fi
