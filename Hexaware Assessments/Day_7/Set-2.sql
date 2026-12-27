CREATE DATABASE Day07Bank;
GO

USE Day07Bank;
GO

CREATE TABLE Branches (
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(100)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
);

CREATE TABLE Loans (
    LoanID INT PRIMARY KEY,
    CustomerID INT REFERENCES Customers(CustomerID),
    BranchID INT REFERENCES Branches(BranchID),
    GuarantorID INT NULL REFERENCES Customers(CustomerID),
    LoanAmount DECIMAL(14,2),
    Status VARCHAR(20)
);

CREATE TABLE Repayments (
    RepaymentID INT PRIMARY KEY,
    LoanID INT REFERENCES Loans(LoanID),
    DueDate DATE,
    PaidDate DATE NULL,
    Amount DECIMAL(12,2)
);

INSERT INTO Branches VALUES
(1,'Chennai'),(2,'Bangalore'),(3,'Mumbai'),(4,'Delhi');

INSERT INTO Customers VALUES
(1,'Ravi'),(2,'Priya'),(3,'Arun'),(4,'Divya'),(5,'Kiran');

INSERT INTO Loans VALUES
(101,1,1,2,500000,'Active'),
(102,1,2,3,300000,'Active'),
(103,2,1,1,200000,'Active'),
(104,3,2,4,700000,'Active'),
(105,4,3,5,400000,'Active'),
(106,5,3,1,250000,'Active');

INSERT INTO Repayments VALUES
(1,101,'2025-09-01',NULL,10000),
(2,101,'2025-10-01',NULL,10000),
(3,101,'2025-11-01',NULL,10000),
(4,101,'2025-12-01',NULL,10000),
(5,102,'2026-01-05','2026-01-05',8000),
(6,103,'2025-10-01','2025-10-03',6000),
(7,104,'2025-10-01',NULL,12000),
(8,105,'2026-01-10','2026-01-12',9000);

DECLARE @today DATE = '2026-01-31';

SELECT
    l.LoanID,
    c.CustomerName,
    COUNT(r.RepaymentID) AS OverdueInstalments
FROM Loans l
JOIN Customers c ON l.CustomerID = c.CustomerID
JOIN Repayments r ON l.LoanID = r.LoanID
WHERE r.DueDate < @today
  AND (r.PaidDate IS NULL OR r.PaidDate > @today)
GROUP BY l.LoanID,c.CustomerName
HAVING COUNT(r.RepaymentID) > 3;

SELECT
    c.CustomerName,
    COUNT(DISTINCT l.BranchID) AS BranchCount
FROM Customers c
JOIN Loans l ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID,c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;

SELECT DISTINCT
    g.CustomerName AS Guarantor,
    b.CustomerName AS Borrower
FROM Loans l
JOIN Customers g ON l.GuarantorID = g.CustomerID
JOIN Customers b ON l.CustomerID = b.CustomerID
WHERE EXISTS (
    SELECT 1
    FROM Loans gl
    WHERE gl.CustomerID = g.CustomerID
);

SELECT
    b.BranchID,
    b.BranchName
FROM Branches b
LEFT JOIN Loans l ON b.BranchID = l.BranchID
WHERE l.LoanID IS NULL;

SELECT
    b.BranchName,
    COUNT(l.LoanID) AS TotalLoans,
    COALESCE(SUM(l.LoanAmount),0) AS TotalExposure
FROM Branches b
LEFT JOIN Loans l ON b.BranchID = l.BranchID
GROUP BY b.BranchID,b.BranchName;

SELECT
    c.CustomerName,
    l.LoanID,
    l.LoanAmount
FROM Customers c
JOIN Loans l ON c.CustomerID = l.CustomerID
WHERE l.LoanAmount > 400000;

SELECT
    l.LoanID,
    b.BranchName,
    l.LoanAmount
FROM Loans l
JOIN Branches b ON l.BranchID = b.BranchID
WHERE l.LoanAmount > (
    SELECT AVG(l2.LoanAmount)
    FROM Loans l2
    WHERE l2.BranchID = l.BranchID
);

WITH Exposure AS (
    SELECT
        BranchID,
        CustomerID,
        SUM(LoanAmount) AS TotalExposure
    FROM Loans
    GROUP BY BranchID,CustomerID
),
BranchAverage AS (
    SELECT
        BranchID,
        AVG(TotalExposure) AS AverageExposure
    FROM Exposure
    GROUP BY BranchID
)
SELECT
    c.CustomerName,
    b.BranchName,
    e.TotalExposure,
    ba.AverageExposure
FROM Exposure e
JOIN BranchAverage ba ON e.BranchID = ba.BranchID
JOIN Customers c ON e.CustomerID = c.CustomerID
JOIN Branches b ON e.BranchID = b.BranchID
WHERE e.TotalExposure > ba.AverageExposure;

WITH Exposure AS (
    SELECT
        BranchID,
        CustomerID,
        SUM(LoanAmount) AS TotalExposure
    FROM Loans
    GROUP BY BranchID,CustomerID
)
SELECT
    c.CustomerName,
    b.BranchName,
    e.TotalExposure
FROM Exposure e
JOIN Customers c ON e.CustomerID = c.CustomerID
JOIN Branches b ON e.BranchID = b.BranchID
WHERE e.TotalExposure > (
    SELECT AVG(e2.TotalExposure)
    FROM Exposure e2
    WHERE e2.BranchID = e.BranchID
);

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    JOIN Repayments r ON l.LoanID = r.LoanID
    WHERE l.CustomerID = c.CustomerID
      AND r.PaidDate >= DATEADD(DAY,-60,@today)
      AND r.PaidDate <= @today
);

SELECT
    b.BranchName,
    (
        SELECT MAX(l.LoanAmount)
        FROM Loans l
        WHERE l.BranchID = b.BranchID
    ) AS HighestLoan
FROM Branches b
WHERE (
    SELECT MAX(l2.LoanAmount)
    FROM Loans l2
    WHERE l2.BranchID = b.BranchID
) > (
    SELECT AVG(BranchMaximum)
    FROM (
        SELECT MAX(LoanAmount) AS BranchMaximum
        FROM Loans
        GROUP BY BranchID
    ) m
);

SELECT
    l.LoanID,
    c.CustomerName,
    l.LoanAmount,
    r.PaidDate,
    r.Amount
FROM Loans l
JOIN Customers c ON l.CustomerID = c.CustomerID
LEFT JOIN Repayments r ON l.LoanID = r.LoanID;

SELECT
    l.LoanID,
    c.CustomerName,
    r.RepaymentID,
    r.PaidDate,
    r.Amount
FROM Loans l
JOIN Customers c ON l.CustomerID = c.CustomerID
OUTER APPLY (
    SELECT TOP 1
        RepaymentID,PaidDate,Amount
    FROM Repayments
    WHERE LoanID = l.LoanID
      AND PaidDate IS NOT NULL
    ORDER BY PaidDate DESC,RepaymentID DESC
) r;

