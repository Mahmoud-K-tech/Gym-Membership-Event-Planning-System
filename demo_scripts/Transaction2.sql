
USE GymManagement;

START TRANSACTION;

INSERT INTO Payment
(member_id, amount, payment_date, method)
VALUES
(1, 250.00, '2026-12-03', 'cash');

SET @new_payment_id = LAST_INSERT_ID();

SELECT *
FROM Payment
WHERE payment_id = @new_payment_id;


COMMIT;

SELECT *
FROM Payment
WHERE payment_id = @new_payment_id;
