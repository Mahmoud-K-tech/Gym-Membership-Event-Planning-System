
USE GymManagement;

DELIMITER $$

CREATE TRIGGER CheckEventRegistration
BEFORE INSERT ON MemberEventRegistration
FOR EACH ROW
BEGIN
    DECLARE bookedCount INT DEFAULT 0;

    IF NOT EXISTS (
        SELECT 1
        FROM Member
        WHERE member_id = NEW.member_id
          AND status = 'active'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member is not active';
    END IF;

    IF NEW.registration_date >= (
        SELECT start_datetime
        FROM `Event`
        WHERE event_id = NEW.event_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Registration is too late';
    END IF;

    SELECT COUNT(*) INTO bookedCount
    FROM MemberEventRegistration
    WHERE event_id = NEW.event_id
      AND status = 'confirmed';

    IF NEW.status = 'confirmed'
       AND bookedCount >= (
           SELECT capacity
           FROM `Event`
           WHERE event_id = NEW.event_id
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event is full';
    END IF;
END $$

DELIMITER ;

INSERT INTO MemberEventRegistration
(member_id, event_id, registration_date, status)
VALUES
(9, 8, '2026-12-03 12:00:00', 'confirmed');

-- Test 2: Valid registration
START TRANSACTION;

INSERT INTO MemberEventRegistration
(member_id, event_id, registration_date, status)
VALUES
(1, 8, '2026-12-03 12:00:00', 'confirmed');

SELECT *
FROM MemberEventRegistration
WHERE member_id = 1 AND event_id = 8;


ROLLBACK;

SELECT *
FROM MemberEventRegistration
WHERE member_id = 1 AND event_id = 8;

