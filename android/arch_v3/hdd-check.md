Dưới đây là quy trình kiểm tra theo thứ tự, từ dễ đến khó qua mặt. Lưu ý: bạn đang dùng `-d sat` qua cầu USB, một số bridge chặn các log nâng cao (FARM, devstat). Nếu được, hãy cắm SATA trực tiếp để kiểm tra chính xác nhất.

## 1. Đối chiếu danh tính ổ (chống "đội lốt")

```bash
sudo smartctl -d sat -i /dev/block/sdh
sudo hdparm -I /dev/block/sdh
```

Cần so sánh mấy thứ sau:

- **Serial, model, firmware** báo trong phần mềm phải khớp với tem dán trên ổ. Lệch là dấu hiệu rõ ràng của việc ổ bị tráo hoặc firmware bị sửa.
- **WWN (World Wide Name)** chứa mã OUI của hãng (ví dụ Seagate `5000c5`, WD/HGST `5000cca` / `50014ee`, Toshiba `500003`). OUI không khớp hãng trên tem thì có vấn đề.
- **Tra serial trên trang bảo hành của hãng** (Seagate, WD, Toshiba). Ngày bắt đầu bảo hành cho biết tuổi thật của ổ, rất khó làm giả. Nếu báo "OEM/system drive" thì đó thường là ổ tháo từ server.
- **Tra model để biết ổ là CMR hay SMR.** Ổ SMR (ví dụ WD Red non-Plus đuôi EFAX) rất tệ khi dùng với ZFS/RAID rebuild, nên tránh cho NAS.

## 2. Phát hiện reset SMART (trò phổ biến nhất)

Kẻ gian thường reset các thuộc tính SMART về 0 để ổ trông như mới, nhưng thường quên các log khác. Hãy so sánh nhiều nguồn với nhau:

```bash
sudo smartctl -d sat -x /dev/block/sdh > smart_full.txt
```

Sau đó xem các phần sau trong file:

**a) FARM log (chỉ Seagate, cần smartmontools ≥ 7.4):**
```bash
sudo smartctl -d sat -l farm /dev/block/sdh
```
Đây là cách đã phát hiện vụ ổ Seagate từ trại đào Chia bị bán lại như mới năm 2025. Nếu "Power on Hours" trong FARM lớn hơn nhiều so với thuộc tính SMART số 9, ổ đã bị reset.

**b) Device Statistics (mọi hãng):**
```bash
sudo smartctl -d sat -l devstat /dev/block/sdh
```
So sánh "Power-on Hours", "Lifetime Power-On Resets", "Logical Sectors Written/Read" với SMART attribute 9 và 12. Nếu ổ báo chỉ chạy 50 giờ nhưng đã ghi hàng trăm TB, đó là bất thường.

**c) Error log và self-test log:**
```bash
sudo smartctl -d sat -l xerror /dev/block/sdh
sudo smartctl -d sat -l selftest /dev/block/sdh
```
Mỗi mục trong log có ghi "LifeTime(hours)". Nếu có mục ghi số giờ **lớn hơn** Power_On_Hours hiện tại, chắc chắn SMART đã bị reset.

**d) Các chỉ số phụ:** Seagate có attribute 240 (Head_Flying_Hours), mọi ổ có 193 (Load_Cycle_Count). Load cycle hàng chục nghìn mà giờ chạy rất thấp là đáng ngờ.

## 3. Các thuộc tính SMART quan trọng

| ID | Tên | Yêu cầu |
|---|---|---|
| 5 | Reallocated_Sector_Ct | Phải = 0. Khác 0 là đã có sector hỏng được thay thế |
| 197 | Current_Pending_Sector | Phải = 0. Sector đang chờ xử lý, rất xấu |
| 198 | Offline_Uncorrectable | Phải = 0 |
| 187 | Reported_Uncorrect | Phải = 0 |
| 188 | Command_Timeout | Nên = 0 hoặc rất thấp |
| 10 | Spin_Retry_Count | Phải = 0, khác 0 là motor có vấn đề |
| 199 | UDMA_CRC_Error_Count | Lỗi cáp/bridge, không phải lỗi ổ, nhưng nên theo dõi |
| 9, 12, 193 | Giờ chạy, số lần bật, load cycle | Đối chiếu với nhau như mục 2 |

Riêng Seagate, raw value của attribute 1 và 7 là số đóng gói, không đọc trực tiếp được, nên đừng hoảng khi thấy số lớn.

## 4. Kiểm tra dung lượng bị can thiệp (HPA/DCO)

```bash
sudo hdparm -N /dev/block/sdh            # HPA: max sectors vs native
sudo hdparm --dco-identify /dev/block/sdh  # DCO: dung lượng gốc nhà máy
```

So sánh số sector với thông số chính thức của model. Nếu HPA/DCO đang ẩn một phần ổ, có thể ai đó đã giấu vùng lỗi hoặc đổi dung lượng.

## 5. Burn-in: kiểm tra thực tế toàn bề mặt

Đây là bước quan trọng nhất, vì phần mềm có thể bị lừa nhưng ghi/đọc toàn bộ ổ thì không. **Lệnh này xóa toàn bộ dữ liệu.**

```bash
# 1. Chụp SMART ban đầu
sudo smartctl -d sat -A /dev/block/sdh > before.txt

# 2. Short test rồi long test
sudo smartctl -d sat -t short /dev/block/sdh
sudo smartctl -d sat -t long /dev/block/sdh

# 3. Ghi/đọc toàn bộ bề mặt với 4 mẫu (rất lâu, vài ngày với ổ lớn)
sudo badblocks -b 4096 -wsv -o badblocks.txt /dev/block/sdh

# 4. Long test lần nữa và so sánh SMART
sudo smartctl -d sat -t long /dev/block/sdh
sudo smartctl -d sat -A /dev/block/sdh > after.txt
diff before.txt after.txt
```

Với ổ trên 16TB, dùng `-b 8192` vì badblocks giới hạn số block 32-bit. Chạy trong tmux hoặc service dinit như lần trước vì badblocks phải giữ tiến trình chạy liên tục (khác với `smartctl -t`).

Sau burn-in, nếu attribute 5, 197, 198 tăng lên dù chỉ 1, đừng dùng ổ đó cho NAS.

## 6. Kiểm tra hiệu năng

```bash
sudo hdparm -t /dev/block/sdh
```

Tốc độ đọc tuần tự quá thấp so với thông số của model có thể là dấu hiệu đầu đọc yếu hoặc ổ SMR. Trong lúc burn-in, hãy để ý tiếng ồn: tiếng "click" lặp lại là dấu hiệu đầu đọc hỏng.

## Giới hạn cần biết

Thợ chuyên nghiệp có thiết bị như PC-3000 có thể sửa cả firmware, kể cả FARM log. Vì vậy không có lệnh nào đảm bảo 100%. Hai thứ khó làm giả nhất là **tra serial bảo hành trên trang hãng** và **burn-in toàn bề mặt**. Nếu ổ qua được cả hai, bạn có thể yên tâm khá nhiều. Với NAS, hãy luôn dùng RAID/ZFS có dư thừa và bật giám sát SMART định kỳ (`smartd`) để phát hiện sớm khi ổ bắt đầu xuống cấp.
