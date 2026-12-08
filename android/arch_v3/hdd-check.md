D\u01b0\u1edbi \u0111\u00e2y l\u00e0 quy tr\u00ecnh ki\u1ec3m tra theo th\u1ee9 t\u1ef1, t\u1eeb d\u1ec5 \u0111\u1ebfn kh\u00f3 qua m\u1eb7t. L\u01b0u \u00fd: b\u1ea1n \u0111ang d\u00f9ng `-d sat` qua c\u1ea7u USB, m\u1ed9t s\u1ed1 bridge ch\u1eb7n c\u00e1c log n\u00e2ng cao (FARM, devstat). N\u1ebfu \u0111\u01b0\u1ee3c, h\u00e3y c\u1eafm SATA tr\u1ef1c ti\u1ebfp \u0111\u1ec3 ki\u1ec3m tra ch\u00ednh x\u00e1c nh\u1ea5t.

## 1. \u0110\u1ed1i chi\u1ebfu danh t\u00ednh \u1ed5 (ch\u1ed1ng "\u0111\u1ed9i l\u1ed1t")

```bash
sudo smartctl -d sat -i /dev/block/sdh
sudo hdparm -I /dev/block/sdh
```

C\u1ea7n so s\u00e1nh m\u1ea5y th\u1ee9 sau:

- **Serial, model, firmware** b\u00e1o trong ph\u1ea7n m\u1ec1m ph\u1ea3i kh\u1edbp v\u1edbi tem d\u00e1n tr\u00ean \u1ed5. L\u1ec7ch l\u00e0 d\u1ea5u hi\u1ec7u r\u00f5 r\u00e0ng c\u1ee7a vi\u1ec7c \u1ed5 b\u1ecb tr\u00e1o ho\u1eb7c firmware b\u1ecb s\u1eeda.
- **WWN (World Wide Name)** ch\u1ee9a m\u00e3 OUI c\u1ee7a h\u00e3ng (v\u00ed d\u1ee5 Seagate `5000c5`, WD/HGST `5000cca` / `50014ee`, Toshiba `500003`). OUI kh\u00f4ng kh\u1edbp h\u00e3ng tr\u00ean tem th\u00ec c\u00f3 v\u1ea5n \u0111\u1ec1.
- **Tra serial tr\u00ean trang b\u1ea3o h\u00e0nh c\u1ee7a h\u00e3ng** (Seagate, WD, Toshiba). Ng\u00e0y b\u1eaft \u0111\u1ea7u b\u1ea3o h\u00e0nh cho bi\u1ebft tu\u1ed5i th\u1eadt c\u1ee7a \u1ed5, r\u1ea5t kh\u00f3 l\u00e0m gi\u1ea3. N\u1ebfu b\u00e1o "OEM/system drive" th\u00ec \u0111\u00f3 th\u01b0\u1eddng l\u00e0 \u1ed5 th\u00e1o t\u1eeb server.
- **Tra model \u0111\u1ec3 bi\u1ebft \u1ed5 l\u00e0 CMR hay SMR.** \u1ed4 SMR (v\u00ed d\u1ee5 WD Red non-Plus \u0111u\u00f4i EFAX) r\u1ea5t t\u1ec7 khi d\u00f9ng v\u1edbi ZFS/RAID rebuild, n\u00ean tr\u00e1nh cho NAS.

## 2. Ph\u00e1t hi\u1ec7n reset SMART (tr\u00f2 ph\u1ed5 bi\u1ebfn nh\u1ea5t)

K\u1ebb gian th\u01b0\u1eddng reset c\u00e1c thu\u1ed9c t\u00ednh SMART v\u1ec1 0 \u0111\u1ec3 \u1ed5 tr\u00f4ng nh\u01b0 m\u1edbi, nh\u01b0ng th\u01b0\u1eddng qu\u00ean c\u00e1c log kh\u00e1c. H\u00e3y so s\u00e1nh nhi\u1ec1u ngu\u1ed3n v\u1edbi nhau:

```bash
sudo smartctl -d sat -x /dev/block/sdh > smart_full.txt
```

Sau \u0111\u00f3 xem c\u00e1c ph\u1ea7n sau trong file:

**a) FARM log (ch\u1ec9 Seagate, c\u1ea7n smartmontools \u2265 7.4):**
```bash
sudo smartctl -d sat -l farm /dev/block/sdh
```
\u0110\u00e2y l\u00e0 c\u00e1ch \u0111\u00e3 ph\u00e1t hi\u1ec7n v\u1ee5 \u1ed5 Seagate t\u1eeb tr\u1ea1i \u0111\u00e0o Chia b\u1ecb b\u00e1n l\u1ea1i nh\u01b0 m\u1edbi n\u0103m 2025. N\u1ebfu "Power on Hours" trong FARM l\u1edbn h\u01a1n nhi\u1ec1u so v\u1edbi thu\u1ed9c t\u00ednh SMART s\u1ed1 9, \u1ed5 \u0111\u00e3 b\u1ecb reset.

