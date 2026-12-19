# Ngữ cảnh Dotfiles

Repo dotfiles cá nhân quản lý bằng **chezmoi**, chạy trên **CachyOS** với shell **fish**, Wayland compositor **Umbriel** (thay **mangowm** — đang làm fallback tạm thời), desktop shell và greeter **Noctalia**, terminal **Ghostty**, file manager **Luciole**, trình duyệt **Helium**, và prompt **Starship** với theme từ **Stellar**.

## Thuật ngữ

**chezmoi**:
Trình quản lý dotfile giữ source of truth trong repo git và áp dụng template lên thư mục home. Source nằm tại `~/.local/share/chezmoi`. Hỗ trợ Go template cho tất cả file (`.tmpl`), bao gồm `.chezmoiignore`.

**`.chezmoiignore`**:
Danh sách file/folder bị bỏ qua khi chezmoi sync ra home. Pattern so sánh với đường dẫn đích (`~/docs`), không phải đường dẫn nguồn. Hỗ trợ Go template conditional và `#` comment.

**CachyOS**:
Linux distribution dựa trên Arch, tối ưu hiệu năng. Ship config fish mặc định xung đột với config do chezmoi quản lý; phải bỏ chọn khi cài đặt.

**Limine**:
Bootloader mặc định của CachyOS, dùng cho cả UEFI lẫn legacy BIOS. File boot UEFI nằm ở `\EFI\limine\limine_x64.efi` trên ESP.
_Avoid_: "lumie"

**Boot entry (NVRAM)**:
Mục boot trong firmware UEFI, trỏ tới file `.efi` trên ESP. Khác với chính file bootloader trên ESP: firmware có thể tự xóa boot entry khi thiết bị chứa nó vắng mặt lúc boot, trong khi file vẫn còn nguyên.
_Avoid_: "boot option"

**cachy-chroot**:
Tiện ích trên live ISO CachyOS bọc quanh `arch-chroot`: tự tìm phân vùng, mount root + mọi mountpoint trong `fstab` (hỗ trợ Btrfs/LUKS) rồi chroot vào hệ thống đã cài.

**mangowm**:
Wayland compositor cũ với animation mượt và config modular chia thành các file `cfg/*.conf`. Đang giữ làm **fallback tạm thời** ở Noctalia Greeter sau khi chuyển sang Umbriel; sẽ gỡ khi Umbriel ổn định.
_Avoid_: dùng "mangowm" khi nói compositor mặc định hiện tại (đó là Umbriel).

**Umbriel**:
Wayland compositor thay mangowm. Config chezmoi ở `~/.config/umbriel/config.toml` (một file TOML; `[include.optional]` nạp `noctalia.toml` do Noctalia template `umbriel` sinh + `cursor.toml` do plugin `vn1k/cursor` sinh — 2 file sinh này không quản lý chezmoi). Validate `umbriel config validate`; lưu file tự hot-reload (trừ `autostart`, `[environment]`, `general.xwayland`, `[drm]` cần restart session). `mod_key = "Super"` nên `Mod` = phím Windows trong keybind. Keybind nền copy từ packaged default rồi thêm app/Noctalia/screenshot của Mango cũ; portal session Umbriel ở `umbriel-portals.conf`.
_Avoid_: nhầm `Mod` với modifier khác; nhầm chữ ký "mangowm" khi đang nói compositor chính.

**workspace**:
Vị trí làm việc trong Umbriel (tương đương tag của mangowm); mỗi output tự giữ danh sách riêng. Mặc định dynamic (tự grow, workspace trống có thể biến mất), `Mod+1..9` chọn theo vị trí `--index`. Layout mặc định `scrolling`; `workspace_axis` mặc định `vertical` khiến dải scrolling chạy ngang; chỉ có 4 layout mode `scrolling`/`dwindle`/`master`/`stacking` (không có `vertical_scroller`).
_Avoid_: gọi "tag" khi đang nói workspace Umbriel.

**cheatsheet (Umbriel)**:
Overlay liệt kê toàn bộ keybind đang active, mở bằng action `cheatsheet-toggle` (bind `Mod+Shift+/`); không có ô search, bấm phím bất kỳ để đóng. `general.show_cheatsheet = false` để không tự hiện lúc login.

