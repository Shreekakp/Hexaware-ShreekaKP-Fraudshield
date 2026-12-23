# Set 1 – Retail Inventory and Product Reviews

## Q1. Normalisation to 3NF

### First Normal Form (1NF)

Each column must contain a single value. Each product and warehouse combination should be stored in a separate row.

### Second Normal Form (2NF)

Remove partial dependencies. Product details depend on SKU, while inventory quantity and reorder level depend on both SKU and WarehouseID.

### Third Normal Form (3NF)

Remove transitive dependencies. Supplier details, category details and warehouse details should be stored in separate tables.

### Normalised Tables

| Table | Primary Key | Attributes |
| --- | --- | --- |
| Category | CategoryID | CategoryName |
| Supplier | SupplierID | SupplierName, Phone |
| Warehouse | WarehouseID | WarehouseName |
| Product | SKU | ProductName, CategoryID, SupplierID, Discontinued |
| Inventory | SKU, WarehouseID | Quantity, ReorderLevel |

### Anomalies in the Original Spreadsheet

| Anomaly | Explanation |
| --- | --- |
| Insert Anomaly | A supplier cannot be added without entering product information. |
| Update Anomaly | A supplier phone number must be updated in multiple rows. |
| Delete Anomaly | Deleting the last product may also remove supplier information. |

### ER Diagram Relationships

| Parent Table | Relationship | Child Table |
| --- | --- | --- |
| Category | One to Many | Product |
| Supplier | One to Many | Product |
| Product | One to Many | Inventory |
| Warehouse | One to Many | Inventory |

## Q2. Database Constraints

| Constraint | Purpose |
| --- | --- |
| Primary Key | Uniquely identifies each record. |
| Foreign Key | Maintains relationships between tables. |
| UNIQUE | Prevents duplicate values. |
| CHECK | Prevents negative inventory quantities. |
| DEFAULT | Provides a default value. |
| NOT NULL | Ensures required fields contain values. |

### Referential Actions

| Relationship | Action | Reason |
| --- | --- | --- |
| Product to Inventory | CASCADE | Removes related inventory when a product is deleted. |
| Supplier to Product | NO ACTION | Prevents deletion of suppliers linked to products. |
| Category to Product | NO ACTION | Protects categories linked to products. |
| Warehouse to Inventory | NO ACTION | Protects warehouses containing inventory. |

## Q3. Purpose of Constraint Testing

Constraint testing verifies that the database prevents invalid data.

| Test | Purpose |
| --- | --- |
| Duplicate Key | Checks primary key uniqueness. |
| Missing Parent | Checks foreign key integrity. |
| Negative Quantity | Checks the quantity validation rule. |
| NULL Mandatory Field | Checks the NOT NULL constraint. |

## Q4. Purpose of UPDATE and DELETE

### UPDATE

The UPDATE operation modifies existing records.

A WHERE clause is used to identify the supplier whose phone number needs correction.

### DELETE

The DELETE operation removes records that are no longer required.

A WHERE clause identifies discontinued products that should be removed.

### Importance of WHERE

The WHERE clause prevents unintended changes to other records.

## Q5. SQL Server and MongoDB

### Data Storage Decisions

| Data | Database | Reason |
| --- | --- | --- |
| Product Reviews | MongoDB | Reviews can contain different fields and structures. |
| Search Activity | MongoDB | Search logs can contain flexible search information. |
| Product Details | SQL Server | Product data has structured relationships. |
| Inventory | SQL Server | Inventory requires reliable relationships and constraints. |

### MongoDB Validation

JSON Schema validation ensures that review documents contain required fields with correct data types.

### MongoDB Operations

| Operation | Purpose |
| --- | --- |
| insertMany | Inserts multiple documents. |
| find | Retrieves matching documents. |
| updateOne | Updates one document. |
| deleteOne | Deletes one document. |

### SQL Server and MongoDB Comparison

| Operation | SQL Server | MongoDB |
| --- | --- | --- |
| Create Structure | Create Table | Create Collection |
| Insert Records | Insert | insertMany |
| Retrieve Records | Select | find |
| Update Record | Update | updateOne |
| Delete Record | Delete | deleteOne |
| Validation | Constraints | JSON Schema |
| Data Format | Rows and Columns | Documents |

## Conclusion

Normalisation reduces duplicate data and improves consistency. SQL Server is suitable for structured inventory data, while MongoDB supports flexible product reviews and search activity.
