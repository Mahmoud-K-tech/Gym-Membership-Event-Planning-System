USE GymManagement;

START TRANSACTION;

UPDATE `Event`
SET capacity = 4
WHERE event_id = 1;

INSERT INTO MemberEventRegistration
(member_id, event_id, registration_date, status)
VALUES
(5, 1, '2026-11-28 10:00:00', 'confirmed');

ROLLBACK;

SELECT event_id, capacity
FROM `Event`
WHERE event_id = 1;