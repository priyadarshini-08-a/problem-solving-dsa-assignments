USE RetailInventoryDB;
GO

-- Task 1: Atomic order reservation + rollback proof on insufficient stock
CREATE OR ALTER PROCEDURE dbo.usp_ReserveOrder
    @CustomerName NVARCHAR(100),
    @ProductId    INT,
    @Qty          INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Price DECIMAL(10, 2);
        SELECT @Price = unit_price FROM dbo.Products WHERE product_id = @ProductId;

        UPDATE dbo.Products WITH (ROWLOCK)
        SET stock_qty = stock_qty - @Qty
        WHERE product_id = @ProductId
          AND stock_qty >= @Qty;

        IF @@ROWCOUNT = 0
            THROW 52001, N'Insufficient stock; reservation rolled back.', 1;

        INSERT INTO dbo.Orders (customer_name, status)
        VALUES (@CustomerName, N'RESERVED');

        DECLARE @OrderId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.OrderLines (order_id, product_id, qty, line_total)
        VALUES (@OrderId, @ProductId, @Qty, @Price * @Qty);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

-- Rollback proof (Monitor Arm has stock_qty = 5; requesting 20 fails)
BEGIN TRY
    EXEC dbo.usp_ReserveOrder N'Arjun', 3, 20;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS err_no, ERROR_MESSAGE() AS err_msg;
END CATCH;
SELECT COUNT(*) AS orders_after_failed_reserve FROM dbo.Orders;
GO

-- Task 2: Correlated subquery – products below category average stock
SELECT p.product_id, p.product_name, p.category_name, p.stock_qty
FROM dbo.Products p
WHERE p.stock_qty < (
    SELECT AVG(CAST(p2.stock_qty AS DECIMAL(10, 2)))
    FROM dbo.Products p2
    WHERE p2.category_name = p.category_name
);
GO