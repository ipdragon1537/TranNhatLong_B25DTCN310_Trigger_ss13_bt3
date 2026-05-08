CREATE TABLE Price_Change_Logs (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    MedicineCode NVARCHAR(50) NOT NULL,
    OldPrice DECIMAL(18, 2) NOT NULL,
    NewPrice DECIMAL(18, 2) NOT NULL,
    Status NVARCHAR(50),
    PriceDifference DECIMAL(18, 2),
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);
DELIMITER //

CREATE TRIGGER trg_Medicines_AuditPrice
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.UnitPrice <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;
    IF NEW.UnitPrice <> OLD.UnitPrice THEN
        INSERT INTO PriceChangeLogs (
            MedicineCode, 
            OldPrice, 
            NewPrice, 
            Status, 
            PriceDifference
        )
        VALUES (
            OLD.MedicineCode, 
            OLD.UnitPrice, 
            NEW.UnitPrice,
            CASE 
                WHEN NEW.UnitPrice > OLD.UnitPrice THEN 'PRICE INCREASE'
                ELSE 'PRICE DECREASE'
            END,
            ABS(NEW.UnitPrice - OLD.UnitPrice)
        );
    END IF;
END //

DELIMITER ;
UPDATE Medicines SET UnitPrice = 150.00 WHERE MedicineCode = 'MED001';
 SELECT * FROM PriceChangeLogs;
UPDATE Medicines SET UnitPrice = 80.00 WHERE MedicineCode = 'MED001';
UPDATE Medicines SET StockQuantity = 100 WHERE MedicineCode = 'MED001';
UPDATE Medicines SET UnitPrice = -5000 WHERE MedicineCode = 'MED001';
