**Lưu ý trước: file bạn gửi không phải file chuyến đi.** `thanh_toan_tuan48.csv` có các cột `thanh_toan_id, chuyen_id, so_tien, don_vi, trang_thai, thoi_diem`, tức là **bảng thanh toán** tuần 48, không có cột nào của bảng chuyến đi (`tai_xe_id`, `gia_cuoc_vnd`, `dat_luc`, `ket_thuc_luc`, `ghi_nhan_luc`, `kenh`...). Vì vậy dưới đây tôi kiểm **bảng thanh toán**; các kiểm tra cần bảng chuyến đi thì ghi "Không đo được". Nếu bạn định gửi file chuyến đi, hãy gửi thêm `chuyen_di_tuan48.csv`, tôi sẽ kiểm cả hai và đối chiếu chéo.

## Tóm tắt

Đã kiểm 322 dòng thanh toán: 2 loại lỗi, 17 dòng lỗi. Nặng nhất là **15 thanh toán ghi `don_vi = nghin_VND`** thay vì `VND`: cộng thẳng cột `so_tien` sẽ tính 15 khoản này là 1.512 đồng thay vì khoảng 1.512.000 đồng, làm sai doanh thu thu được và đối soát tuần 48.

Cách kiểm: script `profile.py` của skill được viết cho file chuyến đi làm đầu vào chính, nên tôi không đưa file thanh toán vào chỗ đó (sẽ cho kết quả sai). Tôi chạy một đoạn Python nhỏ đọc file thanh toán (chỉ đọc, không sửa) để đếm, không đếm bằng mắt.

## Bảng theo chiều

| Chiều | Số lỗi | Số nghi vấn | Loại lỗi (cột, điều kiện) |
|---|---|---|---|
| Chính xác | 0 | 0 | Không đo được việc `so_tien` khớp `gia_cuoc_vnd`: thiếu bảng chuyến đi. Các khoản `VND` nằm trong 25.000 – 160.000, không có giá trị lạ |
| Đầy đủ | 0 | 0 | Không cột nào trống. Không đo được "chuyến hoàn thành mà thiếu thanh toán": thiếu bảng chuyến đi (38 mã `CX48001–CX48360` không có thanh toán, có thể là chuyến hủy hoặc miễn phí) |
| Nhất quán | 0 | 0 | Không đo được đối chiếu `so_tien` với `gia_cuoc_vnd`: thiếu bảng chuyến đi |
| Kịp thời | 2 | 0 | `thoi_diem` = 2026-12-29, sau hôm nay (2026-12-03) và ngoài tuần 48 (23–29/11) |
| Duy nhất | 0 | 0 | `thanh_toan_id` và `chuyen_id` không trùng (322/322 giá trị khác nhau) |
| Hợp lệ | 15 | 0 | `don_vi` = `nghin_VND`, ngoài miền {`VND`} |

## Chi tiết

Số dòng tính từ dòng dữ liệu đầu tiên (không tính tiêu đề), tiền tố `TT:` = file thanh toán.

| Dòng | Chiều | Mức | Cột | Bằng chứng (giá trị thật) |
|---|---|---|---|---|
| TT:10 | Hợp lệ | Lỗi | don_vi | TT480010, CX48011: `so_tien=160`, `don_vi=nghin_VND` |
| TT:36 | Hợp lệ | Lỗi | don_vi | TT480036, CX48040: `46`, `nghin_VND` |
| TT:56 | Hợp lệ | Lỗi | don_vi | TT480056, CX48062: `139`, `nghin_VND` |
| TT:64 | Hợp lệ | Lỗi | don_vi | TT480064, CX48071: `35`, `nghin_VND` |
| TT:76 | Hợp lệ | Lỗi | don_vi | TT480076, CX48087: `125`, `nghin_VND` |
| TT:78 | Hợp lệ | Lỗi | don_vi | TT480078, CX48089: `130`, `nghin_VND` |
| TT:133 | Hợp lệ | Lỗi | don_vi | TT480133, CX48150: `105`, `nghin_VND` |
| TT:173 | Hợp lệ | Lỗi | don_vi | TT480173, CX48192: `26`, `nghin_VND` |
| TT:192 | Hợp lệ | Lỗi | don_vi | TT480192, CX48213: `141`, `nghin_VND` |
| TT:194 | Hợp lệ | Lỗi | don_vi | TT480194, CX48215: `62`, `nghin_VND` |
| TT:205 | Hợp lệ | Lỗi | don_vi | TT480205, CX48230: `90`, `nghin_VND` |
| TT:210 | Hợp lệ | Lỗi | don_vi | TT480210, CX48235: `149`, `nghin_VND` |
| TT:244 | Hợp lệ | Lỗi | don_vi | TT480244, CX48271: `158`, `nghin_VND` |
| TT:245 | Hợp lệ | Lỗi | don_vi | TT480245, CX48272: `39`, `nghin_VND` |
| TT:271 | Hợp lệ | Lỗi | don_vi | TT480271, CX48306: `107`, `nghin_VND` |
| TT:286 | Kịp thời | Lỗi | thoi_diem | TT480286, CX48322: `2026-12-29 17:21` (các dòng kề bên đều là 2026-11-29) |
| TT:316 | Kịp thời | Lỗi | thoi_diem | TT480316, CX48354: `2026-12-29 19:43` (các dòng kề bên đều là 2026-11-29) |

Ghi chú: hai dòng `thoi_diem` trông giống gõ nhầm tháng 11 thành 12, nhưng đó là suy đoán; giá trị đúng phải do hệ thống nguồn xác nhận, tôi không sửa.

## Không tính là lỗi

- Tất cả 322 dòng có `trang_thai = thanh_cong`: hợp lệ, nhưng nghĩa là file chỉ chứa thanh toán thành công. Nếu cần biết thanh toán thất bại hoặc hoàn tiền thì phải lấy nguồn khác.
- 38 mã chuyến trong dải `CX48001–CX48360` không có thanh toán: chưa thể coi là lỗi, vì chuyến hủy hoặc chuyến miễn phí (ví dụ mã `FREE100`) hợp lệ khi không có thanh toán. Cần bảng chuyến đi để phân loại.

## Việc tiếp theo

- **Owner cần quyết định:** `thanh_toan.so_tien` và `thanh_toan.don_vi` thuộc **Kế toán trưởng** (steward: Chuyên viên đối soát thanh toán). Lưu ý: bảng owner hiện là bản nháp, chờ nhóm xác nhận. `thanh_toan.thoi_diem` chưa có trong bảng owner, **cần owner xác nhận**.
- Đề nghị ghi sự cố cho lỗi nặng nhất (15 khoản `nghin_VND`) bằng skill `caseco-dq-incident` để tìm nguyên nhân gốc (ví dụ đối tác hoặc luồng nào gửi đơn vị nghìn đồng) và sửa ở hệ thống nguồn, không sửa tay trên file.
- Gửi thêm `chuyen_di_tuan48.csv` nếu bạn muốn tôi kiểm file chuyến đi và đối chiếu `so_tien` với `gia_cuoc_vnd`, cũng như thanh toán thiếu cho chuyến hoàn thành.
