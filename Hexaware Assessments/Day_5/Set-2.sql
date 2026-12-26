CREATE DATABASE BankAssignment;
GO

USE BankAssignment;
GO

CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Branch (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Manager (
    ManagerID INT IDENTITY(1,1) PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,
    BranchID INT NOT NULL,
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);

CREATE TABLE AccountType (
    TypeID INT IDENTITY(1,1) PRIMARY KEY,
    TypeName VARCHAR(30) UNIQUE NOT NULL
);

CREATE TABLE [Account] (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    TypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NULL,
    OpenedDate DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    Balance DECIMAL(14,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (TypeID) REFERENCES AccountType(TypeID),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    FOREIGN KEY (ManagerID) REFERENCES Manager(ManagerID)
        ON DELETE SET NULL
);

CREATE TABLE AccountTransaction (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionText VARCHAR(200) NOT NULL,
    OccurredAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (AccountID) REFERENCES [Account](AccountID)
);
GO

CREATE TRIGGER AccountSavingsCheckInsert
ON [Account]
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN AccountType t ON t.TypeID = i.TypeID
        WHERE t.TypeName = 'Savings'
          AND i.Balance < 0
    )
    BEGIN
        THROW 50001, 'Savings balance cannot be negative.', 1;
    END;
END;
GO

CREATE TRIGGER AccountSavingsCheckUpdate
ON [Account]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN AccountType t ON t.TypeID = i.TypeID
        WHERE t.TypeName = 'Savings'
          AND i.Balance < 0
    )
    BEGIN
        THROW 50002, 'Savings balance cannot be negative.', 1;
    END;
END;
GO

CREATE TRIGGER AccountTypeNameGuard
ON AccountType
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN [Account] a ON a.TypeID = i.TypeID
        WHERE i.TypeName = 'Savings'
          AND a.Balance < 0
    )
    BEGIN
        THROW 50003, 'Existing balances violate savings rule.', 1;
    END;
END;
GO

CREATE TABLE IdentityTest (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Note VARCHAR(20)
);

INSERT INTO IdentityTest (Note)
VALUES ('one'), ('two');

BEGIN TRANSACTION;

DELETE FROM IdentityTest;

INSERT INTO IdentityTest (Note)
VALUES ('after delete');

SELECT * FROM IdentityTest;

ROLLBACK TRANSACTION;

BEGIN TRANSACTION;

TRUNCATE TABLE IdentityTest;

INSERT INTO IdentityTest (Note)
VALUES ('after truncate');

SELECT * FROM IdentityTest;

ROLLBACK TRANSACTION;

BEGIN TRANSACTION;

DROP TABLE IdentityTest;

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'IdentityTest';

ROLLBACK TRANSACTION;

SELECT * FROM IdentityTest;

DROP TABLE IdentityTest;

INSERT INTO Branch (BranchName)
VALUES ('Central'), ('North');

INSERT INTO Manager (ManagerName, BranchID)
VALUES ('Maya', 1), ('Alex', 2);

INSERT INTO AccountType (TypeName)
VALUES ('Savings'), ('Current');

INSERT INTO Customer (CustomerName, Address)
VALUES
('Asha', '12 Main St'),
('Ben', '24 Oak St'),
('Cara', '36 Park St');

INSERT INTO [Account] (
    AccountNumber, CustomerID, TypeID,
    BranchID, ManagerID, OpenedDate, Balance
)
VALUES
(
    'A001', 1, 1, 1, 1,
    DATEADD(MONTH, -4, CAST(GETDATE() AS DATE)), 12000
),
(
    'A002', 2, 2, 2, 2,
    DATEADD(MONTH, -2, CAST(GETDATE() AS DATE)), 8000
),
(
    'A003', 3, 1, 1, 1,
    CAST(GETDATE() AS DATE), 15000
);

UPDATE [Account]
SET Balance = 12500
WHERE AccountNumber = 'A001';

INSERT INTO [Account] (
    AccountNumber, CustomerID, TypeID,
    BranchID, ManagerID, Balance
)
VALUES ('TEMP', 1, 1, 1, 1, 100);

DELETE FROM [Account]
WHERE AccountNumber = 'TEMP';

INSERT INTO AccountTransaction (AccountID, TransactionText)
VALUES
(1, 'Deposit'),
(2, 'Withdrawal'),
(3, 'Transfer');

SELECT * FROM [Account];

DECLARE @quarter DATE;
DECLARE @end DATE;

SET @quarter = DATEADD(
    QUARTER,
    DATEDIFF(QUARTER, 0, GETDATE()) - 1,
    0
);

SET @end = DATEADD(QUARTER, 1, @quarter);

SELECT AccountNumber, OpenedDate, Balance
FROM [Account]
WHERE OpenedDate >= @quarter
  AND OpenedDate < @end
  AND Balance > 5000
  AND (BranchID = 1 OR BranchID = 2)
  AND TypeID IN (1, 2);
