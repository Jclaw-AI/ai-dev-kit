#!/usr/bin/env bash
# skills/ の各スキルを ~/.claude/skills にシンボリックリンクします（ユーザー単位なので、すべてのプロジェクトで使えます）。
# 使い方: scripts/install-skills.sh
set -euo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$DEST"
for s in "$KIT"/skills/*/; do
  n="$(basename "$s")"
  if [ -e "$DEST/$n" ] && [ ! -L "$DEST/$n" ]; then
    echo "skip $DEST/$n （リンクではない同名のファイル / ディレクトリがあります。移動してから再実行してください）" >&2
    continue
  fi
  ln -sfn "${s%/}" "$DEST/$n"
  echo "linked $DEST/$n -> ${s%/}"
done
