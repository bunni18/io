# Compliance Audit System (MySQL)

## Objective
Make every change to a benefit record traceable: who changed it, what changed, and when. Builds on the Project 1 database.

## What It Does
- Adds foreign keys so enrollments must point to a real citizen and program
- `audit_log` table records each INSERT, UPDATE, and DELETE on `enrollments`, with old and new values, the database user, and a timestamp
- Triggers write the log automatically, so a change cannot skip the trail
- The log is **append-only**: triggers block any UPDATE or DELETE on `audit_log`
- A read-only `analyst_readonly` role applies least privilege

## Review Queries
- Full change history, newest first
- Benefit increases over 20%, flagged for supervisor review
- Change counts by user and action

## Test Results
Four test changes were made (1 insert, 2 updates, 1 delete). All four were logged. The 25% increase on record 1 was flagged. An attempt to delete a log row was rejected with `audit_log is append-only`.

## Files
- Script: [`SQL/audit-trail.sql`](../../SQL/audit-trail.sql) (run after the Project 1 schema and inserts)
- Output: [`results.txt`](results.txt)

All names and figures are synthetic.
