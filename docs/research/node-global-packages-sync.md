# Đồng bộ và giữ global npm packages khi cập nhật Node.js (`mise` + `chezmoi`)

Research date: 2026-12-02. Machine: Linux x86_64, `mise 2026.9.14`, `node 26.14.0` (`npm 11.21.3`), `fish`, `chezmoi`.

## 1. Hiện trạng trên máy

Kiểm tra thực tế môi trường `mise` và `chezmoi` trên máy:

- **Cấu hình `mise` toàn cục:** Chưa có `~/.config/mise/config.toml`, `~/.config/mise.toml`, `~/.mise.toml`, `~/.default-npm-packages` hay `~/.npmrc`. Lệnh `mise config ls` trả về rỗng.
- **Các tool `mise` đang cài (`mise ls`):**
  - `node 26.14.0` (`core:node`, có symlink `26`, `26.14`, `latest -> ./26.14.0` trong `~/.local/share/mise/installs/node/`).
  - `nub 0.11.3` (`npm:@nubjs/nub`, đã cài sẵn qua `npm:` backend của `mise` dùng trình cài nhúng `aube` tại `~/.local/share/mise/installs/nub/latest/`).
  - `github-cli 2.106.0`, `uv 0.13.10`.
- **Global `npm` prefix & packages hiện tại:**
  - `npm config get prefix` → `/home/the99spuppycat/.local/share/mise/installs/node/26.14.0`
  - `npm list -g --depth=0` chỉ có `npm@11.21.3`.
- **Liên kết với `chezmoi`:**
  - `dot_config/private_fish/config.fish` kích hoạt `mise activate fish | source`.
  - `dot_config/private_fish/private_functions/check_tools.fish` kiểm tra `bladebro` và gợi ý `npm install -g bladebro` khi thiếu — cho thấy trước đây có package cài qua `npm -g` nhưng hiện không còn trong `node 26.14.0`.
  - `dot_config/mise/` chưa tồn tại trong repo `chezmoi`.

---

## 2. Tại sao cập nhật Node.js lại mất global packages?

