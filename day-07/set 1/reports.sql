-- ============================================================
-- Day 7 - Set 1: Logistics Shipment Analysis (SQL Server 2025)
-- ============================================================
IF DB_ID(N'LogisticsDB') IS NULL
    CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

IF OBJECT_ID(N'dbo.DeliveryEvents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Hubs (
        hub_id INT PRIMARY KEY,
        hub_name NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Carriers (
        carrier_id INT PRIMARY KEY,
        carrier_name NVARCHAR(100) NOT NULL,
        service_tier NVARCHAR(30) NOT NULL
    );

    CREATE TABLE dbo.Customers (
        customer_id INT PRIMARY KEY,
        customer_name NVARCHAR(100) NOT NULL
    );

    CREATE TABLE dbo.Employees (
        emp_id INT PRIMARY KEY,
        emp_name NVARCHAR(100) NOT NULL,
        supervisor_id INT NULL REFERENCES dbo.Employees(emp_id)
    );

    CREATE TABLE dbo.Shipments (
        shipment_id INT PRIMARY KEY,
        customer_id INT NOT NULL REFERENCES dbo.Customers(customer_id),
        carrier_id INT NOT NULL REFERENCES dbo.Carriers(carrier_id),
        origin_hub_id INT NOT NULL REFERENCES dbo.Hubs(hub_id),
        dest_hub_id INT NOT NULL REFERENCES dbo.Hubs(hub_id),
        shipping_cost DECIMAL(10, 2) NOT NULL,
        promised_date DATE NOT NULL,
        delivered_date DATE NULL
    );

    CREATE TABLE dbo.DeliveryEvents (
        event_id INT PRIMARY KEY,
        shipment_id INT NOT NULL REFERENCES dbo.Shipments(shipment_id),
        event_type NVARCHAR(50) NOT NULL,
        event_time DATETIME2 NOT NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Hubs)
BEGIN
    INSERT INTO dbo.Hubs VALUES
        (1, N'Chennai'),
        (2, N'Bengaluru'),
        (3, N'Mumbai'),
        (4, N'IdleHub'); -- No outbound shipments (tests LEFT JOIN Q2)

    INSERT INTO dbo.Carriers VALUES
        (1, N'BlueDart', N'Express'),
        (2, N'Delhivery', N'Standard'),
        (3, N'UnusedCargo', N'Standard');

    INSERT INTO dbo.Customers VALUES
        (1, N'Acme Retail'),
        (2, N'Beta Traders'),
        (3, N'NoShipment Corp');

    INSERT INTO dbo.Employees VALUES
        (1, N'Ananya', NULL),
        (2, N'Karthik', 1),
        (3, N'Meera', 1),
        (4, N'Rohan', 2);

    INSERT INTO dbo.Shipments VALUES
        (101, 1, 1, 1, 2, 1200.00, '2026-12-01', '2026-12-05'), -- 4 days late
        (102, 1, 2, 1, 3, 2500.00, '2026-12-02', '2026-12-03'),
        (103, 1, 1, 2, 4, 1800.00, '2026-12-03', '2026-12-04'),
        (104, 1, 2, 3, 1, 3100.00, '2026-12-04', '2026-12-04'),
        (105, 2, 2, 2, 1,  900.00, '2026-12-05', '2026-12-06');

    INSERT INTO dbo.DeliveryEvents VALUES
        (1, 101, N'PickedUp', '2026-12-01 09:00:00'),
        (2, 101, N'Delivered', '2026-12-05 16:30:00'),
        (3, 102, N'Delivered', '2026-12-03 14:00:00');
END;
GO

-- Task 1: 10 business questions using INNER, LEFT, FULL, and SELF joins

-- Q1 (INNER): Shipments delayed by more than 2 days with carrier names
SELECT s.shipment_id, c.carrier_name, s.promised_date, s.delivered_date,
       DATEDIFF(DAY, s.promised_date, s.delivered_date) AS delay_days
FROM dbo.Shipments s
INNER JOIN dbo.Carriers c ON s.carrier_id = c.carrier_id
WHERE DATEDIFF(DAY, s.promised_date, s.delivered_date) > 2;

-- Q2 (LEFT): Hubs with no outbound shipments
SELECT h.hub_id, h.hub_name
FROM dbo.Hubs h
LEFT JOIN dbo.Shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q3 (SELF): Employees with their supervisors
SELECT e.emp_id, e.emp_name AS employee, m.emp_name AS supervisor
FROM dbo.Employees e
LEFT JOIN dbo.Employees m ON e.supervisor_id = m.emp_id;

-- Q4 (INNER): Customer shipment count and total shipping cost
SELECT cu.customer_id, cu.customer_name,
       COUNT(s.shipment_id) AS shipment_count,
       SUM(s.shipping_cost) AS total_cost
FROM dbo.Customers cu
INNER JOIN dbo.Shipments s ON cu.customer_id = s.customer_id
GROUP BY cu.customer_id, cu.customer_name;

-- Q5 (FULL OUTER): Reconcile hubs and carriers with missing assignments
SELECT h.hub_name, s.shipment_id, c.carrier_name
FROM dbo.Hubs h
FULL OUTER JOIN dbo.Shipments s ON h.hub_id = s.origin_hub_id
FULL OUTER JOIN dbo.Carriers c ON s.carrier_id = c.carrier_id;

-- Q6 (INNER): Shipments and their delivery event count
SELECT s.shipment_id, COUNT(de.event_id) AS event_count
FROM dbo.Shipments s
INNER JOIN dbo.DeliveryEvents de ON s.shipment_id = de.shipment_id
GROUP BY s.shipment_id;

-- Q7 (LEFT): Carriers with zero shipments assigned
SELECT c.carrier_id, c.carrier_name
FROM dbo.Carriers c
LEFT JOIN dbo.Shipments s ON c.carrier_id = s.carrier_id
WHERE s.shipment_id IS NULL;

-- Q8 (INNER): Origin and destination hub names per shipment
SELECT s.shipment_id, oh.hub_name AS origin_hub, dh.hub_name AS dest_hub
FROM dbo.Shipments s
INNER JOIN dbo.Hubs oh ON s.origin_hub_id = oh.hub_id
INNER JOIN dbo.Hubs dh ON s.dest_hub_id = dh.hub_id;

-- Q9 (LEFT): Customers who have never shipped anything
SELECT cu.customer_id, cu.customer_name
FROM dbo.Customers cu
LEFT JOIN dbo.Shipments s ON cu.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- Q10 (SELF): Pairs of employees sharing the same supervisor
SELECT a.emp_name AS emp_1, b.emp_name AS emp_2, a.supervisor_id
FROM dbo.Employees a
INNER JOIN dbo.Employees b
    ON a.supervisor_id = b.supervisor_id
   AND a.emp_id < b.emp_id;

-- Task 2: IN, EXISTS, ANY, and ALL subqueries

-- IN: Shipments handled by Express carriers
SELECT shipment_id, carrier_id
FROM dbo.Shipments
WHERE carrier_id IN (SELECT carrier_id FROM dbo.Carriers WHERE service_tier = N'Express');

-- EXISTS (relational division): Customers who shipped to EVERY hub
SELECT cu.customer_id, cu.customer_name
FROM dbo.Customers cu
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Hubs h
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Shipments s
        WHERE s.customer_id = cu.customer_id
          AND s.dest_hub_id = h.hub_id
    )
);

-- ALL: Carriers whose average delay is strictly above EVERY Standard carrier's average delay
SELECT c.carrier_id, c.carrier_name,
       AVG(CAST(DATEDIFF(DAY, s.promised_date, s.delivered_date) AS FLOAT)) AS avg_delay
FROM dbo.Carriers c
INNER JOIN dbo.Shipments s ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(CAST(DATEDIFF(DAY, s.promised_date, s.delivered_date) AS FLOAT)) > ALL (
    SELECT AVG(CAST(DATEDIFF(DAY, s2.promised_date, s2.delivered_date) AS FLOAT))
    FROM dbo.Shipments s2
    INNER JOIN dbo.Carriers c2 ON s2.carrier_id = c2.carrier_id
    WHERE c2.service_tier = N'Standard'
    GROUP BY s2.carrier_id
);

-- ANY: Shipments costlier than ANY shipment from Chennai
SELECT shipment_id, shipping_cost
FROM dbo.Shipments
WHERE shipping_cost > ANY (
    SELECT s2.shipping_cost
    FROM dbo.Shipments s2
    INNER JOIN dbo.Hubs h ON s2.origin_hub_id = h.hub_id
    WHERE h.hub_name = N'Chennai'
);

-- Task 3: Rewrite two subqueries as joins
-- 3a. Rewrite IN subquery as INNER JOIN
SELECT s.shipment_id, s.carrier_id, c.carrier_name
FROM dbo.Shipments s
INNER JOIN dbo.Carriers c ON s.carrier_id = c.carrier_id
WHERE c.service_tier = N'Express';

-- 3b. Rewrite NOT EXISTS (customers with no shipments) as LEFT JOIN + IS NULL
SELECT cu.customer_id, cu.customer_name
FROM dbo.Customers cu
LEFT JOIN dbo.Shipments s ON cu.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- Task 4: Nested subquery – second-highest shipping cost per hub
SELECT s1.origin_hub_id, MAX(s1.shipping_cost) AS second_highest_cost
FROM dbo.Shipments s1
WHERE s1.shipping_cost < (
    SELECT MAX(s2.shipping_cost)
    FROM dbo.Shipments s2
    WHERE s2.origin_hub_id = s1.origin_hub_id
)
GROUP BY s1.origin_hub_id;