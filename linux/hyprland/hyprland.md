# Hyprland — phiên thử song song với Wayfire

Wayfire vẫn là phiên chính (`../wayfire/`). Thư mục này cài Hyprland làm phiên thứ hai để so sánh điều khiển cảm ứng qua Apollo/Artemis.

Hyprland 0.57 dùng **cấu hình Lua** (`~/.config/hypr/hyprland.lua`), không còn `hyprland.conf`.

## Cài

```sh
../wayfire/install.sh    # nếu máy mới: alacritty, nwg-drawer, swaybg, rule udev cảm ứng, wayfire-wallpaper
./install.sh             # Hyprland, config, phiên GDM "Hyprland (Intel)", plugin hyprgrass + Hyprspace
```

## File

| File | Cài vào | Vai trò |
|---|---|---|
| `hyprland.lua` | `~/.config/hypr/hyprland.lua` | config chính: phím tắt, layout, cử chỉ |
| `hyprland-session` | `/usr/local/bin/` | chạy Hyprland trên GPU Intel (`AQ_DRM_DEVICES`), để yên NVIDIA MX110 |
| `hyprland-intel.desktop` | `/usr/share/wayland-sessions/` | mục "Hyprland (Intel)" ở GDM |
| `apollo-sunshine.conf` | `~/.config/sunshine/sunshine.conf` | `capture = kms`: **bắt buộc** — để Apollo tự chọn thì nó dùng screencopy và Hyprland crash (SIGABRT trong Mesa), rồi watchdog chạy lại ở `--safe-mode`, stream đen. KMS cũng chạy với Wayfire |
| `install.sh` | — | cài tất cả những thứ trên |

Dùng chung với Wayfire: `~/.local/bin/wayfire-wallpaper` (swaybg, ảnh ngẫu nhiên trong `~/Wallpapers`), nwg-drawer, alacritty, rule udev `70-apollo-touch.rules`.

## Cử chỉ (plugin hyprgrass, 1 ngón)

| Cử chỉ | Hành động |
|---|---|
| mép trái/phải vuốt vào | đóng cửa sổ |
| mép trên vuốt xuống | danh sách app (nwg-drawer) |
| mép dưới vuốt lên | tổng quan workspace (Hyprspace) |
| mép dưới vuốt ngang | kéo dải cửa sổ theo ngón tay (layout scrolling) |
| 3 ngón vuốt ngang | đổi workspace |
| giữ 3 ngón | kéo cửa sổ |

Độ rộng mép: `edge_margin` (px) trong `hyprland.lua`, độ nhạy: `sensitivity`.
hyprgrass không có icon tròn báo hiệu như `wayfire-edge-swipe`.

## Layout

`local layout = "scrolling"` ở đầu `hyprland.lua`: mỗi cửa sổ là một cột rộng 85% màn hình, xếp thành dải cuộn ngang, cột đang chọn nằm giữa (gần kiểu thẻ iOS nhất). Đổi sang `"dwindle"` để tiling cổ điển. Super+V: chuyển cửa sổ sang nổi tự do.

## Phím tắt

| Phím | Hành động |
|---|---|
| Super+Q, Alt+F4 | đóng cửa sổ |
| Super+Enter | alacritty |
| Super+D | nwg-drawer |
| Super+Tab | tổng quan |
| Super+F | toàn màn hình |
| Super+V | nổi / tiling |
| Super+mũi tên | chuyển focus |
| Super+1..4, Super+Shift+1..4 | đổi workspace / chuyển cửa sổ sang workspace |
| Super+R | nạp lại config (file cũng tự nạp lại khi lưu) |
| Super+Shift+E | thoát Hyprland |

## Đổi phiên

Đăng xuất là **mất stream Apollo** (màn GDM không stream được). Hai cách:

1. Tại máy: đăng xuất Wayfire, ở GDM chọn bánh răng → "Hyprland (Intel)", đăng nhập.
2. Từ xa qua ssh, dùng GDM auto-login:
   ```sh
   # /etc/gdm/custom.conf, mục [daemon]:
   #   AutomaticLoginEnable=True
   #   AutomaticLogin=nc
   # Chọn phiên mặc định cho user (AccountsService):
   sudo sed -i 's/^Session=.*/Session=hyprland-intel/' /var/lib/AccountsService/users/nc
   sudo systemctl restart gdm    # đóng phiên hiện tại, tự đăng nhập vào Hyprland
   ```
   Quay lại Wayfire: đặt `Session=wayfire` rồi `sudo systemctl restart gdm`. Nếu Hyprland không lên, ssh vẫn vào được để đổi lại.
   Kiểm tra Apollo sau khi đổi phiên: `systemctl --user status apollo` (khởi động lại nếu cần).

## Plugin

hyprexpo (plugin tổng quan chính thức) đã bị gỡ khỏi hyprland-plugins, nên dùng Hyprspace (hỗ trợ đến Hyprland 0.57.0).
Plugin phải build lại sau mỗi lần cập nhật Hyprland:

```sh
hyprpm update && hyprpm reload -n
```

`hyprpm list` xem plugin nào đang bật. Nếu plugin hỏng, config vẫn chạy (cử chỉ/tổng quan bị bỏ qua), phím tắt vẫn dùng được.

## Nếu hyprgrass không ổn

Dùng lại `../wayfire/wayfire-edge-swipe` (có icon báo hiệu): thay `ACTIONS` bằng lệnh `hyprctl dispatch '...'`, bỏ các bind `hg.bind` trong `hyprland.lua`, thêm script vào `hl.on("hyprland.start", ...)`.
