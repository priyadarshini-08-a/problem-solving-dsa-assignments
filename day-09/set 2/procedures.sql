USE InsuranceRenewalsDB;
GO

-- Task 3a: Scalar NCD discount calculator (capped at 25%)
CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount
(
    @BasePremium    DECIMAL(12, 2),
    @ClaimFreeYears INT
)
RETURNS DECIMAL(12, 2)
AS
BEGIN
    DECLARE @DiscountRate DECIMAL(4, 2) = CASE
        WHEN @ClaimFreeYears >= 5 THEN 0.25
        ELSE @ClaimFreeYears * 0.05
    END;
    RETURN CAST(@BasePremium * (1.00 - @DiscountRate) AS DECIMAL(12, 2));
END;
GO

-- Task 3b: Inline TVF returning renewal quotes for an agent
CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes
(
    @AgentId INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.policy_id,
        c.full_name,
        p.due_date,
        p.base_premium,
        dbo.fn_PremiumWithNoClaimDiscount(p.base_premium, p.claim_free_years) AS quoted_premium
    FROM dbo.Policies AS p
    INNER JOIN dbo.Customers AS c ON p.customer_id = c.customer_id
    WHERE p.agent_id = @AgentId
      AND p.policy_status = N'ACTIVE'
);
GO

-- Task 2: Transactional renewal with validation + audit row
CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Status NVARCHAR(20), @PendingClaim BIT, @Base DECIMAL(12, 2), @Years INT;

        SELECT
            @Status = policy_status,
            @PendingClaim = has_pending_claim,
            @Base = base_premium,
            @Years = claim_free_years
        FROM dbo.Policies WITH (UPDLOCK, ROWLOCK)
        WHERE policy_id = @PolicyId;

        IF @Status IS NULL
            THROW 54001, N'Policy not found.', 1;
        IF @Status <> N'ACTIVE'
            THROW 54002, N'Only ACTIVE policies can be renewed.', 1;
        IF @PendingClaim = 1
            THROW 54003, N'Renewal blocked: pending claim exists.', 1;

        DECLARE @NewPremium DECIMAL(12, 2) = dbo.fn_PremiumWithNoClaimDiscount(@Base, @Years + 1);

        UPDATE dbo.Policies
        SET
            base_premium = @NewPremium,
            claim_free_years = @Years + 1,
            due_date = DATEADD(YEAR, 1, due_date)
        WHERE policy_id = @PolicyId;

        INSERT INTO dbo.RenewalAudit (policy_id, action_type, new_premium, notes)
        VALUES (@PolicyId, N'RENEWED', @NewPremium, N'Policy renewed with updated NCD');

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO