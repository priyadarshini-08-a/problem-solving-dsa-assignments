IF DB_ID(N'TelecomFollowUpDB') IS NULL
    CREATE DATABASE TelecomFollowUpDB;
GO

USE TelecomFollowUpDB;
GO

IF OBJECT_ID(N'dbo.NotificationLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Subscribers (
        subscriber_id INT PRIMARY KEY,
        msisdn NVARCHAR(20) NOT NULL UNIQUE,
        subscriber_type NVARCHAR(15) NOT NULL CHECK (subscriber_type IN (N'PREPAID', N'POSTPAID')),
        balance DECIMAL(10, 2) NOT NULL,
        validity_end_date DATE NOT NULL
    );

    CREATE TABLE dbo.RechargeHistory (
        recharge_id INT IDENTITY(1,1) PRIMARY KEY,
        subscriber_id INT NOT NULL REFERENCES dbo.Subscribers(subscriber_id),
        plan_code NVARCHAR(30) NOT NULL,
        amount DECIMAL(10, 2) NOT NULL,
        validity_days INT NOT NULL,
        recharged_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );

    CREATE TABLE dbo.NotificationLog (
        notif_id INT IDENTITY(1,1) PRIMARY KEY,
        subscriber_id INT NOT NULL REFERENCES dbo.Subscribers(subscriber_id),
        message NVARCHAR(200) NOT NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Subscribers)
BEGIN
    INSERT INTO dbo.Subscribers VALUES
        (1, N'9840011111', N'PREPAID',   28.00, DATEADD(DAY,  4, CAST(GETDATE() AS DATE))),
        (2, N'9840022222', N'PREPAID',  190.00, DATEADD(DAY, 22, CAST(GETDATE() AS DATE))),
        (3, N'9840033333', N'POSTPAID',  10.00, DATEADD(DAY, 30, CAST(GETDATE() AS DATE)));
END;
GO