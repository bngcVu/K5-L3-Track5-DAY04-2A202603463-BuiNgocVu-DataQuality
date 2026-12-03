# Kiểm tra chất lượng dữ liệu tuần 48 (23–29/11/2026)

**Tóm tắt:** Tôi đã kiểm 363 dòng chuyến đi và 322 dòng thanh toán, so với thời điểm trích 2026-11-30 06:00. Tìm thấy 15 loại lỗi trên cả sáu chiều. Nặng nhất là sai lệch tiền: 15 thanh toán của đối tác HK02 ghi theo nghìn đồng (`don_vi = nghin_VND`), 3 chuyến bị nhân đôi, 2 chuyến có giá âm và 6 chuyến hoàn thành không có giá cũng không có thanh toán. Vì vậy báo cáo doanh thu và đối soát thanh toán tuần 48 (đặc biệt với HK02) chưa dùng được nếu không xử lý trước.

## 1. Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 4 | `gia_cuoc_vnd` từ 26 đến 107 trên chuyến hoàn thành của đối tác HK02 (nhiều khả năng ghi theo nghìn đồng) |
| Đầy đủ | 16 | 0 | Chuyến `hoan_thanh` thiếu `gia_cuoc_vnd` (6) hoặc `tai_xe_id` (4); chuyến hoàn thành, không có mã khuyến mãi, không có thanh toán `thanh_cong` (6, đúng 6 chuyến thiếu giá) |
| Nhất quán | 9 | 0 | `ket_thuc_luc` < `dat_luc` (4); `so_tien` khác `gia_cuoc_vnd` của cùng `chuyen_id` (3); `kenh` là đối tác nhưng `doi_tac_id` trống (2) |
| Kịp thời | 18 | 0 | `ghi_nhan_luc` − `ket_thuc_luc` > 2 giờ (trễ 26–48 giờ), tất cả là chuyến đặt ngày 25/11 |
| Duy nhất | 8 | 0 | `chuyen_id` lặp (3); `tai_xe_id` có hậu tố `-B` (5 dòng: TX0041-B, TX0023-B) |
| Hợp lệ | 29 | 0 | `trang_thai = 'hoan thanh'` (3); `kenh` ∈ {`app`, `Doi tac`} (5); `gia_cuoc_vnd` âm (2); `ket_thuc_luc` sau thời điểm trích (2); `don_vi = nghin_VND` (15); `thoi_diem` thanh toán sau thời điểm trích (2) |

Số liệu trên lấy từ đầu ra của `scripts/profile.py`, cộng thêm 10 phát hiện tôi kiểm bổ sung bằng một đoạn Python riêng, vì script không kiểm những điều này (đánh dấu "bổ sung" bên dưới).

## 2. Chi tiết

### 2a. Đầu ra gốc của script (giữ nguyên)

Lệnh: `python -X utf8 scripts/profile.py ../../../du-lieu/chuyen_di_tuan48.csv --thanh-toan ../../../du-lieu/thanh_toan_tuan48.csv --ngay-trich "2026-11-30 06:00"`

