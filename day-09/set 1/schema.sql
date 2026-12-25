IF DB_ID(N'RetailFulfilmentDB') IS NULL
    CREATE DATABASE RetailFulfilmentDB;
GO

USE RetailFulfilmentDB;
GO

IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NULL
    CREATE TABLE dbo.Suppliers (
        supplier_id INT PRIMARY KEY,
        supplier_name NVARCHAR(100) NOT NULL
    );
GO

IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
    CREATE TABLE dbo.Products (
        product_id INT PRIMARY KEY,
        supplier_id INT NOT NULL REFERENCES dbo.Suppliers(supplier_id),
        sku NVARCHAR(40) NOT NULL UNIQUE,
        product_name NVARCHAR(120) NOT NULL,
        category_name NVARCHAR(60) NOT NULL,
        cost_price DECIMAL(10, 2) NOT NULL,
        unit_price DECIMAL(10, 2) NOT NULL,
        stock_qty INT NOT NULL CHECK (stock_qty >= 0),
        reorder_level INT NOT NULL DEFAULT 10
    );
GO

IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
    CREATE TABLE dbo.Orders (
        order_id INT IDENTITY(1,1) PRIMARY KEY,
        customer_id INT NOT NULL,
        customer_name NVARCHAR(120) NOT NULL,
        status NVARCHAR(20) NOT NULL CHECK (status IN (N'PENDING', N'PACKED', N'SHIPPED', N'CANCELLED')),
        order_date DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        subtotal DECIMAL(12, 2) NOT NULL DEFAULT 0
    );
GO

IF OBJECT_ID(N'dbo.OrderLines', N'U') IS NULL
    CREATE TABLE dbo.OrderLines (
        order_line_id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL REFERENCES dbo.Orders(order_id),
        product_id INT NOT NULL REFERENCES dbo.Products(product_id),
        qty INT NOT NULL CHECK (qty > 0),
        unit_price DECIMAL(10, 2) NOT NULL
    );
GO

IF OBJECT_ID(N'dbo.OrderFollowUps', N'U') IS NULL
    CREATE TABLE dbo.OrderFollowUps (
        followup_id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL REFERENCES dbo.Orders(order_id),
        reason NVARCHAR(200) NOT NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Suppliers)
    INSERT INTO dbo.Suppliers (supplier_id, supplier_name) VALUES
        (1, N'Apex Wholesale'), (2, N'CoreTech Supply');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Products)
    INSERT INTO dbo.Products (product_id, supplier_id, sku, product_name, category_name, cost_price, unit_price, stock_qty, reorder_level) VALUES
        (1, 1, N'KB-01', N'Mechanical Keyboard', 1800.00, 4500.00, 25, 10),
        (2, 2, N'HUB-2', N'USB-C Hub',            900.00, 2200.00,  6, 15),
        (3, 1, N'MUG-3', N'Ceramic Mug',          120.00,  450.00,  4, 12);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Orders)
BEGIN
    INSERT INTO dbo.Orders (customer_id, customer_name, status, order_date, subtotal) VALUES
        (10, N'Asha Rao',   N'PENDING', DATEADD(DAY, -6, SYSUTCDATETIME()), 4500.00),
        (10, N'Asha Rao',   N'SHIPPED', DATEADD(DAY, -1, SYSUTCDATETIME()), 2200.00),
        (11, N'Vikram Sen', N'PENDING', DATEADD(DAY, -4, SYSUTCDATETIME()),  900.00);

    INSERT INTO dbo.OrderLines (order_id, product_id, qty, unit_price) VALUES
        (1, 1, 1, 4500.00),
        (2, 2, 1, 2200.00),
        (3, 3, 2,  450.00);
END;
GO