USE GymManagement;

DELETE FROM MemberEventRegistration
WHERE registration_id = 17
  AND member_id = 1
  AND event_id = 8
  AND registration_date = '2026-12-03 12:00:00';
  
  SELECT *
FROM MemberEventRegistration
WHERE registration_id = 17;