# Hồ sơ chất lượng dữ liệu tuần 48 (23–29/11/2026)

**Tóm tắt:** Đã kiểm 363 dòng chuyến đi và 322 dòng thanh toán (trích lúc 2026-11-30 06:00), tìm thấy 16 loại lỗi (82 phát hiện) và 1 loại nghi vấn (4 dòng). Lỗi nặng nhất là tiền: 15 thanh toán của đối tác HK02 ghi đơn vị `nghin_VND`, cộng 2 giá cước âm, 6 chuyến hoàn thành thiếu giá và thiếu thanh toán, 3 chuyến bị nhân đôi. Những lỗi này làm sai báo cáo doanh thu tuần và việc đối soát thanh toán với đối tác HK02.

Cách làm: chạy `scripts/profile.py` của skill `caseco-dq-profile` trên cả hai file với `--ngay-trich "2026-11-30 06:00"`, rồi kiểm bổ sung bằng một script đọc riêng cho các điều script chưa kiểm (`kenh = doi_tac` phải có `doi_tac_id`, trùng `thanh_toan_id`, thanh toán của chuyến không tồn tại, `thoi_diem` thanh toán sau lúc trích, chuyến hoàn thành không có thanh toán `thanh_cong`). Tôi không sửa file nào.

## 1. Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 4 | `gia_cuoc_vnd` > 0 nhưng < 1.000 trên chuyến hoàn thành của đối tác HK02 (nghi vấn) |
| Đầy đủ | 16 (trên 10 dòng) | 0 | Chuyến `hoan_thanh` thiếu `gia_cuoc_vnd` (6); thiếu `tai_xe_id` (4); chuyến hoàn thành, không có mã khuyến mãi, không có thanh toán `thanh_cong` (6, trùng đúng 6 dòng thiếu giá) |
| Nhất quán | 11 | 0 | `ket_thuc_luc` < `dat_luc` (4); `so_tien` lệch `gia_cuoc_vnd` cùng `chuyen_id` (3); `kenh = 'Doi tac'` nhưng trống `doi_tac_id` (2); `ket_thuc_luc` sau `ghi_nhan_luc` (2) |
| Kịp thời | 18 | 0 | `ghi_nhan_luc` − `ket_thuc_luc` > 2 giờ (18 dòng, trễ 26–48 giờ, tất cả là chuyến ngày 25/11) |
| Duy nhất | 8 | 0 | `chuyen_id` lặp (3 cặp, bản sao giống hệt); `tai_xe_id` có hậu tố `-B` (5 dòng: TX0041-B, TX0023-B) |
| Hợp lệ | 29 | 0 | `trang_thai = 'hoan thanh'` (3); `kenh` ∈ {`app`, `Doi tac`} (5); `gia_cuoc_vnd` âm (2); `ket_thuc_luc` sau lúc trích (2); `don_vi = 'nghin_VND'` (15, file thanh toán); `thoi_diem` thanh toán sau lúc trích (2) |

Không có `thanh_toan_id` lặp, không có thanh toán nào trỏ tới chuyến không tồn tại, mọi `so_tien` > 0, mọi `trang_thai` thanh toán là `thanh_cong`, mọi ngày giờ đúng dạng `YYYY-MM-DD HH:MM`. Hai file có đủ cột cho cả sáu chiều.

## 2. Bảng chi tiết

