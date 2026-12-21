# Các biến thể Docker image của Node.js (v27)

Tài liệu tổng hợp các loại image (hệ điều hành nền) của `node` trên Docker Hub cho phiên bản Node.js 27.

- Nguồn: https://hub.docker.com/_/node và repo https://github.com/nodejs/docker-node
- Node 27 là bản **Current** (không phải LTS), phát hành 10/2026.

## Tổng quan

| Node | Tên mã | Debian mặc định | Alpine | Trạng thái |
|---|---|---|---|---|
| 27 | Manganese | bookworm (12) | 3.23, 3.24 | Current (không phải LTS) |

> **Lưu ý:** Node 27 là bản Current — không nhận bảo trì dài hạn. Dùng Node 26 (LTS) cho production.

## Giải thích các loại image

| Tag | Ý nghĩa |
|---|---|
| `node:27` / `node:27-bookworm` | Bản mặc định (Debian 12), đầy đủ công cụ build |
| `node:27-slim` / `node:27-bookworm-slim` | Debian rút gọn, dung lượng nhỏ hơn |
| `node:27-alpine` / `node:27-alpine3.24` | Alpine Linux, rất nhỏ, dùng musl libc |
| `node:27-alpine3.23` | Alpine phiên bản cũ hơn |
| `node:27-trixie` | Debian 13 (trixie) đầy đủ |
| `node:27-trixie-slim` | Debian 13 rút gọn |

## Node 27 (Current)

| Biến thể | Nền tảng | Ghi chú |
|---|---|---|
| `27` / `27-bookworm` | Debian 12 | Bản mặc định |
| `27-slim` / `27-bookworm-slim` | Debian 12 | Rút gọn |
| `27-trixie` | Debian 13 | Đầy đủ |
| `27-trixie-slim` | Debian 13 | Rút gọn |
| `27-alpine` / `27-alpine3.24` | Alpine 3.24 | Dùng musl libc |
| `27-alpine3.23` | Alpine 3.23 | Alpine cũ hơn |

## Lưu ý và gợi ý chọn image

- Node 27 là bản Current, **không dùng cho production** — hết hỗ trợ khi Node 28 ra (04/2027).
- Dùng Node 27 khi muốn thử nghiệm tính năng mới nhất của Node.js trước khi lên LTS.
- Alpine dùng musl libc nên một số package native (cần build bằng node-gyp) có thể gặp lỗi.

| Nhu cầu | Image gợi ý |
|---|---|
| Thử nghiệm tính năng mới | `node:27-bookworm-slim` |
| Dung lượng nhỏ nhất | `node:27-alpine` |
| Cần nhiều công cụ build sẵn | `node:27` |

## Kiểm tra tag

```bash
# Lọc tag theo phiên bản trên Docker Hub
# https://hub.docker.com/_/node/tags?name=27

# Thử kéo image
docker pull node:27-bookworm-slim

# Xem hệ điều hành bên trong image
docker run --rm node:27-bookworm-slim cat /etc/os-release
```
