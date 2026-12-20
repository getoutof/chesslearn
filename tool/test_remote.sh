#!/usr/bin/env bash
# Локальная проверка правил rsync без SSH и настоящих ключей.
set -euo pipefail
tool=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
mkdir -p src/android dst/android other
ln -s dst link
echo unrelated > other/document
for unsafe in . .. / other link link/sub dst/../other; do
  if bash "$tool/remote_guard.sh" "$unsafe"; then exit 1; fi
done
bash "$tool/remote_guard.sh" empty
echo 'name: chesslearn' | tee src/pubspec.yaml > dst/pubspec.yaml
bash "$tool/remote_guard.sh" dst
echo new > src/main.dart
touch dst/old.dart dst/android/remote.keystore src/android/upload.jks
for name in local.properties key.properties; do
  echo local > "src/android/$name"
  echo remote > "dst/android/$name"
done
rsync -az --delete --exclude-from="$tool/remote.exclude" src/ dst/
test -f dst/android/remote.keystore
test ! -e dst/android/upload.jks
grep -qx remote dst/android/key.properties
grep -qx remote dst/android/local.properties
test ! -e dst/old.dart
grep -qx new dst/main.dart
