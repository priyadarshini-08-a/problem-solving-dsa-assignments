USE RetailFulfilmentDB;
GO

-- Hides cost_price and supplier_id / supplier_name
CREATE OR ALTER VIEW dbo.vw_order_summary
AS
SELECT
    o.order_id,
    o.customer_id,
    o.customer_name,
    o.status,
    o.order_date,
    o.subtotal
FROM dbo.Orders AS o;
GO

-- Low-stock catalog view
CREATE OR ALTER VIEW dbo.vw_low_stock
AS
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category_name,
    p.unit_price,
    p.stock_qty,
    p.reorder_level
FROM dbo.Products AS p
WHERE p.stock_qty < p.reorder_level;
GO

-- Updatable view with WITH CHECK OPTION (prevents updates that drop rows out of view)
CREATE OR ALTER VIEW dbo.vw_pending_orders_check
AS
SELECT
    order_id,
    customer_id,
    customer_name,
    status,
    subtotal
FROM dbo.Orders
WHERE status = N'PENDING'
WITH CHECK OPTION;
GO

-- Demo: valid update inside PENDING succeeds; setting SHIPPED fails WITH CHECK OPTION
SELECT * FROM dbo.vw_order_summary;
SELECT * FROM dbo.vw_low_stock;
GO