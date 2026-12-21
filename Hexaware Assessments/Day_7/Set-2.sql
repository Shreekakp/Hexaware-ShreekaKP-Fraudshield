SELECT l.LoanID, c.CustomerName, l.OverdueInstallments
FROM Loans l
INNER JOIN Customers c ON l.CustomerID = c.CustomerID
WHERE l.OverdueInstallments > 3;

SELECT c.CustomerID, c.CustomerName, COUNT(DISTINCT l.BranchID) AS BranchCount
FROM Customers c
INNER JOIN Loans l ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;

SELECT g.CustomerID, g.CustomerName
FROM Customers g
INNER JOIN Customers b ON g.CustomerID = b.GuarantorID
WHERE EXISTS (
    SELECT 1 FROM Loans l WHERE l.CustomerID = g.CustomerID
)
GROUP BY g.CustomerID, g.CustomerName;

SELECT b.BranchID, b.BranchName
FROM Branches b
LEFT JOIN Loans l ON b.BranchID = l.BranchID
WHERE l.LoanID IS NULL;

SELECT l.LoanID, c.CustomerName, b.BranchName, l.LoanAmount
FROM Loans l
INNER JOIN Customers c ON l.CustomerID = c.CustomerID
INNER JOIN Branches b ON l.BranchID = b.BranchID;

SELECT c.CustomerID, c.CustomerName
FROM Customers c
LEFT JOIN Loans l ON c.CustomerID = l.CustomerID
WHERE l.LoanID IS NULL;

SELECT b.BranchID, b.BranchName, COUNT(l.LoanID) AS LoanCount
FROM Branches b
LEFT JOIN Loans l ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName;

SELECT b.BranchID, b.BranchName, SUM(l.LoanAmount) AS TotalLoanAmount
FROM Branches b
INNER JOIN Loans l ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName;

SELECT l.LoanID, c.CustomerName, r.RepaymentID, r.Amount
FROM Loans l
INNER JOIN Customers c ON l.CustomerID = c.CustomerID
INNER JOIN Repayments r ON l.LoanID = r.LoanID;

SELECT l.LoanID, c.CustomerName
FROM Loans l
INNER JOIN Customers c ON l.CustomerID = c.CustomerID
LEFT JOIN Repayments r ON l.LoanID = r.LoanID
WHERE r.RepaymentID IS NULL;

SELECT c.CustomerID, c.CustomerName, l.BranchID, SUM(l.LoanAmount) AS TotalExposure
FROM Customers c
INNER JOIN Loans l ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName, l.BranchID
HAVING SUM(l.LoanAmount) > (
    SELECT AVG(t.Exposure)
    FROM (
        SELECT SUM(LoanAmount) AS Exposure
        FROM Loans
        GROUP BY BranchID, CustomerID
    ) t
);

SELECT c.CustomerID, c.CustomerName, l.BranchID, SUM(l.LoanAmount) AS TotalExposure
FROM Customers c
INNER JOIN Loans l ON c.CustomerID = l.CustomerID
INNER JOIN (
    SELECT BranchID, AVG(Exposure) AS AvgBranchExposure
    FROM (
        SELECT BranchID, CustomerID, SUM(LoanAmount) AS Exposure
        FROM Loans
        GROUP BY BranchID, CustomerID
    ) sub
    GROUP BY BranchID
) b_avg ON l.BranchID = b_avg.BranchID
GROUP BY c.CustomerID, c.CustomerName, l.BranchID, b_avg.AvgBranchExposure
HAVING SUM(l.LoanAmount) > b_avg.AvgBranchExposure;

SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Loans l WHERE l.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    INNER JOIN Repayments r ON l.LoanID = r.LoanID
    WHERE l.CustomerID = c.CustomerID
      AND r.RepaymentDate >= DATE_SUB(NOW(), INTERVAL 60 DAY)
      AND r.RepaymentDate <= NOW()
);

SELECT b.BranchID, b.BranchName, MAX(l.LoanAmount) AS HighestLoan
FROM Branches b
INNER JOIN Loans l ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName
HAVING MAX(l.LoanAmount) > (
    SELECT AVG(CAST(t.MaxLoan AS DECIMAL(12,2)))
    FROM (
        SELECT BranchID, MAX(LoanAmount) AS MaxLoan
        FROM Loans
        GROUP BY BranchID
    ) t
);
