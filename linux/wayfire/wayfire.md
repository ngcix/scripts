# Wayfire: cảm ứng cử chỉ 1 ngón qua Artemis/Apollo + launcher lưới

Thư mục này chứa đủ để dựng lại trên máy Arch-based khác (vd. CachyOS). Đang chạy trên máy `arch` (Wayfire 0.11, Apollo 0.4.8).

## Cài trên máy mới
```bash
git clone <repo scripts> && cd scripts/linux/wayfire
./install.sh          # không chạy bằng sudo; tự gọi sudo khi cần, file cũ được backup .bak-<thời gian>
```
`install.sh` làm: cài gói (repo extra), chép `wayfire.ini` (đổi `/home/nc` thành `$HOME`), alacritty, nwg-drawer, script vào `~/.local/bin`, rule udev; rồi kiểm tra `/dev/uinput`, Apollo, `~/Wallpapers`.

Phần không tự động:
- **Apollo**: không có trong repo chính thức. Trên `arch` là gói `apollo` 0.4.8 build local từ AUR (https://github.com/ClassicOldSong/Apollo). Sau khi cài:
  `systemctl --user enable --now apollo`, mở `https://localhost:47990` đặt tài khoản, pair Artemis bằng PIN.
- **Artemis** (tablet): bật **native touch passthrough**.
- **Ảnh nền**: chép ảnh vào `~/Wallpapers`.
- Đăng nhập lại phiên Wayfire để autostart chạy.

## Các file trong thư mục này
| File | Đích | Vai trò |
|---|---|---|
| `install.sh` | — | dựng lại toàn bộ trên máy mới |
| `wayfire.ini` | `~/.config/wayfire.ini` | config đang dùng |
| `wayfire-edge-swipe` | `~/.local/bin/` | python GTK: vuốt mép 1 ngón, icon chỉ báo kiểu Android (autostart) |
| `wayfire-keys` | `~/.local/bin/` | daemon bàn phím uinput ảo, phát F20–F24 cho binding (autostart) |
| `wayfire-key` | `~/.local/bin/` | helper gửi một phím tới `wayfire-keys` |
| `wayfire-wallpaper` | `~/.local/bin/` | đặt ảnh bằng swaybg, tạo nền mờ tĩnh và khởi động nwg-drawer (autostart) |
| `70-apollo-touch.rules` | `/etc/udev/rules.d/` | cấp quyền đọc cảm ứng ảo (sudo) |
| `alacritty.toml` | `~/.config/alacritty/` | config terminal |
| `nwg-drawer.css` | `~/.config/nwg-drawer/drawer.css` | giao diện app list |
| `wayfire.default.ini` | — | mặc định của Wayfire 0.11 (tham chiếu) |
| `wayfire.ini.bak-basic` | — | config streaming cơ bản, chưa có cử chỉ |
| `wayfire.ini.bak-gestures1` | — | có cử chỉ, workspace 3×3, tổng quan 1 workspace |
| `wayfire.ini.bak-gestures2` | — | có tổng quan tất cả workspace, 4×1, animation mặc định |
| `wayfire.ini.bak-gestures3` | — | 4×1, mép dưới mở scale (cửa sổ tất cả workspace) |
| `wayfire-edge-swipe.bak-evdev` | — | bản vuốt cạnh cũ không có chỉ báo |
| `wayfire-gestures.bak-lisgd` | — | bản cử chỉ 2 ngón bằng lisgd (đã bỏ) |

## Yêu cầu
- Apollo chạy như user service, Artemis bật native touch passthrough.
- Thiết bị cảm ứng ảo của Apollo: `Touch passthrough` (và `Pen passthrough`). Chỉ xuất hiện khi Artemis đang kết nối.
- `wayfire-keys` cần ghi `/dev/uinput`. Trên `arch` quyền này có sẵn qua rule `60-apollo.rules` của gói Apollo.

Kiểm tra quyền đọc cảm ứng (số event lấy từ `grep -A4 "Touch passthrough" /proc/bus/input/devices`):
```bash
getfacl /dev/input/event22 | grep $USER     # phải có user:<tên>:rw-
```

## Áp dụng thay đổi
- Sửa `wayfire.ini` trong repo rồi chép sang `~/.config/wayfire.ini`. Wayfire có vẻ tự nạp lại khi file đổi; nếu không, bấm `Super+R` từ bàn phím (Artemis hoặc bàn phím thật).
- Không restart Wayfire qua ssh vì có thể làm mất session.
- Script autostart tự chờ thiết bị cảm ứng và tự chạy lại khi Artemis ngắt/kết nối lại. Log: `~/.local/state/wayfire-*.log`.

## Cử chỉ trên desktop trống

Lớp GTK `BOTTOM` nằm dưới cửa sổ ứng dụng. Cử chỉ bắt đầu trên vùng trống ngoài dải mép và kích hoạt khi nhấc tay.

| Thao tác | Hành động |
|---|---|
| Chạm đúp | Ẩn hoặc khôi phục cửa sổ (F17, show desktop) |
| Chạm nhanh đồng thời hai ngón | Mở Alacritty |
| Vuốt lên | Tổng quan workspace (F21) |
| Vuốt xuống | Mở nwg-drawer |
| Vuốt trái / phải | Sang workspace bên phải / trái (F19 / F18) |
| Giữ ít nhất 600 ms rồi thả | Xem cửa sổ mọi workspace, kể cả cửa sổ thu nhỏ (F24) |

Khi nâng cấp, cập nhật cả `wayfire.ini`, `wayfire-keys`, `wayfire-edge-swipe` và `wayfire-wallpaper`. Khởi động lại hai script cử chỉ và drawer để nhận phím mới và nút đóng.

## Cử chỉ cạnh và cử chỉ gốc

| Ngón | Cử chỉ | Hành động |
|---|---|---|
| 4 | vuốt ngang | chuyển workspace (vswipe, lưới 3×3) |
| 3 | giữ 750ms rồi kéo | di chuyển cửa sổ (extra-gestures, có sẵn Wayfire) |
| 1 | từ mép trên xuống | app list dạng lưới (nwg-drawer thường trú, autostart `-r`) |
| 1 | từ mép dưới lên | tổng quan lưới workspace 3×3 (F21 → `expo`): chạm ô để chuyển, kéo cửa sổ sang ô khác |
| 1 | nửa DƯỚI mép trái/phải vào trong | đóng cửa sổ đang focus (F20 → close_top_view), icon tròn đỏ dấu X |
| 1 | nửa TRÊN mép trái/phải vào trong | cửa sổ tất cả workspace, gồm cả cửa sổ thu nhỏ (F24 → scale `toggle_all`, `include_minimized`); chạm để hiện lại |

Cử chỉ 1 ngón ở mép có chỉ báo kiểu Android: icon xám dính mép, kéo đủ xa thì tách và đổi màu xanh, thả tay mới kích hoạt. Overlay chỉ hiện khi đang vuốt mép nên không chặn chạm thường.
Các cử chỉ 2 ngón (lisgd) đã bỏ; `wayfire-gestures.bak-lisgd` là bản cũ.

Workspace: lưới 3×3, chuyển bằng `Super+Alt+←/→` hoặc vuốt 4 ngón ngang. Bản 3×3 cũ: `wayfire.ini.bak-gestures1`.
Maximize: `Super+M`. Fullscreen: `Super+F`. (không còn cử chỉ)

Cử chỉ 1 ngón ở mép có chỉ báo kiểu Android: icon xám dính mép, kéo đủ xa thì tách và đổi màu xanh, thả tay mới kích hoạt.

Phím tắt trên máy thật: `Super+Enter` mở alacritty, `Super+D` mở/đóng launcher lưới, `Super+P` tổng quan workspace hiện tại, `Super+Shift+P` cửa sổ của tất cả workspace, `Super+E` lưới workspace (expo).

## Launcher
Khi đăng nhập hoặc đổi nền bằng `wayfire-wallpaper`, ImageMagick tạo lại `~/.cache/wayfire/wallpaper-blur.jpg` (cạnh dài tối đa 640 px, blur 0x12). Drawer đọc ảnh này khi khởi động, phóng đầy màn hình và phủ đen 38% trong `nwg-drawer.css`. Có thể dùng chung ảnh cho bảng điều khiển. Để màu khớp, căn ảnh theo toàn màn hình rồi lấy phần nằm dưới bảng.

Khi nâng cấp thủ công, cài `imagemagick`, cập nhật script và CSS cùng lúc, bỏ dòng `drawer = nwg-drawer -r -term alacritty` khỏi `[autostart]`. Script sẽ tự chạy drawer sau khi tạo ảnh.

Dùng `nwg-drawer` (dạng lưới, có thể chạm). Lý do không chọn wofi/fuzzel: chúng nhẹ hơn nhưng dạng danh sách, không phải lưới.
Đóng: Esc, chạm chỗ trống, mở một app, chạm nút đóng bên phải hoặc vuốt từ mép trên xuống lần nữa.

## Lưu ý
- Wayfire `extra-gestures` dùng 3 ngón, nên `wayfire-gestures` không khai báo 3 ngón để tránh xung đột.
- Bốn dải 8 px chặn chạm sát mép. Ngoài dải này, evdev đọc thụ động nên ứng dụng vẫn có thể nhận cú vuốt.
- Chỉnh vùng cạnh và độ dài vuốt trong `wayfire-edge-swipe` (`EDGE`, `EDGE_BOTTOM`, `DETACH` = 0.08).
- Animation nhanh gấp đôi mặc định: scale 375ms, vswitch 150ms, animate 200ms (`[scale]`, `[vswitch]`, `[animate]` trong wayfire.ini).
- Đổi hình nền: `wayfire-wallpaper` (ngẫu nhiên) hoặc `wayfire-wallpaper ~/Wallpapers/ảnh.jpg`.
- Alt+Tab (switcher) có animation nhưng cần giữ Alt, cử chỉ không giữ phím được nên dùng scale (Super+P) cho màn hình tổng quan.
- Tên action wm-actions đã đối chiếu với binary plugin (`toggle_maximize`, `toggle_fullscreen`).
- Phím F20 (đóng), F21 (expo), F22 (launcher), F23 (fullscreen) được gửi bằng `wayfire-key` tới daemon `wayfire-keys` (bàn phím uinput ảo). `wtype` không kích hoạt được binding của Wayfire, dù gõ chữ bình thường.
- Login shell là fish: heredoc không dùng được trực tiếp, viết file rồi scp hoặc chạy bằng `bash`.
- Khôi phục config cơ bản: `cp wayfire.ini.bak-basic wayfire.ini` rồi scp lên arch và Super+R.
