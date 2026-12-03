# Quy tắc chất lượng cho CDE · Nhóm BuiNgocVu

> **Cuối buổi (phần capstone 2:25–2:45):** dùng skill `caseco-dq-rule` nháp ít nhất hai quy tắc cho mỗi CDE
> `chuyen_di.gia_cuoc_vnd`, `chuyen_di.trang_thai`, `chuyen_di.tai_xe_id`. Nhóm quyết ngưỡng và owner.
> Dòng **Nguồn:** ghi `Nhóm` nếu nhóm tự viết. Nếu dùng AI, ghi tên công cụ thực tế và phần nhóm chỉnh, ví dụ `Codex, nhóm sửa cách đo`. Đây là thói quen minh bạch về đóng góp của AI, dùng lại ở Ngày 13.
>
> **Trước buổi Ngày 5:** thêm thẻ tới ít nhất 12 quy tắc (DQ-R07 trở đi), phủ đủ sáu chiều, có `chuyen_di.kenh`
> và `thanh_toan.so_tien`/`thanh_toan.don_vi`, ít nhất một quy tắc đối chiếu hai bảng. Mỗi thẻ có
> **Hành động khi trượt:** `chặn`, `cảnh báo` hoặc `cách ly`, và một câu SQL cùng mã trong `dq_rules.sql`.
>
> Owner phải trùng `capstone/skills/caseco-dq-rule/references/owners.md`. Ngưỡng là con số.
> "Khi trượt" ghi "Mở sự cố mức 1/2/3, báo <ai>". Cách viết theo `capstone/skills/caseco-dq-rule/assets/the-quy-tac.md`.

### DQ-R01 · Giá cước không âm

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có giá |
| Ngưỡng | 0 dòng giá < 0 mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R01 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên kiểm soát doanh thu |
| Phục vụ quyết định | Tổng doanh thu ngày trên dashboard Giám đốc Kinh doanh; giá trung bình của tài xế (bước 04) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 2 dòng (-103000, -145000).

### DQ-R02 · Giá cước ghi đúng đơn vị đồng

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến không bị hủy; loại chuyến giá 0 có mã khuyến mãi |
| Ngưỡng | 0 dòng có giá từ 1 đến 999 đồng, hoặc giá 0 không có mã khuyến mãi, mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R02 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 1, báo Giám đốc Kinh doanh; nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Doanh thu theo kênh; đặc trưng gia_tb_vnd của mô hình chấm điểm tài xế |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** chặn

Ghi chú: Tuần 48: 4 dòng của đối tác HK02 (26, 90, 105, 107). Ba chuyến giá 0 có FREE100 không bị tính: tránh báo động giả.

### DQ-R03 · Trạng thái thuộc miền giá trị

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · mọi chuyến |
| Ngưỡng | 0 dòng ngoài {hoan_thanh, huy} mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R03 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Giám đốc Kinh doanh; Data Engineering |
| Phục vụ quyết định | Số chuyến và doanh thu theo kênh (bước 01 lọc đúng chữ 'hoan_thanh'); tỷ lệ hủy của tài xế |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** chặn

Ghi chú: Tuần 48: 3 dòng 'hoan thanh' (thiếu gạch dưới) biến mất khỏi doanh thu.

### DQ-R04 · Chuyến hoàn thành có thanh toán

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.trang_thai` · chuyến hoan_thanh không có mã khuyến mãi, đối chiếu bảng thanh_toan |
| Ngưỡng | 0 chuyến hoàn thành thiếu thanh toán thanh_cong mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R04 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Kế toán trưởng |
| Phục vụ quyết định | Đối soát doanh thu với số tiền thực thu |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cảnh báo

Ghi chú: Tuần 48: 6 chuyến, đều là chuyến thiếu giá cước (trùng DQ-R14). Chỉ cảnh báo vì thanh toán có thể về muộn.

### DQ-R05 · Chuyến có tài xế

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · chuyến không bị hủy |
| Ngưỡng | 0 dòng thiếu tai_xe_id mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R05 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Trưởng phòng Quản lý tài xế |
| Khi trượt | Mở sự cố mức 2, báo nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Đặc trưng tài xế (bước 04 bỏ dòng tai_xe_id trống) và thưởng tuần |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 4 chuyến hoàn thành thiếu tài xế.

### DQ-R06 · Một tài xế một mã

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến có tai_xe_id |
| Ngưỡng | 0 dòng có mã không theo mẫu TX + 4 chữ số mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R06 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Trưởng phòng Quản lý tài xế |
| Khi trượt | Mở sự cố mức 2, báo nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Số chuyến và xếp hạng tài xế (một người bị tách thành hai mã) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 5 dòng TX0023-B, TX0041-B.

### DQ-R07 · Mỗi chuyến một dòng

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.chuyen_id` · mọi chuyến |
| Ngưỡng | 0 dòng thừa (mã chuyến lặp) mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R07 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Giám đốc Kinh doanh |
| Phục vụ quyết định | Số chuyến và doanh thu (chuyến lặp bị đếm hai lần) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 3 dòng thừa.

### DQ-R08 · Kênh thuộc miền giá trị

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.kenh` · mọi chuyến |
| Ngưỡng | 0 dòng ngoài {ung_dung, doi_tac, doanh_nghiep} mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R08 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Kinh doanh |
| Khi trượt | Mở sự cố mức 2, báo Trưởng nhóm Marketing |
| Phục vụ quyết định | Doanh thu theo kênh (kênh lạ 'Doi tac', 'app' tách thành dòng riêng trên dashboard) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 5 dòng.

### DQ-R09 · Đơn vị thanh toán là VND

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `thanh_toan.don_vi` · mọi thanh toán |
| Ngưỡng | 0 dòng don_vi khác 'VND' mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R09 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Kế toán trưởng |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Tài chính; Giám đốc Kinh doanh |
| Phục vụ quyết định | Doanh thu theo kênh (bước 03 cộng so_tien mà không đọc don_vi) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** chặn

Ghi chú: Tuần 48: 15 thanh toán 'nghin_VND', đều của đối tác HK02.

### DQ-R10 · Thanh toán khớp giá cước

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `thanh_toan.so_tien` · thanh toán thanh_cong bằng VND của chuyến hoan_thanh có giá ≥ 1.000 |
| Ngưỡng | 0 dòng so_tien khác gia_cuoc_vnd mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R10 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Kế toán trưởng |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Tài chính |
| Phục vụ quyết định | Đối soát thu chi; doanh thu theo kênh |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 3 dòng lệch 10.000–19.000 đồng.

### DQ-R11 · Kết thúc sau khi đặt

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · chuyến có cả dat_luc và ket_thuc_luc |
| Ngưỡng | 0 dòng ket_thuc_luc trước dat_luc mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R11 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 3, báo nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Thời lượng chuyến; ngày ghi doanh thu |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cảnh báo

Ghi chú: Tuần 48: 4 dòng.

### DQ-R12 · Vào kho trong 2 giờ

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `chuyen_di.ghi_nhan_luc` · mọi chuyến; mốc so là ket_thuc_luc, chuyến hủy là dat_luc |
| Ngưỡng | 0 dòng trễ quá 2 giờ mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R12 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 3, báo Data Engineering |
| Phục vụ quyết định | Doanh thu ngày chạy lúc 06:00 (chuyến vào kho trễ bị thiếu ở ngày của nó) |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cảnh báo

Ghi chú: Tuần 48: 18 chuyến của ngày 25/11 vào kho trễ 26–48 giờ.

### DQ-R13 · Không có mốc thời gian ở tương lai

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · chuyến có ket_thuc_luc |
| Ngưỡng | 0 dòng ket_thuc_luc sau :ngay_trich hoặc sau ghi_nhan_luc mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R13 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Giám đốc Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Giám đốc Kinh doanh; nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Ngày doanh thu (tạo ngày giả 29/12); đặc trưng chuyen_cuoi_luc |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 2 dòng ngày 2026-12-29.

### DQ-R14 · Chuyến có giá cước

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến không bị hủy |
| Ngưỡng | 0 dòng thiếu gia_cuoc_vnd mỗi lần chạy |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R14 · chạy lúc 05:45 mỗi ngày, trước pipeline 06:00 |
| Owner | Trưởng khối Tài chính |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên kiểm soát doanh thu |
| Phục vụ quyết định | Doanh thu theo kênh; giá trung bình của tài xế |

**Nguồn:** Claude Code (Sonnet 5.5) nháp ngưỡng, cách đo và SQL; @bngcVu duyệt ngưỡng và owner ngày 2026-12-03, không chỉnh · **Hành động khi trượt:** cách ly

Ghi chú: Tuần 48: 6 chuyến hoàn thành thiếu giá.
