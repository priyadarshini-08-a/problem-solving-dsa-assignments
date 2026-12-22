-- ============================================================================
-- Set 1 - Retail Sales Reporting (SQL Server 2025)
-- Tables: customers, products, orders, order_items, payments
-- ============================================================================

CREATE TABLE dbo.customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    city        VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.products (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL
);

CREATE TABLE dbo.orders (
    order_id     VARCHAR(10) PRIMARY KEY,
    customer_id  INT NOT NULL REFERENCES dbo.customers(customer_id),
    order_date   DATE NOT NULL,
    status       VARCHAR(20) NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL
);

CREATE TABLE dbo.order_items (
    order_item_id INT PRIMARY KEY,
    order_id      VARCHAR(10) NOT NULL REFERENCES dbo.orders(order_id),
    product_id    VARCHAR(10) NOT NULL REFERENCES dbo.products(product_id),
    quantity      INT NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL
);

CREATE TABLE dbo.payments (
    payment_id     INT PRIMARY KEY,
    order_id       VARCHAR(10) NOT NULL REFERENCES dbo.orders(order_id),
    payment_status VARCHAR(20) NOT NULL,
    paid_at        DATE NULL
);

INSERT INTO dbo.customers (customer_id, full_name, city) VALUES
(1, 'Asha Nair', 'Chennai'),
(2, 'Rohan Mehta', 'Bengaluru'),
(3, 'Priya Iyer', 'Chennai'),
(4, 'Kabir Das', 'Mumbai'),
(5, 'Meera Rao', 'Delhi');

INSERT INTO dbo.products (product_id, product_name, category, unit_price) VALUES
('P1', 'Laptop', 'Electronics', 600.00),
('P2', 'Mouse', 'Electronics', 40.00),
('P3', 'Desk Lamp', 'Home', 80.00),
('P4', 'Notebook', 'Stationery', 20.00),
('P5', 'Mug', 'Home', 25.00),
('P6', 'Backpack', 'Accessories', 100.00);

INSERT INTO dbo.orders (order_id, customer_id, order_date, status, total_amount) VALUES
('O1', 1, '2026-10-05', 'COMPLETED', 640.00),
('O2', 1, '2026-10-18', 'COMPLETED', 160.00),
('O3', 1, '2026-11-02', 'COMPLETED', 100.00),
('O4', 1, '2026-11-15', 'PENDING',    50.00),
('O5', 2, '2026-11-15', 'COMPLETED', 600.00),
('O6', 3, '2026-11-20', 'COMPLETED', 200.00),
('O7', 4, '2026-12-01', 'CANCELLED',  40.00);

INSERT INTO dbo.order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1, 'O1', 'P1', 1, 600.00),
(2, 'O1', 'P2', 1,  40.00),
(3, 'O2', 'P3', 2,  80.00),
(4, 'O3', 'P4', 5,  20.00),
(5, 'O4', 'P5', 2,  25.00),
(6, 'O5', 'P1', 1, 600.00),
(7, 'O6', 'P6', 2, 100.00),
(8, 'O7', 'P2', 1,  40.00);

INSERT INTO dbo.payments (payment_id, order_id, payment_status, paid_at) VALUES
(1, 'O1', 'PAID', '2026-10-05'),
(2, 'O2', 'PAID', '2026-10-18'),
(3, 'O3', 'PAID', '2026-11-02'),
(4, 'O5', 'PAID', '2026-11-15'),
(5, 'O6', 'PAID', '2026-11-20'),
(6, 'O7', 'FAILED', NULL);

-- Q1: Top-5 products by revenue
SELECT TOP (5)
    p.product_id,
    p.product_name,
    ROUND(SUM(CAST(oi.quantity * oi.unit_price AS DECIMAL(18,2))), 2) AS total_revenue
FROM dbo.order_items AS oi
INNER JOIN dbo.products AS p ON p.product_id = oi.product_id
INNER JOIN dbo.orders AS o   ON o.order_id = oi.order_id
WHERE o.status <> 'CANCELLED'
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

-- Q2: Month-wise sales
SELECT
    FORMAT(o.order_date, 'yyyy-MM') AS year_month,
    COUNT(DISTINCT o.order_id) AS orders_count,
    ROUND(SUM(CAST(oi.quantity * oi.unit_price AS DECIMAL(18,2))), 2) AS monthly_revenue
FROM dbo.orders AS o
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
WHERE o.status <> 'CANCELLED'
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY year_month;

-- Q3: Customers with more than three orders (HAVING)
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS order_count
FROM dbo.customers AS c
INNER JOIN dbo.orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) > 3;

-- Q4: Average basket value per city
WITH order_totals AS (
    SELECT o.order_id, c.city, SUM(oi.quantity * oi.unit_price) AS basket
    FROM dbo.orders AS o
    INNER JOIN dbo.customers AS c  ON c.customer_id = o.customer_id
    INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status <> 'CANCELLED'
    GROUP BY o.order_id, c.city
)
SELECT city, ROUND(AVG(basket), 2) AS avg_basket_value
FROM order_totals
GROUP BY city
ORDER BY avg_basket_value DESC;

-- Q5: Orders without payment (LEFT JOIN)
SELECT o.order_id, o.customer_id, o.total_amount, p.payment_status
FROM dbo.orders AS o
LEFT JOIN dbo.payments AS p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL OR p.payment_status <> 'PAID';

-- Q6: Customers with no orders
SELECT c.customer_id, c.full_name, c.city
FROM dbo.customers AS c
LEFT JOIN dbo.orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q7: Product-category revenue share
WITH cat_rev AS (
    SELECT p.category, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM dbo.order_items AS oi
    INNER JOIN dbo.products AS p ON p.product_id = oi.product_id
    GROUP BY p.category
)
SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS share_pct
FROM cat_rev
ORDER BY share_pct DESC;

-- Q8: Day with the highest sales
SELECT TOP (1)
    o.order_date,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS daily_revenue
FROM dbo.orders AS o
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
WHERE o.status <> 'CANCELLED'
GROUP BY o.order_date
ORDER BY daily_revenue DESC;

-- Task 2: Customer-friendly output using UPPER, CONCAT, DATEDIFF, FORMAT, ROUND
SELECT
    o.order_id,
    CONCAT(
        UPPER(c.city), ' - ', c.full_name, ' | ',
        DATEDIFF(day, o.order_date, CAST('2026-12-22' AS DATE)), 'd ago | ',
        FORMAT(o.order_date, 'yyyy-MM-dd'), ' | $',
        FORMAT(ROUND(o.total_amount, 2), 'N2')
    ) AS customer_summary
FROM dbo.orders AS o
INNER JOIN dbo.customers AS c ON c.customer_id = o.customer_id
ORDER BY o.order_id;
