# Data Dictionary

## Project 1 – Public Services

| Table | Column | Type | Notes |
|---|---|---|---|
| citizens | citizen_id | INT | Primary key |
| citizens | full_name | VARCHAR(100) | Required |
| citizens | date_of_birth | DATE | Required |
| programs | program_id | INT | Primary key |
| programs | program_name | VARCHAR(100) | Required |
| enrollments | enrollment_id | INT | Primary key |
| enrollments | citizen_id | INT | Foreign key → citizens |
| enrollments | program_id | INT | Foreign key → programs |
| enrollments | benefit_amount | DECIMAL(10,2) | Monthly benefit in dollars |
| enrollments | enrollment_date | DATE | Required |

## Project 2 – Workforce Outcomes

| Table | Column | Type | Notes |
|---|---|---|---|
| training_programs | program_id | INT | Primary key |
| training_programs | program_name | VARCHAR(100) | Unique |
| training_programs | provider | VARCHAR(100) | Training provider |
| training_programs | cost_per_seat | DECIMAL(10,2) | Must be ≥ 0 |
| participants | participant_id | INT | Primary key |
| participants | first_name, last_name | VARCHAR(50) | Required |
| participants | county | VARCHAR(50) | Maryland county |
| participation | participation_id | INT | Primary key |
| participation | participant_id | INT | Foreign key → participants |
| participation | program_id | INT | Foreign key → training_programs |
| participation | start_date, end_date | DATE | end_date is NULL while active |
| participation | status | ENUM | Completed, Withdrawn, Active |
| employment_outcomes | outcome_id | INT | Primary key |
| employment_outcomes | participation_id | INT | Foreign key → participation (one outcome per record) |
| employment_outcomes | wage_before | DECIMAL(6,2) | Hourly wage before training |
| employment_outcomes | employed_90_days | BOOLEAN | Employed 90 days after completion |
| employment_outcomes | wage_after | DECIMAL(6,2) | Hourly wage at 90 days; NULL if not employed |

## Project 3 – Compliance Audit System

| Table | Column | Type | Notes |
|---|---|---|---|
| audit_log | audit_id | INT | Primary key |
| audit_log | table_name | VARCHAR(50) | Table that changed |
| audit_log | record_id | INT | ID of the changed row |
| audit_log | action | ENUM | INSERT, UPDATE, DELETE |
| audit_log | old_benefit, new_benefit | DECIMAL(10,2) | Values before and after |
| audit_log | old_program_id, new_program_id | INT | Program before and after |
| audit_log | changed_by | VARCHAR(100) | Database user (CURRENT_USER) |
| audit_log | changed_at | TIMESTAMP | Set automatically |

All sample data is synthetic.
