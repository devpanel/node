# devpanel/nodejs

Custom Node.js Docker images for the [DevPanel](https://www.devpanel.com) platform.  
Each image ships with **[code-server](https://github.com/coder/code-server)** (browser-based VS Code), letting you code directly in the browser without installing anything locally.

---

## Image variants

| Variant | Description |
|---------|-------------|
| `<version>-base` | Node.js + code-server + dev tools (Rust, pnpm, yarn) |
| `24-aipod` | Extends `24-base` — adds AI SDKs + AI CLIs (`gemini`, `claude`, `grok`, `codex`, `openclaw`) + Tailscale VPN overlay + Paperclip |
| `26-aipod` | Extends `26-base` — adds AI SDKs + AI CLIs (`gemini`, `claude`, `grok`, `codex`, `openclaw`) + Tailscale VPN overlay + Paperclip |

---

## Available tags

| Tag | Node version | Status |
|-----|-------------|--------|
| `26-base` | Node 26 LTS (Lithium) | ✅ Active |
| `26-aipod` | Node 26 LTS + AI SDKs + AI CLIs + Tailscale + Paperclip | ✅ Active |
| `24-base` | Node 24 LTS (Krypton) | ✅ Active |
| `24-aipod` | Node 24 LTS + AI SDKs + AI CLIs + Tailscale + Paperclip | ✅ Active |
| `22-base` | Node 22 LTS (Jod) | ✅ Active |
| `20-base` | Node 20 (Iron) | ⚠️ EOL Apr 2026 |
| `18-base` | Node 18 (Hydrogen) | ⚠️ EOL |
| `16-base` | Node 16 (Gallium) | ⚠️ EOL |
| `12-base` | Node 12 (Erbium) | ⚠️ EOL |
| `27-base-alpha` | Node 27 alpha | 🧪 Alpha |
| `27-aipod-alpha` | Node 27 alpha + AI SDKs | 🧪 Alpha |
| `*-rc` | Release candidates (from `develop` branch) | 🔧 RC |

---

## Quick start

These images are designed as **dev/IDE environments**, not as app runners. They don't contain your source code — your code lives in the mounted working directory or is pulled in at runtime. Use `DP_APP_CMD="tail -f /dev/null"` to keep the container running while you work in the browser IDE.

### `-base` image

```bash
docker run -d \
  -p 3000:3000 \
  -p 8080:8080 \
  -e DP_APP_CMD="tail -f /dev/null" \
  devpanel/nodejs:26-base
```

Open **http://localhost:8080** in your browser for the VS Code IDE.  
Once your code is in place, change `DP_APP_CMD` to your actual start command (e.g. `node server.js`, `npm start`).

### `-aipod` image (AI + Tailscale)

```bash
docker run -d \
  -p 3000:3000 \
  -p 8080:8080 \
  -e DP_APP_CMD="tail -f /dev/null" \
  -e TS_AUTHKEY="tskey-auth-xxxx" \
  -e TS_HOSTNAME="my-ai-pod" \
  devpanel/nodejs:26-aipod
```

---

## Environment variables

### Common (all images)

| Variable | Default | Description |
|----------|---------|-------------|
| `DP_APP_CMD` | *(required)* | Command to run after startup. Use `tail -f /dev/null` to keep the container alive without a source file. Container exits if unset. |
| `PORT` | `3000` | Port your app listens on |
| `CODES_PORT` | `8080` | Port for code-server (browser VS Code) |
| `CODES_ENABLE` | `yes` | Set to `no` to disable code-server |
| `CODES_AUTH` | *(unset)* | Set to `yes` to enable code-server password auth |
| `CODES_WORKING_DIR` | `/var/www/html/` | Working directory opened in code-server |
| `WEB_ROOT` | *(set by DevPanel)* | Directory to `cd` into before running `DP_APP_CMD` |

### `-aipod` only — Tailscale

| Variable | Default | Description |
|----------|---------|-------------|
| `TS_ENABLE` | `yes` | Set to `no` to disable Tailscale |
| `TS_AUTHKEY` | *(unset)* | Tailscale auth key — required to join the network |
| `TS_HOSTNAME` | `devpanel-node26` | Hostname shown in your Tailscale admin console |
| `TS_EXTRA_ARGS` | *(unset)* | Extra args passed to `tailscale up` |

### `-aipod` only — Paperclip

| Variable | Default | Description |
|----------|---------|-------------|
| `PAPERCLIP_ENABLE` | `no` | Set to `yes` to start Paperclip in the background when the container starts |
| `PAPERCLIP_HOME` | `/paperclip` | Data root (config, embedded DB, secrets key, storage, logs). Mount persistent storage here. |
| `PAPERCLIP_PORT` | `3100` | Port Paperclip listens on (the image sets `PORT=3000` for your app; Paperclip uses this separate port). |
| `PAPERCLIP_BIND` | *(unset, Paperclip default: loopback)* | `loopback`, `lan` or `tailnet`. `lan`/`tailnet` enable `authenticated` mode on `0.0.0.0`. |
| `PAPERCLIP_DEPLOYMENT_MODE` | *(unset, `local_trusted`)* | Runtime override: `local_trusted` or `authenticated` |
| `PAPERCLIP_ALLOWED_HOSTNAMES` | *(unset)* | Extra hostnames allowed in `authenticated`/`private` mode (Ingress / Tailscale names) |
| `DATABASE_URL` | *(unset, embedded Postgres)* | External PostgreSQL connection string |
| `BETTER_AUTH_SECRET` | *(unset)* | Session signing secret for `authenticated` mode (falls back to generated `PAPERCLIP_AGENT_JWT_SECRET`) |
| `PAPERCLIP_PUBLIC_URL` | *(unset)* | Public URL behind Ingress |

> **First start:** With `PAPERCLIP_ENABLE=yes` and `PAPERCLIP_BIND=lan`, Paperclip starts in authenticated mode on `0.0.0.0:3100`. The bootstrap CEO invite URL is printed to `/tmp/paperclip.log` on first start. Use it to claim the admin account.
>
> **Persistence:** Mount a PVC at `PAPERCLIP_HOME` (e.g. `/paperclip`) to keep config, database and secrets across pod restarts. With the same `PAPERCLIP_HOME`, the log shows `Existing config preserved` on restart.
>
> **Kubernetes:** Use `replicas: 1` with `strategy: Recreate` when using embedded Postgres. For multi-replica or HA, set `DATABASE_URL` to an external PostgreSQL. Allow ~1 GB extra RAM for Paperclip with embedded Postgres.

### `-aipod` only — AI API keys

Each SDK reads its key automatically from the corresponding environment variable — no code change needed.

| Variable | SDK | Provider |
|----------|-----|----------|
| `ANTHROPIC_API_KEY` | `@anthropic-ai/sdk`, `@anthropic-ai/claude-code` (`claude`) | [Anthropic Console](https://console.anthropic.com/settings/keys) |
| `OPENAI_API_KEY` | `openai`, `@openai/codex`, `openclaw` | [OpenAI Platform](https://platform.openai.com/api-keys) |
| `GEMINI_API_KEY` | `@google/genai`, `@google/gemini-cli` (`gemini`) | [Google AI Studio](https://aistudio.google.com/apikey) |
| `XAI_API_KEY` | `@ai-sdk/xai`, `@xai-official/grok` (`grok`) | [xAI Console](https://console.x.ai) |
| `LANGCHAIN_API_KEY` | `langchain` | Optional — enables [LangSmith](https://smith.langchain.com) tracing |

> `ai` (Vercel AI SDK) delegates to the underlying provider, so it reuses the same keys above.
>
> Never bake API key values into a Dockerfile or image. Always pass them at runtime via `-e` or a secrets manager.

---

## What's included

### `-base`

- **Node.js** (version-specific LTS)
- **code-server** v4.99+ (browser VS Code)
- **Package managers:** pnpm (latest), yarn (stable), npm
- **Rust toolchain:** rustup, rustc, cargo (stable, minimal profile)
- **Build tools:** gcc, make, g++, python3, pkg-config, libssl-dev, libpq-dev
- **Database clients:** MySQL client, PostgreSQL client
- **Utilities:** git, curl, wget, nano, zip/unzip, jq, rsync, dnsutils, procps
- **User:** `www` (UID/GID 1000), passwordless sudo

### `-aipod` (extends `-base`)

Everything in `-base`, plus:

**AI SDKs (globally installed via npm):**
- `@anthropic-ai/sdk` — Anthropic Claude
- `openai` — OpenAI API
- `@openai/codex` — OpenAI Codex CLI agent (`codex`)
- `@google/genai` — Google Gemini
- `@ai-sdk/xai` — xAI Grok
- `ai` — Vercel AI SDK (unified interface)
- `langchain` — LangChain
- `openclaw` — OpenClaw AI agent (`openclaw`; Node `>=24.16.0 <25 || >=26.1.0`; both 24-aipod and 26-aipod)
**AI coding CLIs (globally installed via npm):**
- `@google/gemini-cli` — Gemini CLI (`gemini`)
- `@anthropic-ai/claude-code` — Claude Code (`claude`)
- `@xai-official/grok` — Grok CLI (`grok`)

**Paperclip** (agent orchestration web app, installed in `/opt/paperclip`):
- Self-hosted web UI + API on port `3100`; ships adapters for `claude`, `codex`, `gemini`, `grok` and `openclaw`
- State stored in `PAPERCLIP_HOME` (default `/paperclip`); mount a PVC there to persist config and embedded Postgres across restarts
- Start with `PAPERCLIP_ENABLE=yes`; logs written to `/tmp/paperclip.log`

**VPN:**
- **Tailscale** — userspace-networking mode (no `NET_ADMIN` capability required)

---

## Custom package installer

If your project has a `.devpanel/custom_package_installer.sh` file, it runs automatically on container startup before your app command:

```bash
# .devpanel/custom_package_installer.sh
npm install
```

Logs are written to `/tmp/custom_package_installer.log`.

---

## Dockerfile examples

### Use as base for your own image

```dockerfile
FROM devpanel/nodejs:26-base

WORKDIR /var/www/html
COPY package*.json ./
RUN npm ci

COPY . .
EXPOSE 3000
```

### Extend the AI pod image

```dockerfile
FROM devpanel/nodejs:26-aipod

WORKDIR /var/www/html
COPY . .
RUN npm install
```

---

## Source

- GitHub: [devpanel/devpannel-docker](https://github.com/devpanel/devpannel-docker)
- DevPanel platform: [devpanel.com](https://devpanel.com)
