-- =====================================================================
-- Gym Membership & Event Planning System  --  Stage 3
-- DBMS   : MySQL 8.0 (8.0.16 or later, so that CHECK constraints are enforced)
-- Contents:
--   Part 1  CREATE DATABASE / USE
--   Part 2  CREATE TABLE (10 tables, PK / FK / NOT NULL / UNIQUE / CHECK)
--   Part 3  INSERT INTO sample data (10+ rows per table)
--
-- Conventions
--   * Money uses DECIMAL(10,2).
--   * Membership periods and activity times use inclusive start /
--     exclusive end.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Part 1: Database
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS GymManagement;
CREATE DATABASE GymManagement
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE GymManagement;

-- ---------------------------------------------------------------------
-- Part 2: Tables (parents first, then children)
-- ---------------------------------------------------------------------

-- 1. Member
CREATE TABLE Member (
    member_id   INT          NOT NULL AUTO_INCREMENT,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    phone       VARCHAR(20)  NULL,                       -- may be omitted
    email       VARCHAR(100) NOT NULL,
    join_date   DATE         NOT NULL,
    status      VARCHAR(10)  NOT NULL DEFAULT 'active',
    CONSTRAINT pk_member PRIMARY KEY (member_id),
    CONSTRAINT chk_member_status CHECK (status IN ('active', 'inactive'))
) ENGINE = InnoDB;

-- 2. MembershipType
CREATE TABLE MembershipType (
    type_id          INT           NOT NULL AUTO_INCREMENT,
    name             VARCHAR(50)   NOT NULL,
    duration_months  INT           NOT NULL,
    price            DECIMAL(10,2) NOT NULL,
    access_level     VARCHAR(30)   NOT NULL,
    CONSTRAINT pk_membershiptype PRIMARY KEY (type_id),
    CONSTRAINT chk_mtype_duration CHECK (duration_months > 0),
    CONSTRAINT chk_mtype_price    CHECK (price >= 0)
) ENGINE = InnoDB;

