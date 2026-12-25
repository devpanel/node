# Các biến thể Docker image của Node.js (v12 → v26)

Tài liệu tổng hợp các loại image (hệ điều hành nền) của `node` trên Docker Hub cho các phiên bản Node.js 12, 16, 18, 20, 22, 24 và 26.

- Nguồn: https://hub.docker.com/_/node và repo https://github.com/nodejs/docker-node
- Ngày tổng hợp: 10/11/2026
- Node 26, 24 và 22 lấy từ danh sách tag chính thức hiện tại.
- Node 20, 18, 16 và 12 đã EOL nên không còn trong danh sách chính thức. Phần này được ghép từ lịch sử repo và kiến thức có sẵn, **có thể thiếu một vài tag cũ**. Hãy kiểm tra lại trên Docker Hub nếu cần chắc chắn.

## Mục lục

- [Tổng quan](#tổng-quan)
- [Giải thích các loại image](#giải-thích-các-loại-image)
- [Node 26 (Lithium)](#node-26-lithium-lts)
- [Node 24 (Krypton)](#node-24-krypton-lts)
- [Node 22 (Jod)](#node-22-jod-lts)
- [Node 20 (Iron)](#node-20-iron-eol)
- [Node 18 (Hydrogen)](#node-18-hydrogen-eol)
- [Node 16 (Gallium)](#node-16-gallium-eol)
- [Node 12 (Erbium)](#node-12-erbium-eol)
- [Lưu ý và gợi ý chọn image](#lưu-ý-và-gợi-ý-chọn-image)

## Tổng quan

| Node | Tên mã | Debian mặc định | Alpine | Trạng thái |
|---|---|---|---|---|
| 26 | Lithium | trixie (13) | 3.23, 3.24 | LTS, hỗ trợ đến 04/2029 |
| 24 | Krypton | bookworm (12) | 3.23, 3.24 | LTS |
| 22 | Jod | bookworm (12) | 3.23, 3.24 | LTS |
| 20 | Iron | bookworm (12) | đến 3.23 | EOL (04/2026) |
| 18 | Hydrogen | bookworm (12) | đến 3.21 | EOL (04/2025) |
| 16 | Gallium | bullseye (11) | có | EOL (09/2023) |
| 12 | Erbium | buster (10) | có | EOL (04/2022) |

## Giải thích các loại image

Tên Debian ứng với số phiên bản:

| Tên mã | Phiên bản Debian |
|---|---|
| stretch | 9 |
| buster | 10 |
| bullseye | 11 |
| bookworm | 12 |
| trixie | 13 |

Các hậu tố và alias:

| Tag | Ý nghĩa |
|---|---|
| `node:<version>` | Bản mặc định (Debian), đầy đủ công cụ build như gcc, make, python |
| `-slim` | Debian rút gọn, chỉ có gói tối thiểu để chạy node, dung lượng nhỏ hơn nhiều |
| `-alpine` | Dựa trên Alpine Linux, rất nhỏ, dùng musl libc, mặc định không có git, bash |
| `-bookworm`, `-trixie`... | Chỉ định rõ bản Debian |
| `lithium`, `krypton`, `jod`... | Tên mã của dòng Node, dùng như alias (ví dụ `lithium-slim`) |
| `lts` | Trỏ tới bản LTS mới nhất (hiện tại là Node 26 `lithium`) |
| `current` | Trỏ tới bản Current mới nhất |

> `lithium` **không phải** hệ điều hành. Đây là tên mã của Node 26, giống như `krypton` là của Node 24.

## Node 26 (Lithium, LTS)

| Biến thể | Nền tảng | Ghi chú |
|---|---|---|
| `26` / `26-trixie` | Debian 13 | Bản mặc định, khoảng 420 MB (nén) |
| `26-slim` / `26-trixie-slim` | Debian 13 | Rút gọn, khoảng 80 MB (nén) |
| `26-bookworm` | Debian 12 | Khoảng 390 MB (nén) |
| `26-bookworm-slim` | Debian 12 | Khoảng 80 MB (nén) |
| `26-alpine` / `26-alpine3.24` | Alpine 3.24 | Dùng musl libc |
| `26-alpine3.23` | Alpine 3.23 | Alpine cũ hơn |

- Alias: `lithium-*`, `lts-*`, `current-*`.
- Kiến trúc: Debian trixie có amd64, arm64, ppc64le, s390x. Bookworm có amd64, arm64, ppc64le. Alpine có amd64, arm64.
- Các bản đầu của Node 26 (ví dụ 26.5, 26.7) từng có tag `bullseye`, nhưng hiện không còn trong danh sách chính thức.


## DevPanel images — Node 26

| Tag | Mô tả |
|---|---|
| `devpanel/nodejs:26-base` | Node 26 + code-server + Rust + pnpm/yarn |
| `devpanel/nodejs:26-aipod` | Extends `26-base`, thêm AI SDKs, Tailscale và Paperclip |

### 26-aipod

Extends `devpanel/nodejs:26-base` với:

**AI SDKs (npm global):**
- `@anthropic-ai/sdk` — Anthropic Claude
- `openai` — OpenAI API
- `@openai/codex` — OpenAI Codex CLI agent (`codex`)
- `@google/genai` — Google Gemini
- `@ai-sdk/xai` — xAI Grok
- `ai` — Vercel AI SDK
- `langchain` — LangChain
- `openclaw` — OpenClaw AI agent (`openclaw`); yêu cầu Node `>=24.16.0 <25 || >=26.1.0`

**AI coding CLIs (npm global):**
- `@google/gemini-cli` — Gemini CLI (`gemini`)
- `@anthropic-ai/claude-code` — Claude Code (`claude`)
- `@xai-official/grok` — Grok CLI (`grok`)

**Paperclip** (agent orchestration web app):
- Cài project-local tại `/opt/paperclip`; symlinks `/usr/local/bin/paperclipai` và `/usr/local/bin/pc`
- Self-hosted web UI + API trên port `3100`; hỗ trợ adapter `claude`, `codex`, `gemini`, `grok`, `openclaw`
- State lưu tại `PAPERCLIP_HOME` (mặc định `/paperclip`); mount PVC vào đây để persist qua pod restart
- Log ghi vào `/tmp/paperclip.log`

| ENV | Mô tả |
|---|---|
| `PAPERCLIP_ENABLE` | `no` (mặc định). Đặt `yes` để tự động khởi động Paperclip nền khi container start |
| `PAPERCLIP_HOME` | `/paperclip` (mặc định). Thư mục data (config, embedded DB, secrets). Mount PVC vào đây. |
| `PAPERCLIP_PORT` | `3100` (mặc định). Port Paperclip lắng nghe. |
| `PAPERCLIP_BIND` | *(unset)*. `loopback`, `lan` hoặc `tailnet`. `lan`/`tailnet` bật authenticated mode trên `0.0.0.0`. |
| `DATABASE_URL` | *(unset)*. External PostgreSQL connection string thay cho embedded Postgres. |

**Tailscale** (VPN overlay, userspace-networking):

| ENV | Mô tả |
|---|---|
| `TS_ENABLE` | `yes` (mặc định) hoặc `no` |
| `TS_AUTHKEY` | Auth key để kết nối mạng Tailscale |
| `TS_HOSTNAME` | Hostname trên Tailscale (mặc định: `devpanel-node26`) |
| `TS_EXTRA_ARGS` | Tham số bổ sung cho `tailscale up` |

## Lưu ý và gợi ý chọn image

- Node 18, 16 và 12 không còn nhận bản vá, nên cả Node lẫn hệ điều hành đều có lỗ hổng chưa được vá. Node 20 cũng đã hết hỗ trợ từ 04/2026. Không nên dùng cho production.
- Kiến trúc CPU khác nhau theo từng tag. Hãy kiểm tra trên Docker Hub nếu bạn chạy trên arm32, ppc64le hoặc s390x.
- Alpine dùng musl libc nên một số package native (ví dụ một số module cần build bằng node-gyp) có thể gặp lỗi.

Gợi ý chọn:

| Nhu cầu | Image gợi ý |
|---|---|
| Production ổn định, nhẹ | `node:26-trixie-slim` hoặc `node:lts-trixie-slim` |
| Dung lượng nhỏ nhất | `node:26-alpine` |
| Cần nhiều công cụ build sẵn | `node:26` |
| Pin phiên bản cụ thể | `node:26.13.0-trixie-slim` |

## Kiểm tra tag

```bash
# Lọc tag theo phiên bản trên Docker Hub
# https://hub.docker.com/_/node/tags?name=18

# Thử kéo image
docker pull node:18-bullseye-slim

# Xem hệ điều hành bên trong image
docker run --rm node:26-trixie-slim cat /etc/os-release
```