**b) Device Statistics (m\u1ecdi h\u00e3ng):**
```bash
sudo smartctl -d sat -l devstat /dev/block/sdh
```
So s\u00e1nh "Power-on Hours", "Lifetime Power-On Resets", "Logical Sectors Written/Read" v\u1edbi SMART attribute 9 v\u00e0 12. N\u1ebfu \u1ed5 b\u00e1o ch\u1ec9 ch\u1ea1y 50 gi\u1edd nh\u01b0ng \u0111\u00e3 ghi h\u00e0ng tr\u0103m TB, \u0111\u00f3 l\u00e0 b\u1ea5t th\u01b0\u1eddng.

**c) Error log v\u00e0 self-test log:**
```bash
sudo smartctl -d sat -l xerror /dev/block/sdh
sudo smartctl -d sat -l selftest /dev/block/sdh
```
M\u1ed7i m\u1ee5c trong log c\u00f3 ghi "LifeTime(hours)". N\u1ebfu c\u00f3 m\u1ee5c ghi s\u1ed1 gi\u1edd **l\u1edbn h\u01a1n** Power_On_Hours hi\u1ec7n t\u1ea1i, ch\u1eafc ch\u1eafn SMART \u0111\u00e3 b\u1ecb reset.

**d) C\u00e1c ch\u1ec9 s\u1ed1 ph\u1ee5:** Seagate c\u00f3 attribute 240 (Head_Flying_Hours), m\u1ecdi \u1ed5 c\u00f3 193 (Load_Cycle_Count). Load cycle h\u00e0ng ch\u1ee5c ngh\u00ecn m\u00e0 gi\u1edd ch\u1ea1y r\u1ea5t th\u1ea5p l\u00e0 \u0111\u00e1ng ng\u1edd.

## 3. C\u00e1c thu\u1ed9c t\u00ednh SMART quan tr\u1ecdng

| ID | T\u00ean | Y\u00eau c\u1ea7u |
|---|---|---|
| 5 | Reallocated_Sector_Ct | Ph\u1ea3i = 0. Kh\u00e1c 0 l\u00e0 \u0111\u00e3 c\u00f3 sector h\u1ecfng \u0111\u01b0\u1ee3c thay th\u1ebf |
| 197 | Current_Pending_Sector | Ph\u1ea3i = 0. Sector \u0111ang ch\u1edd x\u1eed l\u00fd, r\u1ea5t x\u1ea5u |
| 198 | Offline_Uncorrectable | Ph\u1ea3i = 0 |
| 187 | Reported_Uncorrect | Ph\u1ea3i = 0 |
| 188 | Command_Timeout | N\u00ean = 0 ho\u1eb7c r\u1ea5t th\u1ea5p |
| 10 | Spin_Retry_Count | Ph\u1ea3i = 0, kh\u00e1c 0 l\u00e0 motor c\u00f3 v\u1ea5n \u0111\u1ec1 |
| 199 | UDMA_CRC_Error_Count | L\u1ed7i c\u00e1p/bridge, kh\u00f4ng ph\u1ea3i l\u1ed7i \u1ed5, nh\u01b0ng n\u00ean theo d\u00f5i |
| 9, 12, 193 | Gi\u1edd ch\u1ea1y, s\u1ed1 l\u1ea7n b\u1eadt, load cycle | \u0110\u1ed1i chi\u1ebfu v\u1edbi nhau nh\u01b0 m\u1ee5c 2 |

Ri\u00eang Seagate, raw value c\u1ee7a attribute 1 v\u00e0 7 l\u00e0 s\u1ed1 \u0111\u00f3ng g\u00f3i, kh\u00f4ng \u0111\u1ecdc tr\u1ef1c ti\u1ebfp \u0111\u01b0\u1ee3c, n\u00ean \u0111\u1eebng ho\u1ea3ng khi th\u1ea5y s\u1ed1 l\u1edbn.

## 4. Ki\u1ec3m tra dung l\u01b0\u1ee3ng b\u1ecb can thi\u1ec7p (HPA/DCO)

```bash
sudo hdparm -N /dev/block/sdh            # HPA: max sectors vs native
sudo hdparm --dco-identify /dev/block/sdh  # DCO: dung l\u01b0\u1ee3ng g\u1ed1c nh\u00e0 m\u00e1y
```

So s\u00e1nh s\u1ed1 sector v\u1edbi th\u00f4ng s\u1ed1 ch\u00ednh th\u1ee9c c\u1ee7a model. N\u1ebfu HPA/DCO \u0111ang \u1ea9n m\u1ed9t ph\u1ea7n \u1ed5, c\u00f3 th\u1ec3 ai \u0111\u00f3 \u0111\u00e3 gi\u1ea5u v\u00f9ng l\u1ed7i ho\u1eb7c \u0111\u1ed5i dung l\u01b0\u1ee3ng.

## 5. Burn-in: ki\u1ec3m tra th\u1ef1c t\u1ebf to\u00e0n b\u1ec1 m\u1eb7t

