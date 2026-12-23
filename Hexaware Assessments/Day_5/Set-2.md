# Set 2 – Bank Branch Accounts and Customer Activity

## Q1. Normalisation to 3NF and BCNF

### First Normal Form (1NF)

Each column contains a single value. Each account is represented separately.

### Second Normal Form (2NF)

Remove partial dependencies. Customer, branch and account information should be stored separately.

### Third Normal Form (3NF)

Remove transitive dependencies. Account type, branch and manager details should be stored in their own tables.

### Boyce-Codd Normal Form (BCNF)

A table satisfies BCNF when every determinant of a non-trivial functional dependency is a superkey.

### Normalised Tables

| Table | Primary Key | Attributes |
| --- | --- | --- |
| Customer | CustomerID | CustomerName, Address |
| Branch | BranchID | BranchName |
| Manager | ManagerID | ManagerName, BranchID |
| AccountType | TypeID | TypeName |
| Account | AccountID | AccountNumber, CustomerID, TypeID, BranchID, ManagerID, OpenedDate, Balance |
| AccountTransaction | TransactionID | AccountID, TransactionText, OccurredAt |

### Candidate Keys

| Table | Candidate Keys |
| --- | --- |
| Customer | CustomerID |
| Branch | BranchID, BranchName if unique |
| Manager | ManagerID |
| AccountType | TypeID, TypeName if unique |
| Account | AccountID, AccountNumber |
| AccountTransaction | TransactionID |

### Composite Key

A composite key contains two or more columns that together uniquely identify a record.

If joint accounts are supported, CustomerID and AccountID can form a composite key in a separate relationship table.

### ER Diagram Relationships

| Parent Table | Relationship | Child Table |
| --- | --- | --- |
| Customer | One to Many | Account |
| Branch | One to Many | Manager |
| Branch | One to Many | Account |
| AccountType | One to Many | Account |
| Manager | One to Many | Account |
| Account | One to Many | AccountTransaction |

## Q2. Database Constraints

| Constraint | Purpose |
| --- | --- |
| IDENTITY | Automatically generates numeric IDs. |
| Primary Key | Uniquely identifies records. |
| Foreign Key | Maintains relationships. |
| UNIQUE | Prevents duplicate account numbers. |
| CHECK | Validates permitted values. |
| DEFAULT | Provides default values. |

### Savings Balance Rule

A savings account must not have a negative balance.

If the account type is stored in another table, a suitable trigger or redesigned constraint structure can enforce this rule.

### Referential Actions

| Relationship | Action | Reason |
| --- | --- | --- |
| Customer to Account | NO ACTION | Protects existing accounts. |
| Branch to Account | NO ACTION | Prevents deletion of branches with accounts. |
| AccountType to Account | NO ACTION | Preserves account classifications. |
| Manager to Account | SET NULL | Allows an account to remain without a manager. |
| Account to AccountTransaction | NO ACTION | Protects transaction history. |

## Q3. Difference Between DROP, TRUNCATE and DELETE

| Feature | DROP | TRUNCATE | DELETE |
| --- | --- | --- | --- |
| Removes Records | Yes | Yes | Yes |
| Removes Table Structure | Yes | No | No |
| Supports WHERE | No | No | Yes |
| Resets Identity | Table Removed | Yes | No |
| Supports Rollback in SQL Server | Yes, within a transaction | Yes, within a transaction | Yes, within a transaction |

### DROP

Removes the complete table, including its structure and records.

### TRUNCATE

Removes all records and resets the identity counter while keeping the table structure.

### DELETE

Removes selected or all records. The table remains available and the identity counter normally continues.

### Rollback

A rollback reverses changes made within a transaction.

SQL Server supports rolling back these operations within an explicit transaction, subject to restrictions.

## Q4. Data Manipulation and Retrieval

| Operation | Purpose |
| --- | --- |
| INSERT | Adds new account records. |
| UPDATE | Changes existing account information. |
| DELETE | Removes eligible records. |
| SELECT | Retrieves account information. |

### WHERE Clause Operators

| Operator | Purpose |
| --- | --- |
| AND | Requires all conditions to be true. |
| OR | Requires at least one condition to be true. |
| IN | Matches values from a list. |
| BETWEEN | Checks whether a value falls within a range. |

### Last Quarter Account Retrieval

The retrieval should identify accounts opened during the previous calendar quarter with a balance above the specified threshold.

### Example Conditions

| Condition | Value |
| --- | --- |
| Balance | Above 5000 |
| Branch | Central or North |
| Account Type | Savings or Current |
| Opening Date | Previous calendar quarter |

## Q5. MongoDB Activity Logs

A capped collection has a fixed maximum storage size.

When the collection reaches its size limit, MongoDB removes older documents as new documents are inserted.

### Activity Log Fields

| Field | Purpose |
| --- | --- |
| CustomerID | Identifies the customer. |
| ActivityType | Identifies the activity. |
| Timestamp | Records the activity time. |
| Device | Identifies the device used. |
| Status | Records whether the activity succeeded. |

### Collection Requirements

| Requirement | Details |
| --- | --- |
| Collection Type | Capped |
| Documents | 20 |
| Activity | Login |
| Sorting | Latest timestamp first |
| Maximum Records Retrieved | 5 |

### Why MongoDB for Activity Logs?

| Benefit | Explanation |
| --- | --- |
| Flexible Schema | Different activities can contain different fields. |
| Document Storage | Activity information can be stored naturally as documents. |
| Indexing | Indexes can improve customer and timestamp searches. |
| Capped Collection | Limits storage growth. |
| Extensibility | New activity fields can be added easily. |

SQL Server can also store activity logs. MongoDB is useful when flexible documents and capped storage are required.

## Conclusion

Normalisation improves banking data consistency. SQL Server manages structured account information, while MongoDB can store flexible customer activity logs.
