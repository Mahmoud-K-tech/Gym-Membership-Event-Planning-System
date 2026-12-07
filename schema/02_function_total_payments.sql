
USE GymManagement;

DELIMITER $$

CREATE FUNCTION GetTotalPayments(
    memberID INT
)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE total DECIMAL(12,2);

    SELECT COALESCE(SUM(amount), 0)
    INTO total
    FROM Payment
    WHERE member_id = memberID;

    RETURN total;
END $$

DELIMITER ;


SELECT GetTotalPayments(1) AS total_payments;
