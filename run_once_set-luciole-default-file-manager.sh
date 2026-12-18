#!/bin/sh
# Ghi MIME default cho Luciole — chạy đúng một lần sau `chezmoi apply`.
# Chỉ ghi key vào ~/.config/mimeapps.list, giữ nguyên association của app khác.
command -v luciole >/dev/null 2>&1 || exit 0
command -v xdg-mime >/dev/null 2>&1 || exit 0

xdg-mime default dev.noctalia.luciole.desktop \
  inode/directory \
  application/zip \
  application/x-tar \
  application/x-7z-compressed \
  application/vnd.rar \
  application/x-rar \
  application/x-rar-compressed \
  application/x-compressed-tar \
  application/x-bzip2-compressed-tar \
  application/x-bzip-compressed-tar \
  application/x-xz-compressed-tar \
  application/x-zstd-compressed-tar \
  application/gzip \
  application/x-bzip2 \
  application/x-xz \
  application/zstd
