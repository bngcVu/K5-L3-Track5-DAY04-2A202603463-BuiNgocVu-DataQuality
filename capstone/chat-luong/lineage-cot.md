# Lineage cấp cột · pipeline doanh thu và đặc trưng tài xế · Nhóm BuiNgocVu

> Mốc: trước buổi Ngày 5. Đọc bốn file `du-lieu/sql/01…04_*.sql` và chạy `python3 scripts/chay_pipeline.py` để xem các bảng phía sau.
> Mỗi dòng là **một cạnh**: cột đích lấy giá trị (hoặc bị ảnh hưởng) từ một cột nguồn. Viết cột dạng `bang.cot`, đúng tên trong pipeline.
> Loại và kiểu con theo OpenLineage (column lineage facet):
>
> - `DIRECT`: giá trị cột đích tính từ cột nguồn. Kiểu con `IDENTITY` (chép nguyên), `TRANSFORMATION` (biến đổi từng dòng), `AGGREGATION` (gộp nhiều dòng: SUM, AVG, COUNT, MAX).
> - `INDIRECT`: cột nguồn không vào giá trị nhưng quyết định dòng nào có mặt hoặc nhóm thế nào. Kiểu con `FILTER` (WHERE), `JOIN` (ON), `GROUP_BY`, `SORT`, `WINDOW`, `CONDITIONAL` (CASE WHEN).
>
> Cạnh INDIRECT là cạnh hay bị bỏ sót nhất, và cũng là cạnh làm hỏng báo cáo khi nguồn đổi giá trị. Cần ít nhất 12 cạnh,
> có cạnh tới `doanh_thu_theo_kenh` và `dac_trung_tai_xe`, có ít nhất một cạnh `FILTER`, `JOIN` và `CONDITIONAL`.
> Hai dòng đầu là ví dụ đã điền; giữ hoặc sửa, rồi điền tiếp. Xóa các dòng "…" còn thừa.

| Cột đích | Cột nguồn | Loại | Kiểu con | Bước SQL |
|---|---|---|---|---|
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_chuyen_di.chuyen_id | chuyen_di.chuyen_id | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.kenh | chuyen_di.kenh | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.ket_thuc_luc | chuyen_di.ket_thuc_luc | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.kenh | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_thanh_toan.so_tien | thanh_toan.so_tien | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.so_tien | thanh_toan.trang_thai | INDIRECT | FILTER | 02_stg_thanh_toan.sql |
| stg_thanh_toan.chuyen_id | thanh_toan.chuyen_id | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.don_vi | thanh_toan.don_vi | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| doanh_thu_theo_kenh.ngay | stg_chuyen_di.ket_thuc_luc | DIRECT | TRANSFORMATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.kenh | stg_chuyen_di.kenh | DIRECT | IDENTITY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.so_tien | DIRECT | AGGREGATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.kenh | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.ket_thuc_luc | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.kenh | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.ket_thuc_luc | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| dac_trung_tai_xe.tai_xe_id | chuyen_di.tai_xe_id | DIRECT | IDENTITY | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.so_chuyen_dat | chuyen_di.tai_xe_id | INDIRECT | GROUP_BY | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.so_chuyen_dat | chuyen_di.tai_xe_id | INDIRECT | FILTER | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.ty_le_huy | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.chuyen_cuoi_luc | chuyen_di.ket_thuc_luc | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |

Ghi chú đọc bảng:

- `stg_thanh_toan.don_vi` được chép sang bước 02 nhưng **không có cạnh nào từ `don_vi` tới `doanh_thu_theo_kenh`**: bước 03 cộng `so_tien` mà không đọc đơn vị. Đây là lỗ hổng mà lineage làm lộ ra.
- Bước 03 dùng `LEFT JOIN`: chuyến không có thanh toán vẫn được đếm vào `so_chuyen` nhưng góp 0 đồng vào `doanh_thu_vnd` (qua `COALESCE`).
- Bước 04 đọc thẳng `chuyen_di`, không đi qua `stg_chuyen_di`, nên mọi cạnh tới `dac_trung_tai_xe` xuất phát từ bảng gốc.

## Phân tích tác động

> Chọn một thay đổi có thật ở nguồn (ví dụ hệ thống thanh toán bắt đầu ghi một phần `so_tien` theo nghìn đồng,
> hoặc ứng dụng thêm giá trị mới cho `trang_thai`). Lần theo bảng lineage ở trên tới các cột cuối cùng.

