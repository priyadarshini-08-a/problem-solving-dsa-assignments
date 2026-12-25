USE BankTransferDB;
GO

-- Task 1: Atomic funds transfer with validation, TRY...CATCH, THROW
CREATE OR ALTER PROCEDURE dbo.usp_TransferFunds
    @FromAccountId INT,
    @ToAccountId   INT,
    @Amount        DECIMAL(14, 2),
    @FeeAmount     DECIMAL(14, 2) = 0.00,
    @SimulateFeeFailure BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @FromAccountId = @ToAccountId
        THROW 50001, N'Source and destination accounts must differ.', 1;

    IF @Amount <= 0
        THROW 50002, N'Transfer amount must be positive.', 1;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @FromStatus NVARCHAR(20), @FromBalance DECIMAL(14, 2);
        DECLARE @ToStatus   NVARCHAR(20), @ToBalance   DECIMAL(14, 2);

        SELECT @FromStatus = status, @FromBalance = balance
        FROM dbo.Accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @FromAccountId;

        SELECT @ToStatus = status, @ToBalance = balance
        FROM dbo.Accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @ToAccountId;

        IF @FromStatus IS NULL OR @ToStatus IS NULL
            THROW 50003, N'One or both accounts do not exist.', 1;

        IF @FromStatus <> N'ACTIVE' OR @ToStatus <> N'ACTIVE'
            THROW 50004, N'Both accounts must be ACTIVE.', 1;

        IF @FromBalance < @Amount
            THROW 50005, N'Insufficient funds in source account.', 1;

        -- Debit source
        UPDATE dbo.Accounts
        SET balance = balance - @Amount
        WHERE account_id = @FromAccountId;

        INSERT INTO dbo.AccountTransactions (account_id, txn_type, amount, balance_after, txn_date, note)
        VALUES (@FromAccountId, N'DEBIT', @Amount, @FromBalance - @Amount, CAST(GETDATE() AS DATE), N'Transfer out');

        -- Credit destination
        UPDATE dbo.Accounts
        SET balance = balance + @Amount
        WHERE account_id = @ToAccountId;

        INSERT INTO dbo.AccountTransactions (account_id, txn_type, amount, balance_after, txn_date, note)
        VALUES (@ToAccountId, N'CREDIT', @Amount, @ToBalance + @Amount, CAST(GETDATE() AS DATE), N'Transfer in');

        -- Task 3: SAVEPOINT for optional fee posting
        IF @FeeAmount > 0
        BEGIN
            SAVE TRAN sp_fee_posting;

            BEGIN TRY
                IF @SimulateFeeFailure = 1
                    THROW 50009, N'Simulated fee ledger failure.', 1;

                UPDATE dbo.Accounts
                SET balance = balance - @FeeAmount
                WHERE account_id = @FromAccountId;

                INSERT INTO dbo.AccountTransactions (account_id, txn_type, amount, balance_after, txn_date, note)
                VALUES (@FromAccountId, N'FEE', @FeeAmount, @FromBalance - @Amount - @FeeAmount, CAST(GETDATE() AS DATE), N'Transfer fee');
            END TRY
            BEGIN CATCH
                -- Roll back ONLY the fee-posting step; keep the transfer
                IF XACT_STATE() <> -1
                    ROLLBACK TRAN sp_fee_posting;
            END CATCH;
        END;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

-- Task 2: Deliberate failure AFTER debit (transferring to FROZEN account 103)
SELECT account_id, status, balance AS before_balances FROM dbo.Accounts;
GO
BEGIN TRY
    EXEC dbo.usp_TransferFunds @FromAccountId = 101, @ToAccountId = 103, @Amount = 5000.00;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS err_no, ERROR_MESSAGE() AS err_msg;
END CATCH;
GO
SELECT account_id, status, balance AS after_failed_transfer FROM dbo.Accounts;
GO

-- Task 3 demo: Transfer succeeds, simulated fee failure rolls back only to sp_fee_posting
EXEC dbo.usp_TransferFunds
    @FromAccountId = 101,
    @ToAccountId = 102,
    @Amount = 2000.00,
    @FeeAmount = 50.00,
    @SimulateFeeFailure = 1;
GO
SELECT account_id, balance AS after_transfer_with_rolled_back_fee FROM dbo.Accounts;
GO