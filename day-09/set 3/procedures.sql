USE TelecomFollowUpDB;
GO

-- Task 2: Transactional recharge returning new balance via OUTPUT
CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberId INT,
    @PlanCode     NVARCHAR(30),
    @Amount       DECIMAL(10, 2),
    @ValidityDays INT,
    @NewBalance   DECIMAL(10, 2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount <= 0 OR @ValidityDays <= 0
        THROW 55001, N'Amount and validity days must be positive.', 1;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Type NVARCHAR(15);
        SELECT @Type = subscriber_type
        FROM dbo.Subscribers WITH (UPDLOCK, ROWLOCK)
        WHERE subscriber_id = @SubscriberId;

        IF @Type IS NULL
            THROW 55002, N'Subscriber not found.', 1;
        IF @Type <> N'PREPAID'
            THROW 55003, N'Recharge is only supported for PREPAID subscribers.', 1;

        UPDATE dbo.Subscribers
        SET
            balance = balance + @Amount,
            validity_end_date = CASE
                WHEN validity_end_date >= CAST(GETDATE() AS DATE)
                    THEN DATEADD(DAY, @ValidityDays, validity_end_date)
                ELSE DATEADD(DAY, @ValidityDays, CAST(GETDATE() AS DATE))
            END,
            @NewBalance = balance + @Amount
        WHERE subscriber_id = @SubscriberId;

        INSERT INTO dbo.RechargeHistory (subscriber_id, plan_code, amount, validity_days)
        VALUES (@SubscriberId, @PlanCode, @Amount, @ValidityDays);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

-- Task 3a: Scalar validity days remaining
CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft
(
    @ValidityEndDate DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Days INT = DATEDIFF(DAY, CAST(GETDATE() AS DATE), @ValidityEndDate);
    RETURN CASE WHEN @Days < 0 THEN 0 ELSE @Days END;
END;
GO

-- Task 3b: Last 5 recharges for a subscriber
CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges
(
    @SubscriberId INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        recharge_id,
        plan_code,
        amount,
        validity_days,
        recharged_at
    FROM dbo.RechargeHistory
    WHERE subscriber_id = @SubscriberId
    ORDER BY recharged_at DESC, recharge_id DESC
);
GO