# CLAUDE.md — DevPanel Docker Node.js Images

## Mục đích dự án

Repo này xây và publish các **Docker image Node.js tùy chỉnh** cho nền tảng [DevPanel](https://devpanel.com). Mỗi image tích hợp sẵn **code-server** (VS Code trên trình duyệt) để người dùng DevPanel có thể code trực tiếp trong browser mà không cần cài gì cục bộ.

Image được publish lên Docker Hub tại `devpanel/nodejs:<version>-base`.

---

## Cấu trúc repo

```
<version>/
└── base/
    ├── Dockerfile
    └── scripts/docker-entrypoint.sh
<version>/readme.md
.github/workflows/docker-publish-nodejs-<version>-base.yml
```

Các phiên bản hiện có: **12, 16, 18, 20, 22, 24, 26, 27**

- 12–20: EOL, chỉ giữ lại cho compatibility
- 22, 24, 26: LTS (production-ready)
- 27: Current (thử nghiệm, không dùng production)

---

## Dockerfile — chuẩn hiện tại (Node 26+)

Mọi Dockerfile mới phải theo chuẩn của `26/base/Dockerfile`. Các điểm quan trọng:

**Base image:** `FROM node:<version>-bookworm`

**ENV vars bắt buộc:**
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

**Apt packages:** dùng `--no-install-recommends` + dọn cache (`rm -rf /var/lib/apt/lists/*`). Danh sách đầy đủ gồm: `sudo curl git wget nano zip unzip python3 python3-apt ca-certificates openssl make build-essential libssl-dev g++ pkg-config default-mysql-client postgresql-client libpq-dev locales rsync jq dnsutils iputils-ping procps gnupg`

**Sau apt:** cài thêm 3 bước theo thứ tự:
1. `npm install -g pnpm@latest corepack@latest` + enable pnpm/yarn qua corepack
2. Locale gen cho `en_US.UTF-8` và `vi_VN UTF-8`
3. Rust toolchain qua `rustup` (profile minimal, stable)

**User:** tạo user `www` (UID/GID 1000), sudo không cần password, chown Rust dirs trước khi `USER www`

**EXPOSE:** `${PORT}` (không hardcode)

---

## Entrypoint (`docker-entrypoint.sh`)

Giống nhau ở tất cả các phiên bản. Làm 3 việc:
1. Chạy `.devpanel/custom_package_installer.sh` nếu tồn tại
2. Start `code-server` trên port `$CODES_PORT` (background); bật auth nếu `$CODES_AUTH=yes`
3. `cd $WEB_ROOT && eval "$DP_APP_CMD"` — **`$DP_APP_CMD` là bắt buộc**, container exit nếu không có

---

## CI/CD (GitHub Actions)

Mỗi phiên bản có 1 workflow riêng tại `.github/workflows/docker-publish-nodejs-<version>-base.yml`.

- Trigger: push vào `main` hoặc `develop`, chỉ khi có thay đổi trong `<version>/base/**`
- `develop` → tag `devpanel/nodejs:<version>-base-rc`
- `main` → tag `devpanel/nodejs:<version>-base`
- Build dùng Docker Buildx + QEMU (multi-arch)
- Secrets cần: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`

Workflow `kb-docs.yml` đồng bộ docs lên knowledge base nội bộ DevPanel khi push vào `main`.

---

## Thêm phiên bản Node mới

1. Copy `26/base/Dockerfile` → `<version>/base/Dockerfile`, đổi dòng `FROM`
2. Copy `26/base/scripts/docker-entrypoint.sh` → `<version>/base/scripts/` (không thay đổi gì)
3. Tạo `<version>/readme.md` theo mẫu của `26/readme.md`
4. Copy `.github/workflows/docker-publish-nodejs-26-base.yml` → `...-<version>-base.yml`, thay số phiên bản

---

## Lưu ý cSpell

Các cảnh báo "Unknown word" trong Dockerfile (dpkg, getent, adduser, usermod, NOPASSWD, rustup, rustc, RUSTUP, libpq, dnsutils, procps, tlsv) là **false positive** của cSpell — đây là lệnh Linux/Rust hợp lệ, bỏ qua.
