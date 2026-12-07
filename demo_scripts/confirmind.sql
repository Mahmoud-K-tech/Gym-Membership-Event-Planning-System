USE GymManagement;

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