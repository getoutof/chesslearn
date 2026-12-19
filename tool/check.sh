#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

case "${1:-}" in
  --push) ;;
  --staged)
    git diff --cached --name-only --diff-filter=ACMRT -z -- lib test integration_test test_driver tool |
      while IFS= read -r -d '' path; do
        if [[ "$path" == *.dart ]]; then
          git show ":$path" | dart format --stdin-name="$path" --output=none --set-exit-if-changed
        fi
      done
    exec dart tool/check_comments.dart --staged
    ;;
  -*)
    echo 'Использование: tool/check.sh [базовая-ветка | --staged | --push]' >&2
    exit 64
    ;;
  *)
    dart format --output=none --set-exit-if-changed lib test integration_test test_driver tool
    dart tool/check_comments.dart --base "${1:-origin/main}"
    ;;
esac
flutter analyze
flutter test