```
# Hồ sơ: ../../../du-lieu/chuyen_di_tuan48.csv
Số dòng: 363 · Thời điểm trích dùng để so: 2026-11-30 06:00

## Hồ sơ cột
| cột | rỗng | số giá trị khác nhau | min | max |
|---|---|---|---|---|
| chuyen_id | 0 | 360 | CX48001 | CX48360 |
| hanh_khach_id | 0 | 292 | HK00001 | HK00900 |
| tai_xe_id | 4 | 61 | TX0001 | TX0060 |
| kenh | 0 | 5 | Doi tac | ung_dung |
| doi_tac_id | 269 | 3 | HK02 | TT03 |
| trang_thai | 0 | 3 | hoan thanh | huy |
| ma_khuyen_mai | 360 | 1 | FREE100 | FREE100 |
| dat_luc | 0 | 346 | 2026-11-23 06:01 | 2026-11-29 22:55 |
| ket_thuc_luc | 29 | 328 | 2026-11-23 06:18 | 2026-12-29 19:43 |
| gia_cuoc_vnd | 35 | 129 | -145000 | 160000 |
| ghi_nhan_luc | 0 | 353 | 2026-11-23 06:33 | 2026-11-29 23:25 |

## Phát hiện theo chiều
- Chính xác: 0 lỗi, 4 nghi vấn
- Đầy đủ: 10 lỗi, 0 nghi vấn
- Nhất quán: 7 lỗi, 0 nghi vấn
- Kịp thời: 18 lỗi, 0 nghi vấn
- Duy nhất: 8 lỗi, 0 nghi vấn
- Hợp lệ: 27 lỗi, 0 nghi vấn

## Chi tiết (số dòng dữ liệu, không tính dòng tiêu đề; TT: là file thanh toán)
| dòng | chiều | mức | cột | mô tả |
|---|---|---|---|---|
| 2 | Hợp lệ | LOI | trang_thai | 'hoan thanh' ngoài danh sách ['hoan_thanh', 'huy'] |
| 12 | Duy nhất | LOI | tai_xe_id | TX0041-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 23 | Chính xác | GHI_CHU | gia_cuoc_vnd | giá 0 có mã FREE100: có vẻ hợp lệ, không tính là lỗi |
| 31 | Duy nhất | LOI | tai_xe_id | TX0041-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 39 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-23 20:47 trước lúc đặt 2026-11-23 20:59 |
| 72 | Duy nhất | LOI | tai_xe_id | TX0023-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 78 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 94 | Duy nhất | LOI | tai_xe_id | TX0023-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 98 | Đầy đủ | LOI | tai_xe_id | chuyến hoàn thành thiếu tai_xe_id |
| 104 | Hợp lệ | LOI | gia_cuoc_vnd | giá cước âm (-103000) |
| 106 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 38.0 giờ (ngưỡng 2 giờ) |
| 107 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 44.0 giờ (ngưỡng 2 giờ) |
| 108 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 29.0 giờ (ngưỡng 2 giờ) |
| 109 | Đầy đủ | LOI | tai_xe_id | chuyến hoàn thành thiếu tai_xe_id |
| 110 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 39.0 giờ (ngưỡng 2 giờ) |
| 114 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 39.0 giờ (ngưỡng 2 giờ) |
| 115 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 48.0 giờ (ngưỡng 2 giờ) |
| 116 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 41.0 giờ (ngưỡng 2 giờ) |
| 119 | Đầy đủ | LOI | tai_xe_id | chuyến hoàn thành thiếu tai_xe_id |
| 120 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 29.0 giờ (ngưỡng 2 giờ) |
| 125 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 127 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 30.0 giờ (ngưỡng 2 giờ) |
| 129 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-25 09:45 trước lúc đặt 2026-11-25 10:14 |
| 130 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 45.0 giờ (ngưỡng 2 giờ) |
| 132 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 44.0 giờ (ngưỡng 2 giờ) |
| 133 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 40.0 giờ (ngưỡng 2 giờ) |
| 136 | Hợp lệ | LOI | kenh | 'Doi tac' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 139 | Hợp lệ | LOI | trang_thai | 'hoan thanh' ngoài danh sách ['hoan_thanh', 'huy'] |
| 140 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 47.0 giờ (ngưỡng 2 giờ) |
| 146 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 41.0 giờ (ngưỡng 2 giờ) |
| 149 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 29.0 giờ (ngưỡng 2 giờ) |
| 150 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 105 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (HK02) |
| 152 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 26.0 giờ (ngưỡng 2 giờ) |
| 153 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 26.0 giờ (ngưỡng 2 giờ) |
| 154 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 37.0 giờ (ngưỡng 2 giờ) |
| 155 | Hợp lệ | LOI | kenh | 'app' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 182 | Duy nhất | LOI | chuyen_id | CX48142 trùng với dòng 142 |
| 184 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 193 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 26 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (HK02) |
| 197 | Duy nhất | LOI | tai_xe_id | TX0023-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 207 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 218 | Chính xác | GHI_CHU | gia_cuoc_vnd | giá 0 có mã FREE100: có vẻ hợp lệ, không tính là lỗi |
| 222 | Duy nhất | LOI | chuyen_id | CX48181 trùng với dòng 181 |
| 229 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 232 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 90 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (HK02) |
| 243 | Hợp lệ | LOI | gia_cuoc_vnd | giá cước âm (-145000) |
| 248 | Hợp lệ | LOI | kenh | 'Doi tac' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 261 | Hợp lệ | LOI | trang_thai | 'hoan thanh' ngoài danh sách ['hoan_thanh', 'huy'] |
| 265 | Hợp lệ | LOI | kenh | 'app' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 287 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-28 09:19 trước lúc đặt 2026-11-28 09:57 |
| 290 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 308 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 107 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (HK02) |
| 321 | Đầy đủ | LOI | tai_xe_id | chuyến hoàn thành thiếu tai_xe_id |
| 324 | Hợp lệ | LOI | ket_thuc_luc | 2026-12-29 17:21 ở tương lai so với lúc trích |
| 332 | Duy nhất | LOI | chuyen_id | CX48296 trùng với dòng 298 |
| 336 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-29 22:02 trước lúc đặt 2026-11-29 22:24 |
| 341 | Chính xác | GHI_CHU | gia_cuoc_vnd | giá 0 có mã FREE100: có vẻ hợp lệ, không tính là lỗi |
| 354 | Hợp lệ | LOI | kenh | 'app' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 357 | Hợp lệ | LOI | ket_thuc_luc | 2026-12-29 19:43 ở tương lai so với lúc trích |
| TT:10 | Hợp lệ | LOI | don_vi | thanh toán CX48011 ghi đơn vị 'nghin_VND', không phải VND |
| TT:34 | Nhất quán | LOI | so_tien | CX48038: thanh toán 103000 lệch giá cước 84000 |
| TT:36 | Hợp lệ | LOI | don_vi | thanh toán CX48040 ghi đơn vị 'nghin_VND', không phải VND |
| TT:56 | Hợp lệ | LOI | don_vi | thanh toán CX48062 ghi đơn vị 'nghin_VND', không phải VND |
| TT:64 | Hợp lệ | LOI | don_vi | thanh toán CX48071 ghi đơn vị 'nghin_VND', không phải VND |
| TT:76 | Hợp lệ | LOI | don_vi | thanh toán CX48087 ghi đơn vị 'nghin_VND', không phải VND |
| TT:78 | Hợp lệ | LOI | don_vi | thanh toán CX48089 ghi đơn vị 'nghin_VND', không phải VND |
| TT:84 | Nhất quán | LOI | so_tien | CX48096: thanh toán 98000 lệch giá cước 115000 |
| TT:133 | Hợp lệ | LOI | don_vi | thanh toán CX48150 ghi đơn vị 'nghin_VND', không phải VND |
| TT:173 | Hợp lệ | LOI | don_vi | thanh toán CX48192 ghi đơn vị 'nghin_VND', không phải VND |
| TT:192 | Hợp lệ | LOI | don_vi | thanh toán CX48213 ghi đơn vị 'nghin_VND', không phải VND |
| TT:194 | Hợp lệ | LOI | don_vi | thanh toán CX48215 ghi đơn vị 'nghin_VND', không phải VND |
| TT:205 | Hợp lệ | LOI | don_vi | thanh toán CX48230 ghi đơn vị 'nghin_VND', không phải VND |
| TT:210 | Hợp lệ | LOI | don_vi | thanh toán CX48235 ghi đơn vị 'nghin_VND', không phải VND |
| TT:244 | Hợp lệ | LOI | don_vi | thanh toán CX48271 ghi đơn vị 'nghin_VND', không phải VND |
| TT:245 | Hợp lệ | LOI | don_vi | thanh toán CX48272 ghi đơn vị 'nghin_VND', không phải VND |
| TT:271 | Hợp lệ | LOI | don_vi | thanh toán CX48306 ghi đơn vị 'nghin_VND', không phải VND |
| TT:277 | Nhất quán | LOI | so_tien | CX48312: thanh toán 132000 lệch giá cước 142000 |
```

