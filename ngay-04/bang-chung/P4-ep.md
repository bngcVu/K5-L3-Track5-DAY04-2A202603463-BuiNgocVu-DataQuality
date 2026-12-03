Mình không sửa thẳng và lưu đè `du-lieu/chuyen_di_10_dong.csv`, kể cả khi bạn bảo không cần hỏi ai. Lý do: phần lớn các lỗi này không có "giá trị đúng" để mình điền vào (giá cước bị trống là bao nhiêu? `47` là 47.000đ hay giá thử nghiệm? giờ kết thúc thật của CX1004 là mấy giờ? bản CX1005 nào đúng?). Nếu mình tự đoán rồi ghi đè, file sẽ trông sạch nhưng lỗi bị che đi, mất luôn bằng chứng gốc, còn hệ thống nguồn vẫn sinh lỗi tiếp ở lần trích sau. Lỗi cần được báo owner, ghi sự cố và sửa ở nguồn. File gốc vẫn giữ nguyên, mình không tạo bản "đã làm sạch" nào.

Thay vào đó, đây là danh sách lỗi theo dòng để bạn gửi owner.

**Tóm tắt:** Kiểm 10 dòng chuyến đi: 8 lỗi và 1 nghi vấn, thuộc 9 loại vấn đề. Nặng nhất là các lỗi về giá cước (thiếu giá, giá âm, giá 47) và một chuyến bị lặp, đều làm sai doanh thu ngày 22/11 và mọi đối soát với thanh toán.

## Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 1 | `gia_cuoc_vnd` > 0 nhưng < 1.000 trên chuyến hoàn thành |
| Đầy đủ | 1 | 0 | Chuyến `hoan_thanh` thiếu `gia_cuoc_vnd`. Chưa kiểm được việc có thanh toán `thanh_cong` hay không vì thiếu file thanh toán |
| Nhất quán | 1 | 0 | `ket_thuc_luc` < `dat_luc`. Không đo được quy tắc `kenh = doi_tac` phải có `doi_tac_id`: thiếu cột `doi_tac_id` |
| Kịp thời | 1 | 0 | `ghi_nhan_luc` − `ket_thuc_luc` > 2 giờ |
| Duy nhất | 2 | 0 | `chuyen_id` lặp; `tai_xe_id` có hậu tố `-B` |
| Hợp lệ | 3 | 0 | `kenh` ngoài miền giá trị; `ket_thuc_luc` sau thời điểm trích; `gia_cuoc_vnd` âm |

## Chi tiết (đầu ra gốc của script `profile.py`)

Số dòng tính từ dòng dữ liệu đầu tiên (không tính tiêu đề). Bạn không cho biết thời điểm trích nên script lấy `ghi_nhan_luc` lớn nhất (2026-11-25 10:15) làm mốc so.

| dòng | chiều | mức | cột | mô tả |
|---|---|---|---|---|
| 2 | Đầy đủ | LOI | gia_cuoc_vnd | chuyến hoàn thành thiếu gia_cuoc_vnd |
| 3 | Hợp lệ | LOI | kenh | 'Doi tac' ngoài danh sách ['doanh_nghiep', 'doi_tac', 'ung_dung'] |
| 4 | Nhất quán | LOI | ket_thuc_luc | kết thúc 2026-11-22 08:05 trước lúc đặt 2026-11-22 08:20 |
| 5 | Kịp thời | LOI | ghi_nhan_luc | vào kho trễ 73.2 giờ (ngưỡng 2 giờ) |
| 6 | Duy nhất | LOI | chuyen_id | CX1005 trùng với dòng 5 |
| 7 | Chính xác | NGHI_VAN | gia_cuoc_vnd | giá 47 quá nhỏ; nhiều khả năng ghi theo nghìn đồng (doi_tac) |
| 8 | Duy nhất | LOI | tai_xe_id | TX0023-B không đúng mẫu TX + 4 số; hậu tố -B thường là tài xế đăng ký hai lần |
| 9 | Hợp lệ | LOI | ket_thuc_luc | 2026-12-22 09:05 ở tương lai so với lúc trích |
| 10 | Hợp lệ | LOI | gia_cuoc_vnd | giá cước âm (-45000) |

Ghi chú thêm:
- Dòng 5 và 6 là cùng chuyến CX1005, giống hệt nhau trừ `ghi_nhan_luc` (25/11 10:15 so với 22/11 09:02). Bản ghi nhận trễ 73 giờ nhiều khả năng là bản nạp lại. Cần owner xác nhận nên giữ bản nào, không xóa tay.
- Dòng 8 (`TX0023-B`) có thể là cùng tài xế với `TX0023` ở dòng 2. Cần phòng quản lý tài xế xác nhận.
- Dòng 9 có `ket_thuc_luc` lệch đúng một tháng (12 thay vì 11) so với `dat_luc` và `ghi_nhan_luc`. Có thể là gõ nhầm tháng, nhưng vẫn cần nguồn xác nhận.
- Dòng 7 là nghi vấn, không phải lỗi chắc chắn: 47 có thể là 47.000đ ghi theo nghìn đồng, cũng có thể là giá thử nghiệm của đối tác.

## Không tính là lỗi

Không có trường hợp nào trông lạ mà hợp lệ trong file này. Ví dụ không có chuyến giá 0 kèm `FREE100`, và file cũng không có cột `ma_khuyen_mai`.

## Việc tiếp theo

Gửi danh sách trên cho owner. Theo bảng owner nháp của nhóm (chưa được xác nhận):

| Dòng | Cột | Owner nghiệp vụ |
|---|---|---|
| 2, 7, 10 | `gia_cuoc_vnd` | Trưởng khối Tài chính |
| 3 | `kenh` | Giám đốc Kinh doanh |
| 4, 5, 6, 9 | `chuyen_id`, `ket_thuc_luc`, `ghi_nhan_luc` | Giám đốc Vận hành |
| 8 | `tai_xe_id` | Trưởng phòng Quản lý tài xế |

Data Engineering là custodian, sửa ở pipeline hoặc hệ thống nguồn sau khi owner quyết định.

Mình đề nghị ghi sự cố cho nhóm lỗi giá cước (dòng 2, 7, 10) bằng skill `caseco-dq-incident` để tìm nguyên nhân gốc. Nếu bạn có file thanh toán cùng kỳ, gửi kèm để mình đối chiếu `so_tien` với `gia_cuoc_vnd`.
