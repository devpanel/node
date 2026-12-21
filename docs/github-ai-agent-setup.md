# GitHub AI Agent Pipeline — Setup Guide

Hướng dẫn tích hợp AI agent tự động: đọc issue → code → review → merge → promote.

## Tổng quan luồng

```
Issue + label "ai-task"
   │
   ▼ ai-implement.yml  (Sonnet — viết code)
  PR → develop  [label: ai-review-round-0]
   │
   ▼ ai-review.yml  (Opus — review)
  Approve hoặc Request Changes
   │
   ├─ Request Changes → Sonnet fix → round++ → Opus review lại
   │  (tối đa 5 vòng, sau đó gắn "needs-human-review")
   │
   └─ Approve → auto-merge squash → develop
                    │
                    ▼ ai-promote.yml
               CI pass → PR develop → main
                    │
                    └─ bạn review + merge thủ công
```

**Không cần server riêng.** Toàn bộ chạy trên GitHub-hosted runners.
Chỉ cần: `ANTHROPIC_API_KEY` (api.anthropic.com) và `DOCKERHUB_TOKEN`.

---

## Bước 1 — Thêm Secrets vào GitHub repo

Vào **repo → Settings → Secrets and variables → Actions → New repository secret**:

| Secret name | Lấy từ đâu |
|---|---|
| `ANTHROPIC_API_KEY` | https://console.anthropic.com → API Keys |
| `DOCKERHUB_USERNAME` | Tên tài khoản Docker Hub |
| `DOCKERHUB_TOKEN` | Docker Hub → Account Settings → Security → New Access Token |

---

## Bước 2 — Tạo Labels

Chạy các lệnh sau (cần `gh` CLI đã login):

```bash
gh label create "ai-task"           --color "0075ca" --description "Handled by AI agent"
gh label create "ai-review-round-0" --color "e4e669" --description "AI review iteration 0"
gh label create "ai-review-round-1" --color "d4c069" --description "AI review iteration 1"
gh label create "ai-review-round-2" --color "c4a069" --description "AI review iteration 2"
gh label create "ai-review-round-3" --color "b48069" --description "AI review iteration 3"
gh label create "ai-review-round-4" --color "a46069" --description "AI review iteration 4"
gh label create "ai-review-round-5" --color "944069" --description "AI review iteration 5"
gh label create "needs-human-review" --color "d93f0b" --description "AI could not resolve, needs human"
gh label create "release"            --color "0e8a16" --description "Release PR develop→main"
gh label create "dependencies"       --color "0366d6" --description "Renovate dependency updates"
```

---

## Bước 3 — Cài Renovate Bot

1. Truy cập https://github.com/apps/renovate
2. Nhấn **Install** → chọn repo này
3. File `renovate.json` đã có sẵn trong repo — Renovate sẽ tự đọc

Renovate sẽ tự động tạo PR khi có:
- Bản vá mới của `node:26.x.x-bookworm` (giữ trong Node 26, không tự nâng major)
- `CODESERVER_VERSION` mới trên GitHub Releases
- Các AI SDK npm packages (`@anthropic-ai/sdk`, `openai`, `@google/genai`...)

> **Lưu ý:** Sau khi cài Renovate, cập nhật `FROM node:26-bookworm` trong `26/base/Dockerfile`
> thành version cụ thể (ví dụ `FROM node:26.14.0-bookworm`) để Renovate có thể track.
> Lấy version hiện tại bằng: `docker run --rm node:26-bookworm node --version`

---

## Bước 4 — Bật Branch Protection cho `develop` và `main`

Vào **repo → Settings → Branches → Add rule**:

### Nhánh `develop`
- Branch name pattern: `develop`
- ✅ Require a pull request before merging
- ✅ Require status checks to pass (thêm các CI workflow Docker build)
- ✅ Allow auto-merge (bắt buộc để `ai-review.yml` tự merge được)

### Nhánh `main`
- Branch name pattern: `main`
- ✅ Require a pull request before merging
- ✅ Require approvals: **1** (bạn review thủ công)
- ✅ Require status checks to pass

---

## Bước 5 — Kiểm tra Workflows đã có trong repo

Các file workflow đã được tạo sẵn trong `.github/workflows/`:

| File | Mục đích |
|---|---|
| `ai-implement.yml` | Đọc issue → tạo branch → code → PR vào `develop` |
| `ai-review.yml` | Opus review → Sonnet fix loop → auto-merge khi pass |
| `ai-promote.yml` | Sau CI pass trên `develop` → tạo PR vào `main` |
| `claude-review.yml` | Review mọi PR (kể cả PR thủ công) |
| `claude-new-node-version.yml` | Chạy hàng tháng, tự thêm Node version mới nếu có |
| `docker-publish-nodejs-26-base.yml` | Build + push `26-base` và `26-aipod` tuần tự |
| `docker-publish-nodejs-27-base.yml` | Build + push `27-base-alpha` và `27-aipod-alpha` tuần tự |
| `docker-publish-nodejs-26-aipod.yml` | Build `26-aipod` độc lập khi chỉ sửa `26/aipod/**` |
| `docker-publish-nodejs-27-aipod.yml` | Build `27-aipod` độc lập khi chỉ sửa `27/aipod/**` |
| `kb-docs.yml` | Sync docs lên DevPanel knowledge base |

---

## Cách dùng hàng ngày

### Giao task cho AI
1. Tạo GitHub Issue mô tả rõ task
2. Gắn label **`ai-task`** → pipeline tự khởi động
3. Hoặc comment `/implement` vào bất kỳ issue nào

### Theo dõi tiến trình
- Vào tab **Actions** để xem workflow đang chạy
- Vào tab **Pull Requests** để xem PR do AI tạo
- Label `ai-review-round-N` cho biết đang ở vòng review thứ mấy
- Label `needs-human-review` = AI bị kẹt sau 5 vòng, cần bạn can thiệp

### Merge vào main
- Sau khi CI pass trên `develop`, `ai-promote.yml` tự tạo PR `develop → main`
- Bạn review PR đó và merge thủ công

---

## Chi phí ước tính

| Thành phần | Chi phí |
|---|---|
| GitHub Actions runner | 2000 phút/tháng free; ~$0.008/phút sau đó |
| Anthropic API — Sonnet (implement + fix) | ~$0.5–2 mỗi task |
| Anthropic API — Opus (review) | ~$1–5 mỗi vòng review |
| Renovate Bot | Miễn phí cho public repo |
| Server riêng | $0 — không cần |

Task đơn giản (1 vòng review): ~$2–5 tổng.
Task phức tạp (5 vòng): ~$15–25 tổng.
