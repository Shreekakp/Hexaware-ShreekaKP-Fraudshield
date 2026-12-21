SELECT s.ShipmentID, c.CarrierName, s.DelayDays
FROM Shipments s
INNER JOIN Carriers c ON s.CarrierID = c.CarrierID
WHERE s.DelayDays > 2;

SELECT h.HubID, h.HubName
FROM Hubs h
LEFT JOIN Shipments s ON h.HubID = s.OriginHubID
WHERE s.ShipmentID IS NULL;

SELECT e.EmployeeName AS Employee,
       m.EmployeeName AS Supervisor
FROM Employees e
LEFT JOIN Employees m ON e.SupervisorID = m.EmployeeID;

SELECT h.HubName, s.ShipmentID
FROM Hubs h
LEFT JOIN Shipments s ON h.HubID = s.OriginHubID
UNION ALL
SELECT h.HubName, s.ShipmentID
FROM Hubs h
RIGHT JOIN Shipments s ON h.HubID = s.OriginHubID
WHERE h.HubID IS NULL;

SELECT c.CustomerName, s.ShipmentID, s.ShippingCost
FROM Customers c
INNER JOIN Shipments s ON c.CustomerID = s.CustomerID;

SELECT s.ShipmentID, d.EventType, d.EventDate
FROM Shipments s
INNER JOIN DeliveryEvents d ON s.ShipmentID = d.ShipmentID;

SELECT s.ShipmentID
FROM Shipments s
LEFT JOIN DeliveryEvents d ON s.ShipmentID = d.ShipmentID
WHERE d.EventID IS NULL;

SELECT c.CarrierName, COUNT(s.ShipmentID) AS ShipmentCount
FROM Carriers c
LEFT JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName;

SELECT h.HubName, SUM(s.ShippingCost) AS TotalCost
FROM Hubs h
INNER JOIN Shipments s ON h.HubID = s.OriginHubID
GROUP BY h.HubID, h.HubName;

SELECT c.CustomerName, s.ShipmentID, ca.CarrierName
FROM Customers c
INNER JOIN Shipments s ON c.CustomerID = s.CustomerID
INNER JOIN Carriers ca ON s.CarrierID = ca.CarrierID;

SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Hubs)
AND NOT EXISTS (
    SELECT 1
    FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
          AND s.DestinationHubID = h.HubID
    )
);

SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Hubs)
AND NOT EXISTS (
    SELECT 1
    FROM Hubs h
    WHERE h.HubID NOT IN (
        SELECT s.DestinationHubID
        FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
          AND s.DestinationHubID IS NOT NULL
    )
);

SELECT c.CarrierID, c.CarrierName,
       AVG(CAST(s.DelayDays AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
INNER JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(CAST(s.DelayDays AS DECIMAL(10,2))) > (
    SELECT AVG(CAST(DelayDays AS DECIMAL(10,2)))
    FROM Shipments
);

SELECT c.CarrierID, c.CarrierName,
       AVG(CAST(s.DelayDays AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
INNER JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(CAST(s.DelayDays AS DECIMAL(10,2))) > ANY (
    SELECT CAST(DelayDays AS DECIMAL(10,2))
    FROM Shipments
    WHERE DelayDays IS NOT NULL
);

SELECT c.CarrierID, c.CarrierName,
       AVG(CAST(s.DelayDays AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
INNER JOIN Shipments s ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(CAST(s.DelayDays AS DECIMAL(10,2))) > ALL (
    SELECT AVG(CAST(DelayDays AS DECIMAL(10,2)))
    FROM Shipments
    WHERE DelayDays IS NOT NULL
    GROUP BY OriginHubID
);

SELECT CustomerID, CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Shipments
    WHERE DelayDays > 2
);

SELECT DISTINCT c.CustomerID, c.CustomerName
FROM Customers c
INNER JOIN Shipments s ON c.CustomerID = s.CustomerID
WHERE s.DelayDays > 2;

SELECT c.CarrierID, c.CarrierName
FROM Carriers c
WHERE EXISTS (
    SELECT 1
    FROM Shipments s
    WHERE s.CarrierID = c.CarrierID
      AND s.DelayDays > 2
);

SELECT DISTINCT c.CarrierID, c.CarrierName
FROM Carriers c
INNER JOIN Shipments s ON c.CarrierID = s.CarrierID
WHERE s.DelayDays > 2;

SELECT h.HubID, h.HubName,
       (
           SELECT MAX(s.ShippingCost)
           FROM Shipments s
           WHERE s.OriginHubID = h.HubID
             AND s.ShippingCost < (
                 SELECT MAX(s2.ShippingCost)
                 FROM Shipments s2
                 WHERE s2.OriginHubID = h.HubID
             )
       ) AS SecondHighestShippingCost
FROM Hubs h;
