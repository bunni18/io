# Workforce Outcomes Reporting (MySQL)

## Objective
Measure whether job training programs lead to completion, employment within 90 days, and higher wages, and what each job placement costs.

## Database
- MySQL 8.x (tested on MariaDB 10.11)
- 4 tables: `training_programs`, `participants`, `participation`, `employment_outcomes`
- Foreign keys, `UNIQUE`, `CHECK`, and `ENUM` constraints keep the data consistent

## Business Questions Answered
- What percent of participants complete each program?
- What percent of completers are employed at 90 days, and how much did their hourly wage rise?
- What is the cost per job placement for each program?

## SQL Techniques Used
- Multi-table JOINs and LEFT JOIN
- Common table expressions (`WITH`)
- Conditional aggregation (`SUM(status = 'Completed')`, `CASE`)
- `NULLIF` to prevent divide-by-zero
- Rounding for report-ready percentages

## Key Findings (sample data)
- Cybersecurity Analyst had the lowest completion rate (66.7%) but placed 100% of completers, with the largest wage gain (+$11.25/hour).
- Medical Billing had the lowest cost per placement ($5,600).
- Cybersecurity Analyst costs the most per placement ($10,800) because of its higher seat price.

## Files
- Query script: [`SQL/workforce-outcomes.sql`](../../SQL/workforce-outcomes.sql)
- Output: [`results.txt`](results.txt)

All names and figures are synthetic.
