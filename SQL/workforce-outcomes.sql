-- ============================================================
-- Project 2: Workforce Outcomes Reporting (MySQL 8.x)
-- Question: Which training programs lead to completion,
-- employment within 90 days, and higher wages?
-- All names and figures are synthetic sample data.
-- ============================================================

-- ---------- Schema ----------
CREATE TABLE training_programs (
  program_id      INT AUTO_INCREMENT PRIMARY KEY,
  program_name    VARCHAR(100) NOT NULL UNIQUE,
  provider        VARCHAR(100) NOT NULL,
  cost_per_seat   DECIMAL(10,2) NOT NULL CHECK (cost_per_seat >= 0)
);

CREATE TABLE participants (
  participant_id  INT AUTO_INCREMENT PRIMARY KEY,
  first_name      VARCHAR(50) NOT NULL,
  last_name       VARCHAR(50) NOT NULL,
  county          VARCHAR(50) NOT NULL
);

CREATE TABLE participation (
  participation_id INT AUTO_INCREMENT PRIMARY KEY,
  participant_id   INT NOT NULL,
  program_id       INT NOT NULL,
  start_date       DATE NOT NULL,
  end_date         DATE NULL,
  status           ENUM('Completed','Withdrawn','Active') NOT NULL,
  FOREIGN KEY (participant_id) REFERENCES participants(participant_id),
  FOREIGN KEY (program_id)     REFERENCES training_programs(program_id)
);

CREATE TABLE employment_outcomes (
  outcome_id         INT AUTO_INCREMENT PRIMARY KEY,
  participation_id   INT NOT NULL UNIQUE,
  wage_before        DECIMAL(6,2) NULL,      -- hourly wage before training
  employed_90_days   BOOLEAN NOT NULL,
  wage_after         DECIMAL(6,2) NULL,      -- hourly wage at 90 days
  FOREIGN KEY (participation_id) REFERENCES participation(participation_id)
);

-- ---------- Sample data ----------
INSERT INTO training_programs (program_name, provider, cost_per_seat) VALUES
('IT Support Fundamentals', 'Baltimore Tech Center', 3200.00),
('Cybersecurity Analyst',   'Baltimore Tech Center', 5400.00),
('Medical Billing',         'Harbor Career Institute', 2800.00);

INSERT INTO participants (first_name, last_name, county) VALUES
('Jordan','Reed','Baltimore City'),   ('Aisha','Grant','Baltimore County'),
('Marcus','Hill','Baltimore City'),   ('Lena','Ortiz','Anne Arundel'),
('Devon','Price','Baltimore City'),   ('Keisha','Moore','Howard'),
('Tyler','Nguyen','Baltimore County'),('Renee','Carter','Baltimore City'),
('Andre','Lewis','Baltimore City'),   ('Sofia','Diaz','Anne Arundel'),
('Brian','Young','Baltimore County'), ('Nia','Walker','Baltimore City');

INSERT INTO participation (participant_id, program_id, start_date, end_date, status) VALUES
(1, 1, '2025-01-06', '2025-03-28', 'Completed'),
(2, 1, '2025-01-06', '2025-03-28', 'Completed'),
(3, 1, '2025-01-06', '2025-02-14', 'Withdrawn'),
(4, 1, '2025-04-07', '2025-06-27', 'Completed'),
(5, 2, '2025-01-13', '2025-05-30', 'Completed'),
(6, 2, '2025-01-13', '2025-05-30', 'Completed'),
(7, 2, '2025-01-13', '2025-03-07', 'Withdrawn'),
(8, 2, '2025-06-02', NULL,         'Active'),
(9, 3, '2025-02-03', '2025-04-25', 'Completed'),
(10,3, '2025-02-03', '2025-04-25', 'Completed'),
(11,3, '2025-02-03', '2025-04-25', 'Completed'),
(12,3, '2025-05-05', '2025-06-13', 'Withdrawn');

-- Outcomes are recorded only for people who completed
INSERT INTO employment_outcomes (participation_id, wage_before, employed_90_days, wage_after) VALUES
(1,  15.50, TRUE,  21.00),
(2,  14.00, TRUE,  19.75),
(4,  16.25, FALSE, NULL),
(5,  17.00, TRUE,  28.50),
(6,  15.00, TRUE,  26.00),
(9,  13.50, TRUE,  18.25),
(10, 14.25, FALSE, NULL),
(11, 15.00, TRUE,  19.00);

-- ---------- Report 1: Completion rate by program ----------
-- Active participants are left out because they have not finished yet.
SELECT
  tp.program_name,
  COUNT(*)                                              AS finished_or_left,
  SUM(p.status = 'Completed')                           AS completed,
  ROUND(100 * SUM(p.status = 'Completed') / COUNT(*), 1) AS completion_rate_pct
FROM participation p
JOIN training_programs tp ON tp.program_id = p.program_id
WHERE p.status <> 'Active'
GROUP BY tp.program_name
ORDER BY completion_rate_pct DESC;

-- ---------- Report 2: Employment and wage gain at 90 days ----------
SELECT
  tp.program_name,
  COUNT(eo.outcome_id)                                         AS completers_tracked,
  ROUND(100 * AVG(eo.employed_90_days), 1)                     AS employed_90_day_pct,
  ROUND(AVG(CASE WHEN eo.employed_90_days
                 THEN eo.wage_after - eo.wage_before END), 2)  AS avg_hourly_wage_gain
FROM employment_outcomes eo
JOIN participation p      ON p.participation_id = eo.participation_id
JOIN training_programs tp ON tp.program_id = p.program_id
GROUP BY tp.program_name
ORDER BY employed_90_day_pct DESC;

-- ---------- Report 3: Cost per job placement ----------
-- Total seats paid (everyone who started) divided by people employed at 90 days.
WITH seats AS (
  SELECT program_id, COUNT(*) AS seats_paid
  FROM participation
  GROUP BY program_id
),
placements AS (
  SELECT p.program_id, SUM(eo.employed_90_days) AS placed
  FROM employment_outcomes eo
  JOIN participation p ON p.participation_id = eo.participation_id
  GROUP BY p.program_id
)
SELECT
  tp.program_name,
  s.seats_paid,
  pl.placed,
  tp.cost_per_seat * s.seats_paid                                AS total_cost,
  ROUND(tp.cost_per_seat * s.seats_paid / NULLIF(pl.placed, 0), 2) AS cost_per_placement
FROM training_programs tp
JOIN seats s       ON s.program_id  = tp.program_id
LEFT JOIN placements pl ON pl.program_id = tp.program_id
ORDER BY cost_per_placement;
