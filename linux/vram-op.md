# Arch Linux: desktop nhẹ VRAM + điều khiển cảm ứng từ xa

Cập nhật: 24/12/2026

**Máy:** i9-13900 (có iGPU, đang tắt trong BIOS) · RTX 5070 12GB · 32GB DDR5 · Gigabyte Z790M AORUS ELITE AX · màn 4K 180Hz

**Mục tiêu:** giảm khoảng 1GB VRAM mà GNOME đang chiếm, và dùng PC từ điện thoại/tablet qua Artemis với cử chỉ giống điện thoại.

> Các đoạn cấu hình được ghép từ tài liệu và báo cáo của người dùng, **chưa chạy thử trên máy này**. Sao lưu trước khi sửa và giữ GNOME để có đường quay lại.

## 1. Kết luận nhanh

- **Màn hình:** giữ cắm vào 5070. Cổng trên mainboard chỉ đạt 4K60.
- **Việc đầu tiên:** thử profile `GLVidHeapReuseRatio` (mục 3). Có thể không cần đổi WM.
- **Nếu đổi WM:** Hyprland + hyprgrass + DankMaterialShell (DMS).
- **Host remote:** dùng Sunshine thay cho Apollo. Trên điện thoại vẫn dùng Artemis.
- **Nếu cần VRAM desktop gần bằng 0:** cắm thêm dây thứ hai từ mainboard và chạy desktop bằng iGPU ở 4K60.

## 2. Thứ tự thực hiện

- [ ] Đo VRAM hiện tại bằng `nvidia-smi`, lúc chỉ mở desktop
- [ ] Tạo profile NVIDIA, đăng nhập lại, đo lại
- [ ] Nếu desktop còn khoảng 300–500 MiB: có thể dừng ở đây
- [ ] Cài Hyprland song song với GNOME, thử vài ngày
- [ ] Cài hyprgrass và DMS, thử cử chỉ
- [ ] Cài Sunshine, kết nối bằng Artemis, stream màn thật trước
- [ ] Chỉ khi vẫn thiếu VRAM: bật iGPU và làm chế độ hai dây

## 3. Giảm VRAM bằng profile NVIDIA

Driver NVIDIA có thể giữ lại buffer đã giải phóng, làm VRAM của compositor phình lên.

Tạo thư mục:

```bash
sudo mkdir -p /etc/nvidia/nvidia-application-profiles-rc.d
```

Tạo file `/etc/nvidia/nvidia-application-profiles-rc.d/50-wayland.json`:

```json
{
  "rules": [
    { "pattern": { "feature": "procname", "matches": "gnome-shell" }, "profile": "wl" },
    { "pattern": { "feature": "cmdline", "matches": "Hyprland" }, "profile": "wl" },
    { "pattern": { "feature": "procname", "matches": "niri" }, "profile": "wl" }
  ],
  "profiles": [
    {
      "name": "wl",
      "settings": [ { "key": "GLVidHeapReuseRatio", "value": 0 } ]
    }
  ]
}
```

Đăng xuất rồi đăng nhập lại, sau đó chạy `nvidia-smi`.

Số liệu tham khảo từ người khác:

| Desktop | VRAM | Ghi chú |
|---|---|---|
| Hyprland | 235 MiB | Một máy RTX 3080, chưa tính shell |
| Quickshell | 264 MiB | Cùng máy trên. DMS cũng dùng Quickshell |
| Sunshine | 346 MiB | Cùng máy trên, khi có dùng Sunshine |
| niri | khoảng 100 MiB | Khi không gặp lỗi giữ buffer, chưa tính shell |

- Có người dùng Hyprland báo giảm từ 4GB xuống 250MB nhờ profile này.
- **Chưa có số liệu cho GNOME**, nên phần `gnome-shell` là thử nghiệm.
- VRAM vẫn có thể tăng dần sau nhiều giờ. Đăng nhập lại sẽ giải phóng.
- 1GB hiện tại có thể gồm cả trình duyệt, Xwayland và Sunshine. Nếu vậy, đổi WM sẽ không giúp nhiều.

## 4. Hyprland và cử chỉ

### Vì sao chọn Hyprland

niri nhẹ hơn, nhưng hyprgrass (plugin cử chỉ cảm ứng) chỉ chạy trên Hyprland. Cần Hyprland 0.55 trở lên với cấu hình Lua: `~/.config/hypr/hyprland.lua`.

### Cài đặt

```bash
sudo pacman -S --needed hyprland foot wvkbd cmake meson ninja cpio git gcc glm
hyprpm update
hyprpm add https://github.com/horriblename/hyprgrass
hyprpm enable hyprgrass
```

Nếu `wvkbd` không có trong repo, tìm trong AUR. Cài DMS theo hướng dẫn chính thức: https://danklinux.com/docs

Khi Hyprland khởi động, cần chạy `hyprpm reload -n` để nạp plugin. Xem cú pháp autostart trong wiki của đúng phiên bản đang dùng.

### Bảng cử chỉ

| Cử chỉ | Chức năng |
|---|---|
| Vuốt từ mép trên xuống | Bảng điều khiển (control center) |
| Vuốt từ mép dưới lên | Các cửa sổ đang mở (overview) |
| Vuốt 3 ngón xuống | Thông báo |
| Vuốt 3 ngón lên | Bật/tắt bàn phím ảo |
| Chạm 4 ngón | Danh sách app |
| Chạm 5 ngón | Terminal |
| Giữ 3 ngón rồi kéo | Di chuyển cửa sổ |

### Cấu hình (thêm vào `hyprland.lua`)

```lua
if hl.plugin.hyprgrass then
  hl.config({ plugin = { hyprgrass = { sensitivity = 4.0, edge_margin = 40 } } })

  local function g(p, cmd)
    hl.plugin.hyprgrass.bind({ pattern = p, action = hl.dsp.exec_cmd(cmd) })
  end

  g({kind="edge", origin="u", direction="d"}, "dms ipc call control-center toggle")
  g({kind="edge", origin="d", direction="u"}, "dms ipc call hypr toggleOverview")
  g({kind="swipe", fingers=3, direction="d"}, "dms ipc call notifications toggle")
  g({kind="swipe", fingers=3, direction="u"}, "pkill wvkbd-mobintl || wvkbd-mobintl")
  g({kind="tap", fingers=4}, "dms ipc call spotlight toggle")
  g({kind="tap", fingers=5}, "foot")

  hl.plugin.hyprgrass.bind({
    pattern = {kind="longpress", fingers=3},
    action = hl.dsp.window.drag(),
    mouse = true,
  })
end
```

### Lưu ý

