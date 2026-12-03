-- Quy tắc chất lượng chạy được · CaseCo · Nhóm BuiNgocVu
-- Mốc: trước buổi Ngày 5. Chạy thử: python3 -m labkit --chay-luat
--
-- Quy ước (handout 10):
--   * Mỗi quy tắc mở đầu bằng MỘT dòng tiêu đề:  -- DQ-R01 | Chiều | bang.cot
--     Chiều là một trong: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ (và "Hợp lý" nếu cần).
--     Mã và chiều phải trùng thẻ trong quy-tac-cde.md.
--   * Sau tiêu đề là đúng MỘT câu SELECT (hoặc WITH ... SELECT) trả về MỘT số: số dòng vi phạm.
--   * Bảng có sẵn: chuyen_di, thanh_toan (tên cột như file CSV, ô trống là NULL).
--     gia_cuoc_vnd và so_tien là số nguyên; thời điểm là chữ 'YYYY-MM-DD HH:MM'.
--   * :ngay_trich là thời điểm trích dữ liệu ('2026-11-30 06:00'), dùng cho chiều Kịp thời.
--   * Chỉ đọc. Câu INSERT, UPDATE, DELETE, CREATE bị chặn.
--   * Quy tắc phải bắt LOẠI lỗi, không bắt từng mã chuyến. Coach chấm trên một tuần dữ liệu khác mà
--     nhóm không được xem: "WHERE chuyen_id = 'CX48038'" sẽ không bắt được gì ở tuần đó.
--
-- Ví dụ (đã tắt, không được chấm; chữ "VD" đứng trước nên labkit bỏ qua):
-- VD DQ-R00 | Đầy đủ | thanh_toan.chuyen_id
-- SELECT COUNT(*) FROM thanh_toan WHERE chuyen_id IS NULL OR TRIM(chuyen_id) = '';
--
-- Viết quy tắc của nhóm từ dưới dòng này.

-- DQ-R01 | Hợp lệ | chuyen_di.gia_cuoc_vnd
-- Giá cước âm: ngoài miền giá trị ≥ 0, ở mọi trạng thái.
SELECT COUNT(*) FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL AND gia_cuoc_vnd < 0;

-- DQ-R02 | Chính xác | chuyen_di.gia_cuoc_vnd
-- Giá cước không thể là VND: từ 1 đến 999 đồng (ghi theo nghìn đồng), hoặc bằng 0 mà không có mã khuyến mãi.
-- Giá 0 có mã khuyến mãi (ví dụ FREE100) là chuyến miễn phí hợp lệ, không tính.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai <> 'huy'
  AND ((gia_cuoc_vnd BETWEEN 1 AND 999)
       OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = '')));

-- DQ-R03 | Hợp lệ | chuyen_di.trang_thai
-- Miền giá trị: chỉ 'hoan_thanh' hoặc 'huy'. Giá trị khác bị bước 01 lọc mất khỏi doanh thu.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai IS NULL OR trang_thai NOT IN ('hoan_thanh', 'huy');

-- DQ-R04 | Nhất quán | chuyen_di.trang_thai
-- Đối chiếu hai bảng: chuyến 'hoan_thanh', không có mã khuyến mãi, phải có ít nhất một thanh toán 'thanh_cong'.
SELECT COUNT(*) FROM chuyen_di AS c
WHERE c.trang_thai = 'hoan_thanh'
  AND (c.ma_khuyen_mai IS NULL OR TRIM(c.ma_khuyen_mai) = '')
  AND NOT EXISTS (SELECT 1 FROM thanh_toan AS t
                  WHERE t.chuyen_id = c.chuyen_id AND t.trang_thai = 'thanh_cong');

-- DQ-R05 | Đầy đủ | chuyen_di.tai_xe_id
-- Chuyến không bị hủy phải có tài xế.
SELECT COUNT(*) FROM chuyen_di
WHERE COALESCE(trang_thai, '') <> 'huy'
  AND (tai_xe_id IS NULL OR TRIM(tai_xe_id) = '');

