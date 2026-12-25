USE TelecomFollowUpDB;
GO

-- Row-level hiding of POSTPAID subscribers
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers
AS
SELECT
    subscriber_id,
    msisdn,
    subscriber_type,
    balance,
    validity_end_date
FROM dbo.Subscribers
WHERE subscriber_type = N'PREPAID';
GO

CREATE OR ALTER VIEW dbo.vw_recharge_summary
AS
SELECT
    s.subscriber_id,
    s.msisdn,
    COUNT(r.recharge_id) AS recharge_count,
    COALESCE(SUM(r.amount), 0) AS total_recharged,
    MAX(r.recharged_at) AS last_recharge_at
FROM dbo.Subscribers AS s
LEFT JOIN dbo.RechargeHistory AS r ON s.subscriber_id = r.subscriber_id
GROUP BY s.subscriber_id, s.msisdn;
GO