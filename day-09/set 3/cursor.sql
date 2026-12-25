USE TelecomFollowUpDB;
GO

SET STATISTICS TIME ON;

-- Cursor-based notifications for PREPAID subscribers below 50
DECLARE @SubId INT;
DECLARE cur_low CURSOR LOCAL FAST_FORWARD FOR
    SELECT subscriber_id
    FROM dbo.Subscribers
    WHERE subscriber_type = N'PREPAID'
      AND balance < 50.00;

OPEN cur_low;
FETCH NEXT FROM cur_low INTO @SubId;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO dbo.NotificationLog (subscriber_id, message)
    VALUES (@SubId, N'Low balance alert (cursor): below 50 units');

    FETCH NEXT FROM cur_low INTO @SubId;
END;

CLOSE cur_low;
DEALLOCATE cur_low;
GO

-- Single set-based INSERT...SELECT
INSERT INTO dbo.NotificationLog (subscriber_id, message)
SELECT
    s.subscriber_id,
    N'Low balance alert (set-based): below 50 units'
FROM dbo.Subscribers AS s
WHERE s.subscriber_type = N'PREPAID'
  AND s.balance < 50.00;
GO

SET STATISTICS TIME OFF;