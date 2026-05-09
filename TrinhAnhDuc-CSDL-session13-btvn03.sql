USE RikkeiClinicDB;

-- PHẦN A: TẠO BẢNG LOG

CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    change_type VARCHAR(20),
    difference DECIMAL(18,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PHẦN B: XÓA TRIGGER CŨ (nếu có)

DROP TRIGGER IF EXISTS TrackMedicinePriceChanges;


-- PHẦN C: TẠO TRIGGER MỚI

DELIMITER //

CREATE TRIGGER TrackMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    -- 1. Chặn giá âm hoặc bằng 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Loi: Gia thuoc moi khong hop le';
    END IF;

    -- 2. Chỉ xử lý nếu giá thay đổi
    IF OLD.price <> NEW.price THEN

        -- tăng giá
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log
            (medicine_id, old_price, new_price, change_type, difference)
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        -- giảm giá
        ELSE
            INSERT INTO Price_Changes_Log
            (medicine_id, old_price, new_price, change_type, difference)
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );
        END IF;

    END IF;

END //

DELIMITER ;


-- KIỂM THỬ

UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 80
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;


SELECT * FROM Price_Changes_Log;

 SELECT * FROM Medicines;