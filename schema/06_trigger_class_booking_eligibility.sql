
USE GymManagement;

DELIMITER $$

CREATE TRIGGER CheckClassBooking
BEFORE INSERT ON ClassBooking
FOR EACH ROW
BEGIN
    DECLARE validMember INT DEFAULT 0;

    SELECT COUNT(*) INTO validMember
    FROM Member m
    INNER JOIN Membership ms
        ON m.member_id = ms.member_id
    INNER JOIN `Class` c
        ON c.class_id = NEW.class_id
    WHERE m.member_id = NEW.member_id
      AND m.status = 'active'
      AND ms.is_active = TRUE
      AND ms.start_date <= DATE(c.start_datetime)
      AND ms.end_date > DATE(c.end_datetime)
      AND NEW.booking_date < c.start_datetime;

    IF validMember = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member not eligible';
    END IF;
END $$

DELIMITER ;

INSERT INTO ClassBooking
(member_id, class_id, booking_date, status)
VALUES
(9, 12, '2026-12-02 10:00:00', 'confirmed');



START TRANSACTION;

INSERT INTO ClassBooking
(member_id, class_id, booking_date, status)
VALUES
(1, 12, '2026-12-02 10:00:00', 'confirmed');

SELECT *
FROM ClassBooking
WHERE member_id = 1 AND class_id = 12;

ROLLBACK;