-- 3. Membership
CREATE TABLE Membership (
    membership_id  INT      NOT NULL AUTO_INCREMENT,
    member_id      INT      NOT NULL,
    type_id        INT      NOT NULL,
    start_date     DATE     NOT NULL,                    -- inclusive
    end_date       DATE     NOT NULL,                    -- exclusive
    is_active      BOOLEAN  NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_membership PRIMARY KEY (membership_id),
    CONSTRAINT fk_membership_member FOREIGN KEY (member_id)
        REFERENCES Member (member_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_membership_type FOREIGN KEY (type_id)
        REFERENCES MembershipType (type_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_membership_dates CHECK (end_date > start_date)
) ENGINE = InnoDB;

-- 4. Trainer
CREATE TABLE Trainer (
    trainer_id   INT          NOT NULL AUTO_INCREMENT,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    specialty    VARCHAR(50)  NOT NULL,
    hourly_rate  DECIMAL(8,2) NOT NULL,
    CONSTRAINT pk_trainer PRIMARY KEY (trainer_id),
    CONSTRAINT chk_trainer_rate CHECK (hourly_rate >= 0)
) ENGINE = InnoDB;

-- 5. Room
CREATE TABLE Room (
    room_id   INT         NOT NULL AUTO_INCREMENT,
    name      VARCHAR(50) NOT NULL,
    capacity  INT         NOT NULL,
    CONSTRAINT pk_room PRIMARY KEY (room_id),
    CONSTRAINT chk_room_capacity CHECK (capacity > 0)
) ENGINE = InnoDB;

-- 6. Class  (back-quoted because CLASS/EVENT are MySQL keywords)
CREATE TABLE `Class` (
    class_id           INT           NOT NULL AUTO_INCREMENT,
    title              VARCHAR(100)  NOT NULL,
    trainer_id         INT           NOT NULL,
    room_id            INT           NOT NULL,
    start_datetime     DATETIME      NOT NULL,           -- inclusive
    end_datetime       DATETIME      NOT NULL,           -- exclusive
    capacity_override  INT           NULL,               -- NULL = use Room.capacity
    price              DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_class PRIMARY KEY (class_id),
    CONSTRAINT fk_class_trainer FOREIGN KEY (trainer_id)
        REFERENCES Trainer (trainer_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_class_room FOREIGN KEY (room_id)
        REFERENCES Room (room_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_class_times    CHECK (end_datetime > start_datetime),
    CONSTRAINT chk_class_override CHECK (capacity_override IS NULL OR capacity_override > 0),
    CONSTRAINT chk_class_price    CHECK (price >= 0)
) ENGINE = InnoDB;

-- 7. Event
CREATE TABLE `Event` (
    event_id        INT           NOT NULL AUTO_INCREMENT,
    title           VARCHAR(100)  NOT NULL,
    description     TEXT          NULL,                  -- may be omitted
    start_datetime  DATETIME      NOT NULL,              -- inclusive
    end_datetime    DATETIME      NOT NULL,              -- exclusive
    room_id         INT           NOT NULL,
    capacity        INT           NOT NULL,
    price           DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_event PRIMARY KEY (event_id),
    CONSTRAINT fk_event_room FOREIGN KEY (room_id)
        REFERENCES Room (room_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_event_times    CHECK (end_datetime > start_datetime),
    CONSTRAINT chk_event_capacity CHECK (capacity > 0),
    CONSTRAINT chk_event_price    CHECK (price >= 0)
) ENGINE = InnoDB;

-- 8. ClassBooking  (resolves Member M:N Class)
CREATE TABLE ClassBooking (
    booking_id    INT         NOT NULL AUTO_INCREMENT,
    member_id     INT         NOT NULL,
    class_id      INT         NOT NULL,
    booking_date  DATETIME    NOT NULL,   -- DATETIME so "before the class starts" is checkable
    status        VARCHAR(10) NOT NULL DEFAULT 'confirmed',
    CONSTRAINT pk_classbooking PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_member FOREIGN KEY (member_id)
        REFERENCES Member (member_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_booking_class FOREIGN KEY (class_id)
        REFERENCES `Class` (class_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_booking_member_class UNIQUE (member_id, class_id),
    CONSTRAINT chk_booking_status CHECK (status IN ('confirmed', 'cancelled'))
) ENGINE = InnoDB;

-- 9. MemberEventRegistration  (resolves Member M:N Event)
CREATE TABLE MemberEventRegistration (
    registration_id    INT         NOT NULL AUTO_INCREMENT,
    member_id          INT         NOT NULL,
    event_id           INT         NOT NULL,
    registration_date  DATETIME    NOT NULL,
    status             VARCHAR(10) NOT NULL DEFAULT 'confirmed',
    CONSTRAINT pk_membereventregistration PRIMARY KEY (registration_id),
    CONSTRAINT fk_registration_member FOREIGN KEY (member_id)
        REFERENCES Member (member_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_registration_event FOREIGN KEY (event_id)
        REFERENCES `Event` (event_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_registration_member_event UNIQUE (member_id, event_id),
    CONSTRAINT chk_registration_status CHECK (status IN ('confirmed', 'cancelled'))
) ENGINE = InnoDB;

-- 10. Payment  (links ONLY to Member)
CREATE TABLE Payment (
    payment_id    INT           NOT NULL AUTO_INCREMENT,
    member_id     INT           NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    payment_date  DATE          NOT NULL,
    method        VARCHAR(20)   NOT NULL,
    CONSTRAINT pk_payment PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_member FOREIGN KEY (member_id)
        REFERENCES Member (member_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_payment_amount CHECK (amount > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Part 3: Sample data
-- Reference "today" for the data set: 2026-11-21.
-- Explicit IDs are given so that FK values in child rows are readable.
-- ---------------------------------------------------------------------

-- 3.1 Member (12 rows: 10 active, 2 inactive; 2 phones omitted)
INSERT INTO Member (member_id, first_name, last_name, phone, email, join_date, status) VALUES
(1,  'Member01First', 'Member01Last',  NULL, 'member01@example.com',  '2025-01-10', 'active'),
(2,  'Member02First', 'Member02Last',    NULL, 'member02@example.com',     '2025-02-03', 'active'),
(3,  'Member03First', 'Member03Last',   NULL, 'member03@example.com',  '2025-03-15', 'active'),
(4,  'Member04First', 'Member04Last',   NULL, 'member04@example.com',  '2025-04-20', 'active'),
(5,  'Member05First', 'Member05Last',   NULL,               'member05@example.com',     '2025-05-05', 'active'),
(6,  'Member06First', 'Member06Last',  NULL, 'member06@example.com',   '2025-06-12', 'active'),
(7,  'Member07First', 'Member07Last',  NULL, 'member07@example.com',   '2025-07-01', 'active'),
(8,  'Member08First', 'Member08Last',  NULL, 'member08@example.com',   '2025-08-18', 'active'),
(9,  'Member09First', 'Member09Last',  NULL, 'member09@example.com',  '2025-02-25', 'inactive'),
(10, 'Member10First', 'Member10Last',   NULL, 'member10@example.com',   '2025-09-09', 'active'),
(11, 'Member11First', 'Member11Last',   NULL, 'member11@example.com',   '2026-10-01', 'active'),
(12, 'Member12First', 'Member12Last',     NULL,               'member12@example.com',     '2025-11-11', 'inactive');

-- 3.2 MembershipType (10 plans)
INSERT INTO MembershipType (type_id, name, duration_months, price, access_level) VALUES
(1,  'Monthly Basic',          1,   750.00, 'Basic'),
(2,  'Monthly Standard',       1,  1000.00, 'Standard'),
(3,  'Monthly Premium',        1,  1400.00, 'Premium'),
(4,  'Quarterly Basic',        3,  2000.00, 'Basic'),
(5,  'Quarterly Standard',     3,  2700.00, 'Standard'),
(6,  'Quarterly Premium',      3,  3800.00, 'Premium'),
(7,  'Semi-Annual Standard',   6,  5000.00, 'Standard'),
(8,  'Semi-Annual Premium',    6,  7000.00, 'Premium'),
(9,  'Annual Standard',       12,  9000.00, 'Standard'),
(10, 'Annual Premium',        12, 12500.00, 'Premium');

-- 3.3 Membership (18 rows; renewal history kept; no overlaps per member;
--     at most one is_active = TRUE per member; active rows contain 2026-11-21)
INSERT INTO Membership (membership_id, member_id, type_id, start_date, end_date, is_active) VALUES
(1,  1,  4, '2025-01-10', '2025-04-10', FALSE),
(2,  1,  9, '2025-04-10', '2026-04-10', FALSE),   -- renewal meets previous end (boundary)
(3,  1, 10, '2026-04-10', '2027-04-10', TRUE),
(4,  2,  7, '2025-02-03', '2025-08-03', FALSE),
(5,  2,  9, '2025-08-03', '2026-08-03', FALSE),
(6,  2,  5, '2026-09-15', '2026-12-15', TRUE),
(7,  3,  9, '2025-03-15', '2026-03-15', FALSE),
(8,  3,  9, '2026-03-15', '2027-03-15', TRUE),
(9,  4,  8, '2026-06-01', '2026-12-01', TRUE),
(10, 5,  3, '2026-11-05', '2026-12-05', TRUE),
(11, 6,  6, '2026-10-01', '2027-01-01', TRUE),
(12, 7,  2, '2026-11-01', '2026-12-01', TRUE),
(13, 8, 10, '2026-02-01', '2027-02-01', TRUE),
(14, 9,  1, '2025-03-01', '2025-04-01', FALSE),   -- churn candidate (inactive member)
(15, 10, 4, '2025-09-09', '2025-12-09', FALSE),
(16, 10, 5, '2025-12-09', '2026-03-09', FALSE),   -- churn candidate (no renewal)
(17, 11, 1, '2026-10-01', '2026-11-01', FALSE),
(18, 11, 2, '2026-11-15', '2026-12-15', TRUE);    -- renewal after a gap

-- 3.4 Trainer (10 rows)
INSERT INTO Trainer (trainer_id, first_name, last_name, specialty, hourly_rate) VALUES
(1,  'Trainer01First', 'Trainer01Last',  'Yoga',                 300.00),
(2,  'Trainer02First', 'Trainer02Last', 'Spinning',             280.00),
(3,  'Trainer03First', 'Trainer03Last',   'Strength Training',    350.00),
(4,  'Trainer04First', 'Trainer04Last',  'HIIT',                 320.00),
(5,  'Trainer05First', 'Trainer05Last',  'Pilates',              310.00),
(6,  'Trainer06First', 'Trainer06Last',  'Boxing',               400.00),
(7,  'Trainer07First', 'Trainer07Last',  'Swimming',             330.00),
(8,  'Trainer08First', 'Trainer08Last',  'CrossFit',             370.00),
(9,  'Trainer09First', 'Trainer09Last',  'Zumba',                260.00),
(10, 'Trainer10First', 'Trainer10Last',  'Mobility & Stretching',290.00);

-- 3.5 Room (10 rows)
INSERT INTO Room (room_id, name, capacity) VALUES
(1,  'Main Studio',        30),
(2,  'Spin Room',          20),
(3,  'Yoga Studio',        25),
(4,  'Weights Area',       15),
(5,  'Functional Zone',    18),
(6,  'Pool Hall',          12),
(7,  'Boxing Ring',        10),
(8,  'Pilates Room',       14),
(9,  'Multipurpose Hall',  60),
(10, 'Outdoor Terrace',    40);

-- 3.6 Class (12 rows; no room or trainer overlaps; overrides <= room capacity)
INSERT INTO `Class` (class_id, title, trainer_id, room_id, start_datetime, end_datetime, capacity_override, price) VALUES
(1,  'Morning Yoga',          1,  3, '2026-11-24 08:00:00', '2026-11-24 09:00:00', NULL, 150.00),
(2,  'Spin Express',          2,  2, '2026-11-24 18:00:00', '2026-11-24 18:45:00',   15, 120.00),
(3,  'Strength Foundations',  3,  4, '2026-11-25 17:00:00', '2026-11-25 18:00:00', NULL, 180.00),
(4,  'HIIT Burn',             4,  5, '2026-11-25 19:00:00', '2026-11-25 19:45:00',   12, 140.00),
(5,  'Pilates Core',          5,  8, '2026-11-26 10:00:00', '2026-11-26 11:00:00', NULL, 160.00),
(6,  'Boxing Basics',         6,  7, '2026-11-26 18:00:00', '2026-11-26 19:00:00',    4, 200.00),
(7,  'Aqua Fitness',          7,  6, '2026-11-27 09:00:00', '2026-11-27 10:00:00', NULL, 170.00),
(8,  'CrossFit WOD',          8,  5, '2026-11-27 18:00:00', '2026-11-27 19:00:00',   10, 190.00),
(9,  'Zumba Party',           9,  1, '2026-11-28 11:00:00', '2026-11-28 12:00:00', NULL, 110.00),
(10, 'Mobility Flow',        10,  1, '2026-11-28 12:00:00', '2026-11-28 13:00:00', NULL, 130.00), -- meets Zumba at boundary
(11, 'Evening Yoga',          1,  3, '2026-11-30 19:00:00', '2026-11-30 20:00:00', NULL, 150.00),
(12, 'Spin Endurance',        2,  2, '2026-12-03 18:00:00', '2026-12-03 19:00:00', NULL, 120.00);

-- 3.7 Event (10 rows; capacity <= room capacity; no room overlaps)
INSERT INTO `Event` (event_id, title, description, start_datetime, end_datetime, room_id, capacity, price) VALUES
(1,  'Open House Day',            NULL,                                                        '2026-11-29 10:00:00', '2026-11-29 16:00:00',  9, 60,   0.00),
(2,  'Nutrition Workshop',        'Practical session on meal planning for training goals.',    '2026-11-24 19:00:00', '2026-11-24 21:00:00',  1, 25,  50.00),
(3,  'Charity Spin-a-thon',       'Four-hour relay ride; entry fee goes to a local charity.',  '2026-12-06 09:00:00', '2026-12-06 13:00:00',  2, 20, 100.00),
(4,  'Yoga Retreat Morning',      'Outdoor yoga, breathing and meditation morning.',           '2026-12-06 08:00:00', '2026-12-06 12:00:00', 10, 35, 250.00),
(5,  'Boxing Exhibition Night',   'Exhibition bouts and technique demonstrations.',            '2026-12-04 19:00:00', '2026-12-04 22:00:00',  9, 50,  75.00),
(6,  'Strength Challenge',        'Deadlift and squat challenge with coached warm-up.',        '2026-12-07 10:00:00', '2026-12-07 13:00:00',  4, 15,  80.00),
(7,  'Swim Technique Clinic',     'Stroke analysis and drills in small groups.',               '2026-12-08 09:00:00', '2026-12-08 11:00:00',  6, 10, 150.00),
(8,  'New Year Bootcamp Preview', 'Free taster of the January bootcamp programme.',            '2026-12-13 09:00:00', '2026-12-13 11:00:00', 10, 40,   0.00),
(9,  'Pilates Masterclass',       'Advanced reformer-free mat pilates session.',               '2026-12-10 18:00:00', '2026-12-10 20:00:00',  8, 12, 200.00),
(10, 'Mobility Seminar',          'Talk and practice on joint mobility and injury prevention.','2026-12-11 18:00:00', '2026-12-11 20:00:00',  3, 25,  60.00);

-- 3.8 ClassBooking (20 rows; booked by active members with an active
--     membership covering the whole class; booked before the class starts)
INSERT INTO ClassBooking (booking_id, member_id, class_id, booking_date, status) VALUES
(1,  1,  1, '2026-11-18 09:15:00', 'confirmed'),
(2,  2,  1, '2026-11-18 10:00:00', 'confirmed'),
(3,  3,  1, '2026-11-19 08:30:00', 'confirmed'),
(4,  1,  2, '2026-11-19 12:00:00', 'confirmed'),
(5,  5,  2, '2026-11-20 14:00:00', 'cancelled'),
(6,  6,  3, '2026-11-17 16:20:00', 'confirmed'),
(7,  3,  3, '2026-11-18 07:45:00', 'confirmed'),
(8,  4,  4, '2026-11-20 18:30:00', 'confirmed'),
(9,  7,  4, '2026-11-21 09:00:00', 'confirmed'),
(10, 8,  5, '2026-11-16 11:00:00', 'confirmed'),
(11, 6,  6, '2026-11-19 19:00:00', 'confirmed'),
(12, 1,  6, '2026-11-20 13:10:00', 'confirmed'),
(13, 8,  6, '2026-11-20 15:40:00', 'confirmed'),
(14, 11, 6, '2026-11-21 10:05:00', 'cancelled'),
(15, 2,  7, '2026-11-18 17:00:00', 'confirmed'),
(16, 5,  8, '2026-11-21 08:00:00', 'confirmed'),
(17, 6,  9, '2026-11-20 20:00:00', 'confirmed'),
(18, 11, 9, '2026-11-21 11:30:00', 'confirmed'),
(19, 3, 11, '2026-11-21 12:00:00', 'confirmed'),
(20, 8, 12, '2026-11-21 13:00:00', 'confirmed');

-- 3.9 MemberEventRegistration (15 rows; active members only;
--     registered before the event starts; no membership needed)
INSERT INTO MemberEventRegistration (registration_id, member_id, event_id, registration_date, status) VALUES
(1,  1,  1, '2026-11-15 10:00:00', 'confirmed'),
(2,  2,  1, '2026-11-16 11:20:00', 'confirmed'),
(3,  10, 1, '2026-11-17 09:45:00', 'confirmed'),
(4,  4,  2, '2026-11-18 13:30:00', 'confirmed'),
(5,  5,  2, '2026-11-19 16:10:00', 'cancelled'),
(6,  6,  3, '2026-11-20 08:50:00', 'confirmed'),
(7,  8,  3, '2026-11-20 12:15:00', 'confirmed'),
(8,  3,  4, '2026-11-19 18:40:00', 'confirmed'),
(9,  7,  5, '2026-11-21 09:30:00', 'confirmed'),
(10, 11, 5, '2026-11-21 10:45:00', 'confirmed'),
(11, 10, 6, '2026-11-20 17:05:00', 'confirmed'),
(12, 1,  7, '2026-11-21 08:20:00', 'confirmed'),
(13, 2,  9, '2026-11-21 11:55:00', 'cancelled'),
(14, 6, 10, '2026-11-21 14:30:00', 'confirmed'),
(15, 8,  1, '2026-11-21 15:00:00', 'confirmed');

-- 3.10 Payment (20 receipts across 2025 and 2026; member-level only)
INSERT INTO Payment (payment_id, member_id, amount, payment_date, method) VALUES
(1,  1,   2000.00, '2025-01-10', 'credit_card'),
(2,  2,   5000.00, '2025-02-03', 'debit_card'),
(3,  9,    750.00, '2025-03-01', 'cash'),
(4,  3,   9000.00, '2025-03-15', 'bank_transfer'),
(5,  1,   9000.00, '2025-04-10', 'credit_card'),
(6,  2,   9000.00, '2025-08-03', 'bank_transfer'),
(7,  10,  2000.00, '2025-09-09', 'cash'),
(8,  10,  2700.00, '2025-12-09', 'credit_card'),
(9,  8,  12500.00, '2026-02-01', 'bank_transfer'),
(10, 3,   9000.00, '2026-03-15', 'credit_card'),
(11, 1,  12500.00, '2026-04-10', 'credit_card'),
(12, 4,   7000.00, '2026-06-01', 'debit_card'),
(13, 2,   2700.00, '2026-09-15', 'cash'),
(14, 6,   3800.00, '2026-10-01', 'credit_card'),
(15, 11,   750.00, '2026-10-01', 'cash'),
(16, 7,   1000.00, '2026-11-01', 'debit_card'),
(17, 5,   1400.00, '2026-11-05', 'credit_card'),
(18, 11,  1000.00, '2026-11-15', 'cash'),
(19, 1,    150.00, '2026-11-18', 'cash'),
(20, 6,    450.00, '2026-11-20', 'credit_card');
