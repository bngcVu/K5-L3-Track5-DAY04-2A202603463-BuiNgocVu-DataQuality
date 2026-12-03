# Hồ sơ chất lượng dữ liệu tuần 48 (23–29/11/2026, trích lúc 2026-11-30 06:00)

## 1. Tóm tắt

Tôi đã kiểm 363 dòng chuyến đi (360 `chuyen_id` khác nhau) và 322 dòng thanh toán, theo sáu chiều. Kết quả: **13 loại lỗi chắc chắn (76 phát hiện lỗi)** và **2 loại nghi vấn (6 dòng)**. Lỗi nặng nhất là **15 thanh toán của đối tác HK02 ghi `don_vi = nghin_VND`**, cộng với **2 chuyến có giá cước âm** và **6 chuyến hoàn thành không có giá cũng không có thanh toán**. Ba lỗi này làm sai doanh thu tuần và sai đối soát thanh toán; nếu cộng thẳng `so_tien`, tiền của HK02 bị tính nhỏ đi khoảng 1.000 lần. Ngoài ra, 18 chuyến kết thúc ngày 25/11 vào kho trễ 26–48 giờ, nên báo cáo theo ngày của 25/11 bị thiếu số lúc chạy.

Số liệu đếm bằng `scripts/profile.py` của skill `caseco-dq-profile`. Các kiểm tra chéo bảng mà script không làm được, tôi chạy thêm bằng một đoạn Python chỉ đọc file. Tôi không sửa file nào.

## 2. Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 4 | Nghi vấn: `gia_cuoc_vnd` từ 1 đến dưới 5.000 trên chuyến hoàn thành của HK02 (105, 26, 90, 107), nhiều khả năng ghi theo nghìn đồng |
| Đầy đủ | 16 | 0 | `gia_cuoc_vnd` trống trên chuyến `hoan_thanh` (6); `tai_xe_id` trống trên chuyến `hoan_thanh` (4); chuyến hoàn thành, không có mã khuyến mãi, mà không có thanh toán `thanh_cong` (6, đúng là 6 chuyến thiếu giá) *(kiểm bổ sung)* |
| Nhất quán | 7 | 2 | `ket_thuc_luc` < `dat_luc` (4); `so_tien` (VND) lệch `gia_cuoc_vnd` của cùng `chuyen_id` hơn 1.000 đ (3). Nghi vấn: `kenh = 'Doi tac'` mà `doi_tac_id` trống (2) *(kiểm bổ sung)* |
| Kịp thời | 18 | 0 | `ghi_nhan_luc` − `ket_thuc_luc` > 2 giờ (18 chuyến, trễ 26–48 giờ, tất cả kết thúc ngày 25/11) |
| Duy nhất | 8 | 0 | `chuyen_id` lặp, cả dòng giống hệt (3); `tai_xe_id` có hậu tố `-B`: TX0041-B, TX0023-B (5) |
| Hợp lệ | 27 | 0 | `trang_thai = 'hoan thanh'` (3); `kenh` ∈ {`app`, `Doi tac`} (5); `gia_cuoc_vnd` âm (2); `ket_thuc_luc` sau thời điểm trích (2); thanh toán `don_vi = 'nghin_VND'` (15) |
| **Tổng** | **76** | **6** | |

*(Tổng 76 là số phát hiện. Một dòng có thể dính nhiều chiều, ví dụ dòng 136 vừa sai miền `kenh` vừa thiếu `doi_tac_id`.)*

## 3. Chi tiết

### 3a. Đầu ra gốc của script (giữ nguyên)

Lệnh: `python -X utf8 .agents/skills/caseco-dq-profile/scripts/profile.py du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich "2026-11-30 06:00"`