Số dòng tính từ dòng dữ liệu đầu tiên (không tính tiêu đề). `TT:` là file thanh toán.

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| 2, 139, 261 | Hợp lệ | Lỗi | trang_thai | `'hoan thanh'` (có dấu cách), ngoài miền {`hoan_thanh`, `huy`} |
| 155, 265, 354 | Hợp lệ | Lỗi | kenh | `'app'`, ngoài miền {`ung_dung`, `doi_tac`, `doanh_nghiep`} |
| 136, 248 | Hợp lệ | Lỗi | kenh | `'Doi tac'`, ngoài miền |
| 136, 248 | Nhất quán | Lỗi | doi_tac_id | kênh là đối tác (`'Doi tac'`) nhưng `doi_tac_id` trống |
| 104 | Hợp lệ | Lỗi | gia_cuoc_vnd | CX48104: `-103000` |
| 243 | Hợp lệ | Lỗi | gia_cuoc_vnd | CX48241: `-145000` |
| 324 | Hợp lệ + Nhất quán | Lỗi | ket_thuc_luc | CX48322: đặt `2026-11-29 16:47`, kết thúc `2026-12-29 17:21` (sau lúc trích), ghi nhận `2026-11-29 17:36` (trước cả lúc kết thúc) |
| 357 | Hợp lệ + Nhất quán | Lỗi | ket_thuc_luc | CX48354: đặt `2026-11-29 19:05`, kết thúc `2026-12-29 19:43`, ghi nhận `2026-11-29 20:03` |
| TT:286 | Hợp lệ | Lỗi | thoi_diem | TT480286 (CX48322): `2026-12-29 17:21`, sau lúc trích, cùng giá trị sai với dòng 324 |
| TT:316 | Hợp lệ | Lỗi | thoi_diem | TT480316 (CX48354): `2026-12-29 19:43`, cùng giá trị sai với dòng 357 |
| 78, 125, 184, 207, 229, 290 | Đầy đủ | Lỗi | gia_cuoc_vnd | chuyến `hoan_thanh` (CX48078, CX48125, CX48183, CX48206, CX48227, CX48288) để trống giá |
| 78, 125, 184, 207, 229, 290 | Đầy đủ | Lỗi | (thanh toán) | cùng 6 chuyến trên, không có mã khuyến mãi, không có dòng thanh toán `thanh_cong` nào |
| 98, 109, 119, 321 | Đầy đủ | Lỗi | tai_xe_id | chuyến `hoan_thanh` để trống tài xế |
| 39 | Nhất quán | Lỗi | ket_thuc_luc | CX48039: kết thúc `2026-11-23 20:47` trước lúc đặt `20:59` |
| 129 | Nhất quán | Lỗi | ket_thuc_luc | kết thúc `2026-11-25 09:45` trước lúc đặt `10:14` |
| 287 | Nhất quán | Lỗi | ket_thuc_luc | kết thúc `2026-11-28 09:19` trước lúc đặt `09:57` |
| 336 | Nhất quán | Lỗi | ket_thuc_luc | kết thúc `2026-11-29 22:02` trước lúc đặt `22:24` |
| TT:34 | Nhất quán | Lỗi | so_tien | CX48038: thanh toán `103000` VND, giá cước `84000` |
| TT:84 | Nhất quán | Lỗi | so_tien | CX48096: thanh toán `98000` VND, giá cước `115000` |
| TT:277 | Nhất quán | Lỗi | so_tien | CX48312: thanh toán `132000` VND, giá cước `142000` |
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 | Hợp lệ | Lỗi | don_vi | `don_vi = 'nghin_VND'`, `so_tien` là số nghìn (ví dụ TT:10, CX48011: `160` trong khi giá cước `160000`). Cả 15 thanh toán đều của chuyến đối tác HK02 |
| 106, 107, 108, 110, 114, 115, 116, 120, 127, 130, 132, 133, 140, 146, 149, 152, 153, 154 | Kịp thời | Lỗi | ghi_nhan_luc | vào kho trễ 26–48 giờ (ngưỡng 2 giờ); ví dụ dòng 115, CX48115: kết thúc `2026-11-25 06:54`, ghi nhận `2026-11-27 06:54` (48 giờ). Cả 18 dòng đều là chuyến ngày 25/11 |
| 182 | Duy nhất | Lỗi | chuyen_id | CX48142 trùng dòng 142, giống hệt mọi cột |
| 222 | Duy nhất | Lỗi | chuyen_id | CX48181 trùng dòng 181, giống hệt mọi cột |
| 332 | Duy nhất | Lỗi | chuyen_id | CX48296 trùng dòng 298, giống hệt mọi cột |
| 12, 31 | Duy nhất | Lỗi | tai_xe_id | `TX0041-B` (trong file cũng có `TX0041`) |
| 72, 94, 197 | Duy nhất | Lỗi | tai_xe_id | `TX0023-B` (trong file cũng có `TX0023`) |
| 150, 193, 232, 308 | Chính xác | Nghi vấn | gia_cuoc_vnd | đối tác HK02, giá `105`, `26`, `90`, `107`. Thanh toán của đúng 4 chuyến này (TT:133, 173, 205, 271) cũng ghi `105`, `26`, `90`, `107` với `don_vi = 'nghin_VND'`, nên nhiều khả năng giá cước đang ghi theo nghìn đồng. Cần owner xác nhận trước khi coi là lỗi |

