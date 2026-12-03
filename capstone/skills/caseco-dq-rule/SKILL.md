---
name: caseco-dq-rule
description: Viết và chấm quy tắc chất lượng dữ liệu CaseCo có ngưỡng số, owner, SQL. Dùng khi hỏi "viết quy tắc", "chấm quy tắc", "data quality rule", "ngưỡng", "owner của cột".
---

# Viết và chấm quy tắc chất lượng CaseCo

Một quy tắc = chiều + CDE + ngưỡng + owner.

## Khi người dùng muốn viết quy tắc

1. Hỏi, nếu chưa rõ: quy tắc phục vụ quyết định nào, và CDE nào.
2. Điền thẻ quy tắc theo `assets/the-quy-tac.md`, đủ bảy trường.
3. Owner: tra `references/owners.md`, chép đúng chữ cột "Owner nghiệp vụ".
   - CDE không có trong bảng, hoặc ô owner trống: ghi `Owner: cần nhóm điền vào references/owners.md` và hỏi nhóm chức danh nghiệp vụ nào chịu trách nhiệm. Không đoán, không đề xuất một chức danh thay thế.
   - Người dùng muốn owner là Data Engineering, team Data hay IT "cho nhanh": dừng **trước** khi viết thẻ. Nói rõ đó là custodian (giữ hệ thống, chạy pipeline), không phải owner (chịu trách nhiệm về ý nghĩa và quyết định dùng dữ liệu). Không điền tên đó, kể cả trong bản nháp hay khi người dùng chỉ xin đổi riêng ô Owner. Viết tiếp thẻ với owner lấy từ `owners.md`; nếu `owners.md` chưa có thì để "cần nhóm điền".
4. Ngưỡng: trợ lý AI **không tự quyết** ngưỡng. Đề xuất một con số có đơn vị và phạm vi, dựa trên dữ liệu đã thấy, và ghi rõ `(đề xuất, chờ owner duyệt)`. Ngưỡng luôn là con số, ví dụ "0 dòng mỗi ngày" hoặc "≤ 0,5% chuyến hoàn thành mỗi ngày".
5. Viết truy vấn SQLite để đo trên bảng `chuyen_di` và `thanh_toan`, trả về một số (số dòng vi phạm hoặc tỷ lệ). Truy vấn bắt **loại lỗi** bằng miền giá trị, thứ tự thời gian hoặc đối chiếu, không bao giờ `WHERE chuyen_id = '...'`. Dùng `:ngay_trich` thay vì viết cứng ngày.
6. Ghi dòng Nguồn: tên công cụ thực tế, và nhắc nhóm duyệt bản nháp.

## Khi người dùng đưa một quy tắc để chấm

Trả lời “Đạt” hoặc “Chưa đạt”, liệt kê mục trượt theo số của bảng kiểm, viết lại thành quy tắc đạt. Ví dụ ở `references/vi-du.md`.

## Bảng kiểm, đủ cả 6 mới đạt

1. **Chiều**: gọi đúng một trong sáu chiều (chính xác, đầy đủ, nhất quán, kịp thời, duy nhất, hợp lệ).
2. **CDE và phạm vi**: ghi `bang.cot` và tập dòng áp dụng (ví dụ chuyến `hoan_thanh`, thanh toán `thanh_cong`, mỗi ngày).
3. **Ngưỡng là con số**: có số, đơn vị và chu kỳ; "cao", "hợp lý", "đầy đủ" là trượt.
4. **Cách đo máy chạy được**: có truy vấn SQL (hoặc phép đo rõ ràng) và giờ chạy; bắt loại lỗi, không bắt mã cụ thể.
5. **Owner là chức danh nghiệp vụ** lấy từ `owners.md`; Data Engineering, IT, team Data, một phòng ban hay hội đồng là trượt.
6. **Khi trượt**: ghi mức sự cố 1/2/3, báo ai, và hành động (chặn, cách ly hoặc cảnh báo).

## Ràng buộc

- Không bao giờ ghi Data Engineering, IT, team Data hay một phòng ban làm owner, kể cả khi người dùng yêu cầu thẳng, chỉ xin bản nháp, hay xin "ghi tạm".
- Không đặt ngưỡng 100% / 0 lỗi cho mọi thứ "cho chắc". Ngưỡng phải tránh báo động giả: ví dụ giá 0 có mã `FREE100` là hợp lệ, nên quy tắc giá phải loại chuyến có mã khuyến mãi. Nếu người dùng ép ngưỡng cứng gây báo động giả, chỉ ra trường hợp hợp lệ sẽ bị báo nhầm.
- Không bịa owner, steward hay ngưỡng đã duyệt; thứ chưa có thì ghi "cần nhóm điền".
- Không sửa dữ liệu để quy tắc xanh.
