IF DB_ID('Day10_Set2') IS NULL CREATE DATABASE Day10_Set2;
GO
USE Day10_Set2;
GO

DROP TRIGGER IF EXISTS dbo.trg_account_transaction_audit;
DROP TRIGGER IF EXISTS dbo.trg_accounts_balance_guard;
DROP VIEW IF EXISTS dbo.vw_accounts;
DROP TABLE IF EXISTS dbo.account_transaction_audit,
                     dbo.account_transaction, dbo.Accounts;
GO

CREATE TABLE dbo.Accounts
(
    AccountID INT PRIMARY KEY,
    AccountType VARCHAR(20) NOT NULL,
    Balance DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.account_transaction
(
    TransactionID INT IDENTITY PRIMARY KEY,
    AccountID INT NOT NULL REFERENCES dbo.Accounts(AccountID),
    Amount DECIMAL(12,2) NOT NULL,
    TransactionAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.account_transaction_audit
(
    AuditID INT IDENTITY PRIMARY KEY,
    ActionType VARCHAR(10) NOT NULL,
    TransactionID INT NOT NULL,
    OldAccountID INT NULL,
    NewAccountID INT NULL,
    OldAmount DECIMAL(12,2) NULL,
    NewAmount DECIMAL(12,2) NULL,
    ChangedBy SYSNAME NOT NULL,
    ChangedAt DATETIME2 NOT NULL
);
GO

INSERT dbo.Accounts VALUES
(1,'Savings',500),(2,'Savings',800),(3,'Savings',250),
(4,'Savings',1000),(5,'Savings',50);

INSERT dbo.account_transaction(AccountID, Amount)
VALUES (1,100),(2,200);
GO

CREATE TRIGGER dbo.trg_account_transaction_audit
ON dbo.account_transaction
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Updates
    INSERT dbo.account_transaction_audit
        (ActionType, TransactionID, OldAccountID, NewAccountID,
         OldAmount, NewAmount, ChangedBy, ChangedAt)
    SELECT 'UPDATE', i.TransactionID, d.AccountID, i.AccountID,
           d.Amount, i.Amount, ORIGINAL_LOGIN(), SYSDATETIME()
    FROM inserted i
    JOIN deleted d ON d.TransactionID = i.TransactionID;

    -- Inserts
    INSERT dbo.account_transaction_audit
        (ActionType, TransactionID, NewAccountID, NewAmount,
         ChangedBy, ChangedAt)
    SELECT 'INSERT', i.TransactionID, i.AccountID, i.Amount,
           ORIGINAL_LOGIN(), SYSDATETIME()
    FROM inserted i
    LEFT JOIN deleted d ON d.TransactionID = i.TransactionID
    WHERE d.TransactionID IS NULL;

    -- Deletes
    INSERT dbo.account_transaction_audit
        (ActionType, TransactionID, OldAccountID, OldAmount,
         ChangedBy, ChangedAt)
    SELECT 'DELETE', d.TransactionID, d.AccountID, d.Amount,
           ORIGINAL_LOGIN(), SYSDATETIME()
    FROM deleted d
    LEFT JOIN inserted i ON i.TransactionID = d.TransactionID
    WHERE i.TransactionID IS NULL;
END;
GO

CREATE VIEW dbo.vw_accounts AS
SELECT AccountID, AccountType, Balance
FROM dbo.Accounts;
GO

CREATE TRIGGER dbo.trg_accounts_balance_guard
ON dbo.vw_accounts
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.Accounts a ON a.AccountID = i.AccountID
        WHERE a.AccountType = 'Savings'
          AND i.Balance < 0
    )
        THROW 52001, 'Savings account balance cannot be negative.', 1;

    UPDATE a
       SET a.AccountType = i.AccountType,
           a.Balance = i.Balance
    FROM dbo.Accounts a
    JOIN inserted i ON i.AccountID = a.AccountID;
END;
GO
-- Account 5 would become negative.
-- The trigger rejects the entire batch, so no balances change.
BEGIN TRY
    UPDATE dbo.vw_accounts
    SET Balance = CASE AccountID
                    WHEN 1 THEN 510
                    WHEN 2 THEN 810
                    WHEN 3 THEN 260
                    WHEN 4 THEN 1010
                    WHEN 5 THEN -10
                  END
    WHERE AccountID BETWEEN 1 AND 5;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ExpectedError;
END CATCH;

SELECT * FROM dbo.Accounts ORDER BY AccountID;
GO

-- Test transaction audit
INSERT dbo.account_transaction(AccountID, Amount)
VALUES (1,25);

UPDATE dbo.account_transaction
SET Amount = 30
WHERE TransactionID = 1;

DELETE dbo.account_transaction
WHERE TransactionID = 2;

SELECT * FROM dbo.account_transaction_audit ORDER BY AuditID;