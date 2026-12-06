# Public Services Data Analysis (MySQL)

## Objective
Provide accurate summary reporting on participation and benefit distribution
across public assistance programs.

## Database
- MySQL 8.x (Avien Console)
- 3 normalized tables: citizens, programs, enrollments

## Business Questions Answered
- How many participants are enrolled per program?
- What is the average benefit amount per program?
- What is the total benefit distribution?

## SQL Techniques Used
- JOINs
- Aggregation (COUNT, AVG, SUM)
- FLOOR for government-style rounding
- Grouped reporting

## Validation
Queries were executed in a live MySQL environment.
Screenshots included for verification.

## Outcome
Produces clear, auditable metrics that support funding and program evaluation decisions.


## Results

| program_name | total_enrolled | avg_benefit_amount | total_benefits |
|---|---|---|---|
| Food Assistance | 1 | 450 | 450.00 |
| Housing Assistance | 1 | 1200 | 1200.00 |
| Workforce Training | 2 | 850 | 1700.00 |

## Files
- [`SQL/project1_schema.sql`](../../SQL/project1_schema.sql), [`SQL/project-1-inserts.sql`](../../SQL/project-1-inserts.sql), [`SQL/project1-summary-query.sql`](../../SQL/project1-summary-query.sql)
- Foreign keys and an audit trail are added to this database in [Project 3](../project-3-audit-system/).
