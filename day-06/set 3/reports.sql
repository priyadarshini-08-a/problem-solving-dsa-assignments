-- ============================================================================
-- Set 3 - Telecom Usage and Billing Reporting (SQL Server 2025)
-- Tables: plans, subscribers, call_records, invoices
-- Reference Date: 2026-12-22
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Schema & Sample Seed Data
-- ----------------------------------------------------------------------------
CREATE TABLE dbo.plans (
    plan_id        INT PRIMARY KEY,
    plan_name      VARCHAR(50) NOT NULL,
    monthly_fee    DECIMAL(10, 2) NOT NULL,
    data_limit_gb  DECIMAL(8, 2) NOT NULL
);

CREATE TABLE dbo.subscribers (
    subscriber_id INT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    circle        VARCHAR(50) NOT NULL,
    plan_id       INT NOT NULL REFERENCES dbo.plans(plan_id),
    joined_date   DATE NOT NULL
);

CREATE TABLE dbo.call_records (
    record_id     INT PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    call_date     DATE NOT NULL,
    call_minutes  DECIMAL(10, 2) NULL,
    data_used_gb  DECIMAL(10, 2) NULL
);

CREATE TABLE dbo.invoices (
    invoice_id    INT PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    billing_month DATE NOT NULL,
    due_date      DATE NOT NULL,
    amount        DECIMAL(10, 2) NOT NULL,
    status        VARCHAR(20) NOT NULL
);

INSERT INTO dbo.plans (plan_id, plan_name, monthly_fee, data_limit_gb) VALUES
(1, 'Basic 299',     299.00,  20.00),
(2, 'Standard 499',  499.00,  50.00),
(3, 'Unlimited 799', 799.00, 100.00);

INSERT INTO dbo.subscribers (subscriber_id, full_name, circle, plan_id, joined_date) VALUES
(1,  'Asha Nair',   'Tamil Nadu', 2, '2026-01-10'),
(2,  'Rohan Mehta', 'Karnataka',  3, '2026-02-15'),
(3,  'Priya Iyer',  'Tamil Nadu', 1, '2026-03-01'),
(4,  'Kabir Das',   'Maharashtra',2, '2026-04-12'),
(5,  'Meera Rao',   'Delhi',      1, '2026-05-20'),
(6,  'Vikram Sen',  'Karnataka',  2, '2026-06-11'),
(7,  'Neha Kapoor', 'Delhi',      3, '2026-07-05'),
(8,  'Arjun Roy',   'Maharashtra',1, '2026-08-19'),
(9,  'Divya Menon', 'Tamil Nadu', 3, '2026-09-02'),
(10, 'Suresh Babu', 'Karnataka',  1, '2026-10-01');

INSERT INTO dbo.call_records (record_id, subscriber_id, call_date, call_minutes, data_used_gb) VALUES
(1,  1, '2026-11-05', 320.00,  42.00),
(2,  1, '2026-11-18', 180.00,  15.00), -- Total 57 GB > 50 GB limit
(3,  2, '2026-11-10', 410.00,  85.00),
(4,  3, '2026-11-12', 150.00,  26.00), -- 26 GB > 20 GB limit
(5,  4, '2026-11-15', 220.00,  30.00),
(6,  6, '2026-11-20', 290.00,  55.00), -- 55 GB > 50 GB limit
(7,  7, '2026-11-22', 500.00, 110.00), -- 110 GB > 100 GB limit
(8,  8, '2026-11-25',  90.00,  12.00),
(9,  9, '2026-11-28', 610.00,  72.00);
-- Note: Subscribers 5 (Meera Rao) and 10 (Suresh Babu) have NO usage rows.

INSERT INTO dbo.invoices (invoice_id, subscriber_id, billing_month, due_date, amount, status) VALUES
(1,  1, '2026-10-01', '2026-10-20', 499.00, 'PAID'),
(2,  1, '2026-11-01', '2026-11-20', 549.00, 'UNPAID'), -- 32 days overdue
(3,  2, '2026-10-01', '2026-10-20', 799.00, 'PAID'),
(4,  2, '2026-11-01', '2026-11-20', 799.00, 'PAID'),
(5,  3, '2026-11-01', '2026-11-20', 349.00, 'UNPAID'), -- 32 days overdue
(6,  4, '2026-11-01', '2026-12-10', 499.00, 'UNPAID'), -- 12 days overdue
(7,  5, '2026-11-01', '2026-12-25', 299.00, 'UNPAID'), -- Upcoming
(8,  6, '2026-11-01', '2026-11-20', 549.00, 'PAID'),
(9,  7, '2026-11-01', '2026-11-20', 899.00, 'PAID'),
(10, 8, '2026-11-01', '2026-11-20', 299.00, 'PAID'),
(11, 9, '2026-11-01', '2026-11-20', 799.00, 'PAID'),
(12,10, '2026-11-01', '2026-12-28', 299.00, 'UNPAID'); -- Upcoming

-- ============================================================================
-- Task 1: Eight Telecom Usage and Billing Queries
-- ============================================================================

-- Q1.1: Total call minutes per plan
SELECT
    p.plan_name,
    COALESCE(SUM(cr.call_minutes), 0) AS total_call_minutes
FROM dbo.plans AS p
LEFT JOIN dbo.subscribers AS s ON s.plan_id = p.plan_id
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY p.plan_name
ORDER BY total_call_minutes DESC;

-- Q1.2: Subscribers exceeding their data limit
SELECT
    s.subscriber_id,
    s.full_name,
    p.plan_name,
    p.data_limit_gb,
    SUM(cr.data_used_gb) AS total_data_used_gb
FROM dbo.subscribers AS s
INNER JOIN dbo.plans AS p ON p.plan_id = s.plan_id
INNER JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.full_name, p.plan_name, p.data_limit_gb
HAVING SUM(cr.data_used_gb) > p.data_limit_gb
ORDER BY total_data_used_gb DESC;

-- Q1.3: Month-wise revenue
SELECT
    FORMAT(i.billing_month, 'yyyy-MM') AS billing_month,
    COUNT(i.invoice_id) AS invoice_count,
    ROUND(SUM(i.amount), 2) AS total_revenue
FROM dbo.invoices AS i
GROUP BY FORMAT(i.billing_month, 'yyyy-MM')
ORDER BY billing_month;

-- Q1.4: Invoices overdue by more than 15 days (reference date: 2026-12-22)
SELECT
    i.invoice_id,
    s.full_name,
    i.due_date,
    i.amount,
    DATEDIFF(DAY, i.due_date, CAST('2026-12-22' AS DATE)) AS days_overdue
FROM dbo.invoices AS i
INNER JOIN dbo.subscribers AS s ON s.subscriber_id = i.subscriber_id
WHERE i.status = 'UNPAID'
  AND DATEDIFF(DAY, i.due_date, CAST('2026-12-22' AS DATE)) > 15
ORDER BY days_overdue DESC;

-- Q1.5: Subscribers with no usage
SELECT
    s.subscriber_id,
    s.full_name,
    s.circle,
    p.plan_name
FROM dbo.subscribers AS s
INNER JOIN dbo.plans AS p ON p.plan_id = s.plan_id
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
WHERE cr.record_id IS NULL
ORDER BY s.subscriber_id;

-- Q1.6: Average Revenue Per User (ARPU) by circle
SELECT
    s.circle,
    COUNT(DISTINCT s.subscriber_id) AS subscriber_count,
    ROUND(SUM(i.amount) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM dbo.subscribers AS s
INNER JOIN dbo.invoices AS i ON i.subscriber_id = s.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- Q1.7: Plan popularity
SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM dbo.plans AS p
LEFT JOIN dbo.subscribers AS s ON s.plan_id = p.plan_id
GROUP BY p.plan_name
ORDER BY subscriber_count DESC;

-- Q1.8: Top-10 data consumers
SELECT TOP (10)
    s.subscriber_id,
    s.full_name,
    s.circle,
    COALESCE(SUM(cr.data_used_gb), 0) AS total_data_gb
FROM dbo.subscribers AS s
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.full_name, s.circle
ORDER BY total_data_gb DESC;

-- ============================================================================
-- Task 2: String and Date Functions (Formatted Invoice Number & Due-Date Status)
-- ============================================================================
SELECT
    i.invoice_id,
    CONCAT('INV-', FORMAT(i.billing_month, 'yyyyMM'), '-', RIGHT(CONCAT('0000', i.invoice_id), 4)) AS formatted_invoice_no,
    i.due_date,
    i.status,
    CASE
        WHEN i.status = 'PAID' THEN 'PAID'
        WHEN DATEDIFF(DAY, i.due_date, CAST('2026-12-22' AS DATE)) > 0
            THEN CONCAT('OVERDUE (', DATEDIFF(DAY, i.due_date, CAST('2026-12-22' AS DATE)), ' days)')
        ELSE CONCAT('DUE IN ', DATEDIFF(DAY, CAST('2026-12-22' AS DATE), i.due_date), ' days')
    END AS due_date_status
FROM dbo.invoices AS i
ORDER BY i.invoice_id;

-- ============================================================================
-- Task 3: Demonstration of NULL Effect on SUM and AVG
-- ============================================================================
SELECT
    COUNT(*) AS total_subscribers,
    COUNT(cr.call_minutes) AS non_null_usage_rows,
    SUM(cr.call_minutes) AS sum_ignoring_null,
    ROUND(AVG(cr.call_minutes), 2) AS avg_ignoring_null,
    ROUND(AVG(COALESCE(cr.call_minutes, 0)), 2) AS avg_treating_null_as_zero
FROM dbo.subscribers AS s
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id;
