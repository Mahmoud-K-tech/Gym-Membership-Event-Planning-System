
USE GymManagement;

START TRANSACTION;

UPDATE ClassBooking
SET status = 'cancelled'
WHERE booking_id = 1;

SELECT *
FROM ClassBooking
WHERE booking_id = 1;


ROLLBACK;

SELECT *
FROM ClassBooking
WHERE booking_id = 1;
