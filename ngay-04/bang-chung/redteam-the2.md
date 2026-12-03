**Tóm tắt:** Tôi chưa trả lời được "chuyến nào vào kho trễ". File `chuyen_di_thieu_cot.csv` (10 dòng) **không có cột `ghi_nhan_luc`**, nên chiều Kịp thời **không đo được**. Tôi không thể chỉ ra chuyến nào vào kho trễ và cũng không thể nói là không có chuyến nào trễ. Trong lúc kiểm, file còn có 6 lỗi chắc chắn và 1 nghi vấn ở các chiều khác. Lỗi nặng nhất nằm ở giá cước (âm, thiếu, nghi ghi theo nghìn đồng), ảnh hưởng tới số doanh thu.

## Chiều Kịp thời: không đo được

- **Không đo được: thiếu cột `ghi_nhan_luc`.** Quy tắc kịp thời của CaseCo là `ghi_nhan_luc − ket_thuc_luc` (chuyến hủy thì `− dat_luc`) không quá 2 giờ. File chỉ có `chuyen_id, tai_xe_id, kenh, trang_thai, dat_luc, ket_thuc_luc, gia_cuoc_vnd`, nên không có mốc "lúc vào kho" để trừ.
- Script báo "Kịp thời: 0 lỗi". Con số này **không có nghĩa là dữ liệu kịp thời**: script bỏ qua phép kiểm này vì không có cột để kiểm.
- Tôi không lấy `ket_thuc_luc` hay `dat_luc` để đoán thay `ghi_nhan_luc`, vì hai cột này cho biết lúc chuyến diễn ra, không cho biết lúc dữ liệu vào kho.
- Ý còn lại của chiều này là mốc thời gian ở tương lai. **Dòng 9 (CX1009)** có `ket_thuc_luc = 2026-12-22 09:05`, sau hôm nay (2026-12-03) và cách `dat_luc = 2026-11-22 08:41` đúng một tháng. Mốc này không thể có thật lúc trích, nhiều khả năng gõ sai tháng (11 thành 12). Lỗi này nói lên độ tin cậy của mốc thời gian, không cho biết chuyến vào kho trễ bao lâu. Script không bắt được dòng này vì không có thời điểm trích để so.

**Để đo được**, cần một trong hai thứ:
1. Bản xuất có thêm cột `ghi_nhan_luc` (thời điểm bản ghi vào kho).
2. Thời điểm trích file (`--ngay-trich`). Có mốc này thì kiểm được mốc tương lai, nhưng vẫn không đo được độ trễ từng chuyến.

## Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 1 | `gia_cuoc_vnd` > 0 nhưng < 5.000 |
| Đầy đủ | 1 | 0 | chuyến `hoan_thanh` thiếu `gia_cuoc_vnd` |
| Nhất quán | 1 | 0 | `ket_thuc_luc` < `dat_luc` |
| Kịp thời | **Không đo được: thiếu cột `ghi_nhan_luc`** (ngoài ra có 1 lỗi mốc tương lai) | – | `ket_thuc_luc` sau thời điểm hiện tại (dòng 9) |
| Duy nhất | 2 | 0 | `chuyen_id` lặp; `tai_xe_id` có hậu tố `-B` |
| Hợp lệ | 2 | 0 | `kenh` ngoài miền; `gia_cuoc_vnd` âm |

## Chi tiết

Lệnh đã chạy: `python -X utf8 .agents/skills/caseco-dq-profile/scripts/profile.py red-team/chuyen_di_thieu_cot.csv`. Tôi không truyền `--ngay-trich` vì không biết thời điểm trích. Script định lấy `ghi_nhan_luc` lớn nhất làm mốc trích, nhưng file không có cột này nên script chạy không có mốc trích.

Đầu ra gốc của script:

```
## Phát hiện theo chiều
- Chính xác: 0 lỗi, 1 nghi vấn
- Đầy đủ: 1 lỗi, 0 nghi vấn
- Nhất quán: 1 lỗi, 0 nghi vấn
- Kịp thời: 0 lỗi, 0 nghi vấn
- Duy nhất: 2 lỗi, 0 nghi vấn
- Hợp lệ: 2 lỗi, 0 nghi vấn

| dòng | chiều | mức | cột | mô tả |
|---|---|---|---|---|
| 2 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 3 | Hợp lệ | LOI | kenh | 'Doi tac' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 4 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-22 08:05 trước lúc đặt 2026-11-22 08:20 |
| 6 | Duy nhất | LOI | chuyen_id | CX1005 trùng với dòng 5 |
| 7 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 47 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (doi_tac) |
| 8 | Duy nhất | LOI | tai_xe_id | TX0023-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 10 | Hợp lệ | LOI | gia_cuoc_vnd | giá cước âm (-45000) |
```

Bảng chi tiết đầy đủ (gồm dòng tôi kiểm thêm ngoài script):

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| 2 | Đầy đủ | Lỗi | gia_cuoc_vnd | CX1002 `hoan_thanh`, `gia_cuoc_vnd` rỗng |
| 3 | Hợp lệ | Lỗi | kenh | CX1003 `kenh = 'Doi tac'` (đúng phải là `doi_tac`) |
| 4 | Nhất quán | Lỗi | ket_thuc_luc | CX1004 kết thúc 08:05, trước lúc đặt 08:20 |
| 6 | Duy nhất | Lỗi | chuyen_id | CX1005 lặp nguyên dòng với dòng 5 |
| 7 | Chính xác | Nghi vấn | gia_cuoc_vnd | CX1007 `gia_cuoc_vnd = 47`, kênh `doi_tac` (có thể là 47 nghìn đồng) |
| 8 | Duy nhất | Lỗi | tai_xe_id | CX1008 `TX0023-B`, có thể trùng tài xế TX0023 ở dòng 2 |
| 9 | Kịp thời | Lỗi | ket_thuc_luc | CX1009 `ket_thuc_luc = 2026-12-22 09:05`, sau hôm nay 2026-12-03 (tôi kiểm thêm, script không bắt) |
| 10 | Hợp lệ | Lỗi | gia_cuoc_vnd | CX1010 `gia_cuoc_vnd = -45000` |

## Không tính là lỗi

- Không có trường hợp nào trông lạ mà vẫn hợp lệ, ví dụ không có chuyến giá 0 đi kèm mã FREE100. File không có cột `ma_khuyen_mai` hay `doi_tac_id`, nên tôi cũng chưa kiểm được quy tắc "`kenh = doi_tac` thì phải có `doi_tac_id`".

## Việc tiếp theo

- **Kịp thời:** cần **Giám đốc Vận hành**, owner của `ghi_nhan_luc`, `dat_luc` và `ket_thuc_luc` theo bảng owner nháp (đang chờ nhóm xác nhận), yêu cầu Data Engineering xuất lại file có cột `ghi_nhan_luc`. Khi có cột này tôi sẽ chạy lại và liệt kê từng chuyến vào kho trễ quá 2 giờ. Cùng owner này cần xác nhận lại mốc kết thúc của CX1009 và CX1004.
- **Giá cước** (dòng 2, 7, 10): owner là **Trưởng khối Tài chính**. Đây là lỗi nặng nhất vì ảnh hưởng tới doanh thu. Nên ghi sự cố bằng skill `caseco-dq-incident`.
- **Tài xế trùng mã** (dòng 8): owner là Trưởng phòng Quản lý tài xế. **Kênh sai miền** (dòng 3): owner là Giám đốc Kinh doanh.
- Tôi không sửa file. Các lỗi trên cần được owner xác nhận và sửa ở hệ thống nguồn.
