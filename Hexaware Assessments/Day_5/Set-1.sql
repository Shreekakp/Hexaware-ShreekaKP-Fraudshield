CREATE DATABASE RetailAssignment;
USE RetailAssignment;
CREATE TABLE Category (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(30) NOT NULL
);
CREATE TABLE Warehouse (
    WarehouseID INT AUTO_INCREMENT PRIMARY KEY,
    WarehouseName VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE Product (
    SKU VARCHAR(20) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    Discontinued BOOLEAN NOT NULL DEFAULT 0,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID),
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
);
CREATE TABLE Inventory (
    SKU VARCHAR(20) NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 0 CHECK (Quantity >= 0),
    ReorderLevel INT NOT NULL DEFAULT 5 CHECK (ReorderLevel >= 0),
    PRIMARY KEY (SKU, WarehouseID),
    FOREIGN KEY (SKU) REFERENCES Product(SKU) ON DELETE CASCADE,
    FOREIGN KEY (WarehouseID) REFERENCES Warehouse(WarehouseID)
);

CREATE TEMPORARY TABLE n_tbl (n INT PRIMARY KEY);
INSERT INTO n_tbl VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10);
INSERT INTO Category (CategoryName)
SELECT CONCAT('Category ', n) FROM n_tbl;
INSERT INTO Supplier (SupplierName, Phone)
SELECT CONCAT('Supplier ', n), CONCAT('555-010', n) FROM n_tbl;
INSERT INTO Warehouse (WarehouseName)
SELECT CONCAT('Warehouse ', n) FROM n_tbl;
INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID, Discontinued)
SELECT CONCAT('SKU', n), CONCAT('Product ', n), n, n,
CASE WHEN n = 10 THEN 1 ELSE 0 END
FROM n_tbl;

SELECT * FROM Supplier WHERE SupplierID = 1;
SELECT * FROM Product WHERE Discontinued = 1;
UPDATE Supplier
SET Phone = '555-0199'
WHERE SupplierID = 1;
DELETE FROM Product
WHERE Discontinued = 1 AND SKU = 'SKU10';
SELECT * FROM Supplier WHERE SupplierID = 1;
SELECT * FROM Product WHERE Discontinued = 1;
INSERT INTO Inventory (SKU, WarehouseID, Quantity)
SELECT CONCAT('SKU', n), n, n * 10 FROM n_tbl;
DROP TEMPORARY TABLE n_tbl;


