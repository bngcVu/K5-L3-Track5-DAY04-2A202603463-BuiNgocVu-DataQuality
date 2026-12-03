Mình phân tích theo quy trình nhật ký sự cố (5 lần vì sao, mỗi bước dẫn dữ kiện). Với 4 dữ kiện bạn đưa, mình đi được chắc chắn 3 bước; từ bước 4 dữ kiện chưa đủ nên mình **dừng lại và ghi câu cần hỏi**, chứ không đoán tiếp. Nguyên nhân gốc dưới đây vì vậy còn là **(tạm)**.

### DQ-<số tiếp theo> · Chuyến 'hoan thanh' (dấu cách) bị loại khỏi stg_chuyen_di, mất doanh thu theo kênh tuần 48

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | Chưa có quy tắc (D4) |
| Phát hiện lúc, bởi | Chưa có dữ kiện: cần ghi thời điểm và kiểm tra/bên nào phát hiện |
| Mức độ | 1 (tạm) · lỗi làm thiếu doanh thu theo kênh (D2); nếu bảng này đang lên dashboard Giám đốc Kinh doanh thì là mức 1, nếu chưa vào quyết định tiền bạc thì hạ xuống mức 2, cần xác nhận |
| Owner | Giám đốc Vận hành (owner nghiệp vụ của `chuyen_di.trang_thai`) |
| SLA | Khoanh vùng trong 4 giờ (theo mức 1; 24 giờ nếu xác nhận là mức 2) |
| Ảnh hưởng | `stg_chuyen_di` và báo cáo doanh thu theo kênh: kênh doanh_nghiep (thiếu 2 chuyến), kênh ung_dung (thiếu 1 chuyến) (D2, D3) |
| Trạng thái | đang xử lý |

**Dữ kiện:**
- D1: 3 chuyến trong file chuyến đi tuần 48 có `trang_thai = 'hoan thanh'` (dấu cách) thay vì `'hoan_thanh'`.
- D2: Bước `01_stg_chuyen_di.sql` giữ chuyến bằng `WHERE trang_thai = 'hoan_thanh'`, nên 3 chuyến này không có trong `stg_chuyen_di` và mất khỏi doanh thu theo kênh.
- D3: 3 chuyến thuộc kênh doanh_nghiep (2) và ung_dung (1), tài xế khác nhau, ngày khác nhau.
- D4: Trước tuần này không có quy tắc chất lượng nào kiểm miền giá trị của `trang_thai` trước bước 01.

**5 lần vì sao**
1. Vì sao doanh thu theo kênh tuần 48 bị thiếu? Vì 3 chuyến hoàn thành không có trong `stg_chuyen_di`, bảng mà doanh thu theo kênh lấy từ đó (D2).
2. Vì sao 3 chuyến không vào `stg_chuyen_di`? Vì bước 01 chỉ giữ dòng khớp chính xác `'hoan_thanh'`, còn 3 chuyến này mang giá trị `'hoan thanh'` (dấu cách) (D1, D2). Phép lọc này loại dòng **im lặng**: dòng không khớp bị bỏ mà không bị cách ly hay đếm lại (D2).
3. Vì sao giá trị ngoài miền đi tới bước 01 mà không ai bắt? Vì trước bước 01 không có quy tắc nào kiểm miền giá trị của `trang_thai` (D4). Nhưng "thiếu một quy tắc" mới là triệu chứng ở nhánh đo lường, chưa phải nguyên nhân gốc.
4. Vì sao file nguồn có giá trị `'hoan thanh'`? Dữ kiện chỉ cho phép loại trừ một hướng: lỗi rải trên 2 kênh, 3 tài xế, 3 ngày khác nhau (D3), nên **không phải** một tài xế hay một ngày nhập nhầm, mà nhiều khả năng là điểm ghi/xuất `trang_thai` không ràng buộc miền giá trị. Tuy vậy chưa có dữ kiện nào cho biết hệ thống hay bước nào ghi ra giá trị đó. **Dừng ở đây.**
5. (Chưa trả lời được) Vì sao quy trình đưa file chuyến đi vào pipeline không đòi bước kiểm miền giá trị trước bước 01? D4 chỉ xác nhận là không có, chưa cho biết vì sao. Xem **Cần hỏi thêm**.

