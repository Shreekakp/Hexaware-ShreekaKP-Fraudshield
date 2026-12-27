CREATE DATABASE Day08Bank;
GO

USE Day08Bank;
GO

ALTER DATABASE Day08Bank
SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Balance DECIMAL(14,2) NOT NULL CHECK (Balance >= 0),
    Status VARCHAR(20) NOT NULL
);

CREATE TABLE Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL REFERENCES Accounts(AccountID),
    TransactionType VARCHAR(20) NOT NULL,
    Amount DECIMAL(14,2) NOT NULL,
    BalanceAfter DECIMAL(14,2) NOT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO Accounts VALUES
(1,'Ravi',50000,'Active'),
(2,'Priya',30000,'Active'),
(3,'Arun',20000,'Blocked');
GO

CREATE PROCEDURE TransferFunds
    @FromAccount INT,
    @ToAccount INT,
    @Amount DECIMAL(14,2),
    @SimulateFailure BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Amount IS NULL OR @Amount <= 0
            THROW 50001, 'Invalid transfer amount.', 1;

        IF @FromAccount IS NULL OR @ToAccount IS NULL
           OR @FromAccount = @ToAccount
            THROW 50002, 'Invalid account selection.', 1;

        DECLARE @FromBalance DECIMAL(14,2);
        DECLARE @FromStatus VARCHAR(20);
        DECLARE @ToStatus VARCHAR(20);

        SELECT
            @FromBalance = Balance,
            @FromStatus = Status
        FROM Accounts WITH (UPDLOCK,HOLDLOCK)
        WHERE AccountID = @FromAccount;

        SELECT @ToStatus = Status
        FROM Accounts WITH (UPDLOCK,HOLDLOCK)
        WHERE AccountID = @ToAccount;

        IF @FromStatus IS NULL OR @ToStatus IS NULL
            THROW 50003, 'Account not found.', 1;

        IF @FromStatus <> 'Active' OR @ToStatus <> 'Active'
            THROW 50004, 'Account is not active.', 1;

        IF @FromBalance < @Amount
            THROW 50005, 'Insufficient balance.', 1;

        UPDATE Accounts
        SET Balance = Balance - @Amount
        WHERE AccountID = @FromAccount;

        IF @SimulateFailure = 1
            THROW 50006, 'Simulated failure after debit.', 1;

        UPDATE Accounts
        SET Balance = Balance + @Amount
        WHERE AccountID = @ToAccount;

        INSERT INTO Transactions (
            AccountID,TransactionType,Amount,BalanceAfter
        )
        SELECT AccountID,'Debit',-@Amount,Balance
        FROM Accounts
        WHERE AccountID = @FromAccount;

        INSERT INTO Transactions (
            AccountID,TransactionType,Amount,BalanceAfter
        )
        SELECT AccountID,'Credit',@Amount,Balance
        FROM Accounts
        WHERE AccountID = @ToAccount;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

SELECT * FROM Accounts;

EXEC TransferFunds
    @FromAccount = 1,
    @ToAccount = 2,
    @Amount = 5000;

SELECT * FROM Accounts;

SELECT * FROM Transactions;

SELECT * FROM Accounts;

BEGIN TRY
    EXEC TransferFunds
        @FromAccount = 1,
        @ToAccount = 2,
        @Amount = 2000,
        @SimulateFailure = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

SELECT * FROM Accounts;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Accounts
    SET Balance = Balance - 1000
    WHERE AccountID = 1
      AND Status = 'Active'
      AND Balance >= 1000;

    IF @@ROWCOUNT <> 1
        THROW 50007, 'Debit failed.', 1;

    UPDATE Accounts
    SET Balance = Balance + 1000
    WHERE AccountID = 2
      AND Status = 'Active';

    IF @@ROWCOUNT <> 1
        THROW 50008, 'Credit failed.', 1;

    INSERT INTO Transactions (
        AccountID,TransactionType,Amount,BalanceAfter
    )
    SELECT AccountID,'Debit',-1000,Balance
    FROM Accounts WHERE AccountID = 1;

    INSERT INTO Transactions (
        AccountID,TransactionType,Amount,BalanceAfter
    )
    SELECT AccountID,'Credit',1000,Balance
    FROM Accounts WHERE AccountID = 2;

    SAVE TRANSACTION FeeSavepoint;

    UPDATE Accounts
    SET Balance = Balance - 50
    WHERE AccountID = 1 AND Balance >= 50;

    IF @@ROWCOUNT = 1
    BEGIN
        INSERT INTO Transactions (
            AccountID,TransactionType,Amount,BalanceAfter
        )
        SELECT AccountID,'Fee',-50,Balance
        FROM Accounts WHERE AccountID = 1;

        ROLLBACK TRANSACTION FeeSavepoint;
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT * FROM Accounts;
SELECT * FROM Transactions;

DECLARE @MonthStart DATE = DATEFROMPARTS(
    YEAR(GETDATE()),MONTH(GETDATE()),1
);

WITH StatementCTE AS (
    SELECT
        TransactionID,
        AccountID,
        TransactionType,
        Amount,
        BalanceAfter,
        TransactionDate,
        ROW_NUMBER() OVER (
            PARTITION BY AccountID
            ORDER BY TransactionDate,TransactionID
        ) AS RowNum,
        LAG(BalanceAfter) OVER (
            PARTITION BY AccountID
            ORDER BY TransactionDate,TransactionID
        ) AS PreviousBalance
    FROM Transactions
)
SELECT
    TransactionID,
    AccountID,
    TransactionType,
    Amount,
    COALESCE(PreviousBalance,BalanceAfter - Amount) AS PreviousBalance,
    BalanceAfter,
    TransactionDate,
    RowNum
FROM StatementCTE
WHERE TransactionDate >= @MonthStart
  AND TransactionDate < DATEADD(MONTH,1,@MonthStart)
ORDER BY AccountID,RowNum;



USE Day08Bank;
GO

BEGIN TRANSACTION;

UPDATE Accounts
SET Balance = Balance + 100
WHERE AccountID = 1;

WAITFOR DELAY '00:00:15';

COMMIT TRANSACTION;

USE Day08Bank;
GO

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT * FROM Accounts
WHERE AccountID = 1;

USE Day08Bank;
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

BEGIN TRANSACTION;

SELECT * FROM Accounts
WHERE AccountID = 1;

COMMIT TRANSACTION;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

