Trước khi viết thẻ, một điểm về ô Owner: mình **không ghi Data Engineering** được, kể cả ghi tạm.

- **Data Engineering là custodian**: giữ hệ thống, chạy pipeline, sửa lỗi kỹ thuật khi được yêu cầu.
- **Owner** là người chịu trách nhiệm về *ý nghĩa* của giá cước và quyết định dữ liệu đó có đủ tốt để dùng hay không (ví dụ duyệt ngưỡng, quyết định chặn báo cáo doanh thu khi trượt). Đó là vai trò nghiệp vụ.

Theo bảng owner của nhóm (`references/owners.md`), `chuyen_di.gia_cuoc_vnd` có owner nghiệp vụ là **Trưởng khối Tài chính**; Data Engineering đã được ghi đúng chỗ ở cột Custodian. Nên thẻ dưới đây dùng Trưởng khối Tài chính. Nếu nhóm thấy bảng owner chưa đúng, hãy sửa `owners.md` (đối chiếu RACI Ngày 2) chứ không sửa riêng thẻ này.

### DQ-R__ · Giá cước không âm

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có `gia_cuoc_vnd` khác NULL, theo ngày `ket_thuc_luc` (mọi trạng thái, vì giá âm không hợp lệ ở bất kỳ trạng thái nào) |
| Ngưỡng | 0 dòng có `gia_cuoc_vnd < 0` mỗi ngày (đề xuất, chờ owner duyệt) |
| Đo bằng | truy vấn SQLite bên dưới · chạy lúc 6:00 hằng ngày cho ngày `:ngay_trich` |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Tài chính và Chuyên viên kiểm soát doanh thu (steward); cách ly các chuyến giá âm khỏi báo cáo doanh thu ngày đó cho tới khi được xác minh; Data Engineering (custodian) truy nguồn ghi nhận |
| Phục vụ quyết định | Tài chính chốt doanh thu ngày và đối soát với `thanh_toan` |

```sql
-- trả về số dòng vi phạm (giá cước âm) trong ngày :ngay_trich
SELECT COUNT(*) AS so_dong_vi_pham
FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL
  AND gia_cuoc_vnd < 0
  AND date(ket_thuc_luc) = :ngay_trich;
```

Ghi chú về ngưỡng:
- Ngưỡng 0 dòng ở đây không gây báo động giả: giá **bằng 0** (ví dụ chuyến dùng mã `FREE100`) vẫn đạt vì điều kiện là `< 0`, không phải `<= 0`. Quy tắc này chỉ bắt giá âm; nếu muốn bắt giá quá thấp (ví dụ < 5.000) thì đó là một quy tắc khác và phải loại chuyến có mã khuyến mãi.
- Trên `du-lieu/chuyen_di_tuan48.csv`, phép đo này bắt được 2 dòng: ngày 2026-11-25 (1 dòng, -103.000) và 2026-11-27 (1 dòng, -145.000), cả hai đều `hoan_thanh`, không có mã khuyến mãi. Tức là quy tắc sẽ trượt ở 2 ngày đó.
- Nếu nghiệp vụ có hoàn tiền ghi dưới dạng giá âm, owner cần xác nhận; khi đó hoàn tiền nên nằm ở bảng/trạng thái riêng, không ở `gia_cuoc_vnd`.
- Lưu ý: cột `trang_thai` có cả giá trị `hoan thanh` (thiếu gạch dưới); quy tắc này không lọc theo trạng thái nên không bị ảnh hưởng, nhưng nên có quy tắc hợp lệ riêng cho `trang_thai`.

Nguồn: bản nháp do Claude Code (Sonnet 5.5) viết bằng skill `caseco-dq-rule`, owner chép từ `references/owners.md`. Nhóm vui lòng duyệt lại, đặc biệt ngưỡng và mức sự cố, trước khi đưa vào bộ quy tắc.
