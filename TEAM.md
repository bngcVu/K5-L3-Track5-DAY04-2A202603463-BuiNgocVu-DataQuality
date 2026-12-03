# TEAM · Track 5 · Day 04

- **Tên nhóm** BuiNgocVu (làm một người)
- **Lớp** K5 · L3 · Track 5
- **Nhóm red-team của chúng tôi trong Lab 4 (nhóm bên cạnh)** Không có; tự red-team bằng phiên Claude Code mới (thẻ 1, 2, 8), xem `ngay-04/lab-4-skill-off.md`

## Thành viên

Điền một dòng cho mỗi thành viên. Cột "Phần việc trước Ngày 5" chia bốn mảng: quy tắc SQL, SLA, lineage cột, hợp đồng và charter.

| STT | Tên GitHub | Họ và tên (bản riêng) | MSSV (bản riêng) | Phần việc trước Ngày 5 |
|---:|---|---|---|---|
| 1 | @bngcVu | Bùi Ngọc Vũ | 2A202603463 | Cả bốn mảng: quy tắc SQL, SLA, lineage cột, hợp đồng và charter (nháp bằng Claude Code, tự duyệt) |

## Vai trong ba chu trình và Lab 4

Vai đổi sau mỗi chu trình: **Người gõ** (gõ SKILL.md và nạp bản mới), **Người đọc slide** (đọc to yêu cầu, giữ giờ), **Người thử** (chạy câu lệnh kiểm thử trong cuộc trò chuyện mới, ghi kết quả và bằng chứng vào `capstone/skills/kiem-thu.md`).

Làm một người nên @bngcVu giữ cả ba vai. Các câu kiểm thử chạy trong phiên Claude Code mới ở workspace `-phong-thu`, bằng chứng ở `ngay-04/bang-chung/`.

| Phần | Người gõ | Người đọc slide | Người thử |
|---|---|---|---|
| Chu trình 1 · skill hồ sơ | @bngcVu | @bngcVu | @bngcVu |
| Chu trình 2 · skill quy tắc | @bngcVu | @bngcVu | @bngcVu |
| Chu trình 3 · skill sự cố | @bngcVu | @bngcVu | @bngcVu |
| Lab 4 · skill-off | @bngcVu | @bngcVu | @bngcVu |

## INDIVIDUAL

Mỗi bạn sao chép mục dưới đây và ghi một việc cụ thể mình đã làm cùng một điều mình học được. Bài viết cá nhân nộp riêng trên LMS.

### @bngcVu

- **Phần tôi đã đóng góp** Toàn bộ bài nhóm: ba skill, 11 câu kiểm thử chạy trong phiên mới, bốn lần chạy Lab 4 và nhật ký sự cố DQ-1 (HK02 ghi thanh toán theo nghìn đồng), 14 quy tắc SQL kèm SLA, lineage cột, hợp đồng và mục charter. Nháp bằng Claude Code (Sonnet 5.5), tôi duyệt.
- **Điều tôi học được** Số 0 của một script kiểm tra không có nghĩa là dữ liệu sạch: khi red-team xóa cột `ghi_nhan_luc`, `profile.py` vẫn in "Kịp thời: 0 lỗi". Script cho kết quả lặp lại được, nhưng vẫn cần hướng dẫn bằng chữ để trợ lý biết khi nào con số đó không đo được gì.

Fork của bài lab hiển thị công khai. Dùng tên GitHub và để trống hai cột họ tên, MSSV trong bản đẩy lên fork. Nếu lớp cần các thông tin này, điền vào bản riêng và gửi qua kênh do giảng viên chỉ định.
