---
status: accepted
date: 2026-12-18
---

# Dùng Luciole thay Dolphin làm file manager mặc định

Chuyển toàn bộ vai trò file manager trên desktop sang **Luciole**: mở thư mục/archive, “Show in folder” (`org.freedesktop.FileManager1`), hộp thoại Open/Save của portal và phím tắt `Super+E`. Dolphin vẫn được giữ cài làm fallback.

## Lý do

1. **Native Wayland, không GTK/Qt**: Luciole là C++23 + OpenGL ES, nhẹ và đồng bộ với hướng Noctalia (v5 native, sắp có Umbriel). Không kéo thêm toolkit cho UI file manager.
2. **Hiệu năng với thư mục lớn**: liệt kê/thumbnail/file operation chạy nền; nhiều cửa sổ dùng chung một process.
3. **Đủ tính năng hằng ngày**: tab/split/Miller, preview ảnh-video-text-PDF, archive (kể cả 7z mã hóa), Trash/undo-redo, GVfs cho network/LUKS, file picker portal.
4. **Đồng bộ theme Noctalia**: template built-in `luciole` ghi `~/.config/luciole/colors.toml`; chỉ cần bật trong `[theme.templates].builtin_ids`.
5. **Không cần bỏ KDE stack**: AppChooser vẫn dùng portal KDE, Secret vẫn dùng KWallet portal; `cachyos-mango-noctalia` phụ thuộc `dolphin` nên giữ Dolphin làm fallback không gây xung đột.

## Các thay đổi đã chọn

| Việc | Cách làm |
|---|---|
| MIME default | `run_once_set-luciole-default-file-manager.sh` ghi `inode/directory` + các MIME archive Luciole hỗ trợ vào `~/.config/mimeapps.list` một lần (giữ nguyên association app khác) |
| `FileManager1` D-Bus | User service `~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service` trỏ `/usr/bin/luciole --file-manager-service` |
| Phím tắt | Mango `Super+E` → `spawn luciole` |
| File picker portal | `mango-portals.conf`: `FileChooser=luciole;kde` (fallback KDE); giữ `AppChooser=kde`, `Secret=kwallet`, `ScreenCast/Screenshot=wlr` |
| Config Luciole | `~/.config/luciole/config.toml` (chezmoi) đặt `terminal_command = "ghostty"`; UI vẫn ghi override vào `settings.toml` |
| Theme | Thêm `"luciole"` vào `builtin_ids` — Noctalia sinh `colors.toml` |
| Kiểm tra tool | Thêm `luciole` vào `check_tools` |
| Ignore chezmoi | Gate `.config/luciole` theo `which luciole` như mango/noctalia |

## Hệ quả

- Optional GVfs backends (`gvfs-smb`, `gvfs-dnssd`, `gvfs-mtp`, `gvfs-afc`) **không** tự cài; cài khi cần network/điện thoại. `luciole` tự kéo `gvfs` (Trash/mount cơ bản).
- Không migrate bookmark/service menu của Dolphin; cấu hình riêng của Luciole nằm ở `~/.config/luciole/`.
- Nếu sau này gỡ Dolphin/Ark, phải gỡ kèm `cachyos-mango-noctalia` (gói meta phụ thuộc `dolphin`); portal KDE/KWallet vẫn phải giữ vì AppChooser/Secret còn dùng.
- Khi chuyển sang Umbriel sau này, chỉ cần thêm `FileChooser=luciole;...` tương tự vào `umbriel-portals.conf`.
