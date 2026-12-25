IF DB_ID(N'BankTransferDB') IS NULL
    CREATE DATABASE BankTransferDB;
GO

USE BankTransferDB;
GO

IF OBJECT_ID(N'dbo.AccountTransactions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Accounts (
        account_id INT PRIMARY KEY,
        account_holder NVARCHAR(100) NOT NULL,
        status NVARCHAR(20) NOT NULL CHECK (status IN (N'ACTIVE', N'FROZEN', N'CLOSED')),
        balance DECIMAL(14, 2) NOT NULL CHECK (balance >= 0)
    );

    CREATE TABLE dbo.AccountTransactions (
        txn_id INT IDENTITY(1,1) PRIMARY KEY,
        account_id INT NOT NULL REFERENCES dbo.Accounts(account_id),
        txn_type NVARCHAR(20) NOT NULL, -- DEBIT, CREDIT, FEE
        amount DECIMAL(14, 2) NOT NULL,
        balance_after DECIMAL(14, 2) NOT NULL,
        txn_date DATE NOT NULL,
        note NVARCHAR(200) NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Accounts)
BEGIN
    INSERT INTO dbo.Accounts (account_id, account_holder, status, balance) VALUES
        (101, N'Meera Nair',   N'ACTIVE', 100000.00),
        (102, N'Rohan Verma',  N'ACTIVE',  25000.00),
        (103, N'Frozen Vault', N'FROZEN', 50000.00);

    INSERT INTO dbo.AccountTransactions (account_id, txn_type, amount, balance_after, txn_date, note) VALUES
        (101, N'CREDIT',  120000.00, 120000.00, '2026-11-05', N'Salary'),
        (101, N'DEBIT',    20000.00, 100000.00, '2026-11-18', N'Rent'),
        (101, N'CREDIT',   15000.00, 115000.00, '2026-12-03', N'Refund'),
        (101, N'DEBIT',    15000.00, 100000.00, '2026-12-15', N'Utility');
END;
GO