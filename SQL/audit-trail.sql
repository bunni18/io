-- ============================================================
-- Project 3: Compliance Audit System (MySQL 8.x)
-- Adds an audit trail to Project 1's enrollments table so every
-- change to a benefit record is logged: who, what, when, old and new values.
-- Run after project1_schema.sql and project-1-inserts.sql.
-- ============================================================

-- ---------- Integrity: link enrollments to citizens and programs ----------
ALTER TABLE enrollments
  ADD CONSTRAINT fk_enroll_citizen FOREIGN KEY (citizen_id) REFERENCES citizens(citizen_id),
  ADD CONSTRAINT fk_enroll_program FOREIGN KEY (program_id) REFERENCES programs(program_id);

-- ---------- Audit log table ----------
CREATE TABLE audit_log (
  audit_id        INT AUTO_INCREMENT PRIMARY KEY,
  table_name      VARCHAR(50)  NOT NULL,
  record_id       INT          NOT NULL,
  action          ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  old_benefit     DECIMAL(10,2) NULL,
  new_benefit     DECIMAL(10,2) NULL,
  old_program_id  INT NULL,
  new_program_id  INT NULL,
  changed_by      VARCHAR(100) NOT NULL,
  changed_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------- Triggers: write a log row on every change ----------
DELIMITER //

CREATE TRIGGER trg_enroll_insert
AFTER INSERT ON enrollments FOR EACH ROW
BEGIN
  INSERT INTO audit_log (table_name, record_id, action, new_benefit, new_program_id, changed_by)
  VALUES ('enrollments', NEW.enrollment_id, 'INSERT', NEW.benefit_amount, NEW.program_id, CURRENT_USER());
END//

CREATE TRIGGER trg_enroll_update
AFTER UPDATE ON enrollments FOR EACH ROW
BEGIN
  INSERT INTO audit_log (table_name, record_id, action, old_benefit, new_benefit,
                         old_program_id, new_program_id, changed_by)
  VALUES ('enrollments', NEW.enrollment_id, 'UPDATE', OLD.benefit_amount, NEW.benefit_amount,
          OLD.program_id, NEW.program_id, CURRENT_USER());
END//

CREATE TRIGGER trg_enroll_delete
AFTER DELETE ON enrollments FOR EACH ROW
BEGIN
  INSERT INTO audit_log (table_name, record_id, action, old_benefit, old_program_id, changed_by)
  VALUES ('enrollments', OLD.enrollment_id, 'DELETE', OLD.benefit_amount, OLD.program_id, CURRENT_USER());
END//

-- Block edits to the log itself so the trail cannot be altered
CREATE TRIGGER trg_audit_no_update
BEFORE UPDATE ON audit_log FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'audit_log is append-only';
END//

CREATE TRIGGER trg_audit_no_delete
BEFORE DELETE ON audit_log FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'audit_log is append-only';
END//

DELIMITER ;

-- ---------- Test activity ----------
INSERT INTO enrollments (citizen_id, program_id, benefit_amount, enrollment_date)
VALUES (1, 2, 300.00, '2024-03-01');                              -- new enrollment

UPDATE enrollments SET benefit_amount = 1500.00 WHERE enrollment_id = 1;  -- +25% raise
UPDATE enrollments SET benefit_amount = 475.00  WHERE enrollment_id = 2;  -- small change
DELETE FROM enrollments WHERE enrollment_id = 5;                          -- removal

-- ---------- Review 1: full trail, newest first ----------
SELECT audit_id, action, record_id, old_benefit, new_benefit, changed_by, changed_at
FROM audit_log
ORDER BY audit_id DESC;

-- ---------- Review 2: benefit increases over 20% (flag for supervisor review) ----------
SELECT
  record_id,
  old_benefit,
  new_benefit,
  ROUND(100 * (new_benefit - old_benefit) / old_benefit, 1) AS pct_change,
  changed_by,
  changed_at
FROM audit_log
WHERE action = 'UPDATE'
  AND new_benefit > old_benefit * 1.20;

-- ---------- Review 3: activity count by user and action ----------
SELECT changed_by, action, COUNT(*) AS changes
FROM audit_log
GROUP BY changed_by, action
ORDER BY changed_by, action;

-- ---------- Least privilege: read-only role for analysts ----------
-- Analysts can read data and the log but cannot change records.
CREATE ROLE IF NOT EXISTS analyst_readonly;
GRANT SELECT ON enrollments TO analyst_readonly;
GRANT SELECT ON programs    TO analyst_readonly;
GRANT SELECT ON audit_log   TO analyst_readonly;
-- Example: GRANT analyst_readonly TO 'jdoe'@'%';