### Đầu ra gốc của script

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

Phần bổ sung so với script: 6 chuyến hoàn thành không có thanh toán (Đầy đủ), 2 dòng `kenh = 'Doi tac'` thiếu `doi_tac_id` và 2 dòng `ket_thuc_luc` sau `ghi_nhan_luc` (Nhất quán), 2 thanh toán có `thoi_diem` sau lúc trích (Hợp lệ). Vì vậy số đếm trong bảng theo chiều lớn hơn số của script.

## 3. Không tính là lỗi

- **Dòng 23, 218, 341**: `gia_cuoc_vnd = 0` có `ma_khuyen_mai = FREE100`. Đây là chuyến miễn phí hợp lệ, không tính vào số lỗi. 3 chuyến này cũng không có thanh toán, đúng với chuyến miễn phí.
- **29 chuyến `huy`** để trống `ket_thuc_luc` và `gia_cuoc_vnd`, không có thanh toán: đúng với chuyến hủy.
- **Dòng 129 và 287** vào kho sau 1,1–1,5 giờ nếu tính từ `ket_thuc_luc`. Tôi không ghi nghi vấn Kịp thời cho 2 dòng này vì chính `ket_thuc_luc` của chúng đã sai (trước `dat_luc`); tính từ `dat_luc` thì vẫn dưới 2 giờ.
- 11 trong 15 thanh toán `nghin_VND` có số tiền khớp giá cước nếu nhân 1.000. Lỗi ở đây là đơn vị, không phải số tiền thanh toán sai.

## 4. Việc tiếp theo

Owner dưới đây lấy từ `caseco-dq-rule/references/owners.md`. File này đang ghi là **bản nháp chờ nhóm xác nhận**, nên cần owner xác nhận trước khi giao việc.

| Nhóm lỗi | Owner nghiệp vụ (bản nháp) | Cần quyết định |
|---|---|---|
| `don_vi = nghin_VND`, `so_tien` lệch giá cước, thanh toán thiếu | Kế toán trưởng | Quy đổi 15 thanh toán HK02 ở hệ thống nguồn; đối soát TT:34, TT:84, TT:277 |
| Giá âm, giá trống, giá < 1.000 của HK02 | Trưởng khối Tài chính | Xác nhận 4 giá HK02 là nghìn đồng hay giá thử nghiệm; xử lý 2 giá âm, 6 giá trống |
| `trang_thai = 'hoan thanh'`, `chuyen_id` trùng, `ket_thuc_luc` sai, trễ 26–48 giờ ngày 25/11 | Giám đốc Vận hành | Tìm nguyên nhân pipeline ngày 25/11 và lỗi tháng `2026-12` ở dòng 324, 357 |
| `tai_xe_id` trống hoặc có `-B` | Trưởng phòng Quản lý tài xế | Gộp TX0041-B và TX0023-B nếu đúng là cùng tài xế |
| `kenh = 'app'`, `'Doi tac'` | Giám đốc Kinh doanh | Chuẩn hóa miền giá trị ở nguồn; bổ sung `doi_tac_id` cho dòng 136, 248 |

`doi_tac_id` chưa có trong bảng owner. Tôi không tự chọn owner cho cột này.

Đề nghị ghi sự cố bằng skill `caseco-dq-incident` cho lỗi nặng nhất: đơn vị `nghin_VND` ở 15 thanh toán đối tác HK02 (kèm 4 giá cước HK02 nghi ghi theo nghìn đồng). Mức sự cố cần owner quyết định. Tôi không sửa hay tạo bản "đã làm sạch" của hai file. Các lỗi trên cần được sửa ở hệ thống nguồn.
