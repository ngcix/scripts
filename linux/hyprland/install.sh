#!/bin/bash
# Cài Hyprland làm phiên thứ hai (thử), không đụng setup Wayfire.
# Chạy KHÔNG bằng sudo: ./install.sh   (script tự gọi sudo khi cần)
# Nên chạy ../wayfire/install.sh trước (alacritty, nwg-drawer, swaybg, udev cảm ứng, wayfire-wallpaper).
set -euo pipefail
cd "$(dirname "$0")"
STAMP=$(date +%Y%m%d-%H%M%S)

backup() { if [ -e "$1" ]; then cp -a "$1" "$1.bak-$STAMP"; echo "  backup: $1.bak-$STAMP"; fi; }

echo "== 1. Gói (pacman): Hyprland + đồ build plugin cho hyprpm"
sudo pacman -S --needed hyprland hyprpm alacritty nwg-drawer swaybg \
  cmake meson ninja cpio git gcc pkgconf glm

echo "== 2. Config -> ~/.config/hypr/hyprland.lua"
mkdir -p ~/.config/hypr ~/.local/bin
backup ~/.config/hypr/hyprland.lua
cp hyprland.lua ~/.config/hypr/hyprland.lua
if [ ! -x ~/.local/bin/wayfire-wallpaper ]; then
  install -m755 ../wayfire/wayfire-wallpaper ~/.local/bin/   # hình nền dùng chung
fi

echo "== 2b. Apollo: ép chụp màn hình bằng KMS"
# Screencopy (giao thức Wayland) làm Hyprland 0.57 crash trong Mesa (Screenshare::copyDmabuf).
mkdir -p ~/.config/sunshine
backup ~/.config/sunshine/sunshine.conf
cp apollo-sunshine.conf ~/.config/sunshine/sunshine.conf

echo "== 3. Phiên GDM 'Hyprland (Intel)'"
sudo install -m755 hyprland-session /usr/local/bin/hyprland-session
sudo install -m644 hyprland-intel.desktop /usr/share/wayland-sessions/hyprland-intel.desktop

echo "== 4. Plugin: hyprgrass (cử chỉ cảm ứng) + Hyprspace (tổng quan)"
# hyprpm tải header đúng bản Hyprland đang cài rồi build; có thể hỏi mật khẩu sudo.
if hyprpm update \
   && hyprpm add https://github.com/horriblename/hyprgrass \
   && hyprpm add https://github.com/KZDKM/Hyprspace \
   && hyprpm enable hyprgrass \
   && hyprpm enable Hyprspace; then
  echo "  OK: plugin đã build và bật"
else
  echo "  Plugin chưa xong. Thử lại trong phiên Hyprland (mở terminal: Super+Enter):"
  echo "    hyprpm update && hyprpm add https://github.com/horriblename/hyprgrass && hyprpm add https://github.com/KZDKM/Hyprspace"
  echo "    hyprpm enable hyprgrass && hyprpm enable Hyprspace && hyprpm reload -n"
fi

echo "== 5. Kiểm tra"
[ -e /etc/udev/rules.d/70-apollo-touch.rules ] || echo "  Chưa có rule udev cảm ứng: chạy ../wayfire/install.sh"
command -v apollo >/dev/null && echo "  OK: có apollo" || echo "  CHƯA có apollo"
[ -n "$(ls ~/Wallpapers 2>/dev/null)" ] || echo "  ~/Wallpapers đang trống"

echo "Xong. Đăng xuất, ở màn GDM chọn 'Hyprland (Intel)' (bánh răng góc dưới) rồi đăng nhập."
echo "Lưu ý: đăng xuất là mất stream Apollo; việc này cần làm tại máy hoặc bật GDM auto-login (xem hyprland.md)."
