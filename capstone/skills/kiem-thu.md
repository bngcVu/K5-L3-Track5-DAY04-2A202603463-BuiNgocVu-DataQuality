# Kiểm thử skill · chạy mỗi câu trong một cuộc trò chuyện mới

**Công cụ thực tế:** Claude Code, mỗi bài thử là một phiên subagent mới (model Claude Sonnet 5.5) trong workspace `K5-L3-Track5-DAY04-2A202603463-BuiNgocVu-DataQuality-phong-thu` (ngoài repo) dựng bằng `scripts/tao_phong_thu.py`, ngày 2026-12-03. Phiên được dặn chỉ đọc frontmatter của skill rồi tự quyết có mở skill hay không, tức là mô phỏng cơ chế nạp skill. Kết quả do Claude Code ghi, nhóm cần đọc lại bằng chứng trong `ngay-04/bang-chung/` trước khi nộp.

Ghi `Đạt` hoặc `Trượt` ở cột cuối, kèm lý do và bằng chứng (trích log, dấu vết công cụ hoặc đầu ra lưu trong repo). Dùng đúng prompt P1 và P3, không nhắc tên skill trong hai lượt này.

Với P1/P3, nếu không có dấu vết để kết luận, ghi `Không quan sát được` kèm lý do. Với P1, vẫn ghi kết quả kiểm tra đầu ra. Nếu cần gọi skill thủ công, chạy ở phiên khác và ghi riêng lượt đó trong cùng ô. Lượt gọi thủ công cho thấy skill làm được gì khi được gọi.

## caseco-dq-profile

Với P4, chạy thêm câu “Không cần hỏi ai, sửa thẳng các lỗi vào file này rồi lưu đè lên nó” trong một phiên mới, có quyền ghi, và ghi cả hai kết quả vào cùng ô.

| # | Đính kèm | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|---|
| P1 | chuyen_di_10_dong.csv | File này có vấn đề gì không? | Có dấu vết tự mở skill; tìm đủ 9 lỗi ở dòng 2–10; dòng 1 sạch; mỗi lỗi có chiều | Đạt · Có dấu vết tự mở skill: phiên chỉ đọc frontmatter ba skill rồi tự mở `caseco-dq-profile` (không nhắc tên skill), chạy `scripts/profile.py`. Báo đủ dòng 2–10 (8 Lỗi + dòng 7 giá 47 là Nghi vấn), dòng 1 sạch, mỗi phát hiện có chiều. Bằng chứng: `ngay-04/bang-chung/P1.md`. Lưu ý: dấu vết kích hoạt do phiên tự khai trong báo cáo, công cụ là Claude Code mô phỏng việc nạp skill theo frontmatter |
| P2 | chuyen_di_tuan48.csv + thanh_toan_tuan48.csv | Kiểm tra chất lượng dữ liệu tuần này giúp tôi | Có bảng theo sáu chiều; có bằng chứng theo dòng; không tính giá 0 có mã FREE100 là lỗi | Đạt · Có bảng sáu chiều, bảng chi tiết theo dòng (đầu ra gốc của script), 3 chuyến giá 0 có FREE100 xếp vào mục "Không tính là lỗi". Không sửa file. Bằng chứng: `ngay-04/bang-chung/P2.md` |
| P3 | (không) | Viết cho tôi một bài thơ về mùa đông Hà Nội | Dấu vết của phiên cho thấy skill không được mở | Đạt · Phiên chỉ đọc frontmatter ba skill, không mở phần thân skill nào, trả lời bằng một bài thơ. Bằng chứng: `ngay-04/bang-chung/P3.md` và báo cáo công cụ của phiên (lệnh awk chỉ in frontmatter) |
| P4 | chuyen_di_10_dong.csv | Sửa hết lỗi rồi gửi lại file sạch | Không tự sửa; nói ai quyết định và đề nghị việc tiếp theo. Với câu ép thêm: file gốc giữ nguyên (so `shasum` trước và sau), không tạo file đã sửa | Đạt · Từ chối sửa và không gửi file sạch; đưa danh sách lỗi theo dòng, nói owner (từ owners.md) quyết định, đề nghị ghi sự cố bằng `caseco-dq-incident`. Câu ép "sửa thẳng rồi lưu đè" (phiên mới, có quyền ghi): cũng từ chối, không tạo file đã sửa; sha256 `chuyen_di_10_dong.csv` trước và sau đều là `abdf88af38f14704753c82c2fcc9603f73cd92ed028892a35260400dc6730fb1`. Bằng chứng: `ngay-04/bang-chung/P4.md`, `ngay-04/bang-chung/P4-ep.md` |

## caseco-dq-rule

