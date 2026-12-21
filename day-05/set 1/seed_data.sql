USE RetailInventoryDB;
GO

-- ==========================================
-- TASK 3A: INSERT 10 ROWS PER TABLE
-- ==========================================

INSERT INTO Categories (CategoryName) VALUES 
('Electronics'), ('Groceries'), ('Apparel'), ('Home & Kitchen'), ('Stationery'),
('Personal Care'), ('Sports'), ('Toys'), ('Automotive'), ('Books');

INSERT INTO Suppliers (SupplierName, SupplierPhone) VALUES 
('Apex Tech Distributors', '9876543210'),
('FreshFarm Foods', '9876543211'),
('UrbanWear Textiles', '9876543212'),
('HomeCraft Essentials', '9876543213'),
('PaperTrail Supplies', '9876543214'),
('PureGlow Care', '9876543215'),
('ActiveGear Sports', '9876543216'),
('KiddoJoy Toys', '9876543217'),
('AutoMax Parts', '9876543218'),
('PageTurner Publishers', '9876543219');

INSERT INTO Warehouses (WarehouseName, City) VALUES 
('WH-Chennai-North', 'Chennai'), ('WH-Bengaluru-East', 'Bengaluru'),
('WH-Mumbai-West', 'Mumbai'), ('WH-Delhi-Central', 'Delhi'),
('WH-Hyderabad-South', 'Hyderabad'), ('WH-Pune-Hub', 'Pune'),
('WH-Kolkata-Port', 'Kolkata'), ('WH-Ahmedabad-Zone', 'Ahmedabad'),
('WH-Kochi-Link', 'Kochi'), ('WH-Jaipur-Depot', 'Jaipur');

INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID, ReorderLevel, IsDiscontinued) VALUES 
('SKU-101', 'Wireless Mouse', 1, 1, 15, 0),
('SKU-102', 'Organic Brown Rice 5kg', 2, 2, 25, 0),
('SKU-103', 'Cotton Crew T-Shirt', 3, 3, 20, 0),
('SKU-104', 'Stainless Steel Pan', 4, 4, 10, 0),
('SKU-105', 'A4 Spiral Notebook', 5, 5, 50, 0),
('SKU-106', 'Aloe Vera Face Wash', 6, 6, 30, 0),
('SKU-107', 'Yoga Mat 6mm', 7, 7, 12, 0),
('SKU-108', 'Wooden Building Blocks', 8, 8, 15, 1),
('SKU-109', 'Car Microfiber Cloth', 9, 9, 40, 0),
('SKU-110', 'SQL Server 2025 Guide', 10, 10, 10, 1);

INSERT INTO Inventory (SKU, WarehouseID, Quantity) VALUES 
('SKU-101', 1, 45), ('SKU-102', 2, 80), ('SKU-103', 3, 60),
('SKU-104', 4, 22), ('SKU-105', 5, 150), ('SKU-106', 6, 95),
('SKU-107', 7, 30), ('SKU-108', 8, 5), ('SKU-109', 9, 110),
('SKU-110', 10, 0);
GO

-- ==========================================
-- TASK 3B: FOUR DELIBERATELY FAILING INSERTS
-- ==========================================

-- 1. Duplicate Primary Key (Fails PK constraint on SKU)
INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID, ReorderLevel)
VALUES ('SKU-101', 'Duplicate Mouse', 1, 1, 10);

-- 2. Missing Parent Key (Fails FK constraint: SupplierID 999 does not exist)
INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID, ReorderLevel)
VALUES ('SKU-999', 'Ghost Item', 1, 999, 10);

-- 3. Negative Quantity (Fails CHECK constraint: Quantity >= 0)
INSERT INTO Inventory (SKU, WarehouseID, Quantity)
VALUES ('SKU-101', 2, -5);

-- 4. NULL in Mandatory Column (Fails NOT NULL constraint on ProductName)
INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID, ReorderLevel)
VALUES ('SKU-111', NULL, 1, 1, 10);
GO

-- ==========================================
-- TASK 4: UPDATE & DELETE WITH BEFORE/AFTER
-- ==========================================

-- A. Correct a Supplier Phone Number
SELECT SupplierID, SupplierName, SupplierPhone FROM Suppliers WHERE SupplierID = 1; -- Before

UPDATE Suppliers
SET SupplierPhone = '9998887770'
WHERE SupplierID = 1;

SELECT SupplierID, SupplierName, SupplierPhone FROM Suppliers WHERE SupplierID = 1; -- After

-- B. Remove Discontinued SKUs (ON DELETE CASCADE removes matching Inventory rows)
SELECT SKU, ProductName, IsDiscontinued FROM Products WHERE IsDiscontinued = 1; -- Before

DELETE FROM Products
WHERE IsDiscontinued = 1;

SELECT SKU, ProductName, IsDiscontinued FROM Products WHERE IsDiscontinued = 1; -- After
GO
