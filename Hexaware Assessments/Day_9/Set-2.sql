IF DB_ID('Day09_Set2') IS NULL
    CREATE DATABASE Day09_Set2;
GO

USE Day09_Set2;
GO

DROP PROCEDURE IF EXISTS dbo.usp_RenewPolicy;
DROP PROCEDURE IF EXISTS dbo.usp_LapsePolicies_Cursor;
DROP FUNCTION IF EXISTS dbo.fn_PremiumWithNoClaimDiscount;
DROP FUNCTION IF EXISTS dbo.fn_AgentRenewalQuotes;
DROP VIEW IF EXISTS dbo.vw_policy_due;
DROP TABLE IF EXISTS dbo.Communications, dbo.PolicyAudit, dbo.Claims, dbo.Policies, dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(80) NOT NULL,
    Email VARCHAR(120) NOT NULL
);

CREATE TABLE dbo.Policies (
    PolicyID INT PRIMARY KEY,
    CustomerID INT NOT NULL REFERENCES dbo.Customers(CustomerID),
    AgentID INT NOT NULL,
    PolicyType VARCHAR(30) NOT NULL,
    AnnualPremium DECIMAL(10,2) NOT NULL,
    RenewalDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK(Status IN ('Active','Lapsed','Cancelled')),
    LastPremiumPaid DATE NULL,
    NoClaimYears INT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.Claims (
    ClaimID INT PRIMARY KEY,
    PolicyID INT NOT NULL REFERENCES dbo.Policies(PolicyID),
    Status VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.PolicyAudit (
    AuditID INT IDENTITY PRIMARY KEY,
    PolicyID INT NOT NULL,
    ActionName VARCHAR(30) NOT NULL,
    OldPremium DECIMAL(10,2) NULL,
    NewPremium DECIMAL(10,2) NULL,
    ActionAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Communications (
    CommunicationID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    MessageText VARCHAR(200) NOT NULL,
    Category VARCHAR(30) NOT NULL,
    Resolved BIT NOT NULL
);

INSERT dbo.Customers
VALUES
(1,'Meera','meera@example.com'),
(2,'Karan','karan@example.com');

INSERT dbo.Policies
VALUES
(501,1,20,'Health',12000,DATEADD(DAY,20,CONVERT(date,GETDATE())),'Active',DATEADD(DAY,-20,CONVERT(date,GETDATE())),3),
(502,2,20,'Auto',9000,DATEADD(DAY,50,CONVERT(date,GETDATE())),'Active',DATEADD(DAY,-400,CONVERT(date,GETDATE())),0);

INSERT dbo.Claims
VALUES
(9001,501,'Closed');

INSERT dbo.Communications
VALUES
(1,1,'Please call about claim delay','Complaint',0),
(2,2,'Policy documents sent','General',1);
GO

CREATE VIEW dbo.vw_policy_due
AS
SELECT
    p.PolicyID,
    p.CustomerID,
    c.CustomerName,
    c.Email,
    p.AgentID,
    p.PolicyType,
    p.RenewalDate,
    p.Status
FROM dbo.Policies p
JOIN dbo.Customers c
    ON c.CustomerID = p.CustomerID
WHERE p.RenewalDate >= CONVERT(date,GETDATE())
  AND p.RenewalDate <= DATEADD(DAY,30,CONVERT(date,GETDATE()));
GO

CREATE FUNCTION dbo.fn_PremiumWithNoClaimDiscount(
    @BasePremium DECIMAL(10,2),
    @NoClaimYears INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @discount DECIMAL(5,4) =
        CASE
            WHEN @NoClaimYears >= 5 THEN .20
            WHEN @NoClaimYears >= 3 THEN .10
            ELSE 0
        END;

    RETURN CONVERT(
        DECIMAL(10,2),
        @BasePremium * (1 - @discount)
    );
END;
GO

CREATE FUNCTION dbo.fn_AgentRenewalQuotes(@AgentID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        PolicyID,
        CustomerID,
        RenewalDate,
        AnnualPremium AS CurrentPremium,
        dbo.fn_PremiumWithNoClaimDiscount(
            AnnualPremium,
            NoClaimYears
        ) AS QuotePremium
    FROM dbo.Policies
    WHERE AgentID = @AgentID
      AND Status = 'Active'
);
GO

CREATE PROCEDURE dbo.usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE
            @old DECIMAL(10,2),
            @new DECIMAL(10,2),
            @years INT;

        SELECT
            @old = AnnualPremium,
            @years = NoClaimYears
        FROM dbo.Policies WITH(UPDLOCK,HOLDLOCK)
        WHERE PolicyID = @PolicyID
          AND Status = 'Active';

        IF @old IS NULL
            THROW 50101, 'Policy is missing or not active.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.Claims
            WHERE PolicyID = @PolicyID
              AND Status = 'Pending'
        )
            THROW 50102, 'Policy has a pending claim.', 1;

        SET @new = dbo.fn_PremiumWithNoClaimDiscount(
            @old,
            @years
        );

        UPDATE dbo.Policies
        SET
            AnnualPremium = @new,
            RenewalDate = DATEADD(YEAR,1,RenewalDate),
            LastPremiumPaid = CONVERT(date,GETDATE())
        WHERE PolicyID = @PolicyID;

        INSERT dbo.PolicyAudit(
            PolicyID,
            ActionName,
            OldPremium,
            NewPremium
        )
        VALUES(
            @PolicyID,
            'Renew',
            @old,
            @new
        );

        COMMIT;
    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;

        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.usp_LapsePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @id INT,
        @old DECIMAL(10,2);

    DECLARE policy_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT
            PolicyID,
            AnnualPremium
        FROM dbo.Policies
        WHERE Status = 'Active'
          AND LastPremiumPaid < DATEADD(
              DAY,-30,CONVERT(date,GETDATE())
          );

    OPEN policy_cursor;

    FETCH NEXT FROM policy_cursor INTO @id,@old;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Policies
        SET Status = 'Lapsed'
        WHERE PolicyID = @id
          AND Status = 'Active';

        IF @@ROWCOUNT = 1
        BEGIN
            INSERT dbo.PolicyAudit(
                PolicyID,
                ActionName,
                OldPremium,
                NewPremium
            )
            VALUES(
                @id,
                'Lapse',
                @old,
                @old
            );
        END

        FETCH NEXT FROM policy_cursor INTO @id,@old;
    END

    CLOSE policy_cursor;
    DEALLOCATE policy_cursor;
END;
GO

-- Set-based version

UPDATE dbo.Policies
SET Status = 'Lapsed'
OUTPUT
    inserted.PolicyID,
    'Lapse',
    deleted.AnnualPremium,
    inserted.AnnualPremium
INTO dbo.PolicyAudit(
    PolicyID,
    ActionName,
    OldPremium,
    NewPremium
)
WHERE Status = 'Active'
  AND LastPremiumPaid < DATEADD(
      DAY,-30,CONVERT(date,GETDATE())
  );
GO