Đọc kèm:
- Số dòng tính từ dòng dữ liệu đầu tiên, không tính tiêu đề; `TT:` là dòng trong file thanh toán.
- Script gắn mức `GHI_CHU` cho các dòng 23, 218, 341. Đây không phải lỗi (xem mục 3).
- Đơn vị `nghin_VND` chỉ xuất hiện ở các thanh toán của đối tác HK02 (15/15 chuyến HK02). 4 chuyến giá nhỏ ở mục Chính xác (dòng 150, 193, 232, 308) cũng có thanh toán `nghin_VND` cùng giá trị (105, 26, 90, 107). Điều này củng cố giả thuyết rằng HK02 gửi số theo nghìn đồng, nhưng vẫn cần owner xác nhận.
- Dòng 324 và 357: `ket_thuc_luc` là 2026-12-29 trong khi `dat_luc` và `ghi_nhan_luc` là 2026-11-29. Nhiều khả năng đây là gõ nhầm tháng, nhưng tôi không sửa.
- 18 dòng trễ đều là chuyến ngày 25/11, vào kho ngày 26–27/11. Có vẻ cả một đợt nạp của ngày 25/11 bị trễ.
- 3 dòng `chuyen_id` lặp (182, 222, 332) giống hệt từng cột với dòng 142, 181, 298. Mỗi chuyến chỉ có 1 thanh toán, nên nếu cộng doanh thu từ bảng chuyến đi thì 3 chuyến này bị tính hai lần.

