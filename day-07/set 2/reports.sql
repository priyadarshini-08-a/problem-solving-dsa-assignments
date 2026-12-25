-- ============================================================
-- Day 7 - Set 2: Bank Loan Portfolio (SQL Server 2025)
-- ============================================================
IF DB_ID(N'BankLoanDB') IS NULL
    CREATE DATABASE BankLoanDB;
GO

USE BankLoanDB;
GO

IF OBJECT_ID(N'dbo.Repayments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Branches (
        branch_id INT PRIMARY KEY,
        branch_name NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Customers (
        customer_id INT PRIMARY KEY,
        customer_name NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Loans (
        loan_id INT PRIMARY KEY,
        customer_id INT NOT NULL REFERENCES dbo.Customers(customer_id),
        branch_id INT NOT NULL REFERENCES dbo.Branches(branch_id),
        guarantor_id INT NULL REFERENCES dbo.Customers(customer_id),
        principal_amount DECIMAL(12, 2) NOT NULL,
        overdue_instalments INT NOT NULL DEFAULT 0
    );

    CREATE TABLE dbo.Repayments (
        repayment_id INT PRIMARY KEY,
        loan_id INT NOT NULL REFERENCES dbo.Loans(loan_id),
        amount DECIMAL(12, 2) NOT NULL,
        repayment_date DATE NOT NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Branches)
BEGIN
    INSERT INTO dbo.Branches VALUES
        (1, N'Chennai Main'),
        (2, N'Bengaluru Central'),
        (3, N'Empty Branch'); -- Tests LEFT JOIN (branches with no loans)

    INSERT INTO dbo.Customers VALUES
        (1, N'Arjun Rao'),
        (2, N'Divya Nair'),
        (3, N'Suresh Menon'),
        (4, N'Kavita Iyer');

    INSERT INTO dbo.Loans VALUES
        (1001, 1, 1, 2, 850000.00, 4), -- Overdue > 3 instalments; guarantor is borrower 2
        (1002, 2, 1, 1, 400000.00, 1), -- Guarantor is borrower 1 (self-join test)
        (1003, 1, 2, NULL, 600000.00, 0), -- Customer 1 has loans in 2 branches
        (1004, 3, 2, 4, 250000.00, 5), -- Overdue > 3 instalments
        (1005, 4, 1, NULL, 300000.00, 0); -- No repayments yet

    INSERT INTO dbo.Repayments VALUES
        (1, 1001, 50000.00, '2026-09-10'), -- Older than 60 days from 2026-12-25
        (2, 1002, 30000.00, '2026-12-10'),
        (3, 1003, 40000.00, '2026-12-15'),
        (4, 1004, 15000.00, '2026-08-01');
END;
GO
-- Task 1: 10 business questions

-- Q1: Loans overdue by more than 3 instalments
SELECT l.loan_id, c.customer_name, l.overdue_instalments
FROM Loans l
INNER JOIN Customers c ON l.customer_id = c.customer_id
WHERE l.overdue_instalments > 3;

-- Q2: Customers with loans in more than one branch
SELECT l.customer_id, c.customer_name, COUNT(DISTINCT l.branch_id) AS branch_count
FROM Loans l
INNER JOIN Customers c ON l.customer_id = c.customer_id
GROUP BY l.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3 (SELF JOIN): Guarantors who are also borrowers
SELECT DISTINCT g.guarantor_id AS guarantor_borrower_id, c.customer_name
FROM Loans g
INNER JOIN Loans b ON g.guarantor_id = b.customer_id
INNER JOIN Customers c ON g.guarantor_id = c.customer_id
WHERE g.guarantor_id IS NOT NULL;

-- Q4 (LEFT JOIN): Branches with no loans
SELECT b.branch_id, b.branch_name
FROM Branches b
LEFT JOIN Loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5 (INNER): Total repayments collected per loan
SELECT l.loan_id, SUM(r.amount) AS total_repaid
FROM Loans l
INNER JOIN Repayments r ON l.loan_id = r.loan_id
GROUP BY l.loan_id;

-- Q6 (LEFT): Active loans with zero repayments so far
SELECT l.loan_id, l.customer_id, l.principal_amount
FROM Loans l
LEFT JOIN Repayments r ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;

-- Q7 (INNER): Branch-wise total loan exposure
SELECT b.branch_name, SUM(l.principal_amount) AS total_exposure
FROM Branches b
INNER JOIN Loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_name;

-- Q8 (FULL OUTER): Audit customers vs loans
SELECT c.customer_id, c.customer_name, l.loan_id
FROM Customers c
FULL OUTER JOIN Loans l ON c.customer_id = l.customer_id;

-- Q9 (INNER): Loans with borrower and guarantor names
SELECT l.loan_id, bc.customer_name AS borrower, gc.customer_name AS guarantor
FROM Loans l
INNER JOIN Customers bc ON l.customer_id = bc.customer_id
LEFT JOIN Customers gc ON l.guarantor_id = gc.customer_id;

-- Q10 (INNER): Customers with loans exceeding 500,000
SELECT DISTINCT c.customer_id, c.customer_name
FROM Customers c
INNER JOIN Loans l ON c.customer_id = l.customer_id
WHERE l.principal_amount > 500000;

-- Task 2: Correlated vs Uncorrelated subquery – exposure above branch average
-- Correlated: compares each customer against THEIR branch's average loan
SELECT l.customer_id, l.branch_id, SUM(l.principal_amount) AS customer_exposure
FROM Loans l
GROUP BY l.customer_id, l.branch_id
HAVING SUM(l.principal_amount) > (
    SELECT AVG(l2.principal_amount)
    FROM Loans l2
    WHERE l2.branch_id = l.branch_id
);

-- Uncorrelated: compares against the bank-wide average loan
SELECT l.customer_id, SUM(l.principal_amount) AS customer_exposure
FROM Loans l
GROUP BY l.customer_id
HAVING SUM(l.principal_amount) > (SELECT AVG(principal_amount) FROM Loans);

-- Task 3: EXISTS and NOT EXISTS – customers with a loan but no repayment in last 60 days
SELECT c.customer_id, c.customer_name
FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Loans l WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    INNER JOIN Repayments r ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
      AND r.repayment_date >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE))
);

-- Task 4: Nested subquery – branches whose highest loan > bank-wide average of branch maximums
SELECT l.branch_id, MAX(l.principal_amount) AS max_loan
FROM Loans l
GROUP BY l.branch_id
HAVING MAX(l.principal_amount) > (
    SELECT AVG(branch_max)
    FROM (
        SELECT branch_id, MAX(principal_amount) AS branch_max
        FROM Loans
        GROUP BY branch_id
    ) bm
);