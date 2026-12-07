
USE GymManagement;

DELIMITER $$

CREATE PROCEDURE GetMemberMemberships(
    IN memberID INT
)
BEGIN
    SELECT
        m.member_id,
        m.first_name,
        m.last_name,
        mt.name AS membership_type,
        ms.start_date,
        ms.end_date
    FROM Member m
    INNER JOIN Membership ms
        ON m.member_id = ms.member_id
    INNER JOIN MembershipType mt
        ON ms.type_id = mt.type_id
    WHERE m.member_id = memberID;
END $$

DELIMITER ;

CALL GetMemberMemberships(1);
