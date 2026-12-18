# Đánh giá thay thế Dolphin → Luciole và MangoWM → Umbriel trên hệ thống hiện tại

Ngày: 2026-12-18. Trạng thái: nghiên cứu, chưa cài/không sửa cấu hình hệ thống.

## Hiện trạng liên quan

| Thành phần | Hiện tại | Ghi chú |
|---|---|---|
| Distro / kernel | CachyOS rolling, 7.3.8-1-cachyos | systemd 262 |
| Compositor | `mangowm 0.19.16-1.1` | config chia nhỏ `~/.config/mango/cfg/*.conf` + `noctalia.conf` |
| Desktop shell | `noctalia 5.8.0-1.1` | đã có hỗ trợ Umbriel/Luciole trong 5.8 |
| Greeter | `noctalia-greeter 1.7.3-1.1`, `greetd 0.10.3-2.1` | `/etc/greetd/config.toml` chạy `noctalia-greeter-session` |
| File manager | `dolphin 26.12.0-1.1` | `inode/directory=org.kde.dolphin.desktop` |
| Portals | `xdg-desktop-portal 1.22.2-1.1`, `-gtk`, `-kde`, `-wlr` | cấu hình người dùng: `~/.config/xdg-desktop-portal/mango-portals.conf` |
| Secret Service | `kwallet` portal (`kwalletd6`), gnome-keyring cho ssh/pkcs11 | giữ `Secret=kwallet` khi đổi portal config |
| GPU | Intel Iris Xe (i915) | không cần workaround NVIDIA |
| Remote VNC | `wayvnc 0.10.2-1.1` | `wayvnc.service` qua Tailscale IP tĩnh, `Restart=always` |
| Tiện ích khác | fcitx5-lotus, EasyEffects, xfce4-power-manager, gpu-screen-recorder 6.2.3 | đều chạy qua `autostart.conf` |
| Plugin Noctalia | `screen_recorder`, `cat`, `dns-switcher`, `vn1k/cursor` | Cursor plugin hiện đã hỗ trợ cả Umbriel |
| Gói meta CachyOS | `cachyos-mango-noctalia` | phụ thuộc `mangowm`, `dolphin`, `xdg-desktop-portal-wlr`… |

Package mới đều có trong repo CachyOS/Arch, cài song song được, không conflict:

| Package | Version repo CachyOS | Phụ thuộc đáng chú ý |
|---|---|---|
| `luciole` | 1.2.0-1.1 (`cachyos-extra-v4`, `extra` 1.2.0-1) | tự kéo `gvfs` |
| `umbriel` | 1.1.0-1.1 (`cachyos-extra-v4`, `extra` 1.1.0-1) | tự kéo `xdg-desktop-portal-umbriel`, dùng `wlroots0.20` (đã có 0.20.2), `xorg-xwayland` (đã có) |
| `xdg-desktop-portal-umbriel` | 1.1.0-1.1 | ScreenCast, Screenshot, InputCapture, GlobalShortcuts; optdep `slurp` (đã có) |

## 1. Luciole — thay file manager

### Bản chất

- File manager native Wayland, C++23 + OpenGL ES, không GTK/Qt, chạy trên mọi compositor Wayland (không bắt buộc Noctalia/Umbriel).
- Tính năng: grid/list/Miller, tabs, split view, preview ảnh/video/text/PDF, copy/move/rename/merge/Trash + undo/redo, archive (kể cả 7z có mật khẩu), LUKS/places, SFTP/SMB/WebDAV qua GVfs, tự làm file picker qua xdg-desktop-portal.
- Config: `~/.config/luciole/config.toml` (nền do người dùng/chezmoi quản lý) và `~/.config/luciole/settings.toml` (override do UI ghi); `~/.config/luciole/colors.toml` do Noctalia template ghi.
- Validate: `luciole config validate <file>`.

### Cần làm nếu thay

1. `sudo pacman -S luciole` (kéo `gvfs`; optional nên cài thêm tùy nhu cầu: `gvfs-smb`, `gvfs-dnssd`, `glib-networking`, `gvfs-mtp`, `gvfs-afc`, `bwrap`, `xdg-terminal-exec`).
   - Đã có sẵn: `ffmpeg`, `poppler`, `7zip`, `bat`, `gdk-pixbuf2`, `librsvg`, `ghostty` (`~/.local/bin/ghostty`).
