# Hồ sơ chất lượng dữ liệu tuần 48 (23–29/11/2026)

> **Lưu ý:** kết quả đếm bằng tay, chưa chạy script. Tôi đã đọc trực tiếp hai file và đối chiếu theo sáu chiều chất lượng. Thời điểm trích: 2026-11-30 06:00.

Đã xác định bảng theo tên cột: `chuyen_di_tuan48.csv` là bảng **chuyến đi** (có `chuyen_id, tai_xe_id, trang_thai, gia_cuoc_vnd`); `thanh_toan_tuan48.csv` là bảng **thanh toán** (có `thanh_toan_id, so_tien, don_vi`).

## 1. Tóm tắt

Đã kiểm 363 dòng chuyến đi (360 `chuyen_id` khác nhau) và 322 dòng thanh toán. Tìm thấy **14 loại lỗi** và 2 loại nghi vấn, trải trên cả sáu chiều. Nặng nhất là **lệch đơn vị tiền ở đối tác HK02**: 15 thanh toán ghi `don_vi = nghin_VND` và 4 chuyến có `gia_cuoc_vnd` < 1.000. Lỗi này làm sai tổng doanh thu tuần và sai đối soát thanh toán với đối tác. Kế đến là 18 chuyến ngày 25/11 vào kho trễ 26–48 giờ, nên báo cáo ngày 25/11 sẽ bị thiếu số.

## 2. Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 3 | 4 | `thanh_toan.so_tien` (VND) ≠ `gia_cuoc_vnd` của cùng `chuyen_id` (3). Nghi vấn: `gia_cuoc_vnd` > 0 nhưng < 1.000 trên chuyến `hoan_thanh`, đều ở đối tác HK02 (4) |
| Đầy đủ | 16 | 0 | Chuyến `hoan_thanh` thiếu `tai_xe_id` (4); chuyến `hoan_thanh` thiếu `gia_cuoc_vnd` (6); chuyến `hoan_thanh`, không có mã khuyến mãi, mà không có thanh toán `thanh_cong` (6, trùng đúng 6 chuyến thiếu giá) |
| Nhất quán | 4 | 2 | `ket_thuc_luc` < `dat_luc` (4). Nghi vấn: `kenh = 'Doi tac'` nhưng `doi_tac_id` trống (2) |
| Kịp thời | 22 | 0 | `ghi_nhan_luc − ket_thuc_luc` > 2 giờ (18, toàn bộ là chuyến ngày 25/11); `ket_thuc_luc` sau thời điểm trích, cụ thể là tháng 12 (2 chuyến); `thanh_toan.thoi_diem` sau thời điểm trích (2 thanh toán) |
| Duy nhất | 8 | 0 | `chuyen_id` lặp, cả dòng giống hệt (3 dòng lặp); `tai_xe_id` có hậu tố `-B` (5 dòng, 2 mã: `TX0041-B`, `TX0023-B`, trong khi `TX0041` và `TX0023` cũng có trong file). `thanh_toan_id` lặp: 0 |
| Hợp lệ | 25 | 0 | `trang_thai = 'hoan thanh'`, ngoài miền giá trị (3); `kenh` ngoài miền: `Doi tac` (2), `app` (3); `gia_cuoc_vnd` < 0 (2); `don_vi = nghin_VND` thay cho `VND` (15). Dạng ngày giờ: 0 lỗi. Hậu tố `-B` ở `tai_xe_id` cũng sai dạng `TX` + 4 số, đã tính ở chiều Duy nhất |

## 3. Bảng chi tiết