**Noctalia**:
Desktop shell cho Wayland, cung cấp bar, panel, launcher, thông báo, wallpaper, màn hình khóa, và ghi màn hình. Cũng ship **Noctalia Greeter** (qua `noctalia-greeter-session`), màn hình đăng nhập thay thế SDDM.

**Noctalia Greeter**:
Login greeter đi kèm Noctalia; gọi bằng `noctalia-greeter-session`. Được chọn thay SDDM để đồng bộ giao diện với Noctalia desktop shell.

**Stellar** (còn gọi là stella):
Trình quản lý theme cho Starship: tải theme từ stellar hub và áp dụng bằng symlink `~/.config/starship.toml`. Tự sở hữu toàn bộ trạng thái của nó trong `~/.config/stellar/`; chezmoi không quản lý (xem ADR-0002).

**Theme mong muốn**:
Theme + version mà bộ dotfiles này mặc định dùng cho Starship (hiện là `presets/rose-pine-moon@1.0`), khai báo trong README và áp dụng thủ công bằng `stellar apply`.
_Avoid_: "config stellar"

**Cache theme**:
Bản sao theme đã tải từ stellar hub trong `~/.config/stellar/presets/`. Tái tạo được bằng `stellar apply`, không phải nguồn để quản lý.

**Trạng thái cài đặt (stellar)**:
Dữ liệu riêng của từng máy trong `~/.config/stellar/config.json`: `install_id`, hash, đường dẫn tuyệt đối. Không bao giờ đồng bộ giữa các máy.
_Avoid_: "config stellar"

**Starship**:
Prompt đa nền tảng. Cấu hình với bảng màu rose-pine tùy chỉnh và layout segment trong `~/.config/starship.toml` — file này do Stellar sở hữu dưới dạng symlink.

**Ghostty**:
Emulator terminal tăng tốc GPU (thay thế Alacritty). Cấu hình tối giản: font, kiểu cursor.

**Helium**:
Trình duyệt dựa trên Chromium (thay thế Firefox). Chạy dạng AppImage quản lý bởi AppManager. Mã hóa cookie/password qua `os_crypt`, bắt buộc cần Secret Service đang chạy; không có thì reboot là phải login lại dù profile còn nguyên.
_Avoid_: "helium browser chung chung khi đang nói profile `net.imput.helium`"

**Default browser (MIME default)**:
Desktop entry được `~/.config/mimeapps.list` gán cho `x-scheme-handler/http`, `https` và `text/html`; là nguồn truth khi `xdg-open` mở link. _Avoid_: "trình duyệt chính", "biến BROWSER"

**Biến `BROWSER`**:
Env var mà xdg-utils chỉ dùng làm fallback khi MIME default không hợp lệ; `xdg-settings` lại ưu tiên nó đến mức chặn lệnh `set`. Không dùng để chọn trình duyệt mặc định. _Avoid_: "default browser"

**Desktop entry**:
File `.desktop` khai báo `Exec`/`MimeType`, định danh bằng desktop ID (vd `helium-browser.desktop`). Với xdg-utils, token đầu của `Exec` phải không có dấu nháy khi path không chứa dấu cách, nếu không entry bị loại. _Avoid_: "file .desktop" khi đang nói desktop ID

**xdg-utils**:
Bộ script `xdg-open`, `xdg-mime`, `xdg-settings` xử lý link và MIME khi không có handler riêng của desktop (trên mangowm chạy generic). _Avoid_: nhầm với `xdg-desktop-portal`

**Secret Service**:
API D-Bus `org.freedesktop.secrets` để app lưu secret mã hóa. Chỉ một provider giữ tên này tại một thời điểm.
_Avoid_: "keyring chung chung"

**gnome-keyring**:
Provider Secret Service dùng trên mangowm. Chạy qua systemd user socket `gnome-keyring-daemon.socket`, unlock bằng PAM lúc login.
_Avoid_: "kwallet" (stack KDE, không dùng ở đây), "password-store=basic" (không mã hóa, chỉ để test)

