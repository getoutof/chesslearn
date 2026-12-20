#!/usr/bin/env bash
# Выполняется на машине сборки из домашнего каталога перед rsync --delete.
set -eu
dir=$1
case "$dir" in
  ''|/*|*//*|*/|*[!a-zA-Z0-9_./-]*) exit 1 ;;
esac
case "/$dir/" in
  */../*|*/./*) exit 1 ;;
esac
# Проверяем каждый компонент, чтобы не перейти по символической ссылке.
IFS=/
set -f
for component in $dir; do
  test ! -L "./$component"
  if test ! -e "./$component"; then exit 0; fi
  cd "./$component"
done
test -r . && test -x .
if test -n "$(ls -A)"; then
  test ! -L pubspec.yaml && test -f pubspec.yaml && grep -Eq '^name: +chesslearn[[:space:]]*$' pubspec.yaml || exit 1
fi
