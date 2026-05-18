-- Phân tích lỗi
-- Câu lệnh UPDATE để tái hiện lỗi:
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;
-- Với Trigger hiện tại, khi bạn muốn chuyển lịch khám từ 'Pending'
-- Chuyển thành 'Completed', hệ thống lại chặn vì nó kiểm tra NEW.status thay vì OLD.status.
-- Để kiểm tra xem một lịch khám đã hoàn tất trong quá khứ hay chưa, bạn phải dùng OLD.status, vì OLD phản ánh trạng thái trước khi cập nhật. NEW chỉ là giá trị sau khi cập nhật.

-- Phần B: Sửa chữa mã nguồn
-- Xóa Trigger cũ:
DROP TRIGGER IF EXISTS PreventStatusRevert;
-- Tạo lại Trigger với logic đúng:
DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu lịch khám đã Completed trong quá khứ thì không cho phép thay đổi
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thay đổi trạng thái lịch khám đã Completed';
    END IF;
END //
DELIMITER ;
-- Ý nghĩa sửa chữa
-- Trigger mới chỉ chặn khi trạng thái cũ (OLD.status) là 'Completed'.
-- vẫn có thể cập nhật từ 'Pending' sang 'Completed' (hợp lệ), nhưng không thể thay đổi một lịch khám đã 'Completed' sang trạng thái khác.