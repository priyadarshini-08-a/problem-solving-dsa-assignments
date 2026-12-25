USE InsuranceRenewalsDB;
GO

-- Cursor: mark overdue ACTIVE policies as LAPSED and log each update
CREATE OR ALTER PROCEDURE dbo.usp_LapseOverduePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PolicyId INT;
    DECLARE cur_lapsed CURSOR LOCAL FAST_FORWARD FOR
        SELECT policy_id
        FROM dbo.Policies
        WHERE policy_status = N'ACTIVE'
          AND due_date < DATEADD(DAY, -30, CAST(GETDATE() AS DATE));

    OPEN cur_lapsed;
    FETCH NEXT FROM cur_lapsed INTO @PolicyId;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Policies SET policy_status = N'LAPSED' WHERE policy_id = @PolicyId;
        INSERT INTO dbo.RenewalAudit (policy_id, action_type, new_premium, notes)
        VALUES (@PolicyId, N'LAPSED', NULL, N'Marked lapsed via cursor');

        FETCH NEXT FROM cur_lapsed INTO @PolicyId;
    END;

    CLOSE cur_lapsed;
    DEALLOCATE cur_lapsed;
END;
GO

-- Set-based rewrite using OUTPUT
UPDATE dbo.Policies
SET policy_status = N'LAPSED'
OUTPUT inserted.policy_id, N'LAPSED', NULL, N'Marked lapsed via set-based UPDATE'
INTO dbo.RenewalAudit (policy_id, action_type, new_premium, notes)
WHERE policy_status = N'ACTIVE'
  AND due_date < DATEADD(DAY, -30, CAST(GETDATE() AS DATE));
GO