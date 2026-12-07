
USE GymManagement;

DELIMITER $$

CREATE FUNCTION GetAveragePayment(
    memberID INT
)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE avgPayment DECIMAL(12,2);

    SELECT COALESCE(AVG(amount), 0)
    INTO avgPayment
    FROM Payment
    WHERE member_id = memberID;

    RETURN avgPayment;
END $$

DELIMITER ;


SELECT GetAveragePayment(1) AS average_payment;