Theo tài liệu chính thức của npm ([npm Docs — Folders](https://docs.npmjs.com/cli/v11/configuring-npm/folders) & [npm Docs — Config `prefix`](https://docs.npmjs.com/cli/v11/using-npm/config#prefix)):

- Mặc định trên Unix, cấu hình `prefix` của `npm` trỏ vào **chính thư mục cài đặt Node.js** (một cấp trên `bin/node`).
- Khi chạy `npm install -g <pkg>`, `npm` đặt code vào `{prefix}/lib/node_modules` và tạo symlink binary vào `{prefix}/bin`.
- Với `mise`, mỗi phiên bản Node được cài vào một thư mục tách biệt: `~/.local/share/mise/installs/node/<version>/`. Khi `node@latest` nâng lên bản mới (ví dụ `26.14.0`), `mise` tạo thư mục mới chỉ kèm `npm` mặc định và trỏ symlink `latest` sang đó. Mọi package từng cài bằng `npm install -g` vẫn nằm kẹt ở thư mục phiên bản cũ (hoặc mất hẳn nếu bản cũ bị gỡ).

---

## 3. So sánh các hướng giải quyết

| Giải pháp | Cơ chế | Ưu điểm | Nhược điểm & rủi ro ABI | Trạng thái / Nguồn |
| --- | --- | --- | --- | --- |
| **`mise` `npm:` backend** (`"npm:<pkg>"`) | `mise` cài từng npm CLI vào `~/.local/share/mise/installs/<tool>/` bằng trình cài nhúng `aube`, tách rời thư mục Node | Khai báo được trong `mise.toml` (sync tốt qua `chezmoi`), cô lập dependency từng tool, sống sót qua mọi lần nâng/gỡ Node, hỗ trợ `mise upgrade` | Cần `node` có mặt lúc chạy CLI; chỉ phù hợp CLI tool (không dùng để đưa lib vào `NODE_PATH` chung). Nếu tool có native addon không dùng Node-API, vẫn cần `mise install --force` khi đổi ABI | **Khuyến nghị chính thức** ([mise npm backend](https://mise.jdx.dev/dev-tools/backends/npm.html)) |
| **`mise` `postinstall` hook** | Chạy lệnh sau khi cài Node mới: `node = { version = "latest", postinstall = "..." }` | Tự động cài lại vào đúng prefix của bản Node mới; native addon được build đúng ABI ngay lúc cài; phù hợp cho `corepack enable` hoặc tool bắt buộc gắn từng bản Node | Tải và cài lại từ đầu mỗi lần nâng patch/minor Node → làm chậm `mise upgrade node` | **Chính thức** ([mise Node docs](https://mise.jdx.dev/lang/node.html), [mise hooks](https://mise.jdx.dev/hooks.html)) |
| **`mise` `node.default_packages_file`** (`~/.default-npm-packages`) | File danh sách package tự động `npm install -g` mỗi khi cài Node mới | Cú pháp đơn giản (mỗi dòng 1 package) | **Đã bị deprecated**, `mise` cảnh báo và sẽ bỏ hỗ trợ | **Deprecated** ([mise Node docs](https://mise.jdx.dev/lang/node.html)) |
| **Dùng chung `NPM_CONFIG_PREFIX`** (`~/.npmrc` `prefix=...`) | Đổi `prefix` của `npm` ra ngoài thư mục `mise` (vd `~/.local/share/npm-global`) và thêm `<prefix>/bin` vào `PATH` | `npm install -g` giữ nguyên sau mọi lần nâng Node, không tốn thời gian cài lại | Mang tính imperative (không tự khai báo phiên bản trong `chezmoi`); **rủi ro vỡ ABI native addon** khi nhảy major Node | **Hỗ trợ bởi npm** ([npm prefix](https://docs.npmjs.com/cli/v11/using-npm/config#prefix)) |
| **`pnpm` global** (`pnpm add -g` + `PNPM_HOME`) | Lưu từng global package cô lập trong `{PNPM_HOME}/global/...`, binary ở `{PNPM_HOME}/bin` | Tách khỏi thư mục cài Node, tránh xung đột dependency giữa các global tool | Thêm một package manager ngoài `mise`; vẫn dính rủi ro ABI native addon nếu nhảy major Node | **Ổn định** ([pnpm add -g](https://pnpm.io/cli/add#--global--g), [PNPM_HOME](https://pnpm.io/settings#pnpm_home)) |
| **`Volta`** (`volta.sh`) | Shim ở `VOLTA_HOME/bin` ghim mỗi global package vào đúng bản Node tại thời điểm cài | Tránh vỡ ABI khi đổi Node mặc định | **Xung đột vai trò với `mise`** (cả hai đều quản lý shim `node`/`npm`) | **Không hợp setup hiện tại** ([Volta docs](https://docs.volta.sh/guide/understanding)) |
| **`nvm` / `fnm`** | `nvm` có `default-packages` & `--reinstall-packages-from`; `fnm` không có sẵn (phải viết script shell) | Quen thuộc với hệ sinh thái cũ | Không cần thiết khi máy đã dùng `mise` làm runtime manager | [nvm](https://github.com/nvm-sh/nvm), [fnm](https://github.com/Schniz/fnm) |

### Lưu ý kỹ thuật về ABI của Native Addons (`node-gyp` vs Node-API)

Theo tài liệu [Node.js — Node-API (N-API)](https://nodejs.org/api/n-api.html):

- Mỗi bản major của Node.js gắn với một mã ABI gọi là `NODE_MODULE_VERSION` (kiểm tra bằng `node -p process.versions.modules`).
- Các native addon C/C++ viết trực tiếp trên API nội bộ của V8/`node.h` (biên dịch qua `node-gyp`) bị khóa chặt vào `NODE_MODULE_VERSION`. Nếu dùng chung `NPM_CONFIG_PREFIX` hoặc `PNPM_HOME` rồi nâng major Node, addon cũ sẽ lỗi ngay lúc chạy (`was compiled against a different Node.js version using NODE_MODULE_VERSION X`).
- Ngược lại, addon viết trên **Node-API** (`#include <node_api.h>`, `node-addon-api`, `napi-rs`) được đảm bảo tương thích ABI tiến (forward ABI stability) qua các bản major Node mà không cần biên dịch lại.

---

## 4. Khuyến nghị cụ thể cho máy này (`mise` + `chezmoi`)

Máy hiện tại đã dùng `mise` (và thực tế đã cài `nub` qua `npm:@nubjs/nub` bằng `npm:` backend), nên hướng sạch và ít bảo trì nhất là **chuẩn hóa toàn bộ qua `mise.toml` + `chezmoi`**:

1. **Tạo global config cho `mise` trong `chezmoi`** tại `~/.local/share/chezmoi/dot_config/mise/config.toml` (map ra `~/.config/mise/config.toml`):
   ```toml
   [tools]
   node = "latest"
   "npm:@nubjs/nub" = "latest"
   "npm:bladebro" = "latest"
   ```
   *(Với package cần chạy script build khi cài qua `aube`, `mise` hỗ trợ tùy chọn `allow_builds`, tương tự file `.mise.backend.toml` hiện có của `nub`.)*

2. **Tự động đồng bộ khi `chezmoi apply` đổi config:**
   Dùng cơ chế `run_onchange_` của `chezmoi` ([chezmoi scripts](https://www.chezmoi.io/user-guide/use-scripts/#run-a-script-when-the-contents-of-another-file-changes)) tại `run_onchange_after_install-mise-tools.sh.tmpl`:
   ```bash
   #!/usr/bin/env bash
   # mise config hash: {{ include "dot_config/mise/config.toml" | sha256sum }}
   set -euo pipefail
   mise trust ~/.config/mise/config.toml
   mise install
   ```

3. **Cập nhật `check_tools.fish`:**
   Ở dòng 47 của `dot_config/private_fish/private_functions/check_tools.fish`, đổi gợi ý `npm install -g bladebro` sang `mise use -g npm:bladebro` để thống nhất một nguồn quản lý, tránh cài rơi rớt vào prefix tạm thời của bản Node hiện tại.

4. **Khi nào mới cần dùng thêm `postinstall` hoặc `NPM_CONFIG_PREFIX`?**
   - Chỉ dùng `node = { version = "latest", postinstall = "corepack enable" }` nếu cần bật Corepack cho từng bản Node.
   - Chỉ đặt `prefix=~/.local/share/npm-global` trong `~/.npmrc` nếu bạn thường xuyên thử nghiệm nhanh các gói `npm install -g` ad-hoc mà không muốn ghi vào `mise/config.toml` (và chấp nhận tự `npm rebuild -g` nếu có native addon V8 bị lệch ABI sau khi nâng major Node).

---

## Nguồn tham khảo chính thức

- `mise` — Node.js language docs (deprecation của `default_packages_file`, `postinstall`): https://mise.jdx.dev/lang/node.html
- `mise` — `npm:` backend & `aube`: https://mise.jdx.dev/dev-tools/backends/npm.html
- `mise` — Hooks (`postinstall`): https://mise.jdx.dev/hooks.html
- `npm` — Folders & global `prefix`: https://docs.npmjs.com/cli/v11/configuring-npm/folders
- `npm` — Config `prefix`: https://docs.npmjs.com/cli/v11/using-npm/config#prefix
- `Node.js` — Node-API (N-API) ABI stability: https://nodejs.org/api/n-api.html
- `pnpm` — `pnpm add -g` & `PNPM_HOME`: https://pnpm.io/cli/add#--global--g , https://pnpm.io/settings#pnpm_home
- `Volta` — Understanding Volta shims: https://docs.volta.sh/guide/understanding
- `nvm` / `fnm` — Upstream repositories: https://github.com/nvm-sh/nvm , https://github.com/Schniz/fnm
- `chezmoi` — `run_onchange_` scripts: https://www.chezmoi.io/user-guide/use-scripts/#run-a-script-when-the-contents-of-another-file-changes
