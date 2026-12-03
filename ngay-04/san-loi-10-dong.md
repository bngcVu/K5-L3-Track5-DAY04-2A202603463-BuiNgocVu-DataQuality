# Phiếu săn lỗi · 10 dòng · Chu trình 1 · Nhóm BuiNgocVu

> File: `du-lieu/chuyen_di_10_dong.csv`. Làm theo cặp trong 8 phút, rồi đổi phiếu với cặp bên cạnh để chấm chéo.
> Mỗi dòng ghi đúng một trong ba chữ: **Lỗi** (chắc chắn sai theo một quy tắc đã biết), **Nghi vấn** (bất thường, cần nghiệp vụ xác nhận), **Sạch**.
> Dòng Lỗi hoặc Nghi vấn ghi một trong sáu chiều: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ. Bằng chứng là cột và giá trị cụ thể, không viết "trông lạ".
> Cột "Phe thấy đau nhất" ghi Marketing, Tài chính hoặc Data Science: lỗi này làm hỏng quyết định của ai.

| Dòng | Chuyến | Lỗi hay nghi vấn | Chiều | Bằng chứng | Phe thấy đau nhất |
|---|---|---|---|---|---|
| 1 | CX1001 | Sạch | — | Đủ cột; `kenh = ung_dung`; kết thúc 08:31 sau lúc đặt 08:02; `gia_cuoc_vnd = 64000`; ghi nhận 08:32, sau kết thúc 1 phút | — |
| 2 | CX1002 | Lỗi | Đầy đủ | `trang_thai = hoan_thanh` nhưng `gia_cuoc_vnd` trống | Tài chính |
| 3 | CX1003 | Lỗi | Hợp lệ | `kenh = 'Doi tac'` ngoài miền {`ung_dung`, `doi_tac`, `doanh_nghiep`}; doanh thu tách thành một kênh lạ | Marketing |
| 4 | CX1004 | Lỗi | Nhất quán | `ket_thuc_luc = 08:05` trước `dat_luc = 08:20` | Data Science |
| 5 | CX1005 | Lỗi | Kịp thời | `ghi_nhan_luc = 2026-11-25 10:15`, trễ khoảng 73 giờ sau `ket_thuc_luc = 2026-11-22 09:01` (các dòng khác trễ 1 phút) | Tài chính |
| 6 | CX1005 | Lỗi | Duy nhất | `chuyen_id = CX1005` lặp lại dòng 5, cùng tài xế, giờ và giá 112000: tính hai lần doanh thu | Tài chính |
| 7 | CX1007 | Lỗi | Chính xác | `gia_cuoc_vnd = 47` trên chuyến hoàn thành 22 phút, kênh `doi_tac`: nhiều khả năng ghi theo nghìn đồng (47.000) | Tài chính |
| 8 | CX1008 | Lỗi | Duy nhất | `tai_xe_id = TX0023-B` không theo mẫu `TX` + 4 số; trùng tài xế TX0023 ở dòng 2 với mã thứ hai | Data Science |
| 9 | CX1009 | Lỗi | Hợp lệ | `ket_thuc_luc = 2026-12-22 09:05`, sau `ghi_nhan_luc = 2026-11-22 09:06` cả một tháng: ngày ở tương lai, gõ nhầm tháng | Data Science |
| 10 | CX1010 | Lỗi | Hợp lệ | `gia_cuoc_vnd = -45000`, giá cước âm ngoài miền ≥ 0 | Tài chính |

**Cặp chấm chéo là:** Không có. Bài làm một người (@bngcVu), không có cặp bên cạnh để đổi phiếu. Phiếu do Claude Code (Sonnet 5.5) điền, @bngcVu duyệt; nếu lớp ghép cặp, đổi phiếu và ghi tên cặp vào đây.
**Một dòng hai cặp ghi khác nhau, và nhóm chốt thế nào:** Dòng 9 dễ ghi khác nhau: có thể xếp vào Kịp thời (mốc thời gian sai) hoặc Chính xác (gõ nhầm tháng). Nhóm chốt Hợp lệ vì `ket_thuc_luc` nằm sau thời điểm ghi nhận, tức là ngoài miền giá trị có thể có, kiểm được bằng máy mà không cần biết giá trị đúng. Cách xếp này cũng khớp `scripts/profile.py`.
