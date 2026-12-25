USE RetailInventoryDB;
GO

-- Task 3: Top 3 products per category by total sales (CTE + ROW_NUMBER)
WITH ProductSales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category_name,
        SUM(m.sales_amount) AS total_sales
    FROM dbo.Products p
    INNER JOIN dbo.MonthlyProductSales m ON p.product_id = m.product_id
    GROUP BY p.product_id, p.product_name, p.category_name
),
Ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_sales DESC, product_id
        ) AS rn
    FROM ProductSales
)
SELECT product_id, product_name, category_name, total_sales, rn
FROM Ranked
WHERE rn <= 3
ORDER BY category_name, rn;

-- Task 4: Month-on-month sales change using LAG
SELECT
    p.product_name,
    m.month_start,
    m.sales_amount,
    LAG(m.sales_amount) OVER (
        PARTITION BY m.product_id
        ORDER BY m.month_start
    ) AS prev_month_sales,
    m.sales_amount - LAG(m.sales_amount) OVER (
        PARTITION BY m.product_id
        ORDER BY m.month_start
    ) AS mom_diff
FROM dbo.MonthlyProductSales m
INNER JOIN dbo.Products p ON m.product_id = p.product_id
ORDER BY p.product_id, m.month_start;