-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS port_logistics;
USE port_logistics;

-- 2. Create the main Containers table
CREATE TABLE IF NOT EXISTS containers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    container_number VARCHAR(11) NOT NULL unique,
    vessel_name VARCHAR(50),
    status ENUM('Pending', 'Cleared', 'Flagged') DEFAULT 'Pending',
    arrival_date DATE NOT NULL,
    clearance_date DATE DEFAULT NULL
);

-- 3. Create the Log table for your Trigger
CREATE TABLE IF NOT EXISTS clearance_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    container_id INT,
    action_performed VARCHAR(50),
    log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Insert dummy cargo data 
INSERT INTO containers (container_number, vessel_name, status, arrival_date) VALUES
('MSCU1234567', 'Ocean Giant', 'Pending', '2026-07-12'),  -- Overdue (over 3 days)
('CMAU9876543', 'Pacific Rider', 'Pending', '2026-07-19'),  -- On time
('OOLU4561230', 'Atlantic Star', 'Flagged', '2026-07-10'),  -- Overdue & Flagged
('HPLU7788990', 'Polaris Dawn', 'Cleared', '2026-07-15');   -- Already Cleared

-- 5. Create the Custom Function (Calculates late fees dynamically)
DELIMITER $$
CREATE FUNCTION calculate_demurrage(arrival_dt DATE, current_dt DATE) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE days_spent INT;
    DECLARE chargeable_days INT;
    SET days_spent = DATEDIFF(current_dt, arrival_dt);
    SET chargeable_days = days_spent - 3; -- 3 free days allowed
    IF chargeable_days < 0 THEN 
        SET chargeable_days = 0; 
    END IF;
    RETURN chargeable_days * 150.00; -- $150 per late day
END$$
DELIMITER ;

-- 6. Create the Trigger (Fires automatically when status changes to 'Cleared')
DELIMITER $$
CREATE TRIGGER after_container_clearance
AFTER UPDATE ON containers
FOR EACH ROW
BEGIN
    IF NEW.status = 'Cleared' AND OLD.status <> 'Cleared' THEN
        INSERT INTO clearance_logs (container_id, action_performed)
        VALUES (NEW.id, 'Cargo Released / Cleared');
    END IF;
END$$
DELIMITER ;

-- 7. Create the Stored Procedure (Updates status safely on click)
DELIMITER $$
CREATE PROCEDURE clear_container_cargo(IN container_id INT)
BEGIN
    UPDATE containers 
    SET status = 'Cleared', clearance_date = CURDATE()
    WHERE id = container_id;
END$$
DELIMITER ;


USE port_logistics;

-- 1. Drop the old unique index constraint (usually named after the column)
ALTER TABLE containers DROP INDEX container_number;

-- 2. Add the new compound rule allowing duplicate numbers if one is 'Cleared' and one is 'Pending'
ALTER TABLE containers ADD UNIQUE KEY unique_container_status (container_number, status);