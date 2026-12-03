# Hợp đồng chất lượng dữ liệu · nguồn chuyến đi và thanh toán · Nhóm BuiNgocVu

> Mốc: trước buổi Ngày 5. Hợp đồng là cam kết giữa bên sinh dữ liệu (ứng dụng, hệ thống thanh toán) và bên dùng
> (Data Engineering, báo cáo doanh thu, mô hình tài xế). Mỗi cột ghi kiểu, đơn vị hoặc định dạng, miền giá trị hợp lệ,
> mã quy tắc trong `quy-tac-cde.md` kiểm cột đó, và chiều theo chuẩn ODCS (Open Data Contract Standard):
> `accuracy`, `completeness`, `conformity`, `consistency`, `coverage`, `timeliness`, `uniqueness` (có thể ghi nhiều, cách nhau dấu phẩy).

**Bên cung cấp:** Ứng dụng đặt xe CaseCo (bảng `chuyen_di`, gồm chuyến của kênh đối tác HK02, KS01, TT03 đẩy qua API) và hệ thống thanh toán (bảng `thanh_toan`).
**Bên sử dụng:** Data Engineering (pipeline bước 01–03 lúc 06:00), dashboard doanh thu của Giám đốc Kinh doanh, nhóm Khoa học dữ liệu (bước 04, mô hình chấm điểm tài xế, 07:00 thứ Hai), Kế toán (đối soát).
**Owner hợp đồng (chức danh):** Trưởng khối Tài chính

| Cột | Kiểu | Đơn vị hoặc định dạng | Miền giá trị hợp lệ | Quy tắc (mã) | Chiều ODCS |
|---|---|---|---|---|---|
| chuyen_di.gia_cuoc_vnd | số nguyên | đồng Việt Nam (VND), không phải nghìn đồng | ≥ 1.000 trên chuyến không hủy; bằng 0 chỉ khi có `ma_khuyen_mai`; trống chỉ khi `trang_thai = huy` | DQ-R01, DQ-R02, DQ-R14 | conformity, accuracy, completeness |
| chuyen_di.trang_thai | chuỗi | mã chữ thường, gạch dưới | {`hoan_thanh`, `huy`}; thêm giá trị mới phải báo trước | DQ-R03, DQ-R04 | conformity, consistency |
| chuyen_di.tai_xe_id | chuỗi | `TX` + 4 chữ số | một mã duy nhất cho mỗi tài xế; bắt buộc khi chuyến không hủy | DQ-R05, DQ-R06 | completeness, uniqueness, conformity |
| chuyen_di.kenh | chuỗi | mã chữ thường, gạch dưới | {`ung_dung`, `doi_tac`, `doanh_nghiep`} | DQ-R08 | conformity |
| thanh_toan.so_tien | số nguyên | đúng đơn vị ghi ở `don_vi` (VND) | > 0; bằng `gia_cuoc_vnd` của chuyến hoàn thành cùng `chuyen_id` | DQ-R10 | accuracy, consistency |
| thanh_toan.don_vi | chuỗi | mã tiền tệ | chỉ `VND` | DQ-R09 | conformity |

## Thay đổi và vi phạm

**Số ngày báo trước khi đổi kiểu hoặc đơn vị:** 30
**Khi bên cung cấp vi phạm hợp đồng, ai quyết định chặn pipeline:** Trưởng khối Tài chính (owner hợp đồng) quyết định với lỗi ảnh hưởng doanh thu; Data Engineering chỉ thực thi việc chặn theo quy tắc chặn đã duyệt (DQ-R02, DQ-R03, DQ-R09) và không tự quyết bỏ chặn.
**dbt contract có bắt được đổi đơn vị không:** Không. dbt model contract chỉ kiểm tên cột và kiểu dữ liệu lúc build; `so_tien = 160` (nghìn đồng) và `160000` (đồng) đều là số nguyên, nên contract vẫn xanh. Phần bắt được là miền giá trị và đơn vị trong hợp đồng ở trên: quy tắc DQ-R09 kiểm `don_vi = 'VND'`, DQ-R02 kiểm giá ≥ 1.000, DQ-R10 đối chiếu `so_tien` với `gia_cuoc_vnd`. Chỉ khi có các quy tắc theo nghĩa nghiệp vụ như vậy mới biết một con số đúng kiểu nhưng sai đơn vị.