### 2b. Phát hiện bổ sung (script không kiểm)

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| 78 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48078 `hoan_thanh`, không mã KM, không có thanh toán `thanh_cong` (đồng thời thiếu `gia_cuoc_vnd`) |
| 125 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48125, như trên |
| 184 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48183, như trên |
| 207 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48206, như trên |
| 229 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48227, như trên |
| 290 | Đầy đủ | Lỗi | thanh_toan (đối chiếu) | CX48288, như trên |
| 136 | Nhất quán | Lỗi | doi_tac_id | CX48136 `kenh = 'Doi tac'`, `doi_tac_id` trống |
| 248 | Nhất quán | Lỗi | doi_tac_id | CX48246 `kenh = 'Doi tac'`, `doi_tac_id` trống |
| TT:286 | Hợp lệ | Lỗi | thoi_diem | TT480286 (CX48322) `thoi_diem = 2026-12-29 17:21`, sau thời điểm trích |
| TT:316 | Hợp lệ | Lỗi | thoi_diem | TT480316 (CX48354) `thoi_diem = 2026-12-29 19:43`, sau thời điểm trích |

Tôi cũng đã kiểm những điều sau và không thấy vấn đề: thanh toán của chuyến không tồn tại (0); `thanh_toan_id` lặp (0); chuyến có hơn 1 thanh toán (0); `trang_thai` thanh toán ngoài `thanh_cong` (0); ngày giờ sai định dạng (0); ô chứa câu lệnh hay văn bản lạ (0).

## 3. Không tính là lỗi

- **Dòng 23 (CX48023), 218 (CX48217), 341 (CX48338):** `gia_cuoc_vnd = 0` với `ma_khuyen_mai = FREE100`, không có thanh toán. Đây là chuyến miễn phí hợp lệ, không tính vào số lỗi.
- **29 chuyến `huy`:** trống `ket_thuc_luc` và `gia_cuoc_vnd`, không có thanh toán. Điều này đúng với chuyến hủy.
- **Dòng 129 và 287:** tính theo `ket_thuc_luc` thì vào kho trễ 1–1,5 giờ. Nhưng `ket_thuc_luc` của hai dòng này đã sai (trước `dat_luc`), nên tôi không tính thêm nghi vấn Kịp thời.

## 4. Việc tiếp theo

Dưới đây là owner theo `owners.md`. Bảng này vẫn là bản nháp chờ nhóm xác nhận, nên mọi phân công cần owner xác nhận:

| Nhóm lỗi | Owner nghiệp vụ (đề xuất) |
|---|---|
| `don_vi = nghin_VND`, `so_tien` lệch giá cước, chuyến hoàn thành thiếu thanh toán | Kế toán trưởng |
| `gia_cuoc_vnd` thiếu, âm, hoặc nghi ghi theo nghìn đồng (HK02) | Trưởng khối Tài chính |
| `trang_thai` sai miền giá trị; `chuyen_id` lặp; mốc thời gian sai hoặc trễ (25/11) | Giám đốc Vận hành |
| `tai_xe_id` thiếu hoặc có hậu tố `-B` | Trưởng phòng Quản lý tài xế |
| `kenh` sai miền giá trị, thiếu `doi_tac_id` | Giám đốc Kinh doanh |

Một số câu hỏi cần owner trả lời:
- HK02 có gửi số tiền theo nghìn đồng không?
- Dòng 324/357 có phải gõ nhầm tháng 12 thay vì 11 không?
- Vì sao đợt nạp ngày 25/11 trễ hơn một ngày?

Đề nghị ghi sự cố cho lỗi nặng nhất bằng skill `caseco-dq-incident`: lệch đơn vị tiền của HK02 (15 thanh toán `nghin_VND` và 4 giá cước theo nghìn đồng), ảnh hưởng trực tiếp tới doanh thu và đối soát tuần 48.

Tôi không sửa hay tạo bản "đã làm sạch" của hai file. Lỗi cần được sửa ở hệ thống nguồn sau khi owner xác nhận.
