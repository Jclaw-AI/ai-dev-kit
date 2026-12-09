<p align="center">
  <img src="docs/brand/hero.png" alt="ai-dev-kit — 複数の Claude Code セッションを「総指揮」セッションが束ね、要件から受け入れまでを回すための開発キット" width="100%">
</p>

<p align="center"><b>複数の Claude Code セッションを「総指揮」セッションが束ね、要件から受け入れまでを回すための開発キット</b></p>

<p align="center">
  <a href="https://github.com/Jclaw-AI/ai-dev-kit/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/Jclaw-AI/ai-dev-kit/ci.yml?branch=main&style=for-the-badge&label=CI&labelColor=0A0D14&color=00D2FF"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/License-Apache_2.0-2E5BFF?style=for-the-badge&labelColor=0A0D14"></a>
  <a href="https://apirouter.jp/register?utm_source=github&utm_medium=readme&utm_campaign=ai-dev-kit"><img alt="Powered by APIRouter" src="https://img.shields.io/badge/Powered_by-APIRouter-2E5BFF?style=for-the-badge&labelColor=0A0D14"></a>
  <a href="https://jclawai.net"><img alt="JClawAI" src="https://img.shields.io/badge/JClawAI-open_source-00D2FF?style=for-the-badge&labelColor=0A0D14"></a>
</p>

<p align="center"><b>日本語</b> · <a href="README.en.md">English</a> · <a href="#クイックスタート">クイックスタート</a> · <a href="https://jclawai.net">jclawai.net</a></p>

## 特長

- **一人で、プロダクトの言葉だけで開発を回せます。** 「X を作りたい。効果は 1/2/3/4」と総指揮に伝えると、方針と指示書を書き、バックエンドやクライアントのセッションへ配送し、納品を確認し、受け入れまで進めます。
- **セッションごとに担当がはっきりしています。** 実行セッションはリポジトリ / クライアントごとに分け、総指揮はコードを書きません。文脈が混ざらず、作業ツリーの取り合いも起きません。
- **状態はチャットではなくファイルに残ります。** 要件ごとに `docs/features/<日付>-<機能>/` を作り、00 要件から 90 受け入れまで番号付きのファイルで進みます。セッション間ではパスだけを渡します。
- **先行クライアント → 移植仕様 → 追従クライアント。** 最初に 1 つのクライアントで動かして人が受け入れ、その実装から移植仕様を書き、残りのクライアントに渡します。
- **人の関門は残します。** 本番環境の変更、リリース、外部へのメッセージ送信は、必ず人が確認します。

## 技術的なポイント

- **状態はファイルの有無で決まります。** 要件ディレクトリに `11-backend-delivery.md` があれば納品済み、`90-acceptance.md` があれば受け入れ済み、というように、別の状態管理を持ちません。総指揮の会話が長くなって新しいセッションに切り替えても、ディレクトリを読み直せば続きから進められます。
- **配送は「受け取りました」の返事が来るまで完了扱いにしません。** 相手が作業中だと、届いたメッセージが背景情報として読み流されることがあるためです。指示書には、作業を始める前に 1 行返すよう必ず書き、返事がなければ未確認として報告します。
- **スキルはクライアント名ではなく役割を見ます。** 役割表の「先行クライアント」「追従クライアント」などの値だけで動きが決まるので、Web 先行でも iOS 先行でも、クライアントが 1 つだけでも、スキルを書き換えずに使えます。追従クライアントがなければ移植仕様の手順は自動で飛ばされます。
- **総指揮はコードを読みません。** 調べる必要があるときは Explore サブエージェントに任せて結論だけを受け取り、総指揮の文脈を方針と受け入れのために空けておきます。
- **導入スクリプトは bash と perl だけで動き、既存のファイルを上書きしません。** プロジェクト名は環境変数経由で置換するので `/` や `&` を含んでも壊れません。CI（GitHub ホストのランナー）で shellcheck と、2 回実行しても上書きしないことを確かめるスモークテストを回しています。

## 仕組み

```
あなた ──「X を作りたい。効果は 1/2/3/4」──▶ 0 総指揮
                                              │ 00 要件 / 01 方針 / 指示書を書く
                                              ├──▶ 1 バックエンド ─┐
                                              └──▶ 2 先行クライアント ┤ 実装 → 納品書 → PR
                                              ◀────────────────────┘
あなた ◀── 「1 回目の受け入れができます」 ── 0 総指揮
あなた ──「OK」──▶ 0 総指揮 ──▶ 2 が移植仕様を書く ──▶ 3 追従クライアントが実装
                   0 総指揮が 90 受け入れを書き、ドメイン文書を更新
```

