# Nhật ký sự cố chất lượng dữ liệu · Nhóm BuiNgocVu

> Mỗi sự cố một mục, đánh mã DQ-1, DQ-2… theo thứ tự. Lab 4 cần ít nhất một mục cho lỗi nặng nhất của tuần 48.
> Skill 3 nháp, nhóm duyệt. Mỗi lần "vì sao" dẫn một dữ kiện trong danh sách, ví dụ "(D2)". Thiếu dữ kiện thì dừng và ghi **Cần hỏi thêm:**, không bịa.
> Nhánh xương cá chọn một trong: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường.
> Owner là chức danh nghiệp vụ trong `references/owners.md`, không phải Data Engineering hay IT.
> Claude Code (Sonnet 5.5) nháp theo skill `caseco-dq-incident` từ kết quả `profile.py` và `python3 -m labkit --chay-luat`; @bngcVu duyệt ngày 2026-12-03. Sự cố vẫn "đang xử lý" vì nguyên nhân gốc còn tạm, chờ trả lời các câu ở **Cần hỏi thêm**.

### DQ-1 · Thanh toán đối tác HK02 ghi theo nghìn đồng, doanh thu kênh đối tác hụt

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | DQ-R09 · Đơn vị thanh toán là VND (15 dòng); kèm DQ-R02 · Giá cước ghi đúng đơn vị đồng (4 dòng) |
| Phát hiện lúc, bởi | 2026-11-30 06:00 (dữ liệu trích) · `scripts/profile.py` của skill `caseco-dq-profile` ở Lab 4 chặng 2, xác nhận bằng `python3 -m labkit --chay-luat` |
| Mức độ | 1 · Làm sai doanh thu theo kênh trên dashboard Giám đốc Kinh doanh, một số tiền dùng để ra quyết định |
| Owner | Kế toán trưởng |
| SLA | Khoanh vùng trong 4 giờ (mức 1): chặn bước 03 khi DQ-R09 > 0 |
| Ảnh hưởng | `doanh_thu_theo_kenh.doanh_thu_vnd` của kênh `doi_tac` ngày 23–28/11; dashboard Giám đốc Kinh doanh; đối soát của Kế toán; `dac_trung_tai_xe.gia_tb_vnd` của tài xế chạy chuyến HK02 có giá ghi theo nghìn |
| Trạng thái | đang xử lý |

**Dữ kiện:** D1: 15/322 thanh toán tuần 48 có `don_vi = 'nghin_VND'`, ví dụ `so_tien = 160` cho chuyến có `gia_cuoc_vnd = 160000`. · D2: Cả 15 thanh toán đó thuộc chuyến `kenh = doi_tac`, `doi_tac_id = HK02`; HK02 có 15 chuyến hoàn thành, tức là mọi thanh toán của HK02 đều ghi nghìn đồng; KS01, TT03 không có dòng nào. · D3: 4 chuyến HK02 còn có `gia_cuoc_vnd` từ 26 đến 107 trong bảng chuyến đi (DQ-R02). · D4: Bước `02_stg_thanh_toan.sql` chỉ lọc `trang_thai = 'thanh_cong'` và chép `don_vi`; bước `03_doanh_thu_theo_kenh.sql` cộng `SUM(t.so_tien)` mà không đọc `don_vi` (lineage cột: không có cạnh từ `don_vi` tới `doanh_thu_theo_kenh`). · D5: Doanh thu kênh đối tác tuần 48 bị hụt 1.510.488 đồng, khoảng 19% doanh thu kênh này; `so_chuyen` không đổi. · D6: Trước Lab 4, repo không có hợp đồng dữ liệu hay quy tắc nào về đơn vị (`hop-dong-chat-luong.md` và `dq_rules.sql` còn trống).

**5 lần vì sao**

1. Vì sao doanh thu kênh đối tác trên dashboard thấp bất thường trong khi số chuyến bình thường? Vì 15 thanh toán được cộng như đồng nhưng thực ra là nghìn đồng, làm hụt khoảng 19% (D1, D5).
2. Vì sao số nghìn đồng được cộng như đồng? Vì bước 03 cộng `so_tien` mà không đọc `don_vi`, còn bước 02 không lọc hay quy đổi đơn vị (D4).
3. Vì sao dữ liệu sai đơn vị đi qua pipeline mà không ai chặn? Vì không có quy tắc nào kiểm `don_vi` hay miền giá trị của tiền trước bước 03, và kiểu số nguyên của `so_tien` vẫn hợp lệ (D4, D6).
4. Vì sao chỉ đối tác HK02 gửi nghìn đồng? Vì đường tích hợp của HK02 gửi cả giá cước lẫn thanh toán theo nghìn đồng, khác hai đối tác còn lại (D2, D3); chưa có hợp đồng dữ liệu nào buộc đối tác gửi VND (D6).
5. Vì sao đường tích hợp HK02 được đưa vào chạy mà không ai phát hiện khác biệt đơn vị? Chưa có dữ kiện: chưa biết HK02 bắt đầu tích hợp khi nào, có ai kiểm thử đầu vào hay không. Dừng ở đây, xem **Cần hỏi thêm**.

**Nguyên nhân gốc:** (tạm, đến lần vì sao thứ 4) Quy trình đưa đối tác vào hệ thống không có hợp đồng dữ liệu về đơn vị tiền và không có bước kiểm `don_vi` trước khi cộng doanh thu, nên một đối tác gửi nghìn đồng lọt thẳng vào dashboard. · **Nhánh xương cá:** quy trình

**Sửa ở nguồn:** Kế toán trưởng yêu cầu đối tác HK02 gửi `so_tien` và giá cước theo VND, hoặc hệ thống thanh toán quy đổi sang VND trước khi ghi; đưa điều khoản "chỉ VND, báo trước 30 ngày khi đổi đơn vị" vào `hop-dong-chat-luong.md` và vào quy trình tích hợp đối tác mới. Không sửa tay CSV. · **Quy tắc mới:** DQ-R09 (`don_vi` chỉ là VND, mức 1, chặn bước 03) và DQ-R10 (`so_tien` khớp `gia_cuoc_vnd`), đã thêm vào `capstone/chat-luong/dq_rules.sql`. · **Cần hỏi thêm:** Hỏi Giám đốc Kinh doanh (quản lý quan hệ đối tác): HK02 bắt đầu tích hợp từ ngày nào, và các tuần trước có cùng lỗi không? Hỏi Kế toán trưởng: tiền thực thu từ HK02 là VND hay nghìn đồng, và báo cáo tài chính các tháng trước có bị ảnh hưởng không? Hỏi Data Engineering (custodian): quy trình đưa nguồn mới vào pipeline có bước kiểm thử đầu vào nào?