Số dòng tính từ dòng dữ liệu đầu tiên (không tính dòng tiêu đề). Dòng thanh toán có tiền tố `TT:`.

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| TT:34 | Chính xác | Lỗi | so_tien | TT480034 / CX48038: so_tien = 103000 VND, gia_cuoc_vnd = 84000 |
| TT:84 | Chính xác | Lỗi | so_tien | TT480084 / CX48096: so_tien = 98000 VND, gia_cuoc_vnd = 115000 |
| TT:277 | Chính xác | Lỗi | so_tien | TT480277 / CX48312: so_tien = 132000 VND, gia_cuoc_vnd = 142000 |
| 150 | Chính xác | Nghi vấn | gia_cuoc_vnd | CX48150, HK02, hoan_thanh: gia_cuoc_vnd = 105 (thanh toán TT:133 ghi 105 nghin_VND) |
| 193 | Chính xác | Nghi vấn | gia_cuoc_vnd | CX48192, HK02: gia_cuoc_vnd = 26 (TT:173 ghi 26 nghin_VND) |
| 232 | Chính xác | Nghi vấn | gia_cuoc_vnd | CX48230, HK02: gia_cuoc_vnd = 90 (TT:205 ghi 90 nghin_VND) |
| 308 | Chính xác | Nghi vấn | gia_cuoc_vnd | CX48306, HK02: gia_cuoc_vnd = 107 (TT:271 ghi 107 nghin_VND) |
| 98 | Đầy đủ | Lỗi | tai_xe_id | CX48098, hoan_thanh: tai_xe_id trống |
| 109 | Đầy đủ | Lỗi | tai_xe_id | CX48109, hoan_thanh: tai_xe_id trống |
| 119 | Đầy đủ | Lỗi | tai_xe_id | CX48119, hoan_thanh: tai_xe_id trống |
| 321 | Đầy đủ | Lỗi | tai_xe_id | CX48319, hoan_thanh: tai_xe_id trống |
| 78 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48078, hoan_thanh, không mã KM: gia_cuoc_vnd trống, không có thanh toán |
| 125 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48125: gia_cuoc_vnd trống, không có thanh toán |
| 184 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48183: gia_cuoc_vnd trống, không có thanh toán |
| 207 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48206: gia_cuoc_vnd trống, không có thanh toán |
| 229 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48227: gia_cuoc_vnd trống, không có thanh toán |
| 290 | Đầy đủ | Lỗi | gia_cuoc_vnd; thanh toán | CX48288: gia_cuoc_vnd trống, không có thanh toán |
| 39 | Nhất quán | Lỗi | ket_thuc_luc | CX48039: dat_luc 2026-11-23 20:59, ket_thuc_luc 2026-11-23 20:47 |
| 129 | Nhất quán | Lỗi | ket_thuc_luc | CX48129: dat_luc 2026-11-25 10:14, ket_thuc_luc 2026-11-25 09:45 |
| 287 | Nhất quán | Lỗi | ket_thuc_luc | CX48285: dat_luc 2026-11-28 09:57, ket_thuc_luc 2026-11-28 09:19 |
| 336 | Nhất quán | Lỗi | ket_thuc_luc | CX48333: dat_luc 2026-11-29 22:24, ket_thuc_luc 2026-11-29 22:02 |
| 136 | Nhất quán | Nghi vấn | kenh, doi_tac_id | CX48136: kenh = 'Doi tac', doi_tac_id trống |
| 248 | Nhất quán | Nghi vấn | kenh, doi_tac_id | CX48246: kenh = 'Doi tac', doi_tac_id trống |
| 106 | Kịp thời | Lỗi | ghi_nhan_luc | CX48106: kết thúc 11-25 18:43, ghi nhận 11-27 08:43 (trễ 38 giờ) |
| 107 | Kịp thời | Lỗi | ghi_nhan_luc | CX48107: 11-25 21:55 → 11-27 17:55 (trễ 44 giờ) |
| 108 | Kịp thời | Lỗi | ghi_nhan_luc | CX48108: 11-25 23:20 → 11-27 04:20 (trễ 29 giờ) |
| 110 | Kịp thời | Lỗi | ghi_nhan_luc | CX48110: 11-25 08:02 → 11-26 23:02 (trễ 39 giờ) |
| 114 | Kịp thời | Lỗi | ghi_nhan_luc | CX48114: 11-25 17:15 → 11-27 08:15 (trễ 39 giờ) |
| 115 | Kịp thời | Lỗi | ghi_nhan_luc | CX48115: 11-25 06:54 → 11-27 06:54 (trễ 48 giờ) |
| 116 | Kịp thời | Lỗi | ghi_nhan_luc | CX48116: 11-25 16:28 → 11-27 09:28 (trễ 41 giờ) |
| 120 | Kịp thời | Lỗi | ghi_nhan_luc | CX48120: 11-25 15:35 → 11-26 20:35 (trễ 29 giờ) |
| 127 | Kịp thời | Lỗi | ghi_nhan_luc | CX48127: 11-25 12:36 → 11-26 18:36 (trễ 30 giờ) |
| 130 | Kịp thời | Lỗi | ghi_nhan_luc | CX48130: 11-25 16:40 → 11-27 13:40 (trễ 45 giờ) |
| 132 | Kịp thời | Lỗi | ghi_nhan_luc | CX48132: 11-25 08:13 → 11-27 04:13 (trễ 44 giờ) |
| 133 | Kịp thời | Lỗi | ghi_nhan_luc | CX48133: 11-25 20:52 → 11-27 12:52 (trễ 40 giờ) |
| 140 | Kịp thời | Lỗi | ghi_nhan_luc | CX48140: 11-25 16:19 → 11-27 15:19 (trễ 47 giờ) |
| 146 | Kịp thời | Lỗi | ghi_nhan_luc | CX48146: 11-25 21:11 → 11-27 14:11 (trễ 41 giờ) |
| 149 | Kịp thời | Lỗi | ghi_nhan_luc | CX48149: 11-25 18:47 → 11-26 23:47 (trễ 29 giờ) |
| 152 | Kịp thời | Lỗi | ghi_nhan_luc | CX48152: 11-25 11:00 → 11-26 13:00 (trễ 26 giờ) |
| 153 | Kịp thời | Lỗi | ghi_nhan_luc | CX48153: 11-25 23:09 → 11-27 01:09 (trễ 26 giờ) |
| 154 | Kịp thời | Lỗi | ghi_nhan_luc | CX48154: 11-25 13:47 → 11-27 02:47 (trễ 37 giờ) |
| 324 | Kịp thời | Lỗi | ket_thuc_luc | CX48322: dat_luc 2026-11-29 16:47, ket_thuc_luc **2026-12-29** 17:21 (sau thời điểm trích, sau cả ghi_nhan_luc 2026-11-29 17:36) |
| 357 | Kịp thời | Lỗi | ket_thuc_luc | CX48354: dat_luc 2026-11-29 19:05, ket_thuc_luc **2026-12-29** 19:43 (ghi_nhan_luc 2026-11-29 20:03) |
| TT:286 | Kịp thời | Lỗi | thoi_diem | TT480286 / CX48322: thoi_diem 2026-12-29 17:21 |
| TT:316 | Kịp thời | Lỗi | thoi_diem | TT480316 / CX48354: thoi_diem 2026-12-29 19:43 |
| 182 | Duy nhất | Lỗi | chuyen_id | CX48142 lặp lại dòng 142, giống hệt |
| 222 | Duy nhất | Lỗi | chuyen_id | CX48181 lặp lại dòng 181, giống hệt |
| 332 | Duy nhất | Lỗi | chuyen_id | CX48296 lặp lại dòng 298, giống hệt |
| 12, 31 | Duy nhất | Lỗi | tai_xe_id | CX48012, CX48031: `TX0041-B` (mã `TX0041` có ở dòng 169, 220, 264, 341, 350) |
| 72, 94, 197 | Duy nhất | Lỗi | tai_xe_id | CX48072, CX48094, CX48196: `TX0023-B` (mã `TX0023` có ở dòng 208, 219, 234, 253) |
| 2 | Hợp lệ | Lỗi | trang_thai | CX48002: 'hoan thanh' |
| 139 | Hợp lệ | Lỗi | trang_thai | CX48139: 'hoan thanh' |
| 261 | Hợp lệ | Lỗi | trang_thai | CX48259: 'hoan thanh' |
| 136 | Hợp lệ | Lỗi | kenh | CX48136: 'Doi tac' |
| 248 | Hợp lệ | Lỗi | kenh | CX48246: 'Doi tac' |
| 155 | Hợp lệ | Lỗi | kenh | CX48155: 'app' |
| 265 | Hợp lệ | Lỗi | kenh | CX48263: 'app' |
| 354 | Hợp lệ | Lỗi | kenh | CX48351: 'app' |
| 104 | Hợp lệ | Lỗi | gia_cuoc_vnd | CX48104: -103000 (thanh toán TT:92 ghi +103000 VND) |
| 243 | Hợp lệ | Lỗi | gia_cuoc_vnd | CX48241: -145000 (thanh toán TT:215 ghi +145000 VND) |
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 | Hợp lệ | Lỗi | don_vi | 15 thanh toán `don_vi = nghin_VND`, ví dụ TT480010 / CX48011: so_tien = 160 nghin_VND, gia_cuoc_vnd = 160000. Cả 15 đều là chuyến của đối tác HK02 |

