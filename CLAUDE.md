# CLAUDE.md — DevPanel Docker Node.js Images

## Project purpose

This repo builds and publishes custom **Node.js Docker images** for the [DevPanel](https://devpanel.com) platform. Each image ships with **code-server** (browser-based VS Code) so DevPanel users can code directly in the browser without installing anything locally.

Images are published to Docker Hub at `devpanel/nodejs:<version>-base`.

Two image variants exist:
- **`-base`** — Node.js + code-server + dev tools (Rust, pnpm, yarn)
- **`-aipod`** — extends `-base`, adds AI SDKs, Tailscale, and Paperclip (Node 24 and 26)

---

## Repo structure

```
<version>/
└── base/
    ├── Dockerfile
    └── scripts/docker-entrypoint.sh
<version>/readme.md
.github/workflows/docker-publish-nodejs-<version>-base.yml
```

Versions present: **12, 16, 18, 20, 22, 24, 26, 27**

- 12–20: EOL, kept for compatibility
- 22, 24, 26: LTS (production-ready)
- 27: Alpha (`node:27.0.0-alpha.0.2.0-bookworm`), tags suffixed with `-alpha` — `27-base-alpha`, `27-aipod-alpha`

---

## Dockerfile — current standard (Node 26+)

All new Dockerfiles must follow `26/base/Dockerfile`. Key points:

**Base image:** `FROM node:<version>-bookworm`

**Required ENV vars:**
```dockerfile
ENV PORT=3000
ENV CODES_PORT=8080
ENV CODES_WORKING_DIR=$APP_ROOT
ENV CODES_USER_DATA_DIR=$APP_ROOT/.vscode
ENV CODES_ENABLE=yes
ENV NPM_GLOBAL_DIR=/home/${USER}/.npm-global
ENV LANG=en_US.UTF-8
ENV RUSTUP_HOME=/usr/local/rustup
ENV CARGO_HOME=/usr/local/cargo
```

**Apt packages:** use `--no-install-recommends` and clean up cache (`rm -rf /var/lib/apt/lists/*`). Full list: `sudo curl git wget nano zip unzip python3 python3-apt ca-certificates openssl make build-essential libssl-dev g++ pkg-config default-mysql-client postgresql-client libpq-dev locales rsync jq dnsutils iputils-ping procps gnupg`

**After apt — install in this order:**
1. `npm install -g pnpm@latest corepack@latest` + enable pnpm/yarn via corepack
2. Locale gen for `en_US.UTF-8` and `vi_VN UTF-8`
3. Rust toolchain via `rustup` (minimal profile, stable)

**User:** create user `www` (UID/GID 1000), passwordless sudo, chown Rust dirs before switching to `USER www`

**EXPOSE:** `${PORT}` (not hardcoded)

---

## Entrypoint (`docker-entrypoint.sh`)

Identical across all versions. Does 3 things:
1. Run `.devpanel/custom_package_installer.sh` if it exists
2. Start `code-server` on `$CODES_PORT` in the background; enable auth if `$CODES_AUTH=yes`
3. `cd $WEB_ROOT && eval "$DP_APP_CMD"` — **`$DP_APP_CMD` is required**, container exits if unset

---

## CI/CD (GitHub Actions)

Each version has its own workflow at `.github/workflows/docker-publish-nodejs-<version>-base.yml`.

- Trigger: push to `main` or `develop`, only when files under `<version>/base/**` change
- `develop` branch → tag `devpanel/nodejs:<version>-base-rc`
- `main` branch → tag `devpanel/nodejs:<version>-base`
- Build uses Docker Buildx + QEMU (multi-arch)
- Required secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`

`kb-docs.yml` syncs repo docs to the DevPanel internal knowledge base on every push to `main`.

---

## aipod variant (Node 24 and 26)

`24/aipod/` extends `devpanel/nodejs:24-base` and `26/aipod/` extends `devpanel/nodejs:26-base` with:

**AI SDKs (npm global, installed as root):**
- `@anthropic-ai/sdk` — Anthropic Claude
- `openai` — OpenAI API
- `@openai/codex` — OpenAI Codex CLI agent
- `@google/genai` — Google Gemini
- `@ai-sdk/xai` — xAI Grok
- `ai` — Vercel AI SDK (unified)
- `langchain` — LangChain
- `openclaw` — OpenClaw AI agent (`npm install -g openclaw@latest --allow-scripts=openclaw`); installed separately due to `--allow-scripts` flag; requires Node `>=24.16.0 <25 || >=26.1.0` (**both Node 24 and Node 26**)

**AI coding CLIs (npm global, installed as root):**
- `@google/gemini-cli` — Gemini CLI (`gemini` binary); `engines.node >= 20`
- `@anthropic-ai/claude-code` — Claude Code (`claude` binary); `engines.node >= 18`; installed with `--allow-scripts=@anthropic-ai/claude-code`
- `@xai-official/grok` — Grok CLI (`grok` binary); `engines.node >= 20`; installed with `--allow-scripts=@xai-official/grok`; `/root/.grok` removed in same layer (~208 MB saving)

**Paperclip** (agent orchestration web app):
- Installed project-locally in `/opt/paperclip` (NOT `npm install -g`; global install leaves dependencies empty); symlinks in `/usr/local/bin/paperclipai` and `/usr/local/bin/pc`
- Requires Node >= 24.11; install with `.npmrc` `allow-scripts=@embedded-postgres/linux-x64,opencode-ai,ssh2,protobufjs,cpu-features,@paperclipai/server`
- State dir: `PAPERCLIP_HOME` (default `/paperclip`); create owned by `www:www` in Dockerfile
- Controlled via ENV: `PAPERCLIP_ENABLE=yes|no` (default `no`); `PAPERCLIP_PORT` (default `3100`); `PAPERCLIP_BIND` (`loopback`/`lan`/`tailnet`)
- Start is idempotent: `PAPERCLIP_NO_BROWSER=1 PORT="${PAPERCLIP_PORT:-3100}" paperclipai onboard --yes --no-install-service`
- Logs to `/tmp/paperclip.log`; `DATABASE_URL` moves DB to external PostgreSQL

**Tailscale** (VPN overlay):
- Installed via official Debian repo
- Runs in userspace-networking mode (no NET_ADMIN cap required)
- Controlled via ENV: `TS_ENABLE=yes|no`, `TS_AUTHKEY`, `TS_HOSTNAME`, `TS_EXTRA_ARGS`

**CI/CD tags (Node 26):**
- `develop` → `devpanel/nodejs:26-aipod-rc`
- `main` → `devpanel/nodejs:26-aipod`
- Workflow auto-rebuilds when `docker-publish-nodejs-26-base` completes (via `workflow_run`)
- Also supports `workflow_dispatch` for manual rebuild

**CI/CD tags (Node 24):**
- `develop` → `devpanel/nodejs:24-aipod-rc`
- `main` → `devpanel/nodejs:24-aipod`

---

## Adding a new Node version

1. Copy `26/base/Dockerfile` → `<version>/base/Dockerfile`, change the `FROM` line
2. Copy `26/base/scripts/docker-entrypoint.sh` → `<version>/base/scripts/` (no changes needed)
3. Create `<version>/readme.md` following the style of `26/readme.md`
4. Copy `.github/workflows/docker-publish-nodejs-26-base.yml` → `...-<version>-base.yml`, replace the version number

---

## AI Agent Pipeline

Tasks are automated end-to-end via GitHub Actions. No manual coding needed for routine changes.

### Triggering a task

1. Create a GitHub Issue describing the work clearly
2. Add label **`ai-task`** — pipeline starts automatically
3. Or comment **`@claude`** on any existing issue to re-trigger

### Full flow

```
Issue + label "ai-task"  (or comment "@claude")
   │
   ▼ ai-implement.yml  — Claude Sonnet
     Checkout main → create branch claude/issue-<N>-<date>
     Implement changes → commit → push
     Create PR → develop  [labels: ai-task, ai-review-round-0]
   │
   ▼ ai-review.yml  — Claude Opus
     Review PR for Dockerfile best practices, security, consistency
     Post comment ending with REVIEW_DECISION: APPROVE or REQUEST_CHANGES
     Submit formal GitHub PR review (approve / request-changes)
   │
   ├─ REQUEST_CHANGES → Claude Sonnet fixes → push to same branch
   │  Label advances: ai-review-round-1, round-2 ... (max 5 rounds)
   │  After round 5 → label "needs-human-review" → stop
   │
   └─ APPROVE → auto-merge squash → develop (branch deleted)
                    │
                    ▼ ai-promote.yml
               Wait for CI on develop to pass
               Create PR develop → main  [label: release]
                    │
                    └─ manual review + merge by human
```

### Workflow files

| File | Model | Purpose |
|---|---|---|
| `ai-implement.yml` | Sonnet 4.6 | Read issue → write code → push branch → create PR |
| `ai-review.yml` | Opus 4.7 / Sonnet 4.6 | Review PR → fix loop → auto-merge on approve |
| `ai-promote.yml` | — | After CI passes on develop → PR to main |
| `claude-review.yml` | Opus 4.7 | Review all PRs (manual ones too) |
| `claude-new-node-version.yml` | Sonnet 4.6 | Monthly: detect new Node major → add version |

### Required secrets

| Secret | Purpose |
|---|---|
| `ANTHROPIC_API_KEY` | Anthropic API access for all Claude steps |
| `PAT_TOKEN` | Personal Access Token with `workflows` scope — allows pushing workflow files |
| `DOCKERHUB_USERNAME` | Docker Hub publish |
| `DOCKERHUB_TOKEN` | Docker Hub publish |

### Branch conventions

- AI branches: `claude/issue-<N>-<YYYYMMDD>-<HHMM>`
- AI PRs target: `develop`
- Promotion PRs: `develop → main`
- AI branches created from: `main`

### Labels used by pipeline

| Label | Meaning |
|---|---|
| `ai-task` | Trigger implement + review loop |
| `ai-review-round-N` | Current review iteration (0–5) |
| `needs-human-review` | AI gave up after 5 rounds |
| `release` | Promote PR develop → main |
| `dependencies` | Renovate dependency update |

---

## cSpell false positives

Warnings like "Unknown word" in Dockerfiles for `dpkg`, `getent`, `adduser`, `usermod`, `NOPASSWD`, `rustup`, `rustc`, `RUSTUP`, `libpq`, `dnsutils`, `procps`, `tlsv` are cSpell false positives — these are valid Linux/Rust commands, ignore them.