-- DQ-R06 | Duy nhất | chuyen_di.tai_xe_id
-- Một tài xế một mã: mã phải đúng mẫu TX + 4 chữ số; hậu tố như '-B' là mã thứ hai của cùng tài xế.
SELECT COUNT(*) FROM chuyen_di
WHERE tai_xe_id IS NOT NULL
  AND NOT (tai_xe_id GLOB 'TX[0-9][0-9][0-9][0-9]');

-- DQ-R07 | Duy nhất | chuyen_di.chuyen_id
-- Số dòng thừa: mỗi mã chuyến xuất hiện n lần thì có n-1 dòng thừa.
SELECT COALESCE(SUM(n - 1), 0) FROM (
  SELECT COUNT(*) AS n FROM chuyen_di GROUP BY chuyen_id HAVING COUNT(*) > 1);

-- DQ-R08 | Hợp lệ | chuyen_di.kenh
-- Miền giá trị kênh: ung_dung, doi_tac, doanh_nghiep (đúng chữ thường, có gạch dưới).
SELECT COUNT(*) FROM chuyen_di
WHERE kenh IS NULL OR kenh NOT IN ('ung_dung', 'doi_tac', 'doanh_nghiep');

-- DQ-R09 | Hợp lệ | thanh_toan.don_vi
-- Đơn vị tiền chỉ được là VND; kiểu số nguyên của so_tien không bắt được đổi đơn vị.
SELECT COUNT(*) FROM thanh_toan
WHERE don_vi IS NULL OR don_vi <> 'VND';

-- DQ-R10 | Nhất quán | thanh_toan.so_tien
-- Đối chiếu hai bảng: thanh toán thành công (VND) phải bằng giá cước của chuyến hoàn thành.
-- Bỏ qua dòng đã bị DQ-R02 hoặc DQ-R09 bắt để không đếm một lỗi hai lần.
SELECT COUNT(*) FROM thanh_toan AS t
JOIN chuyen_di AS c ON c.chuyen_id = t.chuyen_id
WHERE t.trang_thai = 'thanh_cong'
  AND t.don_vi = 'VND'
  AND c.trang_thai = 'hoan_thanh'
  AND c.gia_cuoc_vnd >= 1000
  AND t.so_tien <> c.gia_cuoc_vnd;

-- DQ-R11 | Nhất quán | chuyen_di.ket_thuc_luc
-- Thứ tự thời gian: chuyến không thể kết thúc trước khi được đặt.
SELECT COUNT(*) FROM chuyen_di
WHERE ket_thuc_luc IS NOT NULL AND dat_luc IS NOT NULL
  AND julianday(ket_thuc_luc) < julianday(dat_luc);

-- DQ-R12 | Kịp thời | chuyen_di.ghi_nhan_luc
-- Chuyến phải vào kho trong 2 giờ sau khi kết thúc (chuyến hủy: sau lúc đặt).
SELECT COUNT(*) FROM chuyen_di
WHERE ghi_nhan_luc IS NOT NULL
  AND (julianday(ghi_nhan_luc) - julianday(COALESCE(ket_thuc_luc, dat_luc))) * 24 > 2;

-- DQ-R13 | Hợp lệ | chuyen_di.ket_thuc_luc
-- Mốc thời gian không thể nằm sau thời điểm trích dữ liệu hoặc sau lúc ghi nhận.
SELECT COUNT(*) FROM chuyen_di
WHERE ket_thuc_luc IS NOT NULL
  AND (ket_thuc_luc > :ngay_trich OR julianday(ket_thuc_luc) > julianday(ghi_nhan_luc));

-- DQ-R14 | Đầy đủ | chuyen_di.gia_cuoc_vnd
-- Chuyến không bị hủy phải có giá cước.
SELECT COUNT(*) FROM chuyen_di
WHERE COALESCE(trang_thai, '') <> 'huy' AND gia_cuoc_vnd IS NULL;
