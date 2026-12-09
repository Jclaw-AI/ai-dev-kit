<p align="center">
  <img src="docs/brand/hero.png" alt="ai-dev-kit — Run a full development cycle with multiple Claude Code sessions, coordinated by one dispatcher session" width="100%">
</p>

<p align="center"><b>Run a full development cycle with multiple Claude Code sessions, coordinated by one dispatcher session</b></p>

<p align="center">
  <a href="https://github.com/Jclaw-AI/ai-dev-kit/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/Jclaw-AI/ai-dev-kit/ci.yml?branch=main&style=for-the-badge&label=CI&labelColor=0A0D14&color=00D2FF"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/License-Apache_2.0-2E5BFF?style=for-the-badge&labelColor=0A0D14"></a>
  <a href="https://apirouter.jp/register?utm_source=github&utm_medium=readme&utm_campaign=ai-dev-kit"><img alt="Powered by APIRouter" src="https://img.shields.io/badge/Powered_by-APIRouter-2E5BFF?style=for-the-badge&labelColor=0A0D14"></a>
  <a href="https://jclawai.net"><img alt="JClawAI" src="https://img.shields.io/badge/JClawAI-open_source-00D2FF?style=for-the-badge&labelColor=0A0D14"></a>
</p>

<p align="center"><a href="README.md">日本語</a> · <b>English</b> · <a href="#quick-start">Quick start</a> · <a href="https://jclawai.net">jclawai.net</a></p>

## Features

- **One person can drive development in product language.** Tell the dispatcher "I want X, with effects 1/2/3/4". It writes the plan and briefs, sends them to the backend and client sessions, checks what comes back, and takes the work through to acceptance.
- **Every session has one clear job.** Worker sessions are split by repository or client, and the dispatcher never writes code. Contexts don't mix, and sessions don't fight over the same working tree.
- **State lives in files, not in chat.** Each requirement gets `docs/features/<date>-<feature>/`, moving through numbered files from 00 (requirements) to 90 (acceptance). Sessions pass each other paths only.
- **Lead client → port spec → follower clients.** One client builds the feature first and a human accepts it. That client then writes a port spec from its real implementation, and the other clients follow it.
- **Humans stay in the loop.** Production changes, releases and outgoing messages always need a person's approval.

## Under the hood

- **Status is which files exist.** A requirement directory with `11-backend-delivery.md` has been delivered; one with `90-acceptance.md` has been accepted. There is no separate status store, so when the dispatcher's conversation gets long you can switch to a fresh session and pick up from the directory.
- **A brief isn't delivered until the worker says it got it.** A message that arrives while the other session is busy can be read as background and ignored. Every brief asks for a one-line acknowledgement before work starts, and a missing one is reported as unconfirmed.
- **Skills look at roles, not client names.** Behaviour depends only on the role column ("lead client", "follower client", …), so the same skills work whether the web or the iOS client leads, or there is only one client. With no follower clients, the port-spec step is skipped automatically.
- **The dispatcher never reads code.** When it needs to know something it sends an Explore subagent and takes only the conclusion, keeping its own context for plans and acceptance.
- **The setup scripts need only bash and perl, and never overwrite existing files.** The project name is substituted through an environment variable, so `/` and `&` are safe. CI on GitHub-hosted runners runs shellcheck and smoke tests that check a second run leaves files untouched.

## How it works

```
You ──"I want X, with effects 1/2/3/4"──▶ 0 Dispatcher
                                            │ writes 00 requirements / 01 plan / briefs
                                            ├──▶ 1 Backend ─────┐
                                            └──▶ 2 Lead client ─┤ build → delivery note → PR
                                            ◀───────────────────┘
You ◀── "Ready for the first acceptance" ── 0 Dispatcher
You ──"OK"──▶ 0 Dispatcher ──▶ 2 writes the port spec ──▶ 3 Follower client builds it
              0 Dispatcher writes 90 acceptance and updates the domain docs
```

| Skill | Used by | What it does |
|---|---|---|
| `/dispatch` | Dispatcher | Requirements → plan → briefs → delivered to numbered sessions |
| `/deliver` | Worker sessions | Implement the brief → delivery note (with deviations) → report back |
| `/spec` | Lead client | After acceptance, write a port spec from the real implementation (only when there are follower clients) |
| `/accept` | Dispatcher | Acceptance checklist → wrap-up (domain docs and memory) |

The skills, templates and [methodology](docs/methodology.md) are written in Japanese. The file names and structure are language-neutral, so the kit works the same way in English-language projects.

## Requirements

- The [Claude Code](https://docs.claude.com/en/docs/claude-code/overview) **desktop app** (briefs are delivered with cross-session messages)
- bash and perl on macOS or Linux

## Quick start

```bash
git clone https://github.com/Jclaw-AI/ai-dev-kit.git
cd ai-dev-kit

# 1. Install the skills for your user (symlinked into ~/.claude/skills)
scripts/install-skills.sh

# 2. Add the kit to your project (creates CLAUDE.md and docs/, never overwrites existing files)
scripts/new-project.sh ~/work/my-app "My App"
```

Then:

1. Edit the role table in the generated `CLAUDE.md` to match your repositories.
2. In the Claude Code desktop app, open sessions named exactly as in the table (`0 総指揮`, `1 バックエンド`, `2 Web`, …).
3. In the dispatcher session, run `/dispatch <your requirement>`.

To install the skills somewhere other than `~/.claude/skills` (for example into a single project), set `CLAUDE_SKILLS_DIR`: `CLAUDE_SKILLS_DIR=~/work/my-app/.claude/skills scripts/install-skills.sh`.

## Layout

| Path | Contents |
|---|---|
| `skills/` | The four skills: `dispatch` / `deliver` / `spec` / `accept` |
| `templates/CLAUDE.md.tmpl` | Template for the project-root CLAUDE.md (role table / requirement flow / ground rules / worktrees / docs / memory) |
| `templates/docs/` | The docs/ layout and templates for files 00–90 of a requirement directory |
| `docs/methodology.md` | How sessions are split and how briefs are delivered |
| `scripts/new-project.sh` | Adds the kit to a project |
| `scripts/install-skills.sh` | Installs the skills |

## About the API

The kit itself calls no API. Claude Code can also be pointed at an Anthropic-compatible gateway with the `ANTHROPIC_BASE_URL` environment variable; see the official Claude Code documentation.

## Powered by APIRouter

We test this methodology and these skills in our own day-to-day development, using Claude through [APIRouter](https://apirouter.jp/register?utm_source=github&utm_medium=readme&utm_campaign=ai-dev-kit). APIRouter supports both OpenAI- and Anthropic-compatible formats and gives you the major models through one key.

APIRouter is run by the team behind JClawAI. ai-dev-kit itself calls no API, so the official Anthropic API and other compatible services work just as well.

## Contributing

Issues and pull requests are welcome, in Japanese or English. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[Apache-2.0](LICENSE)

---

<a href="https://jclawai.net">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logotype-dark-bg.svg">
    <img alt="JClawAI" src="docs/brand/logotype.svg" width="140">
  </picture>
</a>

JClawAI is an open-source community for AI developers and app builders in Japan. We publish the tools we use in our own work, as they are. → [jclawai.net](https://jclawai.net)