## 4. Không tính là lỗi

- **Dòng 23 (CX48023), 218 (CX48217), 340 (CX48338):** `gia_cuoc_vnd = 0` và `ma_khuyen_mai = FREE100`. Đây là chuyến miễn phí hợp lệ, nên việc không có dòng thanh toán là đúng. Không tính vào số lỗi.
- **Các chuyến `huy`:** trống `ket_thuc_luc` và `gia_cuoc_vnd`, không có thanh toán. Đúng như mong đợi. Độ trễ ghi nhận tính từ `dat_luc` đều dưới 2 giờ.
- **11 thanh toán `nghin_VND` còn lại của HK02:** sau khi quy đổi ×1.000, số tiền khớp `gia_cuoc_vnd`. Vì vậy tôi chỉ báo lỗi ở chiều Hợp lệ (`don_vi`), không báo thêm ở chiều Chính xác.
- Không có thanh toán nào trỏ tới `chuyen_id` không tồn tại hoặc tới chuyến `huy`.

## 5. Việc tiếp theo

Danh sách owner lấy từ `caseco-dq-rule/references/owners.md`. File này đang là **bản nháp, chờ nhóm xác nhận**, nên mọi owner dưới đây đều **cần owner xác nhận**.

| Nhóm lỗi | Owner đề xuất (theo owners.md nháp) |
|---|---|
| `don_vi = nghin_VND`, `so_tien` lệch giá (HK02, TT:34/84/277) | Kế toán trưởng |
| `gia_cuoc_vnd` âm, trống, < 1.000 | Trưởng khối Tài chính |
| `tai_xe_id` trống và hậu tố `-B` | Trưởng phòng Quản lý tài xế |
| `kenh` sai miền (`app`, `Doi tac`) | Giám đốc Kinh doanh |
| `trang_thai`, `chuyen_id` lặp, mốc thời gian sai, ghi nhận trễ ngày 25/11 | Giám đốc Vận hành |

Đề xuất:
1. Ghi sự cố cho lỗi nặng nhất (lệch đơn vị tiền ở HK02) bằng skill `caseco-dq-incident`. Ngoài ra nên ghi một sự cố riêng cho 18 chuyến ngày 25/11 ghi nhận trễ, vì chúng tập trung vào đúng một ngày nên có thể là sự cố pipeline.
2. Gửi bảng chi tiết ở trên cho từng owner để sửa ở hệ thống nguồn. Tôi không sửa hay tạo bản "đã làm sạch" của hai file.
3. Mức sự cố và ngưỡng chấp nhận do owner quyết định. Tôi chỉ đề xuất.
