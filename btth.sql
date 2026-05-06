/*
Phần A: Phân tích & Thiết kế
1. I/O
Input (IN)
	p_patient_id → mã bệnh nhân
	p_medicine_id → mã thuốc
	p_quantity → số lượng
	p_discount_code → mã giảm giá
Output
	p_message → thông báo → dùng OUT

2. Luồng xử lý
Lấy price, stock của thuốc → lưu vào biến
Check 1: nếu stock < p_quantity → báo lỗi, dừng
Tính tiền:
	total = quantity * price
	nếu 'NV-RIKKEI' → giảm 50%
START TRANSACTION
	Trừ kho
	Cộng tiền vào Patient_Invoices
COMMIT
Trả message thành công
3. Biến cục bộ dùng
v_price
v_stock
v_total
*/

DROP TABLE IF EXISTS Medicines;
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(50),
    price INT,
    stock INT
);

INSERT INTO Medicines VALUES
(1, 'Paracetamol', 10000, 50),
(2, 'Vitamin C', 5000, 20);

DROP TABLE IF EXISTS Patient_Invoices;
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due INT
);

INSERT INTO Patient_Invoices VALUES
(1, 0),
(2, 100000);

DROP PROCEDURE IF EXISTS ProcessPrescription;

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(20),
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_price INT;
    DECLARE v_stock INT;
    DECLARE v_total INT;

    -- lấy giá và tồn kho
    SELECT price, stock INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- check hết hàng
    IF v_stock < p_quantity THEN
        SET p_message = 'That bai: Kho khong du thuoc';

    ELSE
        -- tính tiền
        SET v_total = p_quantity * v_price;

        -- áp dụng giảm giá
        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_total = v_total * 0.5;
        END IF;

        START TRANSACTION;

        -- trừ kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- cộng nợ
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Thanh cong: Da xu ly don thuoc';
    END IF;

END //

DELIMITER ;

-- kiểm thử
SET @msg = '';

-- 1. Bình thường (không mã)
CALL ProcessPrescription(1, 1, 5, NULL, @msg);
SELECT @msg;

-- 2. Có mã giảm giá
CALL ProcessPrescription(1, 1, 5, 'NV-RIKKEI', @msg);
SELECT @msg;

-- 3. Vượt tồn kho
CALL ProcessPrescription(1, 2, 100, NULL, @msg);
SELECT @msg;