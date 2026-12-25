IF DB_ID('Day09_Set1') IS NULL
    CREATE DATABASE Day09_Set1;
GO

USE Day09_Set1;
GO

DROP PROCEDURE IF EXISTS dbo.usp_PlaceOrder;
DROP PROCEDURE IF EXISTS dbo.usp_PendingOrderFollowUps_Cursor;
DROP TYPE IF EXISTS dbo.OrderLineType;
DROP FUNCTION IF EXISTS dbo.fn_OrderTotalWithTax;
DROP FUNCTION IF EXISTS dbo.fn_CustomerOrders;
DROP VIEW IF EXISTS dbo.vw_active_products;
DROP VIEW IF EXISTS dbo.vw_order_summary;
DROP VIEW IF EXISTS dbo.vw_low_stock;
DROP TABLE IF EXISTS dbo.FollowUps, dbo.OrderLines, dbo.Orders, dbo.Products, dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(60) NOT NULL
);

CREATE TABLE dbo.Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(60) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    Supplier VARCHAR(60) NOT NULL,
    StockQty INT NOT NULL CHECK (StockQty >= 0),
    ReorderLevel INT NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY(1001,1) PRIMARY KEY,
    CustomerID INT NOT NULL REFERENCES dbo.Customers(CustomerID),
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending'
);

CREATE TABLE dbo.OrderLines (
    OrderID INT NOT NULL REFERENCES dbo.Orders(OrderID),
    ProductID INT NOT NULL REFERENCES dbo.Products(ProductID),
    Qty INT NOT NULL CHECK (Qty > 0),
    UnitPrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (OrderID, ProductID)
);

CREATE TABLE dbo.FollowUps (
    FollowUpID INT IDENTITY PRIMARY KEY,
    OrderID INT NOT NULL REFERENCES dbo.Orders(OrderID),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Note VARCHAR(100) NOT NULL
);
GO

INSERT dbo.Customers
VALUES
(1,'Asha'),
(2,'Ravi');

INSERT dbo.Products
(ProductID,ProductName,Price,CostPrice,Supplier,StockQty,ReorderLevel)
VALUES
(1,'Rice 5kg',450,380,'AgroCo',50,10),
(2,'Oil 1L',160,130,'PureOil',8,10),
(3,'Sugar 1kg',48,40,'SweetMills',100,20);

INSERT dbo.Orders (CustomerID,OrderDate,Status)
VALUES
(1,DATEADD(DAY,-5,SYSDATETIME()),'Pending'),
(2,DATEADD(DAY,-4,SYSDATETIME()),'Pending'),
(1,SYSDATETIME(),'Shipped');

INSERT dbo.OrderLines
VALUES
(1001,1,2,450),
(1002,3,5,48),
(1003,2,1,160);
GO

CREATE VIEW dbo.vw_order_summary
AS
SELECT
    o.OrderID,
    o.CustomerID,
    c.CustomerName,
    o.OrderDate,
    o.Status,
    SUM(ol.Qty * ol.UnitPrice) AS OrderTotal
FROM dbo.Orders o
JOIN dbo.Customers c
    ON c.CustomerID = o.CustomerID
JOIN dbo.OrderLines ol
    ON ol.OrderID = o.OrderID
GROUP BY
    o.OrderID,
    o.CustomerID,
    c.CustomerName,
    o.OrderDate,
    o.Status;
GO

CREATE VIEW dbo.vw_low_stock
AS
SELECT
    ProductID,
    ProductName,
    Price,
    StockQty,
    ReorderLevel
FROM dbo.Products
WHERE StockQty <= ReorderLevel;
GO

CREATE VIEW dbo.vw_active_products
AS
SELECT
    ProductID,
    ProductName,
    Price,
    CostPrice,
    Supplier,
    StockQty,
    ReorderLevel,
    IsActive
FROM dbo.Products
WHERE IsActive = 1
WITH CHECK OPTION;
GO

UPDATE dbo.vw_active_products
SET Price = 455
WHERE ProductID = 1;
GO

CREATE TYPE dbo.OrderLineType AS TABLE (
    ProductID INT NOT NULL PRIMARY KEY,
    Qty INT NOT NULL CHECK(Qty > 0)
);
GO

CREATE PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @Lines dbo.OrderLineType READONLY,
    @OrderID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Customers
            WHERE CustomerID = @CustomerID
        )
            THROW 50001, 'Customer does not exist.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM @Lines
        )
            THROW 50002, 'Order needs at least one line.', 1;

        IF EXISTS (
            SELECT 1
            FROM @Lines l
            LEFT JOIN dbo.Products p
                ON p.ProductID = l.ProductID
            WHERE p.ProductID IS NULL
               OR p.IsActive = 0
               OR p.StockQty < l.Qty
        )
            THROW 50003, 'Product missing, inactive, or insufficient stock.', 1;

        INSERT dbo.Orders(CustomerID)
        VALUES(@CustomerID);

        SET @OrderID = CONVERT(INT,SCOPE_IDENTITY());

        INSERT dbo.OrderLines(OrderID,ProductID,Qty,UnitPrice)
        SELECT
            @OrderID,
            l.ProductID,
            l.Qty,
            p.Price
        FROM @Lines l
        JOIN dbo.Products p
            ON p.ProductID = l.ProductID;

        UPDATE p
        SET StockQty = p.StockQty - l.Qty
        FROM dbo.Products p
        JOIN @Lines l
            ON l.ProductID = p.ProductID;

        COMMIT;
    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;

        THROW;
    END CATCH
END;
GO

CREATE FUNCTION dbo.fn_OrderTotalWithTax(
    @OrderID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @total DECIMAL(12,2);

    SELECT
        @total = COALESCE(SUM(Qty * UnitPrice),0) * 1.18
    FROM dbo.OrderLines
    WHERE OrderID = @OrderID;

    RETURN @total;
END;
GO

CREATE FUNCTION dbo.fn_CustomerOrders(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.OrderID,
        o.OrderDate,
        o.Status,
        COALESCE(SUM(ol.Qty * ol.UnitPrice),0) AS Subtotal
    FROM dbo.Orders o
    LEFT JOIN dbo.OrderLines ol
        ON ol.OrderID = o.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY
        o.OrderID,
        o.OrderDate,
        o.Status
);
GO

SELECT
    OrderID,
    dbo.fn_OrderTotalWithTax(OrderID) AS TotalWithTax
FROM dbo.Orders;

SELECT *
FROM dbo.fn_CustomerOrders(1);
GO

CREATE PROCEDURE dbo.usp_PendingOrderFollowUps_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id INT;

    DECLARE pending_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT OrderID
        FROM dbo.Orders
        WHERE Status = 'Pending'
          AND OrderDate < DATEADD(DAY,-3,SYSDATETIME());

    OPEN pending_cursor;

    FETCH NEXT FROM pending_cursor INTO @id;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.FollowUps
            WHERE OrderID = @id
              AND Note = 'Pending over 3 days'
        )
        BEGIN
            INSERT dbo.FollowUps(OrderID,Note)
            VALUES(@id,'Pending over 3 days');
        END

        FETCH NEXT FROM pending_cursor INTO @id;
    END

    CLOSE pending_cursor;
    DEALLOCATE pending_cursor;
END;
GO

-- Set-based equivalent

INSERT dbo.FollowUps(OrderID,Note)
SELECT
    o.OrderID,
    'Pending over 3 days'
FROM dbo.Orders o
WHERE o.Status = 'Pending'
  AND o.OrderDate < DATEADD(DAY,-3,SYSDATETIME())
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.FollowUps f
      WHERE f.OrderID = o.OrderID
        AND f.Note = 'Pending over 3 days'
  );
GO