2. Đặt default file manager: `inode/directory=dev.noctalia.luciole.desktop;` trong `~/.config/mimeapps.list` (có thể thêm các MIME archive nếu muốn mở archive bằng Luciole).
   - `~/.config/mimeapps.list` hiện **không** do chezmoi quản lý (chỉ có script một lần cho browser); nếu muốn reproducible nên đưa vào chezmoi hoặc thêm run_once script.
3. Sửa bind `Super+E`: `spawn dolphin` → `spawn luciole` (Mango hiện tại; nếu sang Umbriel thì ở `[keybinds]`).
4. Muốn “Show in folder” / `org.freedesktop.FileManager1` dùng Luciole: hiện chỉ có `/usr/share/dbus-1/services/org.kde.dolphin.FileManager1.service`. Copy service của Luciole:
   `cp /usr/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service ~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service`
5. Nếu muốn dùng Luciole làm hộp thoại Open/Save: thêm vào portal config `org.freedesktop.impl.portal.FileChooser=luciole;kde` (hoặc `luciole;gtk`); xem mục portal bên dưới. Không bắt buộc để dùng Luciole làm file manager.
6. Theme Noctalia: thêm `"luciole"` vào `[theme.templates].builtin_ids`; Noctalia ghi `~/.config/luciole/colors.toml`, Luciole tự nạp và reload nóng. Không cần include.
7. Terminal: đặt `terminal_command = "ghostty"` trong config Luciole hoặc cài `xdg-terminal-exec`; PATH trong session đã có `~/.local/bin`.

### Điều cần biết / giới hạn

- Không migrate bookmark/places/custom service menu của Dolphin; cấu trúc dữ liệu riêng.
- Trash, mount và network phụ thuộc GVfs/D-Bus session (`gvfsd-fuse` cần cho path `/run/user/<uid>/gvfs/` khi dùng picker với network).
- File picker windows có app ID `dev.noctalia.luciole-chooser` để viết window rule nếu cần.
- Có thể giữ Dolphin/Ark/KDE stack để fallback; `cachyos-mango-noctalia` phụ thuộc `dolphin` nên gỡ Dolphin sẽ kéo theo gỡ gói meta CachyOS (không ảnh hưởng dotfiles nhưng mất `/etc/skel` mặc định của gói).
- Luôn giữ `xdg-desktop-portal-kde` + `kwallet` nếu còn dùng `AppChooser=kde` / `Secret=kwallet` (hiện Helium/keyring dựa vào KWallet portal).

## 2. Umbriel — thay compositor

### Bản chất & session

- Wayland compositor viết C++23 trên wlroots 0.20 + `umbrielfx` (hard fork SceneFX); 4 layout: scrolling, dwindle, master, stacking; tab groups, scratchpads, workspace theo từng output hoặc named; window/layer rules; blur/shadow/rounded/animations/GLSL effects; HDR/VRR/tearing/direct scanout; Xwayland lazy; input method; session lock; IPC.
- Version 1.0 mới ra 2026-12-08, 1.1 ngày 2026-12-14 — còn rất mới, upstream ghi rõ “young and actively evolving”, config/hành vi có thể đổi giữa các release.
- Gói cài `/usr/share/wayland-sessions/umbriel.desktop` (`Exec=start-umbriel`, `DesktopNames=Umbriel`); Noctalia Greeter sẽ thấy thêm session Umbriel bên cạnh Mango. Chọn session lúc login; giữ Mango để rollback.
- Với systemd (bạn có 262 ≥ 254): `start-umbriel` chạy compositor qua `umbriel.service` (`Type=notify`), publish `WAYLAND_DISPLAY`, `DISPLAY`, `XDG_CURRENT_DESKTOP=umbriel`, `XDG_SESSION_DESKTOP`, `[environment]` cho systemd user manager/D-Bus trước khi báo ready và Before `graphical-session.target`; mỗi autostart/spawn/event chạy trong transient scope thuộc `app.slice`, được dọn khi logout (SIGTERM 5s rồi SIGKILL). Nhờ vậy không cần thủ thuật `systemctl --user import-environment` như Mango.
- `start-umbriel` đọc login profile của shell (hỗ trợ fish); biến trong `[environment]` không ghi đè được các biến session do Umbriel sở hữu (`WAYLAND_DISPLAY`, `DISPLAY`, `XDG_CURRENT_DESKTOP`…). Đổi `[environment]` cần restart session.

