#!/bin/bash
# Обновляет набор и раскладывает скиллы для Claude Code и Codex.
# Запуск: bash ~/halyk-design-ai-kit/update.sh
set -e
KIT="$(cd "$(dirname "$0")" && pwd)"
git -C "$KIT" pull --ff-only -q || echo "Не удалось скачать обновления, ставлю то, что уже есть."
[ -d "$HOME/BulaqDS/.git" ] && { git -C "$HOME/BulaqDS" pull --ff-only -q && echo "BulaqDS обновлён." || echo "BulaqDS не обновился: есть свои правки или нет сети."; }

ROOTS=()
command -v claude >/dev/null && ROOTS+=("$HOME/.claude/skills")
command -v codex >/dev/null && ROOTS+=("$HOME/.agents/skills")
[ ${#ROOTS[@]} -eq 0 ] && { echo "Не найден ни claude, ни codex."; exit 1; }

for src in "$KIT"/skills/*/; do
  name="$(basename "$src")"
  for root in "${ROOTS[@]}"; do
    dst="$root/$name"
    # Чужой скилл с тем же именем не трогаем: метка .halyk-kit ставится только на наши копии.
    if [ -e "$dst" ] && [ ! -f "$dst/.halyk-kit" ]; then
      echo "Пропущен $dst: такой скилл уже есть и он не из набора."
      continue
    fi
    mkdir -p "$root"
    rm -rf "$dst"
    cp -R "$src" "$dst"
    touch "$dst/.halyk-kit"
    echo "Готово: $dst"
  done
done
echo "Скиллы появятся в новой сессии."
