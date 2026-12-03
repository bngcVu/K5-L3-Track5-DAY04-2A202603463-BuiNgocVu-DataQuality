# Charter quản trị dữ liệu CaseCo · v0 · Nhóm BuiNgocVu

> Charter này lớn dần qua 13 ngày. Ngày 4 bắt buộc mục "Lineage và chất lượng dữ liệu" (mốc trước buổi Ngày 5). Mục "Glossary & catalog" chép từ repo Ngày 3. Các mục khác để nguyên dòng "Điền ở Ngày …".

## Phạm vi và mục tiêu

Điền ở Ngày 12.

## Vai trò

Chép bảng RACI nhóm làm ở Ngày 2 vào đây ở Ngày 12.

## Glossary & catalog

- Ai sở hữu chương trình catalog (chức danh): …
- Baseline độ phủ "đủ cả ba" (owner, mô tả đã duyệt, dữ liệu cá nhân) trên các dòng catalog, ngày đo (lấy từ `python3 -m labkit`): …
- Mục tiêu sau 90 ngày (số, hạn và một chỉ số chất lượng đi kèm): …
- Quy tắc mô tả do AI viết: …
- Luồng duyệt thuật ngữ (ai đề xuất, ai duyệt, trạng thái nào): …
- Nhịp rà lại catalog và glossary: …
- Chỉ số này có thể bị "làm đẹp" thế nào, và nhóm chặn bằng cách nào: …

## Lineage và chất lượng dữ liệu

- Owner chương trình chất lượng dữ liệu (chức danh): Trưởng khối Tài chính
- CDE trọng yếu và số quy tắc của mỗi CDE: `chuyen_di.gia_cuoc_vnd` 3 quy tắc (DQ-R01, DQ-R02, DQ-R14); `chuyen_di.trang_thai` 2 (DQ-R03, DQ-R04); `chuyen_di.tai_xe_id` 2 (DQ-R05, DQ-R06); `chuyen_di.kenh` 1 (DQ-R08); `thanh_toan.so_tien` 1 (DQ-R10); `thanh_toan.don_vi` 1 (DQ-R09); cột phụ trợ `chuyen_id`, `ket_thuc_luc`, `ghi_nhan_luc` 4 (DQ-R07, DQ-R11, DQ-R12, DQ-R13). Tổng 14 quy tắc phủ sáu chiều, xem [quy-tac-cde.md](../chat-luong/quy-tac-cde.md).
- Mức sự cố 1/2/3 và SLA khoanh vùng: mức 1 = 4 giờ (sai số tiền đang dùng ra quyết định: doanh thu, đối soát, thưởng tài xế); mức 2 = 24 giờ (lệch một kênh, một ngày hoặc một nhóm tài xế, cách ly được); mức 3 = 72 giờ (không đổi kết luận báo cáo). Chi tiết từng quy tắc trong [sla.csv](../chat-luong/sla.csv).
- Quy tắc nào chặn pipeline, quy tắc nào chỉ cảnh báo, và vì sao: chặn DQ-R02 (giá theo nghìn đồng), DQ-R03 (trạng thái ngoài miền), DQ-R09 (đơn vị khác VND) vì chúng làm sai doanh thu cả kênh hoặc làm chuyến biến mất khỏi báo cáo, nên dashboard trễ còn hơn sai; cách ly DQ-R01, R05, R06, R07, R08, R10, R13, R14 vì lỗi chỉ ở vài dòng và phần còn lại đáng tin; chỉ cảnh báo DQ-R04 (thanh toán có thể về muộn), DQ-R11 và DQ-R12 (lệch ít, sửa sau được) để pipeline không dừng mỗi ngày.
- Lineage cột và thay đổi nguồn nguy hiểm nhất: [lineage-cot.md](../chat-luong/lineage-cot.md), 26 cạnh. Thay đổi nguy hiểm nhất là bên thanh toán đổi đơn vị `so_tien` sang nghìn đồng: bước 03 cộng `so_tien` mà không đọc `don_vi`, nên doanh thu kênh hụt âm thầm (tuần 48 hụt khoảng 19% kênh đối tác). Thứ hai là thêm giá trị `trang_thai` mới: cạnh FILTER ở bước 01 và CONDITIONAL ở bước 04 làm chuyến biến mất hoặc lệch tỷ lệ hủy.
- Hợp đồng với bên cung cấp: số ngày báo trước khi đổi kiểu hoặc đơn vị: 30 ngày, xem [hop-dong-chat-luong.md](../chat-luong/hop-dong-chat-luong.md).
- Chi phí một lỗi theo quy tắc 1-10-100 (phòng ngừa, sửa, để lọt): với lỗi đơn vị của đối tác HK02, phòng ngừa (1) là thêm điều khoản VND vào hợp đồng và quy tắc DQ-R09 lúc tích hợp, khoảng 2 giờ công; sửa sau khi vào kho (10) là truy 15 thanh toán, quy đổi ở nguồn, chạy lại pipeline và báo lại dashboard cả tuần, khoảng 20 giờ công của Data Engineering và Kế toán; để lọt tới quyết định (100) là ban lãnh đạo thấy doanh thu kênh đối tác thấp hơn thực tế khoảng 1,5 triệu đồng mỗi tuần (khoảng 19%) và có thể cắt ngân sách hoặc chấm dứt hợp tác với một đối tác thật ra đang có doanh thu bình thường.
- Kết quả do trợ lý AI nháp được duyệt thế nào (skill caseco-dq-rule, caseco-dq-incident): mọi thẻ quy tắc, ngưỡng và mục nhật ký sự cố do trợ lý nháp đều ghi dòng Nguồn với tên công cụ thực tế; owner chỉ được chép từ `owners.md` đã duyệt; owner nghiệp vụ của CDE (ví dụ Trưởng khối Tài chính cho giá cước) duyệt ngưỡng và mức trước khi quy tắc được bật chặn; nguyên nhân gốc do trợ lý đề xuất chỉ được đóng khi owner sự cố xác nhận dữ kiện.
- Nhịp rà quy tắc và ngưỡng: hằng tháng owner từng CDE xem số vi phạm và số báo động giả của mỗi quy tắc, chỉnh ngưỡng nếu báo động giả trên 0; rà ngay khi có nguồn hoặc đối tác mới tích hợp, hoặc khi bên cung cấp báo đổi kiểu hay đơn vị theo hợp đồng.

## Bảo vệ dữ liệu cá nhân

Điền ở Ngày 6.

## Vòng đời và lưu giữ

Điền ở Ngày 8.
