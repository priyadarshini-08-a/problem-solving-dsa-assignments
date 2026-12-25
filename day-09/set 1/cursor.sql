USE RetailFulfilmentDB;
GO

-- Cursor-based follow-up for orders PENDING > 3 days
CREATE OR ALTER PROCEDURE dbo.usp_FollowUpPendingOrders_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OrderId INT;
    DECLARE cur_pending CURSOR LOCAL FAST_FORWARD FOR
        SELECT order_id
        FROM dbo.Orders
        WHERE status = N'PENDING'
          AND order_date < DATEADD(DAY, -3, SYSUTCDATETIME());

    OPEN cur_pending;
    FETCH NEXT FROM cur_pending INTO @OrderId;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (
            SELECT 1 FROM dbo.OrderFollowUps
            WHERE order_id = @OrderId AND reason = N'Pending more than 3 days'
        )
        BEGIN
            INSERT INTO dbo.OrderFollowUps (order_id, reason)
            VALUES (@OrderId, N'Pending more than 3 days');
        END;

        FETCH NEXT FROM cur_pending INTO @OrderId;
    END;

    CLOSE cur_pending;
    DEALLOCATE cur_pending;
END;
GO

-- Set-based equivalent
INSERT INTO dbo.OrderFollowUps (order_id, reason)
SELECT o.order_id, N'Pending more than 3 days (set-based)'
FROM dbo.Orders AS o
WHERE o.status = N'PENDING'
  AND o.order_date < DATEADD(DAY, -3, SYSUTCDATETIME())
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.OrderFollowUps AS f
      WHERE f.order_id = o.order_id
        AND f.reason LIKE N'Pending more than 3 days%'
  );
GO