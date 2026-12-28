# niri: điều khiển bằng cử chỉ qua Artemis (Sunshine) + app drawer dạng lưới

File đi kèm trong thư mục này: `niri-gestures` (lisgd, nhiều ngón), `niri-edge-swipe` (python, vuốt cạnh 1 ngón), `70-sunshine-touch.rules` (udev).

## Yêu cầu
- Host: niri, sunshine (tự tạo thiết bị `libvirtualhid Touchscreen`)
- Client: Artemis trên tablet, bật **native touch / multi-touch passthrough**

## 1. Cài gói
```bash
sudo pacman -S libinput-tools nwg-drawer python-evdev
yay -S lisgd
```

## 2. Cấp quyền đọc touchscreen ảo (không cần nhóm `input`)
Tên file phải bắt đầu bằng số < 73, nếu không `uaccess` không có tác dụng (`99-` không chạy).
```bash
sudo cp 70-sunshine-touch.rules /etc/udev/rules.d/
sudo udevadm control --reload; sudo udevadm trigger -s input
```
Nội dung:
```
SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="libvirtualhid Touchscreen", TAG+="uaccess", MODE="0660"
```
Kiểm tra (`eventXX` lấy từ `grep -A4 Touchscreen /proc/bus/input/devices`):
```bash
getfacl /dev/input/eventXX | grep $USER             # phải thấy user:<tên>:rw-
libinput debug-events --device /dev/input/eventXX   # chạm thử, phải thấy TOUCH_DOWN/MOTION
```

## 3. Script
```bash
install -Dm755 niri-gestures niri-edge-swipe -t ~/.local/bin/
```
Script tự tìm thiết bị theo tên (số event đổi sau reboot cũng không sao), tắt lisgd cũ rồi chạy lisgd.

```bash
#!/bin/bash
# Cử chỉ cảm ứng (Artemis/Sunshine touchscreen) -> niri actions
name="libvirtualhid Touchscreen"
for i in {1..60}; do
  dev=$(awk -v n="\"$name\"" '/^N:/{f=index($0,n)} f&&/^H:/{match($0,/event[0-9]+/);print "/dev/input/" substr($0,RSTART,RLENGTH);exit}' /proc/bus/input/devices)
  [ -n "$dev" ] && [ -r "$dev" ] && break
  sleep 2
done
[ -r "$dev" ] || { echo "không đọc được $name ($dev)" >&2; exit 1; }
A="niri msg action"
pkill -x lisgd
exec lisgd -d "$dev" \
  -g "3,RL,*,*,R,$A focus-column-right" \
  -g "3,LR,*,*,R,$A focus-column-left" \
  -g "3,DU,*,*,R,$A focus-workspace-down" \
  -g "3,UD,*,*,R,$A focus-workspace-up" \
  -g "4,DU,*,*,R,$A toggle-overview" \
  -g "4,UD,*,*,R,$A close-window" \
  -g "4,RL,*,*,R,$A move-column-right" \
  -g "4,LR,*,*,R,$A move-column-left" \
  -g "2,DU,B,*,R,pkill nwg-drawer || nwg-drawer -fm nautilus -term alacritty" \
  -g "2,UD,T,*,R,$A maximize-column" \
  -g "2,RL,R,*,R,$A switch-preset-column-width" \
  -g "2,LR,L,*,R,$A fullscreen-window"
```

## 4. Tự chạy khi vào niri
Thêm vào `~/.config/niri/config.kdl`, sau `spawn-at-startup "waybar"`:
```kdl
spawn-at-startup "/home/<user>/.local/bin/niri-gestures"
spawn-at-startup "/home/<user>/.local/bin/niri-edge-swipe"
```
```bash
niri validate
```
Muốn chạy thử ngay mà không cần đăng nhập lại: `~/.local/bin/niri-gestures &` trong terminal của phiên niri.

## Bảng cử chỉ
| Ngón | Vuốt | Hành động |
|---|---|---|
| 3 | ← / → | đổi cột |
| 3 | ↑ / ↓ | đổi workspace |
| 4 | ↑ | overview |
| 4 | ↓ | đóng cửa sổ |
| 4 | ← / → | di chuyển cột |
| 2 | ↑ từ mép dưới | mở/đóng nwg-drawer (lưới app) |
| 2 | ↓ từ mép trên | maximize cột |
| 2 | ← từ mép phải | đổi độ rộng cột |
| 2 | → từ mép trái | fullscreen |
| 1 | từ cạnh trái/phải vào trong, **nửa dưới** | đóng cửa sổ |
| 1 | từ cạnh trái/phải vào trong, **nửa trên** | về cửa sổ trước |

Đóng nwg-drawer: Esc, chạm vào chỗ trống, mở một app, hoặc vuốt 2 ngón lên từ mép dưới lần nữa.

Cử chỉ 2 ngón chỉ ăn khi bắt đầu từ mép, nên cuộn hay zoom 2 ngón trong app vẫn bình thường.

## Lưu ý
- Cả hai script chỉ đọc thụ động, không chặn touch: app dưới ngón tay vẫn nhận cú vuốt. Vuốt cạnh 1 ngón trong Brave có thể kích hoạt back/forward.
- Chỉnh vùng cạnh, độ dài vuốt trong `niri-edge-swipe` (`EDGE`, `MIN_DX`, `MAX_TIME`).
- `niri msg` cần `NIRI_SOCKET`, nên chạy script trong phiên niri, không chạy qua ssh.
- Dùng nwg-drawer thay fuzzel: fuzzel không hỗ trợ cảm ứng (vuốt trong đó bị ngược), nwg-drawer (GTK) thì có.
- Login shell là fish: heredoc `<<EOF` không dùng được, phải viết file rồi scp hoặc chạy bằng `bash`.
- Bản sao lưu config cũ trên archw: `~/.config/niri/config.kdl.bak-gestures`.