- hyprgrass còn ở giai đoạn alpha. Luôn có bàn phím thật bên cạnh khi thử.
- Chạy lại `hyprpm update` sau mỗi lần nâng cấp Hyprland.
- Có plugin [dms-plugin-touch](https://github.com/Blakeinstein/dms-plugin-touch) cho phép chỉnh cử chỉ bằng giao diện, nhưng còn rất mới và ít người dùng.

## 5. Giao diện kiểu One UI / iOS

Chưa tìm thấy theme One UI hoàn chỉnh. DMS theo phong cách Material, có thể chỉnh lại:

- Bo góc 20–28 px, font Inter, icon squircle
- Dock nổi ở cạnh dưới, control center dạng ô lớn
- Blur nhẹ hoặc tắt, vì tốn thêm GPU
- Mở mỗi app toàn màn hình ở một workspace riêng, để overview gần giống màn hình đa nhiệm

Overview của DMS xếp theo workspace. Muốn có thẻ vuốt để đóng như iOS thì phải tự viết QML.

## 6. Remote: Sunshine + Artemis

- Apollo **chưa có màn hình ảo trên Linux**, chỉ có PR và fork thử nghiệm. Vì vậy dùng Sunshine làm host.
- Trong Artemis, chọn chế độ **multi-touch**, không dùng trackpad.
- Nếu chạm bị lệch: gán thiết bị `Touch passthrough` vào đúng màn hình.
- Chạm 3 ngón có thể bị client dùng để mở bàn phím, nên bảng trên dùng 4 và 5 ngón.
- Android có thể bắt cử chỉ vuốt mép trước. Khi đó tăng `edge_margin`, hoặc thêm `fingers=2` vào cử chỉ mép.

**Encoder:**

| Desktop chạy trên | Encoder nên dùng |
|---|---|
| 5070 | NVENC |
| iGPU | VAAPI |

**Màn hình ảo (headless):** có [script cho Hyprland](https://github.com/jhonsnake/sunshine-hyprland-virtual-display). Tuy nhiên, một máy RTX 3080 dùng màn headless đã bị VRAM tăng dần tới khoảng 9GB. Stream màn thật trước, sau đó mới thử headless và theo dõi `nvidia-smi`.

## 7. Dùng iGPU để giải phóng 5070

### Giới hạn của mainboard

| Cổng | Tối đa theo hãng |
|---|---|
| DisplayPort 1.2 | 4096x2304 @ 60Hz |
| HDMI | 4096x2160 @ 60Hz |

Đây là giới hạn phần cứng, không sửa được bằng cấu hình.

### So sánh các cách

| Cách | VRAM desktop trên 5070 | Nhận xét |
|---|---|---|
| Màn cắm 5070, 5070 render | Theo mục 3 | **Mặc định.** Đủ 4K180 |
| Hai dây, đổi input | Gần 0 khi dùng iGPU | Tốt cho AI, làm việc, remote ở 4K60 |
| Màn cắm 5070, iGPU render | Giảm nhưng không về 0 | Dễ giật ở 4K180, không khuyên dùng hằng ngày |

### Bật iGPU trong BIOS

Tên mục có thể khác tùy phiên bản:

- **Settings → IO Ports → Internal Graphics:** `Enabled`
- **Initial Display Output:** `PCIe 1 Slot`

Cài gói và kiểm tra:

```bash
sudo pacman -S --needed mesa vulkan-intel intel-media-driver nvidia-prime
lspci -d ::03xx
ls -l /dev/dri/by-path
```

iGPU Intel thường ở `0000:00:02.0`, card rời thường ở `0000:01:00.0`. Hãy đối chiếu với kết quả thật trước khi dùng các đoạn dưới.

### GNOME

Tạo `/etc/udev/rules.d/61-mutter-primary-gpu.rules` rồi khởi động lại:

```
SUBSYSTEM=="drm", ENV{DEVTYPE}=="drm_minor", KERNELS=="0000:00:02.0", TAG+="mutter-device-preferred-primary"
```

- Nếu bật iGPU mà màn vẫn cắm 5070 và desktop bị giật, đổi địa chỉ trong rule sang 5070.
- [gpu-vacate](https://github.com/matthewlenz/gpu-vacate) chuyển GNOME qua lại giữa hai GPU mà không cần khởi động lại, và có thể tự đổi input màn hình. Cần GNOME 48+. Tác giả chưa thử với iGPU Intel + NVIDIA.

### Hyprland

Tạo `/etc/udev/rules.d/60-gpu-symlink.rules`:

```
KERNEL=="card*", SUBSYSTEM=="drm", KERNELS=="0000:00:02.0", SYMLINK+="dri/intel-igpu"
KERNEL=="card*", SUBSYSTEM=="drm", KERNELS=="0000:01:00.0", SYMLINK+="dri/nvidia-dgpu"
```

Nạp lại:

```bash
sudo udevadm control --reload
sudo udevadm trigger
ls -l /dev/dri/
```

Trong `hyprland.lua`, chọn **một** dòng rồi đăng nhập lại:

```lua
-- Màn cắm mainboard, chạy bằng iGPU
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu")

-- Màn cắm 5070, chạy bằng 5070
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/nvidia-dgpu")

-- Màn cắm 5070, iGPU render
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu:/dev/dri/nvidia-dgpu")
```

### niri

Kiểm tra đúng số `renderD` của iGPU:

```
debug {
    render-drm-device "/dev/dri/renderD128"
}
```

### Chạy game bằng 5070 khi desktop ở iGPU

Launch option trong Steam:

```
prime-run %command%
```

## 8. Xử lý sự cố

| Hiện tượng | Thử |
|---|---|
| Màn đen sau khi đổi GPU | Vào TTY (`Ctrl+Alt+F3`), xóa rule hoặc dòng `AQ_DRM_DEVICES` vừa thêm, khởi động lại |
| Cảm ứng bị treo | Dùng bàn phím, chạy `hyprpm disable hyprgrass`, đăng nhập lại |
| Cử chỉ mất sau khi cập nhật | `hyprpm update` |
| Lệnh DMS không chạy | `dms ipc list` để xem lệnh hiện có |
| VRAM tăng dần | Xem tiến trình nào tăng trong `nvidia-smi`, tắt màn headless, đăng nhập lại |
| Game chạy trên iGPU | Thêm `prime-run` |

## 9. Nguồn

- hyprgrass: https://github.com/horriblename/hyprgrass/blob/main/docs/configuration.md
- Lệnh DMS: https://danklinux.com/docs/1.5/dankmaterialshell/keybinds-ipc
- Hyprland nhiều GPU: https://wiki.hypr.land/Configuring/Advanced-and-Cool/Multi-GPU/
- Hyprland tốn VRAM trên NVIDIA: https://github.com/hyprwm/Hyprland/discussions/10517
- niri trên NVIDIA: https://github.com/niri-wm/niri/issues/1962
- Lỗi VRAM với màn headless: https://github.com/NVIDIA/open-gpu-kernel-modules/issues/1650
- Apollo và màn hình ảo trên Linux: https://github.com/ClassicOldSong/Apollo/discussions/1516
- Cảm ứng của Sunshine trên Wayland: https://github.com/SunshineStream/Sunshine/issues/5371
- Tag GPU chính của GNOME: https://gitlab.gnome.org/GNOME/mutter/-/merge_requests/1562
- Manual mainboard: https://www.bhphotovideo.com/lit_files/1170772.pdf