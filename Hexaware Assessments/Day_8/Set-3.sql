CREATE DATABASE Day08Retail;
GO

USE Day08Retail;
GO

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL REFERENCES Categories(CategoryID),
    Stock INT NOT NULL CHECK (Stock >= 0),
    UnitPrice DECIMAL(12,2) NOT NULL CHECK (UnitPrice > 0)
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Status VARCHAR(20) NOT NULL
);

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL REFERENCES Orders(OrderID),
    ProductID INT NOT NULL REFERENCES Products(ProductID),
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(12,2) NOT NULL
);

INSERT INTO Categories VALUES
(1,'Electronics'),
(2,'Books'),
(3,'Furniture');

INSERT INTO Products VALUES
(1,'Laptop',1,20,50000),
(2,'Mouse',1,100,500),
(3,'Keyboard',1,50,1500),
(4,'SQL Book',2,30,800),
(5,'Python Book',2,60,900),
(6,'Chair',3,15,5000),
(7,'Desk',3,25,8000);

INSERT INTO Orders (OrderDate,Status) VALUES
('2026-01-05','Paid'),
('2026-01-15','Paid'),
('2026-02-05','Paid'),
('2026-02-20','Paid'),
('2026-03-10','Paid');

INSERT INTO OrderItems (
    OrderID,ProductID,Quantity,UnitPrice
)
VALUES
(1,1,2,50000),
(1,2,5,500),
(2,3,4,1500),
(2,4,10,800),
(3,1,1,50000),
(3,5,8,900),
(4,2,10,500),
(4,6,2,5000),
(5,3,6,1500),
(5,7,3,8000);
GO

CREATE PROCEDURE ReserveStock
    @ProductID INT,
    @Quantity INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Quantity IS NULL OR @Quantity <= 0
            THROW 50021, 'Invalid quantity.', 1;

        DECLARE @UnitPrice DECIMAL(12,2);

        UPDATE Products
        SET Stock = Stock - @Quantity
        WHERE ProductID = @ProductID
          AND Stock >= @Quantity;

        IF @@ROWCOUNT <> 1
            THROW 50022, 'Product not found or insufficient stock.', 1;

        SELECT @UnitPrice = UnitPrice
        FROM Products
        WHERE ProductID = @ProductID;

        INSERT INTO Orders (Status)
        VALUES ('Reserved');

        DECLARE @OrderID INT = CONVERT(INT,SCOPE_IDENTITY());

        INSERT INTO OrderItems (
            OrderID,ProductID,Quantity,UnitPrice
        )
        VALUES (
            @OrderID,@ProductID,@Quantity,@UnitPrice
        );

        COMMIT TRANSACTION;

        SELECT @OrderID AS ReservedOrderID;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

SELECT * FROM Products;

EXEC ReserveStock
    @ProductID = 1,
    @Quantity = 2;

SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderItems;

BEGIN TRY
    EXEC ReserveStock
        @ProductID = 1,
        @Quantity = 1000;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderItems;
GO

CREATE PROCEDURE ReleaseReservedStock
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Orders
        SET Status = 'PaymentFailed'
        WHERE OrderID = @OrderID
          AND Status = 'Reserved';

        IF @@ROWCOUNT <> 1
            THROW 50023, 'Order is not reserved.', 1;

        WITH ReleaseQuantities AS (
            SELECT
                ProductID,
                SUM(Quantity) AS Quantity
            FROM OrderItems
            WHERE OrderID = @OrderID
            GROUP BY ProductID
        )
        UPDATE p
        SET p.Stock = p.Stock + r.Quantity
        FROM Products p
        JOIN ReleaseQuantities r
          ON p.ProductID = r.ProductID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

DECLARE @ReservedOrderID INT = (
    SELECT MAX(OrderID)
    FROM Orders
    WHERE Status = 'Reserved'
);

IF @ReservedOrderID IS NOT NULL
    EXEC ReleaseReservedStock @ReservedOrderID;

SELECT * FROM Products;
SELECT * FROM Orders;

SELECT
    p.ProductID,
    p.ProductName,
    p.Stock,
    c.CategoryName
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
WHERE p.Stock < (
    SELECT AVG(CAST(p2.Stock AS DECIMAL(12,2)))
    FROM Products p2
    WHERE p2.CategoryID = p.CategoryID
)
ORDER BY c.CategoryName,p.Stock;

WITH ProductSales AS (
    SELECT
        p.ProductID,
        p.ProductName,
        p.CategoryID,
        COALESCE(
            SUM(
                CASE
                    WHEN o.Status = 'Paid'
                    THEN oi.Quantity * oi.UnitPrice
                    ELSE 0
                END
            ),0
        ) AS SalesRevenue
    FROM Products p
    LEFT JOIN OrderItems oi
      ON p.ProductID = oi.ProductID
    LEFT JOIN Orders o
      ON oi.OrderID = o.OrderID
    GROUP BY
        p.ProductID,p.ProductName,p.CategoryID
),
RankedProducts AS (
    SELECT
        ProductID,
        ProductName,
        CategoryID,
        SalesRevenue,
        ROW_NUMBER() OVER (
            PARTITION BY CategoryID
            ORDER BY SalesRevenue DESC,ProductID
        ) AS SalesRank
    FROM ProductSales
)
SELECT
    c.CategoryName,
    r.ProductName,
    r.SalesRevenue,
    r.SalesRank
FROM RankedProducts r
JOIN Categories c ON r.CategoryID = c.CategoryID
WHERE r.SalesRank <= 3
ORDER BY c.CategoryName,r.SalesRank;

WITH MonthlySales AS (
    SELECT
        oi.ProductID,
        DATEFROMPARTS(
            YEAR(o.OrderDate),
            MONTH(o.OrderDate),
            1
        ) AS SalesMonth,
        SUM(oi.Quantity * oi.UnitPrice) AS SalesRevenue
    FROM OrderItems oi
    JOIN Orders o ON oi.OrderID = o.OrderID
    WHERE o.Status = 'Paid'
    GROUP BY
        oi.ProductID,
        DATEFROMPARTS(
            YEAR(o.OrderDate),
            MONTH(o.OrderDate),
            1
        )
),
SalesComparison AS (
    SELECT
        ProductID,
        SalesMonth,
        SalesRevenue,
        LAG(SalesMonth) OVER (
            PARTITION BY ProductID
            ORDER BY SalesMonth
        ) AS PreviousSalesMonth,
        LAG(SalesRevenue) OVER (
            PARTITION BY ProductID
            ORDER BY SalesMonth
        ) AS PreviousSales,
        LEAD(SalesRevenue) OVER (
            PARTITION BY ProductID
            ORDER BY SalesMonth
        ) AS NextSales
    FROM MonthlySales
)
SELECT
    p.ProductName,
    s.SalesMonth,
    s.SalesRevenue,
    s.PreviousSalesMonth,
    s.PreviousSales,
    CASE
        WHEN s.PreviousSalesMonth =
             DATEADD(MONTH,-1,s.SalesMonth)
        THEN s.SalesRevenue - s.PreviousSales
        ELSE NULL
    END AS MonthlyChange,
    s.NextSales
FROM SalesComparison s
JOIN Products p ON s.ProductID = p.ProductID
ORDER BY p.ProductName,s.SalesMonth;

