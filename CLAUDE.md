# CLAUDE.md — DevPanel Docker Node.js Images

## Project purpose

This repo builds and publishes custom **Node.js Docker images** for the [DevPanel](https://devpanel.com) platform. Each image ships with **code-server** (browser-based VS Code) so DevPanel users can code directly in the browser without installing anything locally.

Images are published to Docker Hub at `devpanel/nodejs:<version>-base`.

Two image variants exist:
- **`-base`** — Node.js + code-server + dev tools (Rust, pnpm, yarn)
- **`-aipod`** — extends `-base`, adds AI SDKs and Tailscale (Node 26 only for now)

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

## aipod variant (Node 26)

`26/aipod/` extends `devpanel/nodejs:26-base` with:

**AI SDKs (npm global, installed as root):**
- `@anthropic-ai/sdk` — Anthropic Claude
- `openai` — OpenAI API
- `@openai/codex` — OpenAI Codex CLI agent
- `@google/genai` — Google Gemini
- `@ai-sdk/xai` — xAI Grok
- `ai` — Vercel AI SDK (unified)
- `langchain` — LangChain
- `openclaw` — OpenClaw AI agent (`npm install -g openclaw@latest --allow-scripts=openclaw`); installed separately due to `--allow-scripts` flag; requires Node 26.1.0+

**Tailscale** (VPN overlay):
- Installed via official Debian repo
- Runs in userspace-networking mode (no NET_ADMIN cap required)
- Controlled via ENV: `TS_ENABLE=yes|no`, `TS_AUTHKEY`, `TS_HOSTNAME`, `TS_EXTRA_ARGS`

**CI/CD tags:**
- `develop` → `devpanel/nodejs:26-aipod-rc`
- `main` → `devpanel/nodejs:26-aipod`
- Workflow auto-rebuilds when `docker-publish-nodejs-26-base` completes (via `workflow_run`)
- Also supports `workflow_dispatch` for manual rebuild

---

## Adding a new Node version

1. Copy `26/base/Dockerfile` → `<version>/base/Dockerfile`, change the `FROM` line
2. Copy `26/base/scripts/docker-entrypoint.sh` → `<version>/base/scripts/` (no changes needed)
3. Create `<version>/readme.md` following the style of `26/readme.md`
4. Copy `.github/workflows/docker-publish-nodejs-26-base.yml` → `...-<version>-base.yml`, replace the version number

---

## cSpell false positives

Warnings like "Unknown word" in Dockerfiles for `dpkg`, `getent`, `adduser`, `usermod`, `NOPASSWD`, `rustup`, `rustc`, `RUSTUP`, `libpq`, `dnsutils`, `procps`, `tlsv` are cSpell false positives — these are valid Linux/Rust commands, ignore them.
