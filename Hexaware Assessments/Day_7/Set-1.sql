CREATE DATABASE Day07Logistics;
GO

USE Day07Logistics;
GO

CREATE TABLE Hubs (
    HubID INT PRIMARY KEY,
    HubName VARCHAR(100)
);

CREATE TABLE Carriers (
    CarrierID INT PRIMARY KEY,
    CarrierName VARCHAR(100)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100),
    SupervisorID INT NULL REFERENCES Employees(EmployeeID)
);

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT REFERENCES Customers(CustomerID),
    CarrierID INT REFERENCES Carriers(CarrierID),
    FromHubID INT REFERENCES Hubs(HubID),
    ToHubID INT REFERENCES Hubs(HubID),
    ExpectedDate DATE,
    DeliveredDate DATE,
    ShippingCost DECIMAL(12,2)
);

CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT REFERENCES Shipments(ShipmentID),
    EventName VARCHAR(100),
    EventDate DATE
);

INSERT INTO Hubs VALUES
(1,'Chennai'),(2,'Bangalore'),(3,'Mumbai');

INSERT INTO Carriers VALUES
(1,'Fast Express'),(2,'Quick Logistics'),(3,'Speed Transport');

INSERT INTO Customers VALUES
(1,'Ravi'),(2,'Priya'),(3,'Arun'),(4,'Divya');

INSERT INTO Employees VALUES
(1,'Manager',NULL);

INSERT INTO Employees VALUES
(2,'Ramesh',1),(3,'Meena',1),(4,'Kiran',2);

INSERT INTO Shipments VALUES
(101,1,1,1,1,'2026-01-01','2026-01-04',500),
(102,1,1,1,2,'2026-01-02','2026-01-07',800),
(103,1,2,2,3,'2026-01-03','2026-01-04',1200),
(104,2,2,1,2,'2026-01-04','2026-01-05',700),
(105,2,3,2,3,'2026-01-05','2026-01-09',1500),
(106,3,3,1,3,'2026-01-06','2026-01-08',900);

INSERT INTO DeliveryEvents VALUES
(1,101,'Delivered','2026-01-04'),
(2,102,'Delivered','2026-01-07'),
(3,103,'Delivered','2026-01-04'),
(4,104,'Delivered','2026-01-05'),
(5,105,'Delivered','2026-01-09'),
(6,106,'Delivered','2026-01-08');

SELECT
    s.ShipmentID,
    c.CarrierName,
    DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c ON s.CarrierID = c.CarrierID
WHERE DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate) > 2;

SELECT
    h.HubID,
    h.HubName
FROM Hubs h
LEFT JOIN Shipments s ON h.HubID = s.FromHubID
WHERE s.ShipmentID IS NULL;

SELECT
    e.EmployeeName,
    m.EmployeeName AS Supervisor
FROM Employees e
LEFT JOIN Employees m ON e.SupervisorID = m.EmployeeID;

SELECT
    h.HubName,
    s.ShipmentID
FROM Hubs h
FULL OUTER JOIN Shipments s ON h.HubID = s.ToHubID
ORDER BY h.HubName;

SELECT
    c.CarrierName,
    COUNT(s.ShipmentID) AS TotalShipments
FROM Carriers c
LEFT JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID,c.CarrierName;

SELECT
    c.CustomerName,
    COUNT(s.ShipmentID) AS TotalShipments
FROM Customers c
LEFT JOIN Shipments s ON c.CustomerID = s.CustomerID
GROUP BY c.CustomerID,c.CustomerName;

SELECT
    s.ShipmentID,
    e.EventName,
    e.EventDate
FROM Shipments s
INNER JOIN DeliveryEvents e ON s.ShipmentID = e.ShipmentID;

SELECT
    c.CarrierName,
    AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate)
        AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID,c.CarrierName;

SELECT
    h.HubName,
    AVG(s.ShippingCost) AS AverageCost
FROM Hubs h
JOIN Shipments s ON h.HubID = s.ToHubID
GROUP BY h.HubID,h.HubName;

SELECT
    c.CustomerName,
    SUM(s.ShippingCost) AS TotalCost
FROM Customers c
JOIN Shipments s ON c.CustomerID = s.CustomerID
GROUP BY c.CustomerID,c.CustomerName;

SELECT c.CustomerName
FROM Customers c
WHERE c.CustomerID IN (
    SELECT s.CustomerID
    FROM Shipments s
    GROUP BY s.CustomerID
    HAVING COUNT(DISTINCT s.ToHubID) =
        (SELECT COUNT(*) FROM Hubs)
);

SELECT c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Hubs)
AND NOT EXISTS (
    SELECT 1
    FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
          AND s.ToHubID = h.HubID
    )
);

SELECT
    c.CarrierName,
    AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate)
        AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
JOIN Shipments s ON c.CarrierID = s.CarrierID
WHERE s.DeliveredDate IS NOT NULL
GROUP BY c.CarrierID,c.CarrierName
HAVING AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate)
    AS DECIMAL(10,2))) > (
        SELECT AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
            AS DECIMAL(10,2)))
        FROM Shipments
    );

SELECT c.CarrierName
FROM Carriers c
WHERE EXISTS (
    SELECT 1
    FROM Shipments s
    WHERE s.CarrierID = c.CarrierID
    GROUP BY s.CarrierID
    HAVING AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,s.DeliveredDate)
        AS DECIMAL(10,2))) > (
            SELECT AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
                AS DECIMAL(10,2)))
            FROM Shipments
        )
);

SELECT c.CarrierName
FROM Carriers c
JOIN (
    SELECT CarrierID,
        AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
            AS DECIMAL(10,2))) AS AvgDelay
    FROM Shipments
    GROUP BY CarrierID
) a ON a.CarrierID = c.CarrierID
WHERE a.AvgDelay > (
    SELECT AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
        AS DECIMAL(10,2)))
    FROM Shipments
);

SELECT c.CarrierName
FROM Carriers c
JOIN (
    SELECT CarrierID,
        AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
            AS DECIMAL(10,2))) AS AvgDelay
    FROM Shipments
    GROUP BY CarrierID
) a ON a.CarrierID = c.CarrierID
WHERE a.AvgDelay > ANY (
    SELECT AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
        AS DECIMAL(10,2)))
    FROM Shipments
);

SELECT c.CarrierName
FROM Carriers c
JOIN (
    SELECT CarrierID,
        AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
            AS DECIMAL(10,2))) AS AvgDelay
    FROM Shipments
    GROUP BY CarrierID
) a ON a.CarrierID = c.CarrierID
WHERE a.AvgDelay > ALL (
    SELECT AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
        AS DECIMAL(10,2)))
    FROM Shipments
    WHERE CarrierID <> c.CarrierID
    GROUP BY CarrierID
    HAVING AVG(CAST(DATEDIFF(DAY,ExpectedDate,DeliveredDate)
        AS DECIMAL(10,2))) IS NOT NULL
);

SELECT
    h.HubName,
    (
        SELECT MAX(s.ShippingCost)
        FROM Shipments s
        WHERE s.ToHubID = h.HubID
          AND s.ShippingCost < (
              SELECT MAX(s2.ShippingCost)
              FROM Shipments s2
              WHERE s2.ToHubID = h.HubID
          )
    ) AS SecondHighestCost
FROM Hubs h;
