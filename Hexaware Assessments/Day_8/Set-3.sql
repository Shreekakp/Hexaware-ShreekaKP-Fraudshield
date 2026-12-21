DROP PROCEDURE IF EXISTS ReserveStock;
DELIMITER //

CREATE PROCEDURE ReserveStock(
    IN p_CustomerID INT,
    IN p_ItemsJson JSON
)
BEGIN
    DECLARE v_OrderID INT;
    DECLARE v_ItemCount INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS TempItems;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_ItemsJson IS NULL OR JSON_TYPE(p_ItemsJson) <> 'ARRAY' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid order items.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS TempItems;
    CREATE TEMPORARY TABLE TempItems (
        ProductID INT PRIMARY KEY,
        Quantity INT NOT NULL
    );

    INSERT INTO TempItems (ProductID, Quantity)
    SELECT jt.ProductID, jt.Quantity
    FROM JSON_TABLE(
        p_ItemsJson,
        '$[*]' COLUMNS (
            ProductID INT PATH '$.productId',
            Quantity INT PATH '$.quantity'
        )
    ) AS jt;

    SELECT COUNT(*) INTO v_ItemCount FROM TempItems;

    IF v_ItemCount = 0 OR EXISTS (SELECT 1 FROM TempItems WHERE Quantity <= 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid product quantity.';
    END IF;

    UPDATE Products p
    INNER JOIN TempItems i ON p.ProductID = i.ProductID
    SET p.Stock = p.Stock - i.Quantity
    WHERE p.Stock >= i.Quantity;

    IF ROW_COUNT() <> v_ItemCount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock or product not found.';
    END IF;

    INSERT INTO Orders (CustomerID, OrderDate, Status)
    VALUES (p_CustomerID, NOW(), 'Reserved');

    SET v_OrderID = LAST_INSERT_ID();

    INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
    SELECT v_OrderID, i.ProductID, i.Quantity, p.UnitPrice
    FROM TempItems i
    INNER JOIN Products p ON i.ProductID = p.ProductID;

    DROP TEMPORARY TABLE IF EXISTS TempItems;

    COMMIT;
    SELECT v_OrderID AS OrderID, 'Reserved' AS OrderStatus;
END //

DELIMITER ;

CALL ReserveStock(1, '[{"productId":1,"quantity":2},{"productId":2,"quantity":1}]');

DROP TEMPORARY TABLE IF EXISTS BeforeStock;
CREATE TEMPORARY TABLE BeforeStock (ProductID INT, Stock INT);
INSERT INTO BeforeStock
SELECT ProductID, Stock FROM Products WHERE ProductID IN (1, 2);

SELECT JSON_ARRAYAGG(JSON_OBJECT('productId', ProductID, 'quantity', Stock + 1))
INTO @InvalidItems
FROM Products
WHERE ProductID IN (1, 2);

DROP PROCEDURE IF EXISTS TestReserveFailure;
DELIMITER //
CREATE PROCEDURE TestReserveFailure()
BEGIN
    DECLARE v_msg TEXT;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        SELECT v_msg AS ErrorMessage;
    END;
    CALL ReserveStock(1, @InvalidItems);
END //
DELIMITER ;

CALL TestReserveFailure();
DROP PROCEDURE IF EXISTS TestReserveFailure;

SELECT b.ProductID, b.Stock AS StockBefore, p.Stock AS StockAfter,
       CASE WHEN b.Stock = p.Stock THEN 'Rollback Successful'
            ELSE 'Stock Changed' END AS RollbackResult
FROM BeforeStock b
INNER JOIN Products p ON b.ProductID = p.ProductID;
DROP TEMPORARY TABLE IF EXISTS BeforeStock;

DROP PROCEDURE IF EXISTS ReleaseStock;
DELIMITER //

CREATE PROCEDURE ReleaseStock(
    IN p_OrderID INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE Orders
    SET Status = 'Cancelled'
    WHERE OrderID = p_OrderID AND Status = 'Reserved';

    IF ROW_COUNT() = 1 THEN
        UPDATE Products p
        INNER JOIN (
            SELECT ProductID, SUM(Quantity) AS Quantity
            FROM OrderItems
            WHERE OrderID = p_OrderID
            GROUP BY ProductID
        ) t ON p.ProductID = t.ProductID
        SET p.Stock = p.Stock + t.Quantity;
    END IF;

    COMMIT;
END //

DELIMITER ;

SELECT p.ProductID, p.ProductName, p.CategoryID, p.Stock
FROM Products p
INNER JOIN (
    SELECT CategoryID, AVG(CAST(Stock AS DECIMAL(18,2))) AS AvgStock
    FROM Products
    GROUP BY CategoryID
) c_avg ON p.CategoryID = c_avg.CategoryID
WHERE p.Stock < c_avg.AvgStock;

WITH ProductSales AS (
    SELECT p.ProductID, p.ProductName, p.CategoryID,
           SUM(oi.Quantity * oi.UnitPrice) AS TotalSales
    FROM Products p
    INNER JOIN OrderItems oi ON p.ProductID = oi.ProductID
    INNER JOIN Orders o ON oi.OrderID = o.OrderID
    WHERE o.Status IN ('Paid', 'Shipped', 'Delivered')
    GROUP BY p.ProductID, p.ProductName, p.CategoryID
),
RankedProducts AS (
    SELECT ProductID, ProductName, CategoryID, TotalSales,
           ROW_NUMBER() OVER (
               PARTITION BY CategoryID
               ORDER BY TotalSales DESC, ProductID
           ) AS SalesRank
    FROM ProductSales
)
SELECT ProductID, ProductName, CategoryID, TotalSales, SalesRank
FROM RankedProducts
WHERE SalesRank <= 3
ORDER BY CategoryID, SalesRank;

WITH MonthlySales AS (
    SELECT oi.ProductID,
           DATE_FORMAT(o.OrderDate, '%Y-%m-01') AS SalesMonth,
           SUM(oi.Quantity * oi.UnitPrice) AS TotalSales
    FROM OrderItems oi
    INNER JOIN Orders o ON oi.OrderID = o.OrderID
    WHERE o.Status IN ('Paid', 'Shipped', 'Delivered')
    GROUP BY oi.ProductID,
             DATE_FORMAT(o.OrderDate, '%Y-%m-01')
),
SalesComparison AS (
    SELECT ProductID, SalesMonth, TotalSales,
           LAG(TotalSales) OVER (
               PARTITION BY ProductID ORDER BY SalesMonth
           ) AS PreviousSales,
           LEAD(TotalSales) OVER (
               PARTITION BY ProductID ORDER BY SalesMonth
           ) AS NextSales,
           LAG(SalesMonth) OVER (
               PARTITION BY ProductID ORDER BY SalesMonth
           ) AS PreviousMonth
    FROM MonthlySales
)
SELECT ProductID, SalesMonth, TotalSales, PreviousSales, NextSales,
       CASE WHEN PERIOD_DIFF(DATE_FORMAT(SalesMonth, '%Y%m'), DATE_FORMAT(PreviousMonth, '%Y%m')) = 1
            THEN TotalSales - PreviousSales END AS MonthlyChange,
       CASE WHEN PERIOD_DIFF(DATE_FORMAT(SalesMonth, '%Y%m'), DATE_FORMAT(PreviousMonth, '%Y%m')) = 1
            THEN 100.0 * (TotalSales - PreviousSales) / NULLIF(PreviousSales, 0)
       END AS MonthlyChangePercent
FROM SalesComparison
ORDER BY ProductID, SalesMonth;

