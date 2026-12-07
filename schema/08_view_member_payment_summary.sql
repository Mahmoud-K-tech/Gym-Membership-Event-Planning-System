
USE GymManagement;

CREATE VIEW MemberPaymentSummary AS
SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    COUNT(p.payment_id) AS payment_count,
    COALESCE(SUM(p.amount), 0) AS total_paid
FROM Payment p
RIGHT JOIN Member m
    ON p.member_id = m.member_id
GROUP BY
    m.member_id,
    m.first_name,
    m.last_name;

SELECT *
FROM MemberPaymentSummary
ORDER BY member_id;
