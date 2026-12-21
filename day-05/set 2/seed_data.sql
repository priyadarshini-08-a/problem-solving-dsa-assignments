USE BankBranchDB;
GO

-- ==========================================================
-- TASK 3: DROP vs TRUNCATE vs DELETE (Identity & Rollback)
-- ==========================================================

CREATE TABLE AuditTest (
    TestID INT IDENTITY(1,1) PRIMARY KEY,
    Note VARCHAR(50)
);

INSERT INTO AuditTest (Note) VALUES ('Row 1'), ('Row 2'), ('Row 3');

-- 1. DELETE: Removes rows one by one, logs each deletion, supports ROLLBACK, and DOES NOT reset IDENTITY.
BEGIN TRANSACTION;
    DELETE FROM AuditTest WHERE TestID = 3;
    SELECT * FROM AuditTest; -- Shows 2 rows
ROLLBACK TRANSACTION;
SELECT * FROM AuditTest; -- All 3 rows restored

DELETE FROM AuditTest;
INSERT INTO AuditTest (Note) VALUES ('After Delete');
SELECT * FROM AuditTest; -- TestID is 4 (Identity preserved)

-- 2. TRUNCATE: Deallocates data pages, supports ROLLBACK inside a transaction in SQL Server, and RESETS IDENTITY to seed (1).
BEGIN TRANSACTION;
    TRUNCATE TABLE AuditTest;
ROLLBACK TRANSACTION;
SELECT * FROM AuditTest; -- Row 4 restored

TRUNCATE TABLE AuditTest;
INSERT INTO AuditTest (Note) VALUES ('After Truncate');
SELECT * FROM AuditTest; -- TestID is 1 (Identity reset)

-- 3. DROP: Removes table structure, data, and metadata completely; supports ROLLBACK in SQL Server if inside an explicit transaction.
DROP TABLE AuditTest;
GO

-- ==========================================================
-- TASK 4A: INSERT SAMPLE RECORDS
-- ==========================================================

INSERT INTO Branches (BranchCode, BranchName, City) VALUES
('BR-CHN-01', 'Anna Nagar Branch', 'Chennai'),
('BR-BLR-02', 'Indiranagar Branch', 'Bengaluru'),
('BR-MUM-03', 'Bandra West Branch', 'Mumbai');

INSERT INTO RelationshipManagers (RMName, RMPhone, BranchID) VALUES
('Vikram Nair', '9840011101', 1),
('Sneha Kulkarni', '9840011102', 2),
('Rohan Mehta', '9840011103', 3);

INSERT INTO Customers (FullName, Email, Phone, StreetAddress, City, PinCode) VALUES
('Arjun Krishnan', 'arjun.k@example.com', '9840123451', '12 2nd Avenue, Anna Nagar', 'Chennai', '600040'),
('Meera Sundaram', 'meera.s@example.com', '9840123452', '45 100ft Road, Indiranagar', 'Bengaluru', '560038'),
('Kabir Sharma', 'kabir.s@example.com', '9840123453', '88 Linking Road, Bandra', 'Mumbai', '400050'),
('Divya Menon', 'divya.m@example.com', '9840123454', '19 Besant Nagar', 'Chennai', '600090'),
('Siddharth Rao', 'sid.rao@example.com', '9840123455', '77 Koramangala 4th Block', 'Bengaluru', '560034');

INSERT INTO Accounts (AccountNumber, CustomerID, BranchID, RM_ID, AccountType, Balance, OpenedDate, Status) VALUES
('ACC100001', 1000, 1, 100, 'Savings', 125000.00, '2026-10-15', 'Active'),
('ACC100002', 1001, 2, 101, 'Current', 450000.00, '2026-11-05', 'Active'),
('ACC100003', 1002, 3, 102, 'Savings', 35000.00,  '2026-11-20', 'Active'),
('ACC100004', 1003, 1, 100, 'Salary',  82000.00,  '2026-12-01', 'Active'),
('ACC100005', 1004, 2, 101, 'Savings', 15000.00,  '2026-06-10', 'Dormant');

INSERT INTO Transactions (AccountID, TransactionText, Amount) VALUES
(5000, 'UPI Credit - Salary Transfer', 75000.00),
(5001, 'NEFT Outward - Vendor Payment', -120000.00),
(5002, 'ATM Withdrawal - Bandra', -5000.00);

-- ==========================================================
-- TASK 4B: UPDATE, DELETE & COMPLEX WHERE QUERY
-- ==========================================================

-- Update balance after a deposit
UPDATE Accounts
SET Balance = Balance + 25000.00
WHERE AccountNumber = 'ACC100001';

-- Delete a dormant account with low balance
DELETE FROM Accounts
WHERE Status = 'Dormant' AND Balance < 20000.00;

-- Retrieve accounts opened in the last quarter (Oct 1, 2026 - Dec 31, 2026) with Balance > 50,000
SELECT 
    a.AccountNumber,
    c.FullName,
    a.AccountType,
    a.Balance,
    a.OpenedDate,
    b.BranchName
FROM Accounts a
JOIN Customers c ON a.CustomerID = c.CustomerID
JOIN Branches b ON a.BranchID = b.BranchID
WHERE (a.OpenedDate BETWEEN '2026-10-01' AND '2026-12-31')
  AND a.AccountType IN ('Savings', 'Current', 'Salary')
  AND (a.Balance > 50000.00 OR a.AccountType = 'Current')
  AND a.Status = 'Active';
GO
