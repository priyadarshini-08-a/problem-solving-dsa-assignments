IF DB_ID(N'InsuranceRenewalsDB') IS NULL
    CREATE DATABASE InsuranceRenewalsDB;
GO

USE InsuranceRenewalsDB;
GO

IF OBJECT_ID(N'dbo.RenewalAudit', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers (
        customer_id INT PRIMARY KEY,
        full_name NVARCHAR(120) NOT NULL,
        pan_masked NVARCHAR(20) NOT NULL,
        email NVARCHAR(120) NOT NULL
    );

    CREATE TABLE dbo.Policies (
        policy_id INT PRIMARY KEY,
        customer_id INT NOT NULL REFERENCES dbo.Customers(customer_id),
        agent_id INT NOT NULL,
        policy_status NVARCHAR(20) NOT NULL CHECK (policy_status IN (N'ACTIVE', N'LAPSED', N'CANCELLED')),
        base_premium DECIMAL(12, 2) NOT NULL,
        claim_free_years INT NOT NULL DEFAULT 0,
        has_pending_claim BIT NOT NULL DEFAULT 0,
        due_date DATE NOT NULL
    );

    CREATE TABLE dbo.RenewalAudit (
        audit_id INT IDENTITY(1,1) PRIMARY KEY,
        policy_id INT NOT NULL REFERENCES dbo.Policies(policy_id),
        action_type NVARCHAR(30) NOT NULL,
        new_premium DECIMAL(12, 2) NULL,
        notes NVARCHAR(200) NOT NULL,
        logged_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Customers)
BEGIN
    INSERT INTO dbo.Customers VALUES
        (1, N'Neha Kulkarni', N'XXXXX1234F', N'neha@example.com'),
        (2, N'Tarun Joshi',   N'XXXXX9876K', N'tarun@example.com'),
        (3, N'Rekha Menon',   N'XXXXX4455L', N'rekha@example.com');

    INSERT INTO dbo.Policies VALUES
        (201, 1, 50, N'ACTIVE', 24000.00, 3, 0, DATEADD(DAY, 15, CAST(GETDATE() AS DATE))),
        (202, 2, 50, N'ACTIVE', 18000.00, 1, 1, DATEADD(DAY, 10, CAST(GETDATE() AS DATE))),
        (203, 3, 51, N'ACTIVE', 15000.00, 0, 0, DATEADD(DAY, -40, CAST(GETDATE() AS DATE)));
END;
GO