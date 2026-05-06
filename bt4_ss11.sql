DROP DATABASE IF EXISTS ClinicDebtDB;
CREATE DATABASE ClinicDebtDB;
USE ClinicDebtDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(15) UNIQUE
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

INSERT INTO Patients VALUES
(1, 'Nguyen Van A', '0901111222'),
(2, 'Tran Thi B', '0912222333');

INSERT INTO Patient_Invoices VALUES
(1, 1500000),
(2, 0);


-- PROCEDURE

DROP PROCEDURE IF EXISTS GetPatientDebt;
DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    --  NULL cả 2
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_message = 'Loi: Phai nhap ID hoac Phone';

    ELSE
        -- Tìm theo ID nếu có
        IF p_patient_id IS NOT NULL THEN

            SELECT COUNT(*) INTO v_count
            FROM Patient_Invoices
            WHERE patient_id = p_patient_id;

            IF v_count = 0 THEN
                SET p_total_due = 0;
                SET p_message = 'Khong tim thay benh nhan';
            ELSE
                SELECT total_due INTO p_total_due
                FROM Patient_Invoices
                WHERE patient_id = p_patient_id;

                SET p_message = 'Tra cuu thanh cong';
            END IF;

        -- Tìm theo Phone
        ELSE

            SELECT COUNT(*) INTO v_count
            FROM Patients p
            JOIN Patient_Invoices i ON p.patient_id = i.patient_id
            WHERE p.phone = p_phone;

            IF v_count = 0 THEN
                SET p_total_due = 0;
                SET p_message = 'Khong tim thay benh nhan';
            ELSE
                SELECT i.total_due INTO p_total_due
                FROM Patients p
                JOIN Patient_Invoices i ON p.patient_id = i.patient_id
                WHERE p.phone = p_phone;

                SET p_message = 'Tra cuu thanh cong';
            END IF;

        END IF;
    END IF;

END //
DELIMITER ;

-- TEST
SET @debt = 0;
SET @msg = '';

-- 1. Chỉ ID
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt, @msg;

-- 2. Chỉ Phone
CALL GetPatientDebt(NULL, '0901111222', @debt, @msg);
SELECT @debt, @msg;

-- 3. NULL cả 2
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt, @msg;

-- 4. Không tồn tại
CALL GetPatientDebt(999, NULL, @debt, @msg);
SELECT @debt, @msg;