| スキル | 使うセッション | やること |
|---|---|---|
| `/dispatch` | 総指揮 | 要件 → 方針 → 指示書 → 番号付きセッションへ配送 |
| `/deliver` | 実行セッション | 指示書どおりに実装 → 納品書（ずれを含む）→ 総指揮へ報告 |
| `/spec` | 先行クライアント | 受け入れ後、実際の実装から移植仕様を書く（追従クライアントがあるときだけ） |
| `/accept` | 総指揮 | 受け入れチェックリスト → 締めくくり（ドメイン文書とメモリの更新） |

考え方の詳細は [docs/methodology.md](docs/methodology.md) にあります。

## 必要なもの

- [Claude Code](https://docs.claude.com/en/docs/claude-code/overview) の**デスクトップアプリ**（セッション間メッセージで配送するため）
- macOS または Linux の bash と perl

## クイックスタート

```bash
git clone https://github.com/Jclaw-AI/ai-dev-kit.git
cd ai-dev-kit

# 1. スキルをユーザー単位でインストール（~/.claude/skills にリンク）
scripts/install-skills.sh

# 2. 自分のプロジェクトに導入（CLAUDE.md と docs/ を作成。既存のファイルは上書きしません）
scripts/new-project.sh ~/work/my-app "My App"
```

続いて：

1. 生成された `CLAUDE.md` の役割表を、実際のリポジトリに合わせて書き換えます。
2. Claude Code デスクトップアプリで、表のとおりの名前でセッションを開きます（`0 総指揮`、`1 バックエンド`、`2 Web` など）。
3. `0 総指揮` で `/dispatch <要件>` と入力します。

スキルを `~/.claude/skills` 以外（たとえば 1 つのプロジェクトだけ）に入れたいときは、`CLAUDE_SKILLS_DIR` を指定します：`CLAUDE_SKILLS_DIR=~/work/my-app/.claude/skills scripts/install-skills.sh`

## 構成

| パス | 内容 |
|---|---|
| `skills/` | `dispatch` / `deliver` / `spec` / `accept` の 4 つのスキル |
| `templates/CLAUDE.md.tmpl` | プロジェクトルートの CLAUDE.md の雛形（役割表 / 要件の流れ / 鉄則 / ワークツリー / 文書 / メモリ） |
| `templates/docs/` | docs/ の構成と、要件ディレクトリの 00〜90 の雛形 |
| `docs/methodology.md` | セッションの分け方と配送の仕組みの解説 |
| `scripts/new-project.sh` | プロジェクトへの導入 |
| `scripts/install-skills.sh` | スキルのインストール |

## API について

このキット自体はどの API も呼びません。Claude Code は環境変数 `ANTHROPIC_BASE_URL` で、Anthropic 互換のゲートウェイにもつなげられます。設定方法は Claude Code の公式ドキュメントを参照してください。

## Powered by APIRouter

この方法論とスキルは、[APIRouter](https://apirouter.jp/register?utm_source=github&utm_medium=readme&utm_campaign=ai-dev-kit) 経由で Claude を使い、日々の開発で検証しています。APIRouter は OpenAI 互換と Anthropic 互換の両方の形式に対応していて、1 つのキーで主要なモデルを呼び出せます。

APIRouter は JClawAI を運営するチームが提供しているサービスです。ai-dev-kit 自体は API を呼ばないので、Anthropic の公式 API でも、ほかの互換サービスでも、そのまま使えます。

## コントリビュート

Issue や Pull Request を歓迎します（日本語・英語どちらでも）。[CONTRIBUTING.md](CONTRIBUTING.md) をご覧ください。

## ライセンス

[Apache-2.0](LICENSE)

---

<a href="https://jclawai.net">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logotype-dark-bg.svg">
    <img alt="JClawAI" src="docs/brand/logotype.svg" width="140">
  </picture>
</a>

JClawAI は、日本の AI 開発者とアプリ開発者のためのオープンソースコミュニティです。現場で使っているツールを、そのまま公開しています。 → [jclawai.net](https://jclawai.net)
