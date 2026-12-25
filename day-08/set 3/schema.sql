IF DB_ID(N'RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

IF OBJECT_ID(N'dbo.OrderLines', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Products (
        product_id INT PRIMARY KEY,
        product_name NVARCHAR(100) NOT NULL,
        category_name NVARCHAR(60) NOT NULL,
        stock_qty INT NOT NULL CHECK (stock_qty >= 0),
        unit_price DECIMAL(10, 2) NOT NULL
    );

    CREATE TABLE dbo.Orders (
        order_id INT IDENTITY(1,1) PRIMARY KEY,
        customer_name NVARCHAR(100) NOT NULL,
        status NVARCHAR(20) NOT NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );

    CREATE TABLE dbo.OrderLines (
        order_line_id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL REFERENCES dbo.Orders(order_id),
        product_id INT NOT NULL REFERENCES dbo.Products(product_id),
        qty INT NOT NULL,
        line_total DECIMAL(12, 2) NOT NULL
    );

    CREATE TABLE dbo.MonthlyProductSales (
        product_id INT NOT NULL REFERENCES dbo.Products(product_id),
        month_start DATE NOT NULL,
        sales_amount DECIMAL(12, 2) NOT NULL,
        PRIMARY KEY (product_id, month_start)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Products)
BEGIN
    INSERT INTO dbo.Products VALUES
        (1, N'Mechanical Keyboard', N'Electronics', 15,  4500.00),
        (2, N'USB-C Hub',           N'Electronics', 40,  2200.00),
        (3, N'Monitor Arm',         N'Electronics',  5,  6000.00),
        (4, N'Ceramic Mug',         N'Home',        50,   450.00),
        (5, N'Desk Mat',            N'Home',        12,   900.00);

    INSERT INTO dbo.MonthlyProductSales VALUES
        (1, '2026-10-01',  45000.00), (1, '2026-11-01',  63000.00), (1, '2026-12-01',  54000.00),
        (2, '2026-10-01',  30800.00), (2, '2026-11-01',  44000.00), (2, '2026-12-01',  52800.00),
        (4, '2026-10-01',  13500.00), (4, '2026-11-01',  18000.00), (4, '2026-12-01',  16200.00);
END;
GO