### Config & mapping từ Mango hiện tại

Config mới: `~/.config/umbriel/config.toml`, TOML, hot reload; kiểm tra `umbriel config validate`, xem schema `umbriel config schema --json`; IPC `umbriel msg ...` thay `mmsg`.

- **Autostart** (`dot_config/mango/cfg/autostart.conf`) → `[general] autostart = [...]`:
  - chuyển `noctalia`, `fcitx5 -d`, `easyeffects --service-mode`, `xfce4-power-manager --daemon`, `gnome-keyring-daemon --start --components=ssh,pkcs11`, `kwalletd6`.
  - bỏ `systemctl --user import-environment` (Umbriel tự làm); bỏ dấu `&` trong lệnh để scope theo dõi tiến trình chính.
  - có thể bỏ xfce4-power-manager và dùng `[events] lid_close/lid_open = "umbriel msg output-disable/enable eDP-1"` nếu muốn; nhưng giữ xfce hiện tại là đơn giản nhất.
- **Env** (`env.conf`) → `[environment]`: `QT_QPA_PLATFORMTHEME="qt6ct"`, `QT_QPA_PLATFORMTHEME_QT6="qt6ct"`, `GTK_USE_PORTAL="1"`, `XDG_MENU_PREFIX="plasma-"`, `GSETTINGS_BACKEND="dconf"`; PATH lấy từ login fish (fish config đã thêm `~/.local/bin`, `~/.ante/bin`), nếu cần set PATH thì dùng đường dẫn tuyệt đối (không có `~` expansion như Mango).
- **Keybinds** (`cfg/keybinds.conf` → `[keybinds]`):
  - Lưu ý lớn: định nghĩa bảng `[keybinds]` sẽ **thay thế bộ bind built-in**, nên phải liệt kê đầy đủ bind muốn giữ hoặc dùng `"unbind"` cho bind thừa; không viết kiểu override lẻ như Mango.
  - Map chính: `SUPER+Return` → `spawn ghostty`; `SUPER+e` → `spawn luciole`; `SUPER+b` → `spawn helium`; `SUPER+q` → `window-close`; các bind `noctalia msg ...` giữ nguyên; screenshot giữ nguyên; `SUPER+r` → `config-reload`; phím media/brightness nên có `allow_when_locked = true`.
  - Focus: `SUPER+Arrow` → `window-focus-left/right/up/down`; `SUPER+Tab` → `window-focus-next`.
  - Swap/exchange: `SUPER+Shift+Arrow` → `window-swap-*` (hoặc `column-move-left/right` cho cột scrolling).
  - State: `SUPER+v` → `window-toggle-floating`; `SUPER+f` → `window-toggle-maximize` / `window-toggle-maximize-to-edges`; `SUPER+Shift+f` → `window-toggle-fullscreen`; `SUPER+Alt+f` → `window-toggle-windowed-fullscreen`; `SUPER+i`/`SUPER+Shift+i` → `window-minimize` / `window-restore-minimized` (chú ý Umbriel chỉ minimize cửa sổ floating đủ điều kiện); `SUPER+z` → `scratchpad-toggle`; `Alt+Tab` → `overview-toggle` hoặc `noctalia msg window-switcher hold`; `SUPER+g`/`SUPER+o` không có tương đương trực tiếp (`toggleglobal`/`toggleoverlay` của Mango) → dùng overview/spread hoặc bỏ.
  - Layout/scroller: `SUPER+Shift+e` (`set_proportion 1.0`) → `window-set-primary-extent 1.0`; `SUPER+x` (`switch_proportion_preset`) → `window-cycle-primary-extent`; `SUPER+n` → `workspace-set-layout toggle scrolling dwindle master stacking`.
  - Workspace: `SUPER+1..9` → `workspace-switch --index N`; `SUPER+Shift+1..9` → `window-move-to-workspace --index N`; cần đặt `[output.eDP-1] workspaces = 9` (hoặc named) nếu muốn cố định 9 workspace như Mango tags.
  - Monitor: `SUPER+Alt+Left/Right` → `output-focus-left/right`; `SUPER+Alt+Shift+Left/Right` → `window-move-to-output-left/right` (hoặc `column-move-to-output-*`).
  - Move/resize: `CTRL+SHIFT+Arrow` → `window-move-by dx dy`; `CTRL+ALT+Arrow` → `window-modify-width-left/right` / `window-modify-height-up/down` (đơn vị fraction, không phải px).
  - Gaps: Umbriel chỉ có một `layout.gap` (không tách inner/outer, không có action `incgaps`/`togglegaps`); muốn phím tăng/giảm gap phải bind `spawn umbriel config set layout.gap ...` hoặc chấp nhận bỏ.
  - Chuột: Umbriel hỗ trợ `Mod+drag` move/resize mặc định; bind chuột trong `[keybinds]` phải có modifier, nên `btn_middle` trần của Mango không tái hiện nguyên văn.
  - Xung đột mặc định cần xử lý: Umbriel mặc định `Mod` mở Noctalia launcher, `Mod+Space` toggle scratchpad, `Mod+T` floating, `Mod+W` tabs…; hiện tại bạn dùng `Super+Space` cho launcher và `Super+Z` cho scratchpad → đặt lại đúng ý.
- **Workspace/layout** (`cfg/layout.conf`):
  - Mango tags 1 = scroller, 2 = vertical_scroller, 3–9 = dwindle + `circle_layout`. Umbriel chỉ có 4 mode, không có layout `vertical_scroller` riêng và không có `circle_layout`; hướng scrolling gắn với `workspace_axis` của cả output (không phải từng workspace). Gần nhất: `[[workspace]] index=... layout.mode="scrolling"/"dwindle"` + `[output.eDP-1] workspace_axis` nếu muốn đổi trục.
  - Gap: Mango 10/20 inner/outer, border 4, radius 10 → Umbriel `[layout] gap` (một giá trị, gợi ý 10–20), `[appearance] border_width`, `corner_radius = 10`, `prefer_no_csd = true`.
- **Appearance** (`cfg/appearance.conf`, `noctalia.conf`):
  - Blur: `[appearance.blur]` bật global + phải có `[[window_rule]] blur = true` cho cửa sổ (Umbriel bật blur theo rule); layer blur mặc định tắt → thêm `[[layer_rule]] match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$" blur = true ...` theo đúng docs Noctalia/Umbriel.
  - Shadows: `[appearance.shadow]` (softness/offset).
  - Animation: `[animation]` với curve Bézier/spring, style `popin`/`zoom`/`slide`/`fade`…; **để `[animation.layers]` tắt** (Noctalia tự animate surface; Mango hiện đang bật `layer_animations = 1` trái khuyến nghị docs Noctalia).
  - Màu: Noctalia template `umbriel` ghi `~/.config/umbriel/noctalia.toml` (border, title bar, tab bar, insertion hint, backdrop, overview tint…). Template chỉ tự thêm include nếu `~/.config/umbriel/config.toml` đã tồn tại và ghi được; với config do chezmoi quản lý nên tự thêm `"noctalia.toml"` vào `[include.optional].files` trong source để tránh Noctalia sửa file làm drift.
  - Effects: có preset GLSL mới (`/usr/share/umbriel/effects/...`), không tương đương 1-1 với style Mango; cần chọn/tinh chỉnh lại.
- **Window/layer rules** (`cfg/rules.conf`):
  - `app_id:[Ss]team` float → `[[window_rule]] match.app_id = "^[Ss]team$"` + `default_floating = true`; `app_id:steam` + title `Steam Settings` → rule theo `match.app_id`/`match.title`; thêm rule mặc định của docs Noctalia cho `dev.noctalia.Noctalia` (`default_floating = true`, `default_floating_size_px = {width=1020, height=900}`), share picker/shortcut windows.
  - `layer_rule ... layer_name:selection` → `[[layer_rule]] match.namespace = ...` (lưu ý Mango dùng `selection` cho picker; Umbriel portal có picker riêng trong compositor/portal).
- **Misc**:
  - `allow_tearing = 2` → `[output.eDP-1] tearing = true` + `[[window_rule]] tearing = true` (theo docs, tearing cần opt-in ở cả output lẫn window rule). Explicit sync Umbriel hỗ trợ sẵn; Xwayland lazy mặc định bật; `xwayland_native_resolution`/`xwayland_xsettings` tùy nhu cầu; GPU Intel nên không cần `nvidia_sync_workaround`.
  - X11 input kiểu Steam XTest: Umbriel mặc định hỏi approval mỗi session (Enter cho phép, Escape từ chối); `x11_input_allow = true` tắt hỏi nhưng cho mọi app X11 điều khiển chuột/phím — không khuyến nghị.

### Khác biệt hệ thống cần biết

- **Portals**: `XDG_CURRENT_DESKTOP` của Umbriel là `umbriel` (source `server.cpp`), nên portal đọc `umbriel-portals.conf`. Giữ nguyên `mango-portals.conf` cho fallback Mango; thêm `~/.config/xdg-desktop-portal/umbriel-portals.conf` (chezmoi) cho session Umbriel. Package `xdg-desktop-portal-umbriel` ship config mặc định `default=umbriel;gtk`, `FileChooser=luciole;gtk`, nhưng nếu có user config thì nó được chọn trọn gói (không merge), nên phải giữ đủ các preference hiện tại:
  - `ScreenCast`, `Screenshot` → `umbriel` (hoặc để default=umbriel;gtk).
  - `FileChooser` → `luciole;kde` (nếu dùng Luciole picker) — backend umbriel không làm FileChooser.
  - `AppChooser=kde`, `Secret=kwallet`, `Inhibit=none` giữ nguyên. Tuyệt đối không làm mất `Secret=kwallet` vì Helium/keyring hiện dùng KWallet portal.
  - Portal backend `xdg-desktop-portal-wlr` không còn cần cho session Umbriel (giữ cho Mango); `xdg-desktop-portal-umbriel` đảm nhận ScreenCast/Screenshot/InputCapture/GlobalShortcuts, có share picker tích hợp (không cần `slurp` cho picker, chỉ còn optdep color picking; `slurp` vẫn có sẵn cho region record plugin).
  - Sau khi đổi cấu hình/đăng nhập lại nên `systemctl --user restart xdg-desktop-portal` hoặc logout; kiểm tra `xdg-desktop-portal-umbriel.service` và journal nếu picker không hiện.
- **WayVNC**: Umbriel tạo `zwlr_screencopy_manager_v1`, `zwlr_virtual_pointer_manager_v1`, `wlr_output_manager_v1` và `ext_image_copy_capture_manager_v1`; `wayvnc 0.10.2` hỗ trợ cả screencopy lẫn image-copy-capture + virtual pointer → dự kiến chạy được. Lưu ý `wayvnc.service` hiện `WantedBy=default.target`, `After=graphical-session.target`, `Restart=always`: trong journal hiện tại lần đầu fail vì `WAYLAND_DISPLAY` chưa set rồi restart sau `import-environment`. Sang Umbriel có thể sửa unit thành `WantedBy=graphical-session.target` (và đổi Description Mango → Umbriel) để khởi động sau khi env được publish, tránh log fail; test lại qua Tailscale.
- **Noctalia**:
  - Thêm `"umbriel"` (và `"luciole"`) vào `[theme.templates].builtin_ids`; có thể giữ `"mango"` khi còn fallback. Noctalia 5.8 đã hỗ trợ Umbriel (workspace/window IPC, template, audio provider tùy chọn, type-to-launch trong overview).
  - Plugin `vn1k/cursor` bản hiện tại đã hỗ trợ Umbriel: ghi `~/.config/umbriel/cursor.toml` (`[input.cursor]` + `[environment] XCURSOR_*`), tự thêm include vào `config.toml`, validate bằng `umbriel config validate`. Khi dùng Umbriel, plugin sẽ tự comment các key cursor trùng trong `config.toml` và thêm include một lần — nên hoặc để plugin own cursor.toml và pre-add include trong source, hoặc không tự set `[input.cursor]` trong config chezmoi.
  - `noctalia/screen_recorder`: chạy `gpu-screen-recorder -w portal`; backend ScreenCast giờ là Umbriel portal; `restore_portal = false` đã set đúng; cần test record/replay/region (`slurp` còn). Noctalia screenshot qua `noctalia msg screenshot-*` giữ nguyên, dùng picker/portal mới.
- **Fish/tooling/docs trong repo**:
  - `check_mango_stack` kiểm tra `xdg-desktop-portal-wlr` + service `xdg-desktop-portal-wlr` → sẽ sai trên Umbriel; cần `check_umbriel_stack` (kiểm tra `umbriel`, `xdg-desktop-portal-umbriel`, service tương ứng).
  - `check_tools.fish` đang check `mmsg`/`mango`; khi thay cần check `umbriel` (và trạng thái session) thay vì/ngoài `mango`.
  - `.chezmoiignore.tmpl` chỉ gate `.config/mango` theo `which mango`; cần gate `.config/umbriel` tương tự nếu thêm config Umbriel vào chezmoi.
  - README/CONTEXT/ADR/cheatsheet keybinds sẽ lỗi thời (Super+E Dolphin, `mmsg`, portal-wlr, mục “Dolphin không mở được file”, “Qt app mở từ browser…”).
  - `cachyos-mango-noctalia` kéo `mangowm`, `dolphin`, `xdg-desktop-portal-wlr`; không xung đột với package mới, có thể giữ trong lúc thử nghiệm; khi bỏ hẳn Mango/Dolphin mới gỡ kèm.
- **Không cần lo**: `xdg-desktop-portal` 1.22.2 đáp ứng InputCapture v2/GlobalShortcuts; systemd 262 đạt yêu cầu ≥254; `xorg-xwayland`, `wlroots0.20`, `slurp`, `gpu-screen-recorder`, `fcitx5` đã cài; Noctalia Greeter tự thấy session mới (không cần sửa `/etc/greetd/config.toml`).

## Rủi ro & thứ tự thử khuyến nghị

- Luciole: rủi ro thấp, thay độc lập được ngay cả khi vẫn ở Mango; chỉ cần cài, đặt MIME/FileManager1, bind `Super+E`, (tùy chọn) portal picker + template.
- Umbriel: rủi ro trung bình/cao vì là đổi cả compositor + viết lại keybind/layout/rule/portal; giữ Mango cài song song và chọn session ở Greeter để rollback. Nên làm thành 2 bước:
  1. Cài `luciole` + extras, thử dùng trong session Mango hiện tại (kể cả portal picker nếu muốn) để tách lỗi file manager khỏi lỗi compositor.
  2. Cài `umbriel` (kéo portal-umbriel), viết config Umbriel đầy đủ trong nhánh thử/commit riêng, thêm `umbriel-portals.conf`, bật template `umbriel` (+ `luciole`), rồi login session Umbriel để test các luồng sống còn: login/keyring/Helium cookies, fcitx5 lotus (Wayland text-input v3 + input-method v2), EasyEffects, lid/suspend, wayvnc Tailscale, screen recorder/replay buffer, screenshot region, Noctalia lockscreen/idle, plugin Cursor, XWayland (Steam + prompt XTest), cửa sổ/popup/tray/workspace. Nếu ổn mới đổi default/cleanup Mango/Dolphin; nếu lỗi chỉ cần chọn lại Mango ở Greeter.

## Nguồn chính

- Noctalia docs: Umbriel compositor settings (`https://docs.noctalia.dev/noctalia/compositor-settings/umbriel/`), template Umbriel (`https://docs.noctalia.dev/noctalia/templates/official/umbriel/`), template Luciole (`https://docs.noctalia.dev/noctalia/templates/official/luciole/`), Mango compositor settings.
- Umbriel docs/repo: `https://docs.noctalia.dev/umbriel/` và `https://github.com/noctalia-dev/umbriel` (examples/config.toml, docs/user/configuration.md, keybinds.md, actions.md, workspaces*.md, appearance.md, troubleshooting.md, PACKAGING.md, data/start-umbriel.in, src/server/server.cpp).
- xdg-desktop-portal-umbriel: `https://github.com/noctalia-dev/xdg-desktop-portal-umbriel` (README, data/umbriel-portals.conf, data/umbriel.portal).
- Luciole: `https://github.com/noctalia-dev/luciole` (PACKAGING.md, docs/user/installation.md, configuration.md, opening-files.md, docs/user/file-picker.md), `https://noctalia.dev/changelogs/luciole/v1.2.0`.
- Plugin: `https://github.com/noctalia-dev/community-plugins` (`cursor/README.md`, code `curmgr.py` hỗ trợ Umbriel); `https://github.com/noctalia-dev/official-plugins` (`screen_recorder`).
- Dữ liệu cục bộ: `pacman -Si` cho `umbriel`, `xdg-desktop-portal-umbriel`, `luciole`; `pacman -Qi cachyos-mango-noctalia`; cấu hình trong repo chezmoi và trạng thái runtime (`wayvnc.service` journal, portal files, `wayvnc --version`).
