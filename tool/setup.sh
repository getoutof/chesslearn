#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Не перекрываем глобальные настройки, менеджеры хуков и локальные скрипты.
if current=$(git config --get core.hooksPath); then
  if [[ "$current" == .githooks ]]; then
    echo 'Хуки ChessLearn уже подключены.'
    exit 0
  fi
  echo "Уже задан core.hooksPath=$current. Настройки сохранены." >&2
  exit 1
fi
for file in "$(git rev-parse --git-path hooks)"/*; do
  if [[ -f "$file" && -x "$file" && "$file" != *.sample ]]; then
    echo "Обнаружен хук $file. Настройки сохранены." >&2
    exit 1
  fi
done
git config --local core.hooksPath .githooks
echo 'Хуки ChessLearn подключены для этого репозитория.'