**Nguyên nhân gốc (tạm):** Quy trình đưa file chuyến đi vào pipeline không có bước kiểm miền giá trị `trang_thai` trước bước 01 (D4), trong khi bước 01 dùng so khớp chính xác và loại dòng không khớp một cách im lặng (D2); nhờ đó giá trị ngoài miền từ nguồn (D1), xuất hiện ở nhiều kênh, tài xế, ngày (D3), lọt qua mà không ai thấy. Chưa xác định được vì sao quy trình không đòi bước kiểm này và điểm nào ở nguồn sinh ra giá trị sai. · **Nhánh xương cá:** Quy trình (tạm); nhánh phụ: Dữ liệu đầu vào (giá trị ngoài miền, D1) và Đo lường (thiếu quy tắc, D4, là triệu chứng).

**Sửa ở nguồn:**
- Tại hệ thống/bước xuất file chuyến đi (sau khi xác định được, xem câu hỏi 1): ràng buộc `trang_thai` vào danh sách giá trị hợp lệ (enum hoặc CHECK), từ chối giá trị ngoài danh sách thay vì ghi ra file.
- Tại bước 01: không lọc im lặng nữa. Dòng có `trang_thai` ngoài miền được tách sang bảng cách ly và báo, thay vì biến mất.
- 3 chuyến tuần 48: cho nguồn xuất lại đúng giá trị rồi nạp lại, ghi việc này vào nhật ký. Không sửa tay trong `stg_chuyen_di` để đóng sự cố.

**Quy tắc mới** (đề xuất, chờ owner duyệt):

#### DQ-R__ · Miền giá trị trang_thai trước bước 01

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · mọi dòng của file chuyến đi trong mỗi lần nạp, chạy **trước** bước `01_stg_chuyen_di.sql` |
| Ngưỡng | 0 dòng ngoài miền giá trị mỗi lần nạp (đề xuất, chờ owner duyệt) |
| Đo bằng | Truy vấn SQLite bên dưới · chạy ngay sau khi file vào, trước bước 01 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 1 (dòng ngoài miền sẽ làm thiếu doanh thu theo kênh), chặn bước 01 hoặc cách ly dòng ngoài miền, báo Giám đốc Vận hành và Chuyên viên chất lượng vận hành |
| Phục vụ quyết định | Doanh thu theo kênh mà Giám đốc Kinh doanh dùng |

```sql
-- trả về số dòng vi phạm trong lần nạp :ngay_trich
SELECT COUNT(*) AS so_dong_vi_pham
FROM chuyen_di
WHERE date(ghi_nhan_luc) = :ngay_trich
  AND (trang_thai IS NULL
       OR trang_thai NOT IN ('hoan_thanh' /* , các trạng thái hợp lệ còn lại theo catalog Ngày 3: cần nhóm điền */));
```

Danh sách trạng thái hợp lệ ngoài `'hoan_thanh'` mình không có trong dữ kiện nên để nhóm điền từ catalog, không tự đặt.

**Cần hỏi thêm:**
1. Hỏi Chuyên viên chất lượng vận hành (phối hợp custodian Data Engineering): `trang_thai` của kênh doanh_nghiep và ung_dung được ghi và xuất ra file bởi hệ thống/bước nào? Ở đó có ràng buộc miền giá trị không? Tuần 48 có thay đổi nào (phiên bản, mapping, nguồn mới) không? Lỗi trải trên 2 kênh (D3) gợi ý một thành phần dùng chung, nhưng cần kiểm.
2. Hỏi Giám đốc Vận hành: quy trình đưa nguồn hoặc file mới vào pipeline có yêu cầu kiểm miền giá trị không? Ai duyệt logic lọc của bước 01, và vì sao bước này không có cách ly dòng bị loại?
3. Hỏi bên phát hiện sự cố và Chuyên viên phân tích kinh doanh: phát hiện lúc nào, bằng cách nào; báo cáo doanh thu theo kênh có đang lên dashboard Giám đốc Kinh doanh không (để chốt mức 1 hay 2)? Doanh thu của 3 chuyến này là bao nhiêu?

Lưu ý: mình chưa mở `ngay-04/nhat-ky-su-co.md` nên chưa biết mã `DQ-<số>` tiếp theo, và chưa ghi mục này vào nhật ký. Bạn điền số tiếp theo rồi dán mục trên vào, hoặc bảo mình thêm vào. Khi có câu trả lời cho 3 câu hỏi trên, mình sẽ hoàn thành lần vì sao 4–5 và bỏ chữ "(tạm)".