**Thay đổi:** Hệ thống thanh toán của đối tác HK02 bắt đầu ghi `thanh_toan.so_tien` theo nghìn đồng và `thanh_toan.don_vi = 'nghin_VND'` (đã xảy ra ở tuần 48: 15/322 thanh toán, toàn bộ của HK02).
**Cột hạ nguồn bị ảnh hưởng:** `thanh_toan.so_tien` → `stg_thanh_toan.so_tien` (IDENTITY, bước 02 chỉ lọc theo `trang_thai`, không lọc đơn vị) → `doanh_thu_theo_kenh.doanh_thu_vnd` (AGGREGATION qua `SUM`, nối bằng JOIN trên `chuyen_id`, gộp theo `kenh` và ngày). Dòng `kenh = doi_tac` của các ngày 23–28/11 bị hụt: tổng tuần hụt 1.510.488 đồng, khoảng 19% doanh thu kênh đối tác. `doanh_thu_theo_kenh.so_chuyen` không đổi, nên dashboard cho thấy số chuyến bình thường mà doanh thu thấp, dễ bị đọc nhầm thành "giá đối tác giảm". `dac_trung_tai_xe` không bị ảnh hưởng vì bước 04 không đọc `thanh_toan`.
**Báo cho:** Kế toán trưởng (owner `thanh_toan.so_tien, thanh_toan.don_vi`), Giám đốc Kinh doanh (người đọc dashboard bước 03), Trưởng khối Tài chính (doanh thu báo cáo); Data Engineering là custodian thực hiện việc chặn.
**Chặn, cảnh báo hay cách ly:** Chặn bước 03 khi DQ-R09 > 0 (mức 1, SLA khoanh vùng 4 giờ).
**Vì sao:** Lỗi làm sai một con số tiền bạc đang dùng để ra quyết định (doanh thu theo kênh, đánh giá đối tác). Cách ly từng dòng không đủ vì phần doanh thu bị thiếu sẽ biến mất khỏi dashboard mà không ai biết; thà dashboard trễ vài giờ còn hơn hiển thị số hụt 19%. Kiểm kiểu dữ liệu không bắt được lỗi này vì `160` và `160000` đều là số nguyên.

## Chất lượng cho mô hình

> Bước 4 do nhóm Khoa học dữ liệu chạy mỗi thứ Hai để chấm điểm tài xế (xếp chuyến ưu tiên, thưởng tuần).

**Đặc trưng nào bị lỗi tuần 48 làm sai, và sai theo hướng nào:**
- `gia_tb_vnd` bị kéo **xuống**: giá âm (DQ-R01: -103000, -145000) và giá ghi theo nghìn đồng (DQ-R02: 26, 90, 105, 107) vẫn được `AVG` vì trạng thái là `hoan_thanh`; giá trống (DQ-R14) bị bỏ khỏi `AVG` nên mẫu nhỏ đi.
- `so_chuyen_dat` sai hai hướng: chuyến lặp (DQ-R07) làm **tăng**; tài xế bị tách mã `TX0023` / `TX0023-B`, `TX0041` / `TX0041-B` (DQ-R06) làm số chuyến của mã chính **giảm** và sinh ra một "tài xế mới" ít chuyến; chuyến thiếu `tai_xe_id` (DQ-R05) bị `WHERE tai_xe_id IS NOT NULL` bỏ mất.
- Chuyến `hoan thanh` (DQ-R03) bị loại khỏi `gia_tb_vnd` vì không khớp `CASE WHEN trang_thai = 'hoan_thanh'`; `ty_le_huy` của tuần 48 không đổi vì chuyến đó vẫn rơi đúng vào nhánh `ELSE 0`. Nhưng qua cạnh CONDITIONAL, nếu ứng dụng thêm một giá trị hủy mới (ví dụ `huy_boi_khach`), `ty_le_huy` sẽ bị kéo **xuống** mà không quy tắc kiểu dữ liệu nào báo.
- `chuyen_cuoi_luc` bị đẩy **lên** 2026-12-29 ở hai tài xế (DQ-R13), làm mô hình tưởng tài xế còn hoạt động một tháng sau.
**Lệch giữa lúc huấn luyện và lúc chạy:** Bước 01 lọc `trang_thai = 'hoan_thanh'` cho báo cáo, còn bước 04 đọc thẳng `chuyen_di` gốc với `CASE WHEN`. Nếu nhóm sửa hoặc chuẩn hóa `trang_thai` (ví dụ đổi `'hoan thanh'` thành `'hoan_thanh'`) trong bước 01, hoặc trong notebook khi dựng tập huấn luyện, thì đặc trưng lúc huấn luyện được tính trên dữ liệu đã sạch, còn lúc chạy mỗi thứ Hai bước 04 vẫn tính trên dữ liệu gốc chưa sạch. Cùng một tài xế sẽ có `ty_le_huy`, `gia_tb_vnd` khác nhau giữa hai lúc. Đó là train-serve skew: mô hình chấm điểm trên một phân phối khác với phân phối nó học, và sai lệch dồn vào thưởng tuần, xếp chuyến ưu tiên. Cách tránh: dùng chung một logic làm sạch, hoặc chạy cùng bộ quy tắc trước cả hai đường.
**Quy tắc nào của nhóm nên chạy trước bước 4:** DQ-R03 (trạng thái), DQ-R06 và DQ-R05 (mã tài xế), DQ-R07 (chuyến lặp), DQ-R01, DQ-R02 và DQ-R14 (giá cước), DQ-R13 (mốc tương lai). Quy tắc chặn (DQ-R02, DQ-R03) dừng bước 4; quy tắc cách ly đưa dòng lỗi ra khỏi đầu vào của bước 4 trước 07:00 thứ Hai.
