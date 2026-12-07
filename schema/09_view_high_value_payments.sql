
USE GymManagement;

CREATE VIEW HighValuePayments AS
SELECT
    p.payment_id,
    m.first_name,
    m.last_name,
    p.amount,
    p.payment_date
FROM Payment p
INNER JOIN Member m
    ON p.member_id = m.member_id
WHERE p.amount > (
    SELECT AVG(amount)
    FROM Payment
);

SELECT *
FROM HighValuePayments
ORDER BY amount DESC;


SELECT COUNT(*) AS total_high_payments
FROM HighValuePayments;

