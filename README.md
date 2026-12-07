# Gym Membership & Event Planning System

A relational database for managing a gym's memberships, class bookings, trainers, rooms, events, and payments — built with advanced MySQL features (functions, stored procedures, triggers, and views) to enforce real business rules at the database layer.

## Features

- **Schema**: 10 normalized tables (Member, MembershipType, Membership, Class, ClassBooking, Trainer, Room, Event, MemberEventRegistration, Payment) with primary/foreign keys, `NOT NULL`, `UNIQUE`, and `CHECK` constraints.
- **Functions**: compute a member's total and average payments.
- **Stored procedures**: list a member's membership history; rank classes by booking popularity.
- **Triggers**: enforce business rules before insert —
  - a member must have an active membership to book a class,
  - a member must be active and the event must have capacity and be within its registration window to register for an event.
- **Views**: per-member payment summary; high-value payment report.
- **Transactions**: examples showing `COMMIT` and `ROLLBACK` usage for booking cancellations and payments.

## Requirements

- MySQL 8.0+ or MariaDB 10.6+

## Setup

Run the files in `schema/` in order (they're numbered) to build the database and all its logic:

```bash
mysql -u root < schema/01_schema.sql
mysql -u root < schema/02_function_total_payments.sql
mysql -u root < schema/03_function_average_payment.sql
mysql -u root < schema/04_procedure_member_memberships.sql
mysql -u root < schema/05_procedure_popular_classes.sql
mysql -u root < schema/06_trigger_class_booking_eligibility.sql
mysql -u root < schema/07_trigger_event_registration_rules.sql
mysql -u root < schema/08_view_member_payment_summary.sql
mysql -u root < schema/09_view_high_value_payments.sql
```

`demo_scripts/` contains example queries exercising the functions, procedures, triggers (including the intentional rejection paths, e.g. "member not eligible" or "event is full"), and transaction rollback scenarios — useful as a quick tour of what the database can do, not meant to be re-run unmodified since they reference specific sample rows.

## Verified

Every script above was executed end-to-end against a fresh MariaDB 10.11 instance with no errors. Note: the original schema specified `utf8mb4_0900_ai_ci` (a MySQL 8.0-only collation); it was switched to the cross-compatible `utf8mb4_unicode_ci` so the schema runs on both MySQL and MariaDB.