\u0110\u00e2y l\u00e0 b\u01b0\u1edbc quan tr\u1ecdng nh\u1ea5t, v\u00ec ph\u1ea7n m\u1ec1m c\u00f3 th\u1ec3 b\u1ecb l\u1eeba nh\u01b0ng ghi/\u0111\u1ecdc to\u00e0n b\u1ed9 \u1ed5 th\u00ec kh\u00f4ng. **L\u1ec7nh n\u00e0y x\u00f3a to\u00e0n b\u1ed9 d\u1eef li\u1ec7u.**

```bash
# 1. Ch\u1ee5p SMART ban \u0111\u1ea7u
sudo smartctl -d sat -A /dev/block/sdh > before.txt

# 2. Short test r\u1ed3i long test
sudo smartctl -d sat -t short /dev/block/sdh
sudo smartctl -d sat -t long /dev/block/sdh

# 3. Ghi/\u0111\u1ecdc to\u00e0n b\u1ed9 b\u1ec1 m\u1eb7t v\u1edbi 4 m\u1eabu (r\u1ea5t l\u00e2u, v\u00e0i ng\u00e0y v\u1edbi \u1ed5 l\u1edbn)
sudo badblocks -b 4096 -wsv -o badblocks.txt /dev/block/sdh

# 4. Long test l\u1ea7n n\u1eefa v\u00e0 so s\u00e1nh SMART
sudo smartctl -d sat -t long /dev/block/sdh
sudo smartctl -d sat -A /dev/block/sdh > after.txt
diff before.txt after.txt
```

V\u1edbi \u1ed5 tr\u00ean 16TB, d\u00f9ng `-b 8192` v\u00ec badblocks gi\u1edbi h\u1ea1n s\u1ed1 block 32-bit. Ch\u1ea1y trong tmux ho\u1eb7c service dinit nh\u01b0 l\u1ea7n tr\u01b0\u1edbc v\u00ec badblocks ph\u1ea3i gi\u1eef ti\u1ebfn tr\u00ecnh ch\u1ea1y li\u00ean t\u1ee5c (kh\u00e1c v\u1edbi `smartctl -t`).

Sau burn-in, n\u1ebfu attribute 5, 197, 198 t\u0103ng l\u00ean d\u00f9 ch\u1ec9 1, \u0111\u1eebng d\u00f9ng \u1ed5 \u0111\u00f3 cho NAS.

## 6. Ki\u1ec3m tra hi\u1ec7u n\u0103ng

```bash
sudo hdparm -t /dev/block/sdh
```

T\u1ed1c \u0111\u1ed9 \u0111\u1ecdc tu\u1ea7n t\u1ef1 qu\u00e1 th\u1ea5p so v\u1edbi th\u00f4ng s\u1ed1 c\u1ee7a model c\u00f3 th\u1ec3 l\u00e0 d\u1ea5u hi\u1ec7u \u0111\u1ea7u \u0111\u1ecdc y\u1ebfu ho\u1eb7c \u1ed5 SMR. Trong l\u00fac burn-in, h\u00e3y \u0111\u1ec3 \u00fd ti\u1ebfng \u1ed3n: ti\u1ebfng "click" l\u1eb7p l\u1ea1i l\u00e0 d\u1ea5u hi\u1ec7u \u0111\u1ea7u \u0111\u1ecdc h\u1ecfng.

## Gi\u1edbi h\u1ea1n c\u1ea7n bi\u1ebft

Th\u1ee3 chuy\u00ean nghi\u1ec7p c\u00f3 thi\u1ebft b\u1ecb nh\u01b0 PC-3000 c\u00f3 th\u1ec3 s\u1eeda c\u1ea3 firmware, k\u1ec3 c\u1ea3 FARM log. V\u00ec v\u1eady kh\u00f4ng c\u00f3 l\u1ec7nh n\u00e0o \u0111\u1ea3m b\u1ea3o 100%. Hai th\u1ee9 kh\u00f3 l\u00e0m gi\u1ea3 nh\u1ea5t l\u00e0 **tra serial b\u1ea3o h\u00e0nh tr\u00ean trang h\u00e3ng** v\u00e0 **burn-in to\u00e0n b\u1ec1 m\u1eb7t**. N\u1ebfu \u1ed5 qua \u0111\u01b0\u1ee3c c\u1ea3 hai, b\u1ea1n c\u00f3 th\u1ec3 y\u00ean t\u00e2m kh\u00e1 nhi\u1ec1u. V\u1edbi NAS, h\u00e3y lu\u00f4n d\u00f9ng RAID/ZFS c\u00f3 d\u01b0 th\u1eeba v\u00e0 b\u1eadt gi\u00e1m s\u00e1t SMART \u0111\u1ecbnh k\u1ef3 (`smartd`) \u0111\u1ec3 ph\u00e1t hi\u1ec7n s\u1edbm khi \u1ed5 b\u1eaft \u0111\u1ea7u xu\u1ed1ng c\u1ea5p.
