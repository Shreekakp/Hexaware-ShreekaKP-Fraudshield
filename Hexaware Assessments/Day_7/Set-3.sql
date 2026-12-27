CREATE DATABASE Day07Retail;
GO

USE Day07Retail;
GO

CREATE TABLE Stores (
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(100),
    Region VARCHAR(50)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100),
    ManagerID INT NULL REFERENCES Employees(EmployeeID),
    StoreID INT REFERENCES Stores(StoreID)
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    CustomerID INT REFERENCES Customers(CustomerID),
    StoreID INT REFERENCES Stores(StoreID),
    SaleDate DATE
);

CREATE TABLE SaleItems (
    SaleItemID INT PRIMARY KEY,
    SaleID INT REFERENCES Sales(SaleID),
    ProductID INT REFERENCES Products(ProductID),
    Quantity INT,
    UnitPrice DECIMAL(12,2)
);

CREATE TABLE [Returns] (
    ReturnID INT PRIMARY KEY,
    SaleItemID INT REFERENCES SaleItems(SaleItemID),
    ReturnQuantity INT,
    ReturnDate DATE
);

CREATE TABLE Refunds (
    RefundID INT PRIMARY KEY,
    ReturnID INT NULL REFERENCES [Returns](ReturnID),
    RefundAmount DECIMAL(12,2),
    RefundDate DATE
);

INSERT INTO Stores VALUES
(1,'Chennai Central','South'),
(2,'Madurai','South'),
(3,'Bangalore','South'),
(4,'Mumbai','West');

INSERT INTO Customers VALUES
(1,'Ravi'),(2,'Priya'),(3,'Arun'),(4,'Divya');

INSERT INTO Products VALUES
(1,'Laptop'),(2,'Mouse'),(3,'Book'),(4,'Chair');

INSERT INTO Employees VALUES
(1,'Manager',NULL,1);

INSERT INTO Employees VALUES
(2,'Ramesh',1,1),
(3,'Meena',1,2),
(4,'Kiran',2,3);

INSERT INTO Sales VALUES
(101,1,1,'2026-01-01'),
(102,2,2,'2026-01-03'),
(103,3,3,'2026-01-05'),
(104,1,4,'2026-01-07');

INSERT INTO SaleItems VALUES
(1,101,1,5,50000),
(2,101,2,10,500),
(3,102,1,4,50000),
(4,102,3,20,300),
(5,103,4,8,5000),
(6,104,2,6,500);

INSERT INTO [Returns] VALUES
(1,1,1,'2026-01-10'),
(2,2,2,'2026-01-11'),
(3,3,1,'2026-01-12'),
(4,5,1,'2026-01-13'),
(5,6,1,'2026-01-14');

INSERT INTO Refunds VALUES
(1,1,50000,'2026-01-15'),
(2,2,1000,'2026-01-15'),
(3,3,50000,'2026-01-16'),
(4,4,5000,'2026-01-17');

SELECT
    p.ProductName,
    SUM(si.Quantity) AS SoldQuantity,
    COALESCE(r.ReturnedQuantity,0) AS ReturnedQuantity,
    ROUND(
        100.0 * COALESCE(r.ReturnedQuantity,0) /
        NULLIF(SUM(si.Quantity),0),
        2
    ) AS ReturnRate
FROM Products p
JOIN SaleItems si ON p.ProductID = si.ProductID
LEFT JOIN (
    SELECT
        si2.ProductID,
        SUM(r2.ReturnQuantity) AS ReturnedQuantity
    FROM [Returns] r2
    JOIN SaleItems si2 ON r2.SaleItemID = si2.SaleItemID
    GROUP BY si2.ProductID
) r ON p.ProductID = r.ProductID
GROUP BY p.ProductID,p.ProductName,r.ReturnedQuantity
HAVING 100.0 * COALESCE(r.ReturnedQuantity,0) /
       NULLIF(SUM(si.Quantity),0) > 10;

SELECT DISTINCT
    c.CustomerName
FROM Customers c
JOIN Sales s ON c.CustomerID = s.CustomerID
JOIN SaleItems si ON s.SaleID = si.SaleID
JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
WHERE f.RefundID IS NULL;

SELECT TOP 1
    st.StoreName,
    SUM(f.RefundAmount) AS TotalRefund
FROM Stores st
JOIN Sales s ON st.StoreID = s.StoreID
JOIN SaleItems si ON s.SaleID = si.SaleID
JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
JOIN Refunds f ON r.ReturnID = f.ReturnID
GROUP BY st.StoreID,st.StoreName
ORDER BY TotalRefund DESC,st.StoreID;

SELECT
    e.EmployeeName,
    m.EmployeeName AS ManagerName
FROM Employees e
LEFT JOIN Employees m ON e.ManagerID = m.EmployeeID;

SELECT
    p.ProductName,
    SUM(r.ReturnQuantity) AS TotalReturned
FROM Products p
JOIN SaleItems si ON p.ProductID = si.ProductID
JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
GROUP BY p.ProductID,p.ProductName
ORDER BY TotalReturned DESC;

SELECT
    st.StoreName,
    COUNT(DISTINCT r.ReturnID) AS ReturnCount
FROM Stores st
LEFT JOIN Sales s ON st.StoreID = s.StoreID
LEFT JOIN SaleItems si ON s.SaleID = si.SaleID
LEFT JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
GROUP BY st.StoreID,st.StoreName;

SELECT
    c.CustomerName,
    COUNT(DISTINCT r.ReturnID) AS TotalReturns
FROM Customers c
JOIN Sales s ON c.CustomerID = s.CustomerID
JOIN SaleItems si ON s.SaleID = si.SaleID
JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
GROUP BY c.CustomerID,c.CustomerName;

SELECT
    p.ProductName,
    SUM(si.Quantity * si.UnitPrice) AS SalesRevenue
FROM Products p
JOIN SaleItems si ON p.ProductID = si.ProductID
GROUP BY p.ProductID,p.ProductName
ORDER BY SalesRevenue DESC;

SELECT
    r.ReturnID,
    r.ReturnDate
FROM [Returns] r
LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
WHERE f.RefundID IS NULL;

SELECT
    st.StoreName,
    COALESCE(SUM(f.RefundAmount),0) AS TotalRefund
FROM Stores st
LEFT JOIN Sales s ON st.StoreID = s.StoreID
LEFT JOIN SaleItems si ON s.SaleID = si.SaleID
LEFT JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
GROUP BY st.StoreID,st.StoreName
ORDER BY TotalRefund DESC;

SELECT ProductName
FROM Products
WHERE ProductID IN (
    SELECT si.ProductID
    FROM SaleItems si
    JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
);

SELECT ReturnID
FROM [Returns]
WHERE ReturnID NOT IN (
    SELECT ReturnID
    FROM Refunds
);

SELECT ReturnID
FROM [Returns]
WHERE NOT EXISTS (
    SELECT 1
    FROM Refunds f
    WHERE f.ReturnID = [Returns].ReturnID
);

WITH StoreRefunds AS (
    SELECT
        st.StoreID,
        st.StoreName,
        st.Region,
        COALESCE(SUM(f.RefundAmount),0) AS TotalRefund
    FROM Stores st
    LEFT JOIN Sales s ON st.StoreID = s.StoreID
    LEFT JOIN SaleItems si ON s.SaleID = si.SaleID
    LEFT JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
    LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
    GROUP BY st.StoreID,st.StoreName,st.Region
)
SELECT
    a.StoreName,
    a.Region,
    a.TotalRefund
FROM StoreRefunds a
WHERE a.TotalRefund > ANY (
    SELECT b.TotalRefund
    FROM StoreRefunds b
    WHERE b.Region = a.Region
      AND b.StoreID <> a.StoreID
);

WITH StoreRefunds AS (
    SELECT
        st.StoreID,
        st.StoreName,
        st.Region,
        COALESCE(SUM(f.RefundAmount),0) AS TotalRefund
    FROM Stores st
    LEFT JOIN Sales s ON st.StoreID = s.StoreID
    LEFT JOIN SaleItems si ON s.SaleID = si.SaleID
    LEFT JOIN [Returns] r ON si.SaleItemID = r.SaleItemID
    LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
    GROUP BY st.StoreID,st.StoreName,st.Region
)
SELECT
    a.StoreName,
    a.Region,
    a.TotalRefund
FROM StoreRefunds a
WHERE EXISTS (
    SELECT 1
    FROM StoreRefunds b
    WHERE b.Region = a.Region
      AND b.StoreID <> a.StoreID
)
AND a.TotalRefund > ALL (
    SELECT b.TotalRefund
    FROM StoreRefunds b
    WHERE b.Region = a.Region
      AND b.StoreID <> a.StoreID
);

SELECT
    p.ProductName,
    (
        SELECT SUM(r.ReturnQuantity)
        FROM [Returns] r
        JOIN SaleItems si ON r.SaleItemID = si.SaleItemID
        WHERE si.ProductID = p.ProductID
    ) AS ReturnedQuantity
FROM Products p
WHERE p.ProductID IN (
    SELECT si2.ProductID
    FROM SaleItems si2
    WHERE si2.SaleItemID IN (
        SELECT r2.SaleItemID
        FROM [Returns] r2
    )
);

SELECT
    st.StoreName,
    (
        SELECT SUM(f.RefundAmount)
        FROM Refunds f
        JOIN [Returns] r ON f.ReturnID = r.ReturnID
        JOIN SaleItems si ON r.SaleItemID = si.SaleItemID
        JOIN Sales s ON si.SaleID = s.SaleID
        WHERE s.StoreID = st.StoreID
    ) AS TotalRefund
FROM Stores st
WHERE st.StoreID IN (
    SELECT s2.StoreID
    FROM Sales s2
    WHERE EXISTS (
        SELECT 1
        FROM SaleItems si2
        JOIN [Returns] r2 ON si2.SaleItemID = r2.SaleItemID
        WHERE si2.SaleID = s2.SaleID
    )
);
