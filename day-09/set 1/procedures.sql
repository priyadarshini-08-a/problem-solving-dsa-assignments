USE RetailFulfilmentDB;
GO

-- Task 2: Stored procedure with OUTPUT parameter and atomic transaction
CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerId    INT,
    @CustomerName  NVARCHAR(120),
    @ProductId     INT,
    @Qty           INT,
    @NewOrderId    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Qty <= 0
        THROW 53001, N'Quantity must be greater than zero.', 1;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @UnitPrice DECIMAL(10, 2);
        SELECT @UnitPrice = unit_price
        FROM dbo.Products WITH (UPDLOCK, ROWLOCK)
        WHERE product_id = @ProductId;

        IF @UnitPrice IS NULL
            THROW 53002, N'Product not found.', 1;

        UPDATE dbo.Products WITH (ROWLOCK)
        SET stock_qty = stock_qty - @Qty
        WHERE product_id = @ProductId
          AND stock_qty >= @Qty;

        IF @@ROWCOUNT = 0
            THROW 53003, N'Insufficient stock to fulfil order.', 1;

        DECLARE @LineTotal DECIMAL(12, 2) = @UnitPrice * @Qty;

        INSERT INTO dbo.Orders (customer_id, customer_name, status, subtotal)
        VALUES (@CustomerId, @CustomerName, N'PENDING', @LineTotal);

        SET @NewOrderId = SCOPE_IDENTITY();

        INSERT INTO dbo.OrderLines (order_id, product_id, qty, unit_price)
        VALUES (@NewOrderId, @ProductId, @Qty, @UnitPrice);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

-- Task 3a: Scalar function for order total with tax
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax
(
    @Subtotal DECIMAL(12, 2),
    @TaxRate  DECIMAL(5, 4)
)
RETURNS DECIMAL(12, 2)
AS
BEGIN
    RETURN CAST(@Subtotal * (1.0000 + @TaxRate) AS DECIMAL(12, 2));
END;
GO

-- Task 3b: Inline table-valued function (iTVF) for a customer's orders
CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders
(
    @CustomerId INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.order_id,
        o.status,
        o.order_date,
        o.subtotal,
        dbo.fn_OrderTotalWithTax(o.subtotal, 0.18) AS total_with_gst
    FROM dbo.Orders AS o
    WHERE o.customer_id = @CustomerId
);
GO

-- Verification
DECLARE @OrderOut INT;
EXEC dbo.usp_PlaceOrder
    @CustomerId = 10,
    @CustomerName = N'Asha Rao',
    @ProductId = 1,
    @Qty = 2,
    @NewOrderId = @OrderOut OUTPUT;
SELECT @OrderOut AS created_order_id;
SELECT * FROM dbo.fn_CustomerOrders(10);
GO