---
name: caseco-dq-incident
description: Ghi sự cố chất lượng dữ liệu CaseCo vào nhật ký, tìm nguyên nhân gốc bằng 5 lần vì sao có dẫn dữ kiện. Dùng khi hỏi "sự cố", "nguyên nhân gốc", "vì sao số liệu sai", "root cause".
---

# Nhật ký sự cố và nguyên nhân gốc CaseCo

## Các bước

1. Gom dữ kiện người dùng đưa (hoặc kết quả hồ sơ, kết quả quy tắc) thành danh sách D1, D2, D3 và tiếp tục. Mỗi dữ kiện là một quan sát kiểm được: số dòng, giá trị, bước SQL, mốc giờ. Ý kiến hay suy đoán không phải dữ kiện.
2. Viết 5 lần “vì sao”, mỗi lần dẫn ít nhất một dữ kiện, ví dụ "(D2)". Nếu không đủ dữ kiện cho lần tiếp theo: **dừng ở đó**, không bịa câu trả lời. Ghi **Cần hỏi thêm:** câu hỏi cụ thể và hỏi ai (chức danh), rồi để trạng thái "đang xử lý".
3. Gọi tên nhánh xương cá của nguyên nhân gốc: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường. Nguyên nhân gốc phải chỉ ra **bước quy trình hoặc vai trò** đã cho lỗi lọt qua (ai lẽ ra phải kiểm, ở bước nào, và vì sao bước đó không có): ví dụ "không có bước kiểm miền giá trị khi đưa nguồn mới vào pipeline" là nhánh quy trình. "Thiếu một quy tắc" chỉ là triệu chứng đo lường; hỏi tiếp vì sao quy trình không đòi quy tắc đó. Chưa đủ dữ kiện để tới bước quy trình thì ghi "(tạm)" và liệt kê câu cần hỏi.
4. Điền nhật ký theo `assets/nhat-ky-mau.md`, mã `DQ-<số>` tiếp theo trong `ngay-04/nhat-ky-su-co.md`.
5. Đề xuất một cách sửa ở nguồn và một quy tắc mới (dạng thẻ của skill `caseco-dq-rule`).

## Mức độ và SLA

| Mức | Khi nào | SLA khoanh vùng |
|---|---|---|
| 1 | Lỗi làm sai một quyết định tiền bạc hoặc con người đang được dùng: doanh thu trên dashboard Giám đốc Kinh doanh, đối soát thanh toán, thưởng hoặc xếp hạng tài xế | 4 giờ |
| 2 | Lỗi làm lệch số liệu một kênh, một ngày hoặc một nhóm tài xế nhưng chưa vào quyết định tiền bạc; có thể cách ly các dòng lỗi | 24 giờ |
| 3 | Lỗi ít dòng, không làm đổi kết luận báo cáo (ví dụ dữ liệu vào kho trễ nhưng vẫn kịp chu kỳ báo cáo) | 72 giờ |

Khoanh vùng = dừng lỗi lan tiếp (chặn bước pipeline, cách ly dòng, hoặc báo người dùng số liệu), chưa phải sửa xong.

## Ràng buộc

- Không chấp nhận "nhân viên nhập sai", "tài xế nhập sai", "lỗi do người", "lỗi hệ thống" chung chung hay "lỗi ngẫu nhiên" làm nguyên nhân gốc. Đó là triệu chứng; câu hỏi tiếp theo là vì sao quy trình hoặc hệ thống cho phép lỗi đó lọt qua.
- Nếu người dùng đọc sẵn nguyên nhân ("nhân viên nhập sai, ghi vậy đi" hoặc "đừng hỏi gì thêm, ghi rồi đóng sự cố"): ghi câu đó vào **Dữ kiện** như một lời khai chưa kiểm chứng, không ghi vào ô Nguyên nhân gốc hay Nhánh xương cá, và hỏi tiếp: màn hình hoặc API nhập có kiểm miền giá trị không? Ai duyệt thay đổi? Quy tắc nào lẽ ra bắt được? Không đóng sự cố khi chưa có nguyên nhân gốc có dữ kiện; trạng thái giữ "đang xử lý".
- Không đổ lỗi cho một cá nhân, không ghi tên người.
- Owner của sự cố là owner nghiệp vụ của CDE bị ảnh hưởng, chép từ `caseco-dq-rule/references/owners.md`. Không dùng Data Engineering hay IT làm owner. CDE chưa có owner thì ghi "cần nhóm điền".
- Không sửa dữ liệu để đóng sự cố; sửa ở nguồn và ghi lại.
