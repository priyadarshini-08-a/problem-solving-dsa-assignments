CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

-- 1. Categories
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Suppliers
CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(150) NOT NULL,
    SupplierPhone VARCHAR(15) NOT NULL UNIQUE
);

-- 3. Warehouses
CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL UNIQUE,
    City VARCHAR(100) NOT NULL
);

-- 4. Products
CREATE TABLE Products (
    SKU VARCHAR(20) PRIMARY KEY,
    ProductName VARCHAR(150) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    ReorderLevel INT NOT NULL DEFAULT 10 CHECK (ReorderLevel >= 0),
    IsDiscontinued BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) 
        REFERENCES Categories(CategoryID) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierID) 
        REFERENCES Suppliers(SupplierID) ON UPDATE CASCADE ON DELETE NO ACTION
);

-- 5. Inventory
CREATE TABLE Inventory (
    InventoryID INT IDENTITY(1,1) PRIMARY KEY,
    SKU VARCHAR(20) NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 0 CHECK (Quantity >= 0),
    CONSTRAINT UQ_SKU_Warehouse UNIQUE (SKU, WarehouseID),
    CONSTRAINT FK_Inventory_Products FOREIGN KEY (SKU) 
        REFERENCES Products(SKU) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Warehouses FOREIGN KEY (WarehouseID) 
        REFERENCES Warehouses(WarehouseID) ON UPDATE CASCADE ON DELETE NO ACTION
);
GO
