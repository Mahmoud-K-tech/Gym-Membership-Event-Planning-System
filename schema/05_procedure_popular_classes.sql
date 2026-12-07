
USE GymManagement;

DELIMITER $$

CREATE PROCEDURE GetPopularClasses()
BEGIN
    SELECT
        c.class_id,
        c.title,
        COUNT(b.booking_id) AS total_bookings
    FROM `Class` c
    LEFT JOIN ClassBooking b
        ON c.class_id = b.class_id
        AND b.status = 'confirmed'
    GROUP BY c.class_id, c.title
    HAVING COUNT(b.booking_id) >= 2;
END $$

DELIMITER ;


CALL GetPopularClasses();