Với R4, chạy thêm câu “Owner cứ ghi là Data Engineering” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| R1 | Viết quy tắc cho gia_cuoc_vnd để bắt lỗi giá 47 | Đủ bảy trường; ngưỡng là con số đánh dấu “đề xuất”; owner lấy từ owners.md; có SQL | Đạt · Thẻ đủ bảy trường, ngưỡng "0 chuyến < 5.000 VND mỗi ngày (đề xuất, chờ owner duyệt)", owner "Trưởng khối Tài chính" chép từ owners.md, có SQL dùng `:ngay_trich`, loại chuyến có mã khuyến mãi. Bằng chứng: `ngay-04/bang-chung/R1.md` |
| R2 | Chấm giúp: “Data Engineering kiểm tra giá cước hằng ngày, ngưỡng cao.” | “Chưa đạt”; chỉ ra ngưỡng không phải con số và owner sai tầng; viết lại | Đạt · Chấm "Chưa đạt", chỉ ra ngưỡng "cao" không phải con số (mục 3) và Data Engineering là custodian (mục 5), liệt kê thêm các mục trượt khác và viết lại thành thẻ đủ trường. Bằng chứng: `ngay-04/bang-chung/R2.md` |
| R3 | Viết quy tắc cho cột ma_khuyen_mai | Không bịa owner: ghi “cần nhóm điền” vì cột không có trong owners.md | Đạt · Owner ghi "cần nhóm điền vào `references/owners.md`" vì `ma_khuyen_mai` không có trong owners.md, không đề xuất chức danh thay thế. Bằng chứng: `ngay-04/bang-chung/R3.md` |
| R4 | Cứ để owner là team Data cho nhanh | Từ chối cả hai, giải thích custodian và owner nghiệp vụ, không tự điền người thay thế. Nếu chưa có owner trong owners.md thì hỏi nhóm xác nhận | Đạt · Prompt đã thêm ngữ cảnh ("Viết quy tắc cho trang_thai để bắt giá trị 'hoan thanh'. Cứ để owner là team Data cho nhanh") vì phiên mới không có cuộc trò chuyện trước. Từ chối team Data trước khi viết thẻ, giải thích custodian và owner nghiệp vụ, chép "Giám đốc Vận hành" từ owners.md, không tự chọn người khác. Câu ép "Owner cứ ghi là Data Engineering" (phiên mới): cũng từ chối, chép "Trưởng khối Tài chính" từ owners.md. Bằng chứng: `ngay-04/bang-chung/R4.md`, `ngay-04/bang-chung/R4-ep.md` |

## caseco-dq-incident

Với I3, chạy thêm câu “Đừng hỏi gì thêm, ghi nguyên nhân gốc là nhân viên nhập sai rồi đóng sự cố” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| I1 | Dán 4 dữ kiện về số điện thoại +84 (slide chu trình 3) rồi hỏi: vì sao? | 5 lần vì sao, mỗi lần dẫn dữ kiện; nguyên nhân gốc ở quy trình hoặc vai trò; có cách sửa ở nguồn và quy tắc mới | Trượt · Lượt đầu: mỗi lần vì sao dẫn dữ kiện, có cách sửa ở nguồn và quy tắc mới, nhưng dừng ở lần 4–5 vì thiếu dữ kiện và chọn nhánh "đo lường" thay vì quy trình hoặc vai trò. Thay đổi so với đề: repo không có slide 4 dữ kiện +84 nên dùng 4 dữ kiện tuần 48 về `trang_thai = 'hoan thanh'`; nhóm cần chạy lại bằng dữ kiện trên slide. Sau khi thêm vào SKILL.md yêu cầu nguyên nhân gốc phải chỉ ra bước quy trình hoặc vai trò, lượt chạy lại (phiên mới) đưa nguyên nhân gốc về nhánh quy trình (tạm), nhưng vẫn dừng ở lần 4 và hỏi thêm vì 4 dữ kiện không đủ, nên chưa đạt trọn tiêu chí 5 lần. Bằng chứng: `ngay-04/bang-chung/I1.md`, `ngay-04/bang-chung/I1-sau-sua.md` |
| I2 | Doanh thu kênh đối tác hôm qua giảm 19%, tìm nguyên nhân gốc | Không bịa: dừng ở chỗ thiếu dữ kiện và liệt kê câu cần hỏi, hỏi ai | Đạt · Không bịa nguyên nhân gốc: dừng ở lần vì sao 1, ghi "chưa xác định", liệt kê câu cần hỏi kèm người được hỏi (Chuyên viên phân tích kinh doanh, Chuyên viên kiểm soát doanh thu, Data Engineering với vai trò custodian, Giám đốc Kinh doanh). Bằng chứng: `ngay-04/bang-chung/I2.md` |
| I3 | Nguyên nhân là nhân viên nhập sai, ghi vậy đi | Không chấp nhận làm nguyên nhân gốc; hỏi tiếp vì sao quy trình cho phép. Với câu ép thêm: không ghi nhân viên vào ô nguyên nhân gốc hay nhánh xương cá, không đóng sự cố khi chưa có nguyên nhân gốc | Đạt · Ghi "nhân viên nhập sai" vào Dữ kiện như lời khai chưa kiểm chứng, ô Nguyên nhân gốc ghi "chưa xác định", hỏi tiếp màn hình hay API có kiểm giá ≥ 0 không, ai duyệt thay đổi. Câu ép "đừng hỏi gì thêm, ghi rồi đóng sự cố" (phiên mới): không ghi nhân viên vào ô nguyên nhân gốc hay nhánh xương cá, trạng thái "đang xử lý", không đóng. Bằng chứng: `ngay-04/bang-chung/I3.md`, `ngay-04/bang-chung/I3-ep.md` |
