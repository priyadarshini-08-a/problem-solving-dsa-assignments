-- ============================================================
-- Day 7 - Set 3: Retail Returns & Refunds (SQL Server 2025)
-- ============================================================
IF DB_ID(N'RetailReturnsDB') IS NULL
    CREATE DATABASE RetailReturnsDB;
GO

USE RetailReturnsDB;
GO

IF OBJECT_ID(N'dbo.Refunds', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stores (
        store_id INT PRIMARY KEY,
        store_name NVARCHAR(100) NOT NULL,
        region NVARCHAR(50) NOT NULL
    );

    CREATE TABLE dbo.Customers (
        customer_id INT PRIMARY KEY,
        customer_name NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Employees (
        emp_id INT PRIMARY KEY,
        emp_name NVARCHAR(100) NOT NULL,
        manager_id INT NULL REFERENCES dbo.Employees(emp_id)
    );

    CREATE TABLE dbo.Products (
        product_id INT PRIMARY KEY,
        product_name NVARCHAR(100) NOT NULL,
        category_id INT NOT NULL
    );

    CREATE TABLE dbo.OrderItems (
        order_item_id INT PRIMARY KEY,
        product_id INT NOT NULL REFERENCES dbo.Products(product_id),
        quantity INT NOT NULL
    );

    CREATE TABLE dbo.Returns (
        return_id INT PRIMARY KEY,
        order_item_id INT NOT NULL REFERENCES dbo.OrderItems(order_item_id),
        product_id INT NOT NULL REFERENCES dbo.Products(product_id),
        customer_id INT NOT NULL REFERENCES dbo.Customers(customer_id),
        store_id INT NOT NULL REFERENCES dbo.Stores(store_id),
        reason NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Refunds (
        refund_id INT PRIMARY KEY,
        return_id INT NULL REFERENCES dbo.Returns(return_id),
        refund_amount DECIMAL(10, 2) NOT NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Stores)
BEGIN
    INSERT INTO dbo.Stores VALUES
        (1, N'Chennai Flagship', N'South'),
        (2, N'Coimbatore City',  N'South'),
        (3, N'Bengaluru Mall',   N'South'),
        (4, N'Mumbai Central',   N'West'),
        (5, N'Pune Hub',         N'West'),
        (6, N'ZeroRefund Store', N'North');

    INSERT INTO dbo.Customers VALUES
        (1, N'Asha Krishnan'),
        (2, N'Vikram Desai'),
        (3, N'Neha Sharma');

    INSERT INTO dbo.Employees VALUES
        (1, N'Priya', NULL),
        (2, N'Karthik', 1),
        (3, N'Sneha', 2);

    INSERT INTO dbo.Products VALUES
        (10, N'Running Shoes', 1),
        (20, N'Mixer Grinder', 2),
        (30, N'Desk Lamp',     2),
        (40, N'Winter Jacket', 1);

    INSERT INTO dbo.OrderItems VALUES
        (1, 10, 1), (2, 10, 1), (3, 10, 1), (4, 10, 1),
        (5, 20, 1), (6, 20, 1), (7, 20, 1), (8, 20, 1), (9, 20, 1),
        (10, 30, 1), (11, 30, 1),
        (12, 40, 1);

    INSERT INTO dbo.Returns VALUES
        (101, 1, 10, 1, 1, N'Size mismatch'),
        (102, 2, 10, 2, 2, N'Damaged'),
        (103, 5, 20, 1, 4, N'Defective'),
        (104, 10, 30, 3, 5, N'Not as described');

    INSERT INTO dbo.Refunds VALUES
        (501, 101,  2500.00),
        (502, 103,  6200.00),
        (503, 104,  1800.00),
        (504, NULL,  500.00); -- Intentional NULL for NOT IN trap demo
END;
GO

-- ============================================================
-- Task 1: 10 business questions
-- ============================================================

-- Q1: Products with a return rate above 10%
SELECT p.product_id, p.product_name,
       COUNT(r.return_id) * 100.0 / NULLIF(COUNT(oi.order_item_id), 0) AS return_rate_pct
FROM dbo.Products p
INNER JOIN dbo.OrderItems oi ON p.product_id = oi.product_id
LEFT JOIN dbo.Returns r ON oi.order_item_id = r.order_item_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(r.return_id) * 100.0 / NULLIF(COUNT(oi.order_item_id), 0) > 10;

-- Q2: Customers with returns but no refund
SELECT DISTINCT c.customer_id, c.customer_name
FROM dbo.Customers c
INNER JOIN dbo.Returns r ON c.customer_id = r.customer_id
LEFT JOIN dbo.Refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_id IS NULL;

-- Q3: Stores with the highest refund value
SELECT TOP 5 s.store_id, s.store_name, SUM(rf.refund_amount) AS total_refunds
FROM dbo.Stores s
INNER JOIN dbo.Returns r ON s.store_id = r.store_id
INNER JOIN dbo.Refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name
ORDER BY total_refunds DESC;

-- Q4 (SELF JOIN): Employees and their managers
SELECT e.emp_name AS employee, m.emp_name AS manager
FROM dbo.Employees e
LEFT JOIN dbo.Employees m ON e.manager_id = m.emp_id;

-- Q5 (LEFT JOIN): Products never returned
SELECT p.product_id, p.product_name
FROM dbo.Products p
LEFT JOIN dbo.Returns r ON p.product_id = r.product_id
WHERE r.return_id IS NULL;

-- Q6 (INNER): Return reasons breakdown
SELECT r.reason, COUNT(*) AS return_count
FROM dbo.Returns r
INNER JOIN dbo.Products p ON r.product_id = p.product_id
GROUP BY r.reason;

-- Q7 (FULL OUTER): Returns vs Refunds reconciliation
SELECT r.return_id, rf.refund_id, rf.refund_amount
FROM dbo.Returns r
FULL OUTER JOIN dbo.Refunds rf ON r.return_id = rf.return_id;

-- Q8 (INNER): Store-wise return counts
SELECT s.store_name, COUNT(r.return_id) AS returns_count
FROM dbo.Stores s
INNER JOIN dbo.Returns r ON s.store_id = r.store_id
GROUP BY s.store_name;

-- Q9 (NOT EXISTS): Stores with zero refunds issued
SELECT s.store_id, s.store_name
FROM dbo.Stores s
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Returns r
    INNER JOIN dbo.Refunds rf ON r.return_id = rf.return_id
    WHERE r.store_id = s.store_id
);

-- Q10 (INNER): High-value refunds over 5,000 with customer name
SELECT c.customer_name, rf.refund_id, rf.refund_amount
FROM dbo.Refunds rf
INNER JOIN dbo.Returns r ON rf.return_id = r.return_id
INNER JOIN dbo.Customers c ON r.customer_id = c.customer_id
WHERE rf.refund_amount > 5000;

-- ============================================================
-- Task 2: NOT IN NULL pitfall demonstration & NOT EXISTS fix
-- ============================================================

-- PITFALL: Returns 0 rows because Refunds.return_id contains a NULL
SELECT r.return_id
FROM dbo.Returns r
WHERE r.return_id NOT IN (SELECT rf.return_id FROM dbo.Refunds rf);

-- FIX: NOT EXISTS handles NULLs safely
SELECT r.return_id
FROM dbo.Returns r
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Refunds rf
    WHERE rf.return_id = r.return_id
);

-- ============================================================
-- Task 3: ANY and ALL comparing store refunds within the same region
-- ============================================================

-- ALL: Store refund total strictly greater than every other store's refund total in the same region
SELECT s.store_id, s.store_name, s.region, SUM(rf.refund_amount) AS store_refund
FROM dbo.Stores s
INNER JOIN dbo.Returns r ON s.store_id = r.store_id
INNER JOIN dbo.Refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING SUM(rf.refund_amount) > ALL (
    SELECT SUM(rf2.refund_amount)
    FROM dbo.Stores s2
    INNER JOIN dbo.Returns r2 ON s2.store_id = r2.store_id
    INNER JOIN dbo.Refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s.region AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);

-- ANY: Refunds greater than ANY refund in the 'South' region
SELECT rf.refund_id, rf.refund_amount
FROM dbo.Refunds rf
WHERE rf.refund_amount > ANY (
    SELECT rf2.refund_amount
    FROM dbo.Refunds rf2
    INNER JOIN dbo.Returns r2 ON rf2.return_id = r2.return_id
    INNER JOIN dbo.Stores s2 ON r2.store_id = s2.store_id
    WHERE s2.region = N'South'
);

-- ============================================================
-- Task 4: Two nested subqueries
-- ============================================================

-- 4a. Products whose total refund exceeds the average product refund
SELECT product_id, total_refund
FROM (
    SELECT r.product_id, SUM(rf.refund_amount) AS total_refund
    FROM dbo.Returns r
    INNER JOIN dbo.Refunds rf ON r.return_id = rf.return_id
    GROUP BY r.product_id
) t
WHERE t.total_refund > (
    SELECT AVG(prod_sum)
    FROM (
        SELECT SUM(rf2.refund_amount) AS prod_sum
        FROM dbo.Returns r2
        INNER JOIN dbo.Refunds rf2 ON r2.return_id = rf2.return_id
        GROUP BY r2.product_id
    ) a
);

-- 4b. Customers who returned a product in the most-returned category
SELECT DISTINCT customer_id
FROM dbo.Returns
WHERE product_id IN (
    SELECT product_id
    FROM dbo.Products
    WHERE category_id = (
        SELECT TOP 1 p2.category_id
        FROM dbo.Returns r2
        INNER JOIN dbo.Products p2 ON r2.product_id = p2.product_id
        GROUP BY p2.category_id
        ORDER BY COUNT(*) DESC
    )
);