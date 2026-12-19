---
status: accepted
date: 2026-12-19
---

# Dùng Umbriel thay mangowm làm compositor mặc định

Chuyển compositor chính từ **mangowm** sang **Umbriel** (wlroots 0.20), giữ Mango + `cachyos-mango-noctalia` + Dolphin làm **fallback** ở Noctalia Greeter để test/thích nghi và rollback. Chưa có kế hoạch cleanup/gỡ Mango, meta hay Dolphin; chỉ gỡ khi người dùng chủ động quyết định sau thời gian thích nghi.

## Lý do

1. **Cùng hệ sinh thái Noctalia**: Noctalia 5.8 hỗ trợ Umbriel (workspace/window IPC, template `umbriel`, audio provider, type-to-launch overview); panel/lockscreen/idle/screenshot/screen recorder đồng bộ hơn với compositor.
2. **Tính năng compositor**: 4 layout (`scrolling`/`dwindle`/`master`/`stacking`), per-workspace layout, blur/shadow/rounded/animations/effects, HDR/VRR/tearing, Xwayland lazy, session lock, IPC `umbriel msg`.
3. **Tích hợp systemd tốt**: `start-umbriel` chạy compositor qua `umbriel.service` (`Type=notify`), tự publish env cho systemd/D-Bus (bỏ `systemctl --user import-environment`), autostart chạy trong transient scope dưới `app.slice` và được dọn khi logout.
4. **Giữ đường lùi rẻ**: cài song song được (không conflict); session `Umbriel` xuất hiện cạnh `Mango` ở Greeter; config Umbriel gate theo `which umbriel` trong `.chezmoiignore.tmpl`, Mango config còn nguyên.

## Các thay đổi đã chọn

| Việc | Cách làm |
|---|---|
| Package | `umbriel` (repo) hoặc `umbriel-git` (AUR; máy hiện cài `umbriel-git 1.1.0.r2017` + `xdg-desktop-portal-umbriel-git`) |
| Config | Một file `~/.config/umbriel/config.toml` (chezmoi sync); `[include.optional].files = ["~/.config/umbriel/noctalia.toml", "~/.config/umbriel/cursor.toml"]`; validate bằng `umbriel config validate`; lưu file tự hot-reload (trừ `autostart`, `[environment]`, `general.xwayland`, `[drm]` cần restart session) |
| File sinh | `noctalia.toml` do Noctalia template `umbriel` sinh, `cursor.toml` do plugin `vn1k/cursor` sinh — không quản lý chezmoi (giống `luciole/colors.toml`) |
| Keybinds | Copy bộ `[keybinds]` nền từ packaged default `/usr/share/umbriel/config.toml` (có config riêng thì Umbriel không đọc default package nữa); `mod_key = "Super"`, `show_cheatsheet = false`; thêm `Mod+Shift+Slash = cheatsheet-toggle` |
| App/Noctalia | `Mod+Return` = ghostty (thay kitty), `Mod` tap = launcher, `Mod+E` luciole, `Mod+B` helium, `Mod+S` control-center, `Mod+Alt+S` settings, `Mod+C` clipboard, `Mod+Shift+Q` session; bỏ bind wallpaper `Super+W` (vẫn giữ built-in `Mod+W` tabs); bỏ `Super+Space`/`Super+Z` |
| Screenshot | `Mod+Shift+S` = `screenshot-region`, `Mod+Shift+X` = `screenshot-window`, `Mod+Shift+P` = `screenshot-fullscreen`, `Mod+Alt+P` = `screenshot-fullscreen all`; `Mod+P` giữ built-in pin |
| Workspace/layout | Mặc định Umbriel: dynamic workspaces (không ép 9 tag cố định), layout `scrolling` (dải ngang, `workspace_axis` mặc định `vertical`), `extent_presets = [0.5, 0.8, 1.0]` để `Mod+R`/`Mod+Shift+R` xoay độ rộng cột giống Mango cũ, 4 mode qua `Mod+N = workspace-set-layout toggle scrolling dwindle master stacking`; không có `vertical_scroller`/`circle_layout` |
| Window/Minimize/Switcher | Giữ built-in focus/move/window state; thêm `Mod+I` = `window-minimize`, `Mod+Shift+I` = `window-restore-minimized` (chỉ cửa sổ floating minimize được); `Alt+Tab` / `Alt+Shift+Tab` = `spawn noctalia msg window-switcher hold [reverse]` |
| Reload | Không bind phím reload; giữ built-in `Mod+R` = cycle extent (config tự hot-reload khi lưu; khi cần `umbriel msg config-reload`) |
| Appearance | Mặc định Umbriel + docs Noctalia: `layout.gap = 8`, `border_width = 2`, `corner_radius = 10`, `prefer_no_csd = true`; blur `enabled/optimized/passes=2/radius=3/noise=0.02/brightness=0.9/contrast=0.9/saturation=1.1`; `[[window_rule]] blur = true`; layer rule blur cho `^noctalia-(bar-…|notification|dock|panel|attached-panel|osd|desktop-widget-…)$`; `[animation.layers] enabled = false` |
| Rules/misc | Port rule Steam (`[Ss]team`, `Steam`, `Steam Settings`); thêm rule float Noctalia (`dev.noctalia.Noctalia` 1020×900, `UmbrielSharePicker` 800×600, `UmbrielShortcuts` 940×640); bỏ layer rule `selection` Mango; tearing opt-in `[output.eDP-1] tearing = true` + `[[window_rule]] tearing = true`; giữ prompt X11 input (`x11_input_allow = false`) |
| Autostart/env | `[general].autostart` = `noctalia`, `fcitx5 -d`, `easyeffects --service-mode`, `xfce4-power-manager --daemon`, `kwalletd6` (bỏ `import-environment`, bỏ `gnome-keyring-daemon` vì user unit đã chạy); `[environment]` giữ `QT_QPA_PLATFORMTHEME=qt6ct`, `QT_QPA_PLATFORMTHEME_QT6=qt6ct`, `GTK_USE_PORTAL=1`, `XDG_MENU_PREFIX=plasma-`, `GSETTINGS_BACKEND=dconf`; PATH lấy từ login fish profile |
| Lid | Giữ `xfce4-power-manager` (autostart) cho lid switch; không dùng `[events]` native của Umbriel |
| Portals | Thêm `~/.config/xdg-desktop-portal/umbriel-portals.conf` (`ScreenCast`/`Screenshot`/`InputCapture`/`GlobalShortcuts=umbriel`, `FileChooser=luciole;kde`, `AppChooser=kde`, `Secret=kwallet`, `Inhibit=none`, `default=gtk`); giữ `mango-portals.conf` cho fallback |
| WayVNC | `wayvnc.service`: `WantedBy=graphical-session.target` (thay `default.target`), Description bỏ chữ Mango; test lại qua Tailscale |
| Noctalia/theme | Bật `"umbriel"` trong `[theme.templates].builtin_ids` (giữ `mango`, `luciole`); cập nhật live override bằng `noctalia msg config-set theme.templates.builtin_ids '["btop","gtk3","gtk4","kcolorscheme","luciole","mango","qt","umbriel"]'` |
| Tooling/docs | Thêm `check_umbriel_stack.fish`, `umbriel` vào `check_tools.fish`; gate `.config/umbriel` trong `.chezmoiignore.tmpl` theo `which umbriel`; cập nhật `README.md`, `CONTEXT.md`, bảng phím tắt + ADR này |

## Hệ quả

- **Mango vẫn là session fallback** ở Greeter (giữ lâu dài để thích nghi Umbriel); `~/.config/mango/cfg/*.conf`, `mango-portals.conf`, `check_mango_stack` và package meta `cachyos-mango-noctalia`/Dolphin vẫn giữ nguyên. Keybind/Mango env/wayvnc cũ vẫn hoạt động khi chọn session Mango.
- Keybind đổi thói quen so với Mango: `Super+Space` launcher → tap `Super`; Settings `Super+Shift+S` → `Super+Alt+S`; chụp vùng `Super+P` → `Super+Shift+S` (thêm `Super+Shift+X` chụp cửa sổ); `Super+V/F/Shift+F` → built-in `Super+T`/`Super+F`/`Super+Ctrl+F`/`Super+M`; overview chuyển từ `Super+O` sang `Super+Tab` (thay bind scratchpad-focus-next), `Alt+Tab` → Noctalia window switcher; thêm `Super+N` layout, `Super+I`/`Super+Shift+I` minimize/restore.
- Giới hạn Umbriel: không có `vertical_scroller`/`circle_layout`; workspace mặc định dynamic; chỉ cửa sổ floating minimize được; tearing cần opt-in cả output lẫn window rule; screenshot `screenshot-window` chụp cửa sổ đang focus, không có "region theo window".
- **Không có kế hoạch cleanup tự động**: Mango (`dot_config/mango`, `mango-portals.conf`, `check_mango_stack`, template `"mango"` trong `builtin_ids`), meta `cachyos-mango-noctalia` và Dolphin vẫn giữ; chỉ gỡ khi người dùng chủ động quyết định sau thời gian thích nghi.
- Bản `umbriel-git` hiện mới hơn tag 1.1.0 vài chục commit; mọi thay đổi config cần `umbriel config validate` theo binary đang cài trước khi login session Umbriel.
