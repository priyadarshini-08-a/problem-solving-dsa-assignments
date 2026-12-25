USE InsuranceRenewalsDB;
GO

-- Policies due within 30 days without sensitive PAN/auth columns
CREATE OR ALTER VIEW dbo.vw_policy_due
AS
SELECT
    p.policy_id,
    p.agent_id,
    p.policy_status,
    p.base_premium,
    p.claim_free_years,
    p.due_date,
    c.customer_id,
    c.full_name,
    c.email
FROM dbo.Policies AS p
INNER JOIN dbo.Customers AS c ON p.customer_id = c.customer_id
WHERE p.policy_status = N'ACTIVE'
  AND p.due_date BETWEEN CAST(GETDATE() AS DATE)
                     AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO