SELECT p.ProductID, p.ProductName,
       100.0 * COUNT(DISTINCT r.OrderItemID) / NULLIF(COUNT(DISTINCT oi.OrderItemID), 0) AS ReturnRate
FROM Products p
INNER JOIN OrderItems oi ON p.ProductID = oi.ProductID
LEFT JOIN Returns r ON oi.OrderItemID = r.OrderItemID
GROUP BY p.ProductID, p.ProductName
HAVING 100.0 * COUNT(DISTINCT r.OrderItemID) / NULLIF(COUNT(DISTINCT oi.OrderItemID), 0) > 10;

SELECT DISTINCT c.CustomerID, c.CustomerName
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
LEFT JOIN Refunds f ON r.ReturnID = f.ReturnID
WHERE f.RefundID IS NULL;

SELECT s.StoreID, s.StoreName, SUM(f.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Orders o ON s.StoreID = o.StoreID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
GROUP BY s.StoreID, s.StoreName
HAVING SUM(f.RefundAmount) >= ALL (
    SELECT SUM(f2.RefundAmount)
    FROM Orders o2
    INNER JOIN OrderItems oi2 ON o2.OrderID = oi2.OrderID
    INNER JOIN Returns r2 ON oi2.OrderItemID = r2.OrderItemID
    INNER JOIN Refunds f2 ON r2.ReturnID = f2.ReturnID
    GROUP BY o2.StoreID
);

SELECT e.EmployeeName AS Employee, m.EmployeeName AS Manager
FROM Employees e
LEFT JOIN Employees m ON e.ManagerID = m.EmployeeID;

SELECT r.ReturnID, p.ProductName, r.ReturnDate
FROM Returns r
INNER JOIN OrderItems oi ON r.OrderItemID = oi.OrderItemID
INNER JOIN Products p ON oi.ProductID = p.ProductID;

SELECT p.ProductID, p.ProductName
FROM Products p
WHERE p.ProductID IN (
    SELECT oi.ProductID
    FROM OrderItems oi
    INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
);

SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.CustomerID = c.CustomerID
);

SELECT p.ProductID, p.ProductName
FROM Products p
WHERE p.ProductID NOT IN (
    SELECT oi.ProductID
    FROM OrderItems oi
    INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
);

SELECT p.ProductID, p.ProductName
FROM Products p
WHERE p.ProductID NOT IN (
    SELECT x.ProductID
    FROM (
        SELECT 1 AS ProductID
        UNION ALL
        SELECT NULL
    ) x
);

SELECT p.ProductID, p.ProductName
FROM Products p
WHERE NOT EXISTS (
    SELECT 1
    FROM OrderItems oi
    INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
    WHERE oi.ProductID = p.ProductID
);

SELECT s.StoreID, s.StoreName, s.RegionID, SUM(f.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Orders o ON s.StoreID = o.StoreID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
GROUP BY s.StoreID, s.StoreName, s.RegionID;

SELECT s.StoreID, s.StoreName, s.RegionID,
       COALESCE((
           SELECT SUM(f.RefundAmount)
           FROM Orders o
           INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
           INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
           INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
           WHERE o.StoreID = s.StoreID
       ), 0) AS TotalRefund
FROM Stores s;

SELECT s.StoreID, s.StoreName, s.RegionID, t.TotalRefund
FROM Stores s
INNER JOIN (
    SELECT o.StoreID, SUM(f.RefundAmount) AS TotalRefund
    FROM Orders o
    INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
    INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
    INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
    GROUP BY o.StoreID
) t ON s.StoreID = t.StoreID
WHERE t.TotalRefund > ANY (
    SELECT SUM(f2.RefundAmount)
    FROM Stores s2
    INNER JOIN Orders o2 ON s2.StoreID = o2.StoreID
    INNER JOIN OrderItems oi2 ON o2.OrderID = oi2.OrderID
    INNER JOIN Returns r2 ON oi2.OrderItemID = r2.OrderItemID
    INNER JOIN Refunds f2 ON r2.ReturnID = f2.ReturnID
    WHERE s2.RegionID = s.RegionID
      AND s2.StoreID <> s.StoreID
    GROUP BY s2.StoreID
);

SELECT s.StoreID, s.StoreName, s.RegionID, t.TotalRefund
FROM Stores s
INNER JOIN (
    SELECT o.StoreID, SUM(f.RefundAmount) AS TotalRefund
    FROM Orders o
    INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
    INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
    INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
    GROUP BY o.StoreID
) t ON s.StoreID = t.StoreID
WHERE t.TotalRefund > ALL (
    SELECT SUM(f2.RefundAmount)
    FROM Stores s2
    INNER JOIN Orders o2 ON s2.StoreID = o2.StoreID
    INNER JOIN OrderItems oi2 ON o2.OrderID = oi2.OrderID
    INNER JOIN Returns r2 ON oi2.OrderItemID = r2.OrderItemID
    INNER JOIN Refunds f2 ON r2.ReturnID = f2.ReturnID
    WHERE s2.RegionID = s.RegionID
      AND s2.StoreID <> s.StoreID
    GROUP BY s2.StoreID
);

SELECT p.ProductID, p.ProductName, COUNT(r.ReturnID) AS ReturnCount
FROM Products p
INNER JOIN OrderItems oi ON p.ProductID = oi.ProductID
INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
GROUP BY p.ProductID, p.ProductName
HAVING COUNT(r.ReturnID) > (
    SELECT AVG(CAST(t.ReturnCount AS DECIMAL(12,2)))
    FROM (
        SELECT oi2.ProductID, COUNT(r2.ReturnID) AS ReturnCount
        FROM OrderItems oi2
        INNER JOIN Returns r2 ON oi2.OrderItemID = r2.OrderItemID
        GROUP BY oi2.ProductID
    ) t
);

SELECT s.StoreID, s.StoreName, SUM(f.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Orders o ON s.StoreID = o.StoreID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN Returns r ON oi.OrderItemID = r.OrderItemID
INNER JOIN Refunds f ON r.ReturnID = f.ReturnID
GROUP BY s.StoreID, s.StoreName
HAVING SUM(f.RefundAmount) > (
    SELECT AVG(CAST(t.TotalRefund AS DECIMAL(12,2)))
    FROM (
        SELECT o2.StoreID, SUM(f2.RefundAmount) AS TotalRefund
        FROM Orders o2
        INNER JOIN OrderItems oi2 ON o2.OrderID = oi2.OrderID
        INNER JOIN Returns r2 ON oi2.OrderItemID = r2.OrderItemID
        INNER JOIN Refunds f2 ON r2.ReturnID = f2.ReturnID
        GROUP BY o2.StoreID
    ) t
);
