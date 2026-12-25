IF DB_ID('Day09_Set3') IS NULL
    CREATE DATABASE Day09_Set3;
GO

USE Day09_Set3;
GO

DROP PROCEDURE IF EXISTS dbo.usp_Recharge;
DROP PROCEDURE IF EXISTS dbo.usp_LowBalanceNotifications_Cursor;
DROP FUNCTION IF EXISTS dbo.fn_ValidityDaysLeft;
DROP FUNCTION IF EXISTS dbo.fn_LastFiveRecharges;
DROP VIEW IF EXISTS dbo.vw_prepaid_subscribers;
DROP VIEW IF EXISTS dbo.vw_recharge_summary;
DROP TABLE IF EXISTS dbo.NotificationLog, dbo.RechargeHistory, dbo.Subscribers, dbo.Plans;
GO

CREATE TABLE dbo.Plans (
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(50) NOT NULL,
    RechargeAmount DECIMAL(10,2) NOT NULL,
    ValidityDays INT NOT NULL
);

CREATE TABLE dbo.Subscribers (
    SubscriberID INT PRIMARY KEY,
    SubscriberName VARCHAR(80) NOT NULL,
    PlanID INT NOT NULL REFERENCES dbo.Plans,
    AccountType VARCHAR(10) NOT NULL CHECK(AccountType IN ('Prepaid','Postpaid')),
    Balance DECIMAL(10,2) NOT NULL CHECK(Balance >= 0),
    ValidUntil DATE NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.RechargeHistory (
    RechargeID INT IDENTITY PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES dbo.Subscribers,
    PlanID INT NOT NULL REFERENCES dbo.Plans,
    Amount DECIMAL(10,2) NOT NULL,
    RechargedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.NotificationLog (
    NotificationID INT IDENTITY PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES dbo.Subscribers,
    MessageText VARCHAR(150) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsRead BIT NOT NULL DEFAULT 0
);

INSERT dbo.Plans
VALUES
(1,'Talk 28',199,28),
(2,'Data 56',399,56);

INSERT dbo.Subscribers
VALUES
(100,'Nila',1,'Prepaid',35,DATEADD(DAY,8,CONVERT(date,GETDATE())),1),
(101,'Dev',2,'Prepaid',250,DATEADD(DAY,25,CONVERT(date,GETDATE())),1),
(102,'Omar',1,'Postpaid',0,DATEADD(DAY,12,CONVERT(date,GETDATE())),1);

INSERT dbo.RechargeHistory(SubscriberID,PlanID,Amount)
VALUES
(100,1,199),
(100,2,399),
(101,1,199);
GO

CREATE VIEW dbo.vw_prepaid_subscribers
AS
SELECT
    SubscriberID,
    SubscriberName,
    PlanID,
    Balance,
    ValidUntil,
    IsActive
FROM dbo.Subscribers
WHERE AccountType = 'Prepaid';
GO

CREATE VIEW dbo.vw_recharge_summary
AS
SELECT
    s.SubscriberID,
    s.SubscriberName,
    COUNT(r.RechargeID) AS RechargeCount,
    COALESCE(SUM(r.Amount),0) AS TotalRecharged,
    MAX(r.RechargedAt) AS LastRechargeAt
FROM dbo.Subscribers s
LEFT JOIN dbo.RechargeHistory r
    ON r.SubscriberID = s.SubscriberID
GROUP BY
    s.SubscriberID,
    s.SubscriberName;
GO

CREATE FUNCTION dbo.fn_ValidityDaysLeft(@SubscriberID INT)
RETURNS INT
AS
BEGIN
    DECLARE @days INT;

    SELECT @days = DATEDIFF(
        DAY,
        CONVERT(date,GETDATE()),
        ValidUntil
    )
    FROM dbo.Subscribers
    WHERE SubscriberID = @SubscriberID;

    RETURN @days;
END;
GO

CREATE FUNCTION dbo.fn_LastFiveRecharges(@SubscriberID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        RechargeID,
        PlanID,
        Amount,
        RechargedAt
    FROM dbo.RechargeHistory
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargedAt DESC, RechargeID DESC
);
GO

CREATE PROCEDURE dbo.usp_Recharge
    @SubscriberID INT,
    @PlanID INT,
    @Amount DECIMAL(10,2),
    @NewBalance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF @Amount <= 0
            THROW 50201, 'Recharge amount must be positive.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Plans
            WHERE PlanID = @PlanID
        )
            THROW 50202, 'Plan does not exist.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Subscribers
            WHERE SubscriberID = @SubscriberID
              AND AccountType = 'Prepaid'
              AND IsActive = 1
        )
            THROW 50203, 'Active prepaid subscriber not found.', 1;

        UPDATE dbo.Subscribers WITH(UPDLOCK)
        SET
            Balance = Balance + @Amount,
            PlanID = @PlanID,
            ValidUntil = DATEADD(
                DAY,
                (
                    SELECT ValidityDays
                    FROM dbo.Plans
                    WHERE PlanID = @PlanID
                ),
                CASE
                    WHEN ValidUntil < CONVERT(date,GETDATE())
                    THEN CONVERT(date,GETDATE())
                    ELSE ValidUntil
                END
            )
        WHERE SubscriberID = @SubscriberID;

        SELECT @NewBalance = Balance
        FROM dbo.Subscribers
        WHERE SubscriberID = @SubscriberID;

        INSERT dbo.RechargeHistory(SubscriberID,PlanID,Amount)
        VALUES(@SubscriberID,@PlanID,@Amount);

        COMMIT;
    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;

        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.usp_LowBalanceNotifications_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id INT;

    DECLARE subscriber_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT SubscriberID
        FROM dbo.Subscribers
        WHERE AccountType = 'Prepaid'
          AND IsActive = 1
          AND Balance < 50;

    OPEN subscriber_cursor;

    FETCH NEXT FROM subscriber_cursor INTO @id;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT dbo.NotificationLog(SubscriberID,MessageText)
        VALUES(
            @id,
            'Your prepaid balance is below 50. Please recharge.'
        );

        FETCH NEXT FROM subscriber_cursor INTO @id;
    END

    CLOSE subscriber_cursor;
    DEALLOCATE subscriber_cursor;
END;
GO

-- Set-based equivalent

INSERT dbo.NotificationLog(SubscriberID,MessageText)
SELECT
    SubscriberID,
    'Your prepaid balance is below 50. Please recharge.'
FROM dbo.Subscribers
WHERE AccountType = 'Prepaid'
  AND IsActive = 1
  AND Balance < 50;

-- Compare execution time

SET STATISTICS TIME ON;
GO