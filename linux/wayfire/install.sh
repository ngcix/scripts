#!/bin/bash
# Dựng lại setup Wayfire + cử chỉ cảm ứng (Artemis/Apollo) trên máy Arch-based (Arch, CachyOS).
# Chạy từ bất kỳ đâu, KHÔNG chạy bằng sudo: ./install.sh   (script tự gọi sudo khi cần)
# File cũ bị ghi đè được backup thành <file>.bak-<thời gian>.
set -euo pipefail
cd "$(dirname "$0")"
STAMP=$(date +%Y%m%d-%H%M%S)

backup() { if [ -e "$1" ]; then cp -a "$1" "$1.bak-$STAMP"; echo "  backup: $1.bak-$STAMP"; fi; }

echo "== 1. Gói (pacman, repo extra)"
sudo pacman -S --needed wayfire alacritty nwg-drawer swaybg imagemagick \
  python-evdev python-gobject python-cairo gtk3 gtk-layer-shell

echo "== 2. Config"
mkdir -p ~/.config/alacritty ~/.config/nwg-drawer ~/.local/bin ~/.local/state ~/Wallpapers
backup ~/.config/wayfire.ini
sed "s|/home/nc|$HOME|g" wayfire.ini > ~/.config/wayfire.ini   # autostart dùng đường dẫn tuyệt đối
backup ~/.config/alacritty/alacritty.toml
cp alacritty.toml ~/.config/alacritty/alacritty.toml
backup ~/.config/nwg-drawer/drawer.css
cp nwg-drawer.css ~/.config/nwg-drawer/drawer.css

echo "== 3. Script -> ~/.local/bin"
install -m755 wayfire-edge-swipe wayfire-keys wayfire-key wayfire-wallpaper ~/.local/bin/

echo "== 4. udev: quyền đọc cảm ứng ảo của Apollo"
sudo install -m644 70-apollo-touch.rules /etc/udev/rules.d/
sudo udevadm control --reload
sudo udevadm trigger -s input

echo "== 5. Kiểm tra"
if [ -w /dev/uinput ]; then
  echo "  OK: ghi được /dev/uinput (wayfire-keys cần)"
else
  echo "  CHƯA ghi được /dev/uinput: cài Apollo (gói có rule 60-apollo.rules) rồi chạy lại bước này,"
  echo "  hoặc: sudo usermod -aG input \$USER (đăng xuất/đăng nhập lại)"
fi
command -v apollo >/dev/null && echo "  OK: có apollo" || echo "  CHƯA có apollo: xem mục Apollo trong wayfire.md"
[ -n "$(ls ~/Wallpapers 2>/dev/null)" ] || echo "  ~/Wallpapers đang trống: chép ảnh vào để có hình nền"

echo "Xong. Đăng nhập lại phiên Wayfire để autostart chạy (wayfire-keys, wayfire-edge-swipe, wayfire-wallpaper)."
