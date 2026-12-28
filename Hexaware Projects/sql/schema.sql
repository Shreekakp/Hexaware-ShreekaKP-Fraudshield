USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'FraudShieldDB')
BEGIN
    ALTER DATABASE FraudShieldDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FraudShieldDB;
END
GO

CREATE DATABASE FraudShieldDB;
GO

USE FraudShieldDB;
GO

CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    CONSTRAINT uq_customer_email UNIQUE (Email)
);

CREATE TABLE Card (
    CardID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    CardNumberMasked VARCHAR(20) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_card_customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT chk_card_status CHECK (Status IN ('Active', 'Blocked', 'Expired'))
);

CREATE TABLE Merchant (
    MerchantID INT IDENTITY(1,1) PRIMARY KEY,
    MerchantName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(50) NOT NULL
);

CREATE TABLE [Transaction] (
    TransactionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    CardID INT NOT NULL,
    MerchantID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    OccurredAt DATETIME2(6) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_txn_card FOREIGN KEY (CardID) REFERENCES Card(CardID),
    CONSTRAINT fk_txn_merchant FOREIGN KEY (MerchantID) REFERENCES Merchant(MerchantID),
    CONSTRAINT chk_txn_amount CHECK (Amount > 0)
);

CREATE INDEX idx_txn_card_occurred ON [Transaction] (CardID, OccurredAt);

CREATE TABLE FraudFlag (
    FlagID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID BIGINT NOT NULL,
    RiskScore DECIMAL(5,2),
    Reason NVARCHAR(200),
    FlaggedAt DATETIME2(6),
    ReviewStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_flag_txn FOREIGN KEY (TransactionID) REFERENCES [Transaction](TransactionID),
    CONSTRAINT chk_flag_score CHECK (RiskScore BETWEEN 0 AND 100)
);

CREATE TABLE RiskRule (
    RuleID INT IDENTITY(1,1) PRIMARY KEY,
    RuleName NVARCHAR(100) NOT NULL,
    Threshold DECIMAL(10,2),
    Active BIT NOT NULL DEFAULT 1
);
GO