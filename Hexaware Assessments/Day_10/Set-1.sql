IF DB_ID('Day10_Set1') IS NULL CREATE DATABASE Day10_Set1;
GO
USE Day10_Set1;
GO

DROP TRIGGER IF EXISTS dbo.trg_Products_PriceAudit;
DROP TRIGGER IF EXISTS dbo.trg_product_price_Validate;
DROP VIEW IF EXISTS dbo.product_price;
DROP TABLE IF EXISTS dbo.price_audit, dbo.price_rejected, dbo.Products;
GO

CREATE TABLE dbo.Products
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(60) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.price_audit
(
    AuditID INT IDENTITY PRIMARY KEY,
    ProductID INT NOT NULL,
    OldPrice DECIMAL(10,2) NOT NULL,
    NewPrice DECIMAL(10,2) NOT NULL,
    ChangedBy SYSNAME NOT NULL,
    ChangedAt DATETIME2 NOT NULL
);

CREATE TABLE dbo.price_rejected
(
    RejectedID INT IDENTITY PRIMARY KEY,
    ProductID INT NOT NULL,
    AttemptedPrice DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    AttemptedBy SYSNAME NOT NULL,
    AttemptedAt DATETIME2 NOT NULL,
    Reason VARCHAR(200) NOT NULL
);
GO

INSERT dbo.Products VALUES
(1,'Rice',450,380),
(2,'Oil',160,130),
(3,'Sugar',48,40);
GO

CREATE VIEW dbo.product_price AS
SELECT ProductID, Price, CostPrice
FROM dbo.Products;
GO

CREATE TRIGGER dbo.trg_Products_PriceAudit
ON dbo.Products
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT dbo.price_audit
        (ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt)
    SELECT i.ProductID, d.Price, i.Price, ORIGINAL_LOGIN(), SYSDATETIME()
    FROM inserted i
    JOIN deleted d ON d.ProductID = i.ProductID
    WHERE i.Price <> d.Price;
END;
GO

CREATE TRIGGER dbo.trg_product_price_Validate
ON dbo.product_price
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT dbo.price_rejected
        (ProductID, AttemptedPrice, CostPrice, AttemptedBy, AttemptedAt, Reason)
    SELECT i.ProductID, i.Price, p.CostPrice, ORIGINAL_LOGIN(),
           SYSDATETIME(), 'Attempted price was below cost'
    FROM inserted i
    JOIN dbo.Products p ON p.ProductID = i.ProductID
    WHERE i.Price < p.CostPrice;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.Products p ON p.ProductID = i.ProductID
        WHERE i.Price < p.CostPrice
    )
        THROW 51001, 'Price cannot be lower than cost.', 1;

    UPDATE p
       SET p.Price = i.Price
    FROM dbo.Products p
    JOIN inserted i ON i.ProductID = p.ProductID;
END;
GO

-- Single-row update
UPDATE dbo.product_price
SET Price = 460
WHERE ProductID = 1;

-- Multi-row update
UPDATE dbo.product_price
SET Price = Price + 5
WHERE ProductID IN (2, 3);

SELECT * FROM dbo.price_audit ORDER BY AuditID;

-- Rejected update; error is expected
BEGIN TRY
    UPDATE dbo.product_price
    SET Price = 100
    WHERE ProductID = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ExpectedError;
END CATCH;

SELECT * FROM dbo.price_rejected ORDER BY RejectedID;
SELECT * FROM dbo.Products ORDER BY ProductID;