**os_crypt**:
Cơ chế Chromium mã hóa cookie/password bằng key trong Secret Service. `Local State` có `os_crypt.encrypted_key` nghĩa là init thành công; `portal.prev_init_success=false` nghĩa là thất bại.
_Avoid_: "cookie bị xóa"

**Tuios**:
Terminal window manager / multiplexer, đảm nhận vai trò tmux (tiling, workspace, session daemon persist khi detach, multi-client, Inbox cho agent trong pane). Binary `tuios`. Config `~/.config/tuios/config.toml` do chezmoi sync.
_Avoid_: "tmux" (dùng Tuios).

**Fresh**:
Dashboard / trình khởi chạy ứng dụng TUI.

**AppManager**:
Công cụ GUI tích hợp AppImage vào hệ thống (desktop entry, icon). Function fish `appimage_update_icon` sắp xếp icon đã tạo vào `hicolor` và refresh cache GTK/desktop.

**fcitx5-lotus**:
Engine nhập liệu tiếng Việt cho fcitx5. IM mặc định đặt là `lotus` với toggle `Alt+Space`.

**QT_QPA_PLATFORMTHEME**:
Biến môi trường đặt là `qt6ct` trong `[environment]` của Umbriel (và `env.conf` của mangowm fallback) để Qt6 app dùng theme qt6ct (bảng màu Noctalia). Cũng set `QT_QPA_PLATFORMTHEME_QT6=qt6ct` cho Qt6 rõ ràng.

**qt6ct / qt5ct**:
Công cụ cấu hình Qt. Cả hai trỏ đến bảng màu Noctalia (`~/.config/qt6ct/colors/noctalia.conf` và `~/.config/qt5ct/colors/noctalia.conf`) để đồng bộ theme.

**cachyos-fish-config**:
Gói `cachyos-fish-config` (CachyOS repo) ship config fish mặc định. bị bỏ qua vì nó override `config.fish` do chezmoi quản lý, cài thêm prompt không mong muốn, và định nghĩa abbreviation/function mâu thuẫn với thiết kế.

**SDDM**:
Simple Desktop Display Manager. Rõ ràng không dùng; thay bằng Noctalia Greeter.

**Luciole**:
File manager native Wayland thay Dolphin. Default `inode/directory` + archive qua `run_once_set-luciole-default-file-manager.sh` ghi `~/.config/mimeapps.list`; `org.freedesktop.FileManager1` ưu tiên qua user D-Bus service; Open/Save picker qua portal backend `luciole`; bảng màu do Noctalia template `luciole` sinh ở `~/.config/luciole/colors.toml`; config chezmoi ở `config.toml`, override UI ở `settings.toml`.
_Avoid_: "Dolphin" khi nói file manager mặc định (Dolphin chỉ còn là fallback).

**xdg-desktop-portal**:
Mặt tiền D-Bus điều phối yêu cầu desktop (screencast, screenshot, file chooser) tới backend phù hợp. Chọn file cấu hình theo `XDG_CURRENT_DESKTOP`: `umbriel-portals.conf` cho session Umbriel (`ScreenCast`/`Screenshot`/`InputCapture`/`GlobalShortcuts=umbriel`, `FileChooser=luciole;kde`, `AppChooser=kde`, `Secret=kwallet`, `Inhibit=none`, `default=gtk`) và `mango-portals.conf` cho Mango fallback (`ScreenCast`/`Screenshot=wlr`, cùng FileChooser/AppChooser/Secret/Inhibit).
_Avoid_: gọi chung là "portal" khi đang nói tới backend cụ thể.

**portal backend**:
Daemon D-Bus thực thi một nhóm portal interface cho một họ compositor. Ví dụ `xdg-desktop-portal-umbriel` cho Umbriel, `xdg-desktop-portal-wlr` cho wlroots/mango fallback, `luciole` cho file chooser, `xdg-desktop-portal-gtk` cho fallback, `xdg-desktop-portal-kde` cho AppChooser/Plasma.
_Avoid_: "lib", "portal" chung chung.

**picker**:
Tool chọn nguồn share được portal backend gọi hộ khi app xin screencast. `slurp` chọn màn hình/vùng, `fuzzel`/`wofi`/`rofi` chọn theo danh sách window/output.
_Avoid_: "lib".

**tool (trong check_tools)**:
Binary người dùng gõ trực tiếp được trên terminal (`type -q` thấy). Daemon portal trong `/usr/lib` hay `/usr/libexec` không phải tool theo nghĩa này.
_Avoid_: nhét daemon D-Bus vào check_tools.

**lib**:
Chỉ file thư viện `.so` mà binary link tới. Không dùng cho daemon hay picker.
_Avoid_: "lib portal", "lib picker".

**LocalSend**:
Công cụ chuyển file qua mạng local. Cần rule firewall `ufw` để cho phép kết nối đến.

**Koonde + Proton Pass**:
Đồng bộ dữ liệu web (bookmark, mật khẩu, v.v.).

**Ante**:
AI agent dùng cho workflow phát triển.

**lazygit**:
TUI cho git. Tích hợp với Ante qua custom command menu (`Ctrl+A`): gen commit message từ staged diff rồi commit trực tiếp, push, copy clipboard, hoặc undo. Script bridge `~/.local/bin/lazygit-generate-msg` nhận mode flag, fish function `lazygit_generate_msg` delegate tới script đó.

**fzf / zoxide / eza / tealdeer / bat**:
CLI tiện ích: fuzzy finder, nhảy thư mục, ls thay thế hiện đại, tóm tắt man page, cat với syntax highlighting.

**fastfetch**:
Công cụ hiển thị thông tin hệ thống khi mở shell (thay thế neofetch, nhanh hơn). Dùng preset `examples/12.jsonc` (tên preset, không cần đường dẫn đầy đủ). Chạy khi interactive session bắt đầu.

**full experience (cursor)**:
Bốn deps để plugin Cursor `vn1k/cursor` dùng hết tính năng theo doc của nó: `win2xcur` (preview, import pack Windows `.cur`/`.ani`, build theme), `python-wand` (resize/render ảnh), `imagemagick` (lib mà `wand` bind tới), `zenity` (nút Folder… browse). Kiểm tra bằng `check_cursor_stack`.
_Avoid_: "cài full cursor" (không rõ gồm những gì)

**minimal (cursor)**:
Chỉ `python3` (engine `bin/curmgr.py` đi kèm plugin). Đủ để list và apply theme; import/build báo thiếu thay vì fail giữa chừng, thiếu `zenity` thì gõ path tay.
_Avoid_: "cursor cơ bản"

**cursor layer**:
Một trong 6 nơi plugin Cursor `vn1k/cursor` đồng bộ theme về: compositor (`cursor.conf`), `gsettings`, `gtk3`, `gtk4`, `xdg_default` (`~/.icons/default`), `environment` (`90-xcursor.conf`).
_Avoid_: "theme" chung chung khi đang nói cursor

**consistent (cursor)**:
`curmgr.py current` báo `true` khi cả 6 cursor layer cùng một theme và không lớp nào trống. Panel báo drift khi ngược lại.
_Avoid_: "đồng bộ" chung chung

**cursor.conf (mango)**:
File cursor của Mango do plugin own, không do chezmoi quản lý. `appearance.conf` không giữ `cursor_theme`/`cursor_size` để tránh 2 nguồn truth; `config.conf` chèn `source=` tới file này bằng template `homeDir` cho portable đa username.

**cursor.toml (Umbriel)**:
File cursor của Umbriel do plugin `vn1k/cursor` own (`[input.cursor]` + `[environment] XCURSOR_*`), không do chezmoi quản lý; được nạp qua `[include.optional].files` trong `~/.config/umbriel/config.toml` để plugin không phải sửa config chezmoi.

---
_Nên tránh_: "Alacritty" (đã thay bằng Ghostty), "Firefox" (đã thay bằng Helium), "Dolphin" (file manager mặc định — đã thay bằng Luciole), "SDDM" (đã thay bằng Noctalia Greeter), "tmux" (đã thay bằng Tuios), "cachyos-fish-config" (xung đột với chezmoi), "mangowm" (compositor mặc định — đã thay bằng Umbriel, chỉ còn fallback).
