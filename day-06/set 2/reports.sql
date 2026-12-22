-- ============================================================================
-- Policy Administration Management Reports (SQL Server 2025)
-- Tables: customers, policies, premiums, claims
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Schema & Sample Seed Data
-- ----------------------------------------------------------------------------
CREATE TABLE dbo.customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    dob         DATE NOT NULL,
    city        VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.policies (
    policy_id     INT PRIMARY KEY,
    policy_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id   INT NOT NULL REFERENCES dbo.customers(customer_id),
    product_name  VARCHAR(50) NOT NULL,
    agent_name    VARCHAR(50) NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    status        VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.premiums (
    premium_id   INT PRIMARY KEY,
    policy_id    INT NOT NULL REFERENCES dbo.policies(policy_id),
    amount       DECIMAL(12, 2) NOT NULL,
    payment_date DATE NOT NULL
);

CREATE TABLE dbo.claims (
    claim_id        INT PRIMARY KEY,
    policy_id       INT NOT NULL REFERENCES dbo.policies(policy_id),
    claim_amount    DECIMAL(12, 2) NOT NULL,
    claim_status    VARCHAR(20) NOT NULL,
    filed_date      DATE NOT NULL,
    settlement_date DATE NULL
);

INSERT INTO dbo.customers (customer_id, full_name, dob, city) VALUES
(1, 'Asha Nair',   '1998-05-12', 'Chennai'),
(2, 'Rohan Mehta', '1986-09-20', 'Bengaluru'),
(3, 'Priya Iyer',  '1974-02-14', 'Chennai'),
(4, 'Kabir Das',   '1960-11-03', 'Mumbai'),
(5, 'Meera Rao',   '1992-07-30', 'Delhi');

INSERT INTO dbo.policies (policy_id, policy_number, customer_id, product_name, agent_name, start_date, end_date, status) VALUES
(101, 'POL-2026-000101', 1, 'Motor',  'Agent A', '2026-01-10', '2027-01-09', 'ACTIVE'),
(102, 'POL-2026-000102', 1, 'Health', 'Agent B', '2026-03-01', '2027-02-28', 'ACTIVE'),
(103, 'POL-2026-000103', 2, 'Life',   'Agent A', '2026-02-15', '2027-02-14', 'ACTIVE'),
(104, 'POL-2026-000104', 2, 'Home',   'Agent C', '2025-12-28', '2026-12-27', 'ACTIVE'),
(105, 'POL-2026-000105', 3, 'Health', 'Agent D', '2026-01-20', '2027-01-19', 'ACTIVE'),
(106, 'POL-2026-000106', 4, 'Motor',  'Agent E', '2026-04-05', '2027-04-04', 'ACTIVE'),
(107, 'POL-2026-000107', 5, 'Travel', 'Agent F', '2026-06-01', '2027-05-31', 'ACTIVE');

INSERT INTO dbo.premiums (premium_id, policy_id, amount, payment_date) VALUES
(1, 101, 12000.00, '2026-01-10'),
(2, 102, 24000.00, '2026-03-01'),
(3, 103, 50000.00, '2026-02-15'),
(4, 104, 18000.00, '2025-12-28'),
(5, 105, 30000.00, '2026-01-20'),
(6, 106, 15000.00, '2026-04-05'),
(7, 107,  6000.00, '2026-06-01');

INSERT INTO dbo.claims (claim_id, policy_id, claim_amount, claim_status, filed_date, settlement_date) VALUES
(1, 101,  6000.00, 'SETTLED', '2026-05-01', '2026-05-11'),
(2, 102, 12000.00, 'SETTLED', '2026-07-10', '2026-07-25'),
(3, 105, 15000.00, 'OPEN',    '2026-10-01', NULL),
(4, 106,  9000.00, 'SETTLED', '2026-08-12', '2026-08-20');

-- ============================================================================
-- Question 1: Eight Management Report Queries
-- ============================================================================

-- Q1.1: Policies expiring in the next 30 days (reference date: 2026-12-22)
SELECT
    p.policy_id,
    p.policy_number,
    p.product_name,
    p.end_date,
    DATEDIFF(DAY, CAST('2026-12-22' AS DATE), p.end_date) AS days_to_expiry
FROM dbo.policies AS p
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN CAST('2026-12-22' AS DATE)
                     AND DATEADD(DAY, 30, CAST('2026-12-22' AS DATE))
ORDER BY p.end_date ASC;

-- Q1.2: Premium collected per product
SELECT
    p.product_name,
    COUNT(pr.premium_id) AS payment_count,
    ROUND(SUM(pr.amount), 2) AS total_premium
FROM dbo.policies AS p
INNER JOIN dbo.premiums AS pr ON pr.policy_id = p.policy_id
GROUP BY p.product_name
ORDER BY total_premium DESC;

-- Q1.3: Customers with more than one active policy
SELECT
    c.customer_id,
    c.full_name,
    COUNT(p.policy_id) AS active_policy_count
FROM dbo.customers AS c
INNER JOIN dbo.policies AS p ON p.customer_id = c.customer_id
WHERE p.status = 'ACTIVE'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(p.policy_id) > 1
ORDER BY active_policy_count DESC;

-- Q1.4: Claim ratio per product (Total Claims / Total Premium)
WITH prod_premium AS (
    SELECT p.product_name, SUM(pr.amount) AS total_premium
    FROM dbo.policies AS p
    INNER JOIN dbo.premiums AS pr ON pr.policy_id = p.policy_id
    GROUP BY p.product_name
),
prod_claims AS (
    SELECT p.product_name, SUM(cl.claim_amount) AS total_claims
    FROM dbo.policies AS p
    LEFT JOIN dbo.claims AS cl ON cl.policy_id = p.policy_id
    GROUP BY p.product_name
)
SELECT
    pp.product_name,
    ROUND(COALESCE(pc.total_claims, 0), 2) AS total_claims,
    ROUND(pp.total_premium, 2) AS total_premium,
    ROUND(COALESCE(pc.total_claims, 0) * 100.0 / NULLIF(pp.total_premium, 0), 2) AS claim_ratio_pct
FROM prod_premium AS pp
LEFT JOIN prod_claims AS pc ON pc.product_name = pp.product_name
ORDER BY claim_ratio_pct DESC;

-- Q1.5: Policies without claims
SELECT
    p.policy_id,
    p.policy_number,
    p.product_name,
    p.status
FROM dbo.policies AS p
LEFT JOIN dbo.claims AS cl ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

-- Q1.6: Average premium by customer age band
WITH customer_ages AS (
    SELECT
        c.customer_id,
        DATEDIFF(YEAR, c.dob, CAST('2026-12-22' AS DATE)) AS age_years,
        pr.amount
    FROM dbo.customers AS c
    INNER JOIN dbo.policies AS p  ON p.customer_id = c.customer_id
    INNER JOIN dbo.premiums AS pr ON pr.policy_id = p.policy_id
)
SELECT
    CASE
        WHEN age_years < 30 THEN 'Under 30'
        WHEN age_years BETWEEN 30 AND 44 THEN '30-44'
        WHEN age_years BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END AS age_band,
    COUNT(*) AS policy_count,
    ROUND(AVG(amount), 2) AS avg_premium
FROM customer_ages
GROUP BY
    CASE
        WHEN age_years < 30 THEN 'Under 30'
        WHEN age_years BETWEEN 30 AND 44 THEN '30-44'
        WHEN age_years BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END
ORDER BY age_band;

-- Q1.7: Monthly new policies
SELECT
    FORMAT(p.start_date, 'yyyy-MM') AS start_month,
    COUNT(p.policy_id) AS new_policies_count
FROM dbo.policies AS p
GROUP BY FORMAT(p.start_date, 'yyyy-MM')
ORDER BY start_month ASC;

-- Q1.8: Top 5 agents by premium
SELECT TOP (5)
    p.agent_name,
    COUNT(DISTINCT p.policy_id) AS policies_sold,
    ROUND(SUM(pr.amount), 2) AS total_premium
FROM dbo.policies AS p
INNER JOIN dbo.premiums AS pr ON pr.policy_id = p.policy_id
GROUP BY p.agent_name
ORDER BY total_premium DESC;

-- ============================================================================
-- Question 2: DATEADD, DATEDIFF, CASE & String Functions
-- Policy age bands and masked policy numbers
-- ============================================================================
SELECT
    p.policy_id,
    CONCAT('XXXX-XXXX-', RIGHT(p.policy_number, 4)) AS masked_policy_number,
    UPPER(p.product_name) AS product_upper,
    DATEDIFF(DAY, p.start_date, CAST('2026-12-22' AS DATE)) AS policy_age_days,
    DATEADD(DAY, 30, p.end_date) AS grace_period_end,
    CASE
        WHEN DATEDIFF(DAY, p.start_date, CAST('2026-12-22' AS DATE)) < 180 THEN 'New (< 6 months)'
        WHEN DATEDIFF(DAY, p.start_date, CAST('2026-12-22' AS DATE)) < 365 THEN 'Established (6-12 months)'
        ELSE 'Seasoned (1+ year)'
    END AS policy_age_band
FROM dbo.policies AS p
ORDER BY p.policy_id;
