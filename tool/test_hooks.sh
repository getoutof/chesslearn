#!/usr/bin/env bash
# Проверяем настоящие коммиты в отдельном репозитории без доступа к сети.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Не наследуем индекс и рабочее дерево родительского репозитория.
unset $(git rev-parse --local-env-vars)
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q "$tmp"
cp -R .githooks "$tmp/"
mkdir "$tmp/tool" "$tmp/lib" "$tmp/bin"
cp tool/{setup.sh,check.sh,check_comments.dart} "$tmp/tool/"
cd "$tmp"
git config user.name Tester
git config user.email test@example.org

reject() {
  if "$@" >"$tmp/output" 2>&1; then
    echo "Ожидался отказ команды $*" >&2
    exit 1
  fi
}

git config core.hooksPath custom
reject tool/setup.sh
test "$(git config core.hooksPath)" = custom
git config --unset core.hooksPath
touch .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
reject tool/setup.sh
mv .git/hooks/pre-commit .git/hooks/pre-commit.sample
tool/setup.sh
tool/setup.sh

file='lib/example with spaces.dart'
echo 'void main() {}' > "$file"
git add "$file"
reject git commit -qm 'Русский заголовок'
reject git commit -qm 'Add проверку'
reject git commit -qm "$(printf 'A%072d' 1)"
# Неиндексированная правка не мешает коммиту и остаётся на месте.
echo '// English' > "$file"
git commit -qm 'Add example'
grep -q English "$file"
git add "$file"
echo 'void main() {}' > "$file"
reject git commit -qm 'Add comment'
grep -q 'комментарий не на русском' output
echo 'void main( ){}' > "$file"
git add "$file"
reject git commit -qm 'Break format'
git rm -qf "$file"
git commit -qm 'Remove example'

echo '# English' > pubspec.yaml
git add pubspec.yaml
reject git commit -qm 'Add invalid template comment'
grep -q 'комментарий не на русском' output

# Подмена Flutter проверяет порядок команд и передачу ошибки вызывающему Git.
export PATH="$tmp/bin:$PATH"
printf '%s\n' '#!/bin/sh' 'echo "$1" >> calls' 'test "$1" != test' > bin/flutter
chmod +x bin/flutter
echo 'refs/heads/topic 0000 refs/heads/topic 1234' | .githooks/pre-push
test ! -e calls
echo 'refs/heads/topic 1234 refs/heads/topic 0000' > refs
reject .githooks/pre-push < refs
test "$(cat calls)" = "$(printf 'analyze\ntest')"
echo 'Проверки хуков прошли.'