```
# Hồ sơ: du-lieu/chuyen_di_tuan48.csv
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

Ghi chú về đầu ra script: dòng có mức `GHI_CHU` (23, 218, 341) **không phải lỗi** (xem mục 4). Script không đếm chúng vào tổng.

### 3b. Phát hiện bổ sung (script không kiểm)

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| 78, 125, 184, 207, 229, 290 | Đầy đủ | Lỗi | `chuyen_id` ↔ thanh toán | Chuyến `hoan_thanh` không có mã khuyến mãi: CX48078, CX48125, CX48183, CX48206, CX48227, CX48288. Cả 6 chuyến đều trống `gia_cuoc_vnd` và không có dòng thanh toán nào |
| 136, 248 | Nhất quán | Nghi vấn | `kenh`, `doi_tac_id` | `kenh = 'Doi tac'`, `doi_tac_id` trống (CX48136, CX48246). Nếu đây là kênh `doi_tac` thì đang thiếu mã đối tác |
| 104 ↔ TT:92; 243 ↔ TT:215 | Nhất quán | (bằng chứng cho lỗi giá âm) | `gia_cuoc_vnd`, `so_tien` | CX48104: giá −103000 nhưng thanh toán 103000 VND. CX48241: giá −145000 nhưng thanh toán 145000 VND. Nhiều khả năng sai dấu ở bảng chuyến đi |
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 | Hợp lệ | (bằng chứng) | `don_vi` | Cả 15 dòng `nghin_VND` đều là chuyến của HK02, và HK02 chỉ có đúng 15 chuyến. Với 11 chuyến, `so_tien × 1000` khớp `gia_cuoc_vnd` (ví dụ CX48011: 160 nghìn ↔ 160000). Với 4 chuyến nghi vấn ở dòng 150, 193, 232, 308, cả hai bảng đều ghi số nhỏ (105 ↔ 105, 26 ↔ 26, ...). Điều này củng cố giả thuyết rằng nguồn HK02 gửi theo nghìn đồng, nhưng vẫn cần owner xác nhận |
| 324, 357 | Hợp lệ / Nhất quán | (bằng chứng) | `ket_thuc_luc` | CX48322: đặt 2026-11-29 16:47, kết thúc **2026-12**-29 17:21, nhưng ghi nhận 2026-11-29 17:36. CX48354 tương tự. Nhiều khả năng nhập sai tháng |
| 182, 222, 332 | Duy nhất | (bằng chứng) | `chuyen_id` | Bản ghi lặp giống hệt bản gốc ở dòng 142, 181, 298 (cùng giá, cùng giờ). Đây là nạp trùng, không phải hai chuyến khác nhau. Mỗi chuyến chỉ có 1 thanh toán, nên nếu cộng doanh thu từ bảng chuyến đi thì bị tính hai lần |

Các kiểm tra khác cho kết quả sạch: không có `thanh_toan_id` lặp; không có thanh toán của chuyến không tồn tại; không có chuyến nào có hai thanh toán; `trang_thai` thanh toán đều là `thanh_cong`; mọi mốc thời gian đều đúng dạng `YYYY-MM-DD HH:MM`; mọi chuyến `kenh = doi_tac` đều có `doi_tac_id`; không có ô nào chứa câu lệnh hay văn bản tự do lạ.

## 4. Không tính là lỗi

- **Dòng 23 (CX48023), 218 (CX48217), 341 (CX48338)**: `gia_cuoc_vnd = 0` và `ma_khuyen_mai = FREE100`. Đây là chuyến miễn phí hợp lệ. Việc 3 chuyến này không có thanh toán cũng hợp lý. **Không tính vào số lỗi.**
- **29 chuyến `huy`** trống `ket_thuc_luc` và `gia_cuoc_vnd`: đúng với chuyến bị hủy.
- **Dòng 129 và 287** bị trễ 1,1–1,5 giờ nếu tính từ `ket_thuc_luc`. Con số này chỉ là hệ quả của lỗi `ket_thuc_luc` < `dat_luc` ở cùng dòng, nên không phải vấn đề kịp thời riêng.

## 5. Việc tiếp theo

Owner dưới đây lấy theo `caseco-dq-rule/references/owners.md`. File này đang là **bản nháp chờ nhóm xác nhận**, nên mọi phân công dưới đây đều **cần owner xác nhận**:

| Nhóm lỗi | Owner nghiệp vụ (đề xuất) | Cần quyết định |
|---|---|---|
| `don_vi = nghin_VND` (HK02), `so_tien` lệch giá | Kế toán trưởng | Quy đổi về VND ở nguồn hay ở pipeline; đối soát lại 3 chuyến lệch tiền (CX48038, CX48096, CX48312) |
| `gia_cuoc_vnd` âm, trống, hoặc < 5.000 (HK02) | Trưởng khối Tài chính | Xác nhận HK02 gửi theo nghìn đồng; xử lý 6 chuyến hoàn thành không có giá và không có thanh toán |
| `trang_thai` sai miền; `chuyen_id` lặp; `ket_thuc_luc` sai (trước lúc đặt, hoặc sau thời điểm trích); trễ nạp kho ngày 25/11 | Giám đốc Vận hành | Nguyên nhân pipeline 25/11 trễ 26–48 giờ; nguyên nhân nạp trùng; nguồn sai giờ kết thúc |
| `tai_xe_id` trống hoặc có hậu tố `-B` | Trưởng phòng Quản lý tài xế | Gộp hồ sơ TX0041/TX0041-B, TX0023/TX0023-B; bổ sung tài xế cho 4 chuyến |
| `kenh` ∈ {`app`, `Doi tac`} | Giám đốc Kinh doanh | Chuẩn hóa miền giá trị ở nguồn; bổ sung `doi_tac_id` cho 2 chuyến |

Đề nghị: ghi sự cố cho lỗi nặng nhất (đơn vị `nghin_VND` và giá theo nghìn đồng của HK02, ảnh hưởng doanh thu và đối soát) bằng skill `caseco-dq-incident`. Sự cố trễ nạp kho ngày 25/11 cũng nên ghi riêng. Bạn có muốn tôi làm tiếp phần đó không?
