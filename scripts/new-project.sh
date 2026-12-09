#!/usr/bin/env bash
# プロジェクトに ai-dev-kit を導入します：CLAUDE.md を生成し、docs/ の構成を作り、開くべきセッションを表示します。
# 既存のファイルは上書きしません。
# 使い方: scripts/new-project.sh <プロジェクトのディレクトリ> <プロジェクト名>
set -euo pipefail
DIR="${1:?プロジェクトのディレクトリを指定してください}"
NAME="${2:?プロジェクト名を指定してください}"
KIT="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$DIR/docs/features" "$DIR/docs/domains" "$DIR/docs/postmortems" "$DIR/docs/archive"
cp -n "$KIT/templates/docs/README.md" "$DIR/docs/README.md" 2>/dev/null || true
cp -n "$KIT/docs/methodology.md" "$DIR/docs/methodology.md" 2>/dev/null || true
cp -Rn "$KIT/templates/docs/features/." "$DIR/docs/features/" 2>/dev/null || true

if [ ! -f "$DIR/CLAUDE.md" ]; then
  # プロジェクト名に / や & が入っていても壊れないよう、環境変数で渡す
  PROJECT="$NAME" perl -pe 's/%%PROJECT%%/$ENV{PROJECT}/g' "$KIT/templates/CLAUDE.md.tmpl" > "$DIR/CLAUDE.md"
  echo "$DIR/CLAUDE.md を生成しました。<バックエンドのディレクトリ> などの <…> の部分を実際のディレクトリに置き換え、不要な行を消し、鉄則を書き足してください。"
else
  echo "$DIR/CLAUDE.md はすでにあるので上書きしていません。$KIT/templates/CLAUDE.md.tmpl の 6 つの節を手で取り込んでください。"
fi

cat <<MSG

次に、Claude Code デスクトップアプリで「$NAME」のグループを作り、次のセッションを名前どおりに開いてください（名前がそのまま配送先になります）。
  0 総指揮          cwd=$DIR              役割=総指揮            最初のひと言：「CLAUDE.md を読んで。あなたは 0 総指揮です」
  1 バックエンド    cwd=<バックエンドのリポジトリ>  役割=バックエンド      （バックエンドがなければ不要）
  2 <先行クライアント>  cwd=<そのリポジトリ>   役割=先行クライアント  最初に動かし、あなたが自分で受け入れるクライアント
  3 <ほかのクライアント>  cwd=<そのリポジトリ>   役割=追従クライアント  （クライアントが 1 つだけならこの行は不要。移植仕様の手順は自動で飛ばされます）
  4 運用・リリースなど    役割=その他。広報・運営などは「対象外」
そのあと 0 総指揮で：/dispatch <要件>
MSG
