CREATE DATABASE BankBranchDB;
GO

USE BankBranchDB;
GO

-- 1. Branches
CREATE TABLE Branches (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchCode VARCHAR(15) NOT NULL UNIQUE,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL
);

-- 2. Relationship Managers
CREATE TABLE RelationshipManagers (
    RM_ID INT IDENTITY(100,1) PRIMARY KEY,
    RMName VARCHAR(120) NOT NULL,
    RMPhone VARCHAR(15) NOT NULL UNIQUE,
    BranchID INT NOT NULL,
    CONSTRAINT FK_RM_Branches FOREIGN KEY (BranchID)
        REFERENCES Branches(BranchID) ON UPDATE CASCADE ON DELETE NO ACTION
);

-- 3. Customers
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1000,1) PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL,
    StreetAddress VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    PinCode VARCHAR(10) NOT NULL
);

-- 4. Accounts
-- Cascading Justification:
-- ON DELETE NO ACTION on Customer/Branch/RM prevents accidental deletion of active financial accounts.
-- ON UPDATE NO ACTION keeps historical financial identifiers stable.
CREATE TABLE Accounts (
    AccountID INT IDENTITY(5000,1) PRIMARY KEY,
    AccountNumber VARCHAR(20) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    RM_ID INT NOT NULL,
    AccountType VARCHAR(20) NOT NULL CHECK (AccountType IN ('Savings', 'Current', 'Salary')),
    Balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    OpenedDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    Status VARCHAR(15) NOT NULL DEFAULT 'Active' CHECK (Status IN ('Active', 'Dormant', 'Closed')),
    CONSTRAINT CHK_Savings_Balance CHECK (AccountType <> 'Savings' OR Balance >= 0),
    CONSTRAINT FK_Accounts_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID) ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_Accounts_Branches FOREIGN KEY (BranchID)
        REFERENCES Branches(BranchID) ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_Accounts_RM FOREIGN KEY (RM_ID)
        REFERENCES RelationshipManagers(RM_ID) ON UPDATE NO ACTION ON DELETE NO ACTION
);

-- 5. Transactions
-- ON DELETE CASCADE on AccountID ensures child transaction logs are removed if a test/draft account is purged.
CREATE TABLE Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionText VARCHAR(255) NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Transactions_Accounts FOREIGN KEY (AccountID)
        REFERENCES Accounts(AccountID) ON UPDATE CASCADE ON DELETE CASCADE
);
GO
