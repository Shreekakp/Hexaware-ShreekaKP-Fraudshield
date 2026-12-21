CREATE DATABASE BankAssignment;
USE BankAssignment;
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);
CREATE TABLE Branch (
    BranchID INT AUTO_INCREMENT PRIMARY KEY,
    BranchName VARCHAR(100) UNIQUE NOT NULL
);
CREATE TABLE Manager (
    ManagerID INT AUTO_INCREMENT PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,
    BranchID INT NOT NULL,
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);
CREATE TABLE AccountType (
    TypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(30) UNIQUE NOT NULL
);
CREATE TABLE Account (
    AccountID INT AUTO_INCREMENT PRIMARY KEY,
    AccountNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    TypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NULL,
    OpenedDate DATE NOT NULL DEFAULT (CURRENT_DATE),
    Balance DECIMAL(14,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (TypeID) REFERENCES AccountType(TypeID),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    FOREIGN KEY (ManagerID) REFERENCES Manager(ManagerID) ON DELETE SET NULL
);
CREATE TABLE AccountTransaction (
    TransactionID INT AUTO_INCREMENT PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionText VARCHAR(200) NOT NULL,
    OccurredAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);
DELIMITER //
CREATE TRIGGER AccountSavingsCheckInsert
BEFORE INSERT ON Account
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM AccountType t 
        WHERE t.TypeID = NEW.TypeID 
          AND t.TypeName = 'Savings' 
          AND NEW.Balance < 0
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Savings balance cannot be negative.';
    END IF;
END //
CREATE TRIGGER AccountSavingsCheckUpdate
BEFORE UPDATE ON Account
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM AccountType t 
        WHERE t.TypeID = NEW.TypeID 
          AND t.TypeName = 'Savings' 
          AND NEW.Balance < 0
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Savings balance cannot be negative.';
    END IF;
END //
CREATE TRIGGER AccountTypeNameGuard
BEFORE UPDATE ON AccountType
FOR EACH ROW
BEGIN
    IF NEW.TypeName = 'Savings' AND EXISTS (
        SELECT 1 
        FROM Account a 
        WHERE a.TypeID = NEW.TypeID 
          AND a.Balance < 0
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existing balances violate savings rule.';
    END IF;
END //
DELIMITER ;

CREATE TABLE IdentityTest(ID INT AUTO_INCREMENT PRIMARY KEY,Note VARCHAR(20));
INSERT INTO IdentityTest(Note) VALUES('one'),('two');
START TRANSACTION;
DELETE FROM IdentityTest;
INSERT INTO IdentityTest(Note) VALUES('after delete');
SELECT * FROM IdentityTest;
ROLLBACK;
START TRANSACTION;
TRUNCATE TABLE IdentityTest;
INSERT INTO IdentityTest(Note) VALUES('after truncate');
SELECT * FROM IdentityTest;
ROLLBACK;
START TRANSACTION;
DROP TABLE IdentityTest;
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='IdentityTest';
ROLLBACK;
CREATE TABLE IdentityTest(ID INT AUTO_INCREMENT PRIMARY KEY,Note VARCHAR(20));
SELECT * FROM IdentityTest;
DROP TABLE IdentityTest;

INSERT INTO Branch(BranchName) VALUES('Central'),('North');
INSERT INTO Manager(ManagerName,BranchID) VALUES('Maya',1),('Alex',2);
INSERT INTO AccountType(TypeName) VALUES('Savings'),('Current');
INSERT INTO Customer(CustomerName,Address) VALUES('Asha','12 Main St'),('Ben','24 Oak St'),('Cara','36 Park St');
INSERT INTO Account(AccountNumber,CustomerID,TypeID,BranchID,ManagerID,OpenedDate,Balance) VALUES('A001',1,1,1,1,DATE_SUB(CURDATE(),INTERVAL 4 MONTH),12000),('A002',2,2,2,2,DATE_SUB(CURDATE(),INTERVAL 2 MONTH),8000),('A003',3,1,1,1,CURDATE(),15000);
UPDATE Account SET Balance=12500 WHERE AccountNumber='A001';
INSERT INTO Account(AccountNumber,CustomerID,TypeID,BranchID,ManagerID,Balance) VALUES('TEMP',1,1,1,1,100);
DELETE FROM Account WHERE AccountNumber='TEMP';
INSERT INTO AccountTransaction(AccountID,TransactionText) VALUES(1,'Deposit'),(2,'Withdrawal'),(3,'Transfer');
SELECT * FROM Account;
SET @quarter=DATE_SUB(DATE_ADD(DATE_FORMAT(CURDATE(),'%Y-01-01'),INTERVAL(QUARTER(CURDATE())-1) QUARTER),INTERVAL 1 QUARTER);
SET @end=DATE_ADD(@quarter,INTERVAL 1 QUARTER);
SELECT AccountNumber,OpenedDate,Balance FROM Account WHERE OpenedDate BETWEEN @quarter AND DATE_SUB(@end,INTERVAL 1 DAY) AND Balance>5000 AND(BranchID=1 OR BranchID=2) AND TypeID IN(1,2);
