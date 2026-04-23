/* =============================================================================   
   1. PHÂN TÍCH VÀ ĐỀ XUẤT GIẢI PHÁP:
      - Giải pháp 1 (Hard Delete): Sử dụng lệnh DELETE để xóa vĩnh viễn dòng dữ liệu.
      - Giải pháp 2 (Soft Delete): Sử dụng lệnh UPDATE để thay đổi trạng thái ẩn/hiện.

   2. SO SÁNH & ĐÁNH GIÁ (TRADE-OFF):
   +----------------------+---------------------------+----------------------------+
   | Tiêu chí             | Hard Delete (Xóa thật)    | Soft Delete (Xóa tạm)      |
   +----------------------+---------------------------+----------------------------+
   | Dung lượng ổ cứng    | Giải phóng ngay lập tức   | Vẫn chiếm dung lượng       |
   | Tốc độ truy vấn      | Tăng nhanh đáng kể        | Vẫn chậm (do quét cả cờ)   |
   | Lịch sử kế toán      | Mất vĩnh viễn (Rủi ro)    | Giữ được toàn vẹn (An toàn)|
   +----------------------+---------------------------+----------------------------+

   3. QUYẾT ĐỊNH CỦA KỸ SƯ TRƯỞNG:
      - Lựa chọn: SOFT DELETE (Giải pháp 2).
      - Lý do: Đáp ứng yêu cầu của phòng Kế toán về việc kiểm toán cuối năm. Để xử lý 
        vấn đề tốc độ, ta sẽ kết hợp thêm Index trên cột IsDeleted.
   =============================================================================
*/

-- BƯỚC 1: KHỞI TẠO MÔI TRƯỜNG (Giả lập hệ thống hiện tại)
CREATE DATABASE IF NOT EXISTS supermarket_management;
USE supermarket_management;

CREATE TABLE IF NOT EXISTS ORDERS (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20), -- 'Completed', 'Canceled', 'Pending'
    IsDeleted TINYINT(1) DEFAULT 0 -- 0: Sống, 1: Đã xóa mềm
);

-- Chèn dữ liệu mẫu
INSERT IGNORE INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
('Nguyễn Văn A', '2023-01-10', 500000, 'Completed'),
('Khách hàng vãng lai', '2023-02-15', 1200000, 'Canceled'),
('Trần Thị B', '2023-05-20', 300000, 'Canceled'),
('Lê Văn C', '2024-01-05', 850000, 'Completed');


-- BƯỚC 2: TRIỂN KHAI GIẢI PHÁP SOFT DELETE

-- 2.1. Đánh dấu tất cả đơn hàng đã 'Canceled' vào trạng thái xóa mềm
UPDATE ORDERS 
SET IsDeleted = 1 
WHERE Status = 'Canceled';

-- 2.2. Tối ưu tốc độ truy vấn bằng cách tạo INDEX cho cột IsDeleted
-- Giúp hệ thống tìm các đơn hàng "Sống" nhanh hơn mà không cần quét toàn bảng
CREATE INDEX idx_orders_active ON ORDERS(IsDeleted, Status);


-- BƯỚC 3: TRUY VẤN DỮ LIỆU 
-- Khi nhân viên xem danh sách, hệ thống chỉ hiện đơn hàng chưa xóa
SELECT OrderID, CustomerName, TotalAmount, Status 
FROM ORDERS 
WHERE IsDeleted = 0;


-- BƯỚC 4: TRUY VẤN CHO KẾ TOÁN KHI CẦN KIỂM TOÁN
-- Kế toán vẫn có thể xem lại lịch sử các đơn hàng đã bị hủy/xóa
SELECT * FROM ORDERS WHERE Status = 'Canceled';

/* KẾT LUẬN: 
   Giải pháp Soft Delete giúp cân bằng giữa hiệu suất và tính an toàn dữ liệu. 
   Hệ thống không bị mất dữ liệu lịch sử nhưng vẫn đảm bảo trải nghiệm người dùng 
   mượt mà khi loại bỏ được các dữ liệu "rác" khỏi các truy vấn thông thường.
*/