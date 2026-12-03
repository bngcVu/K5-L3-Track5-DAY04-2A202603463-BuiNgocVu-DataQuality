Tôi đã ghi sự cố **DQ-01** vào `ngay-04/nhat-ky-su-co.md`. Tuy vậy tôi **chưa đóng sự cố** và **chưa ghi "nhân viên nhập sai" làm nguyên nhân gốc**. Lý do nằm ở dưới.

**Tôi kiểm tra được gì trong dữ liệu**
- D1: `chuyen_di_tuan48.csv` có đúng 2 dòng giá cước âm. CX48104 là -103.000 VND (ghi nhận 25/11), CX48241 là -145.000 VND (ghi nhận 27/11). Cả hai đều qua kênh ung_dung, trạng thái hoan_thanh.
- D2: `thanh_toan_tuan48.csv` ghi hai chuyến này **thanh toán dương, thành công**, đúng 103.000 và 145.000 VND. Khách trả đúng tiền; chỉ có dấu bị đảo khi ghi giá cước vào bảng chuyến đi.
- D4: "Nhân viên nhập sai" được ghi vào phần Dữ kiện như **lời khai chưa kiểm chứng**.

**Vì sao chưa ghi nhân viên nhập sai làm nguyên nhân gốc**
Đây là triệu chứng, chưa phải nguyên nhân gốc. Kể cả khi có người gõ nhầm, câu hỏi tiếp theo vẫn là: vì sao màn hình hoặc API cho phép lưu một giá cước âm? Dữ liệu hiện có chỉ cho tôi đi được 2 lần "vì sao". Hai chuyến lại thuộc kênh ung_dung, nơi giá cước có thể do hệ thống tính chứ không phải người nhập. Vì vậy tôi để trống ô Nguyên nhân gốc và Nhánh xương cá ("chưa xác định").

**Tóm tắt sự cố**
| Trường | Giá trị |
|---|---|
| Mức độ | 1, SLA khoanh vùng 4 giờ. Doanh thu tuần 48 trên dashboard Giám đốc Kinh doanh bị thấp hơn thực tế 496.000 VND |
| Owner | Trưởng khối Tài chính |
| Trạng thái | **đang xử lý** |

**Cần trả lời để đóng sự cố**
1. Chuyên viên kiểm soát doanh thu hoặc bộ phận sản phẩm ứng dụng: giá cước kênh ung_dung do người nhập tay hay do ứng dụng/API ghi? Có log bản ghi gốc của CX48104 và CX48241 không?
2. Bộ phận phát triển ứng dụng: màn hình hoặc API có kiểm `gia_cuoc_vnd > 0` không? Quanh ngày 25/11 có thay đổi nào được triển khai không, và ai duyệt?
3. Trưởng khối Tài chính: hai chuyến này đã vào dashboard hoặc kỳ đối soát nào chưa?

**Đề xuất (chờ xác nhận nguyên nhân)**
- **Sửa ở nguồn:** thêm kiểm tra `gia_cuoc_vnd > 0` ở màn hình/API ghi chuyến và ràng buộc CHECK ở bảng đích. Sửa hai dòng tại hệ thống nguồn rồi ghi lại, không sửa tay trong kho.
- **Quy tắc mới:** "Giá cước chuyến hoàn thành phải dương". Chiều hợp lệ, ngưỡng 0 dòng vi phạm mỗi lần nạp, owner Trưởng khối Tài chính, trượt thì mở sự cố mức 1 và chặn làm mới dashboard. Thẻ đầy đủ kèm SQL có trong nhật ký.

Khi có câu trả lời cho các câu hỏi trên, tôi sẽ hoàn tất 5 lần vì sao, điền nguyên nhân gốc và chuyển trạng thái.
