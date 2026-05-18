DROP PROCEDURE IF EXISTS PayOneClick;

DELIMITER //
CREATE PROCEDURE PayOneClick(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)
BEGIN
    DECLARE v_balance DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Loi he thong - giao dich bi huy' AS message;
    END;

    START TRANSACTION;
    SELECT balance INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;

    IF v_balance < p_amount THEN
        ROLLBACK;
        SELECT 'Loi: Khong du so du' AS message;
    ELSE
        UPDATE Wallets
        SET balance = balance - p_amount
        WHERE patient_id = p_patient_id;

        UPDATE Patient_Invoices
        SET total_due = total_due - p_amount
        WHERE patient_id = p_patient_id;

        COMMIT;
        SELECT 'Thanh toan thanh cong' AS message;
    END IF;
END //

DELIMITER ;