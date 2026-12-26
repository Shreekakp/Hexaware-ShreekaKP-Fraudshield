CREATE DATABASE HospitalAssignment;
GO

USE HospitalAssignment;
GO

CREATE TABLE Department (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Doctor (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID)
);

CREATE TABLE Patient (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Visit (
    VisitID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Prescription VARCHAR(200),
    Status VARCHAR(20) NOT NULL DEFAULT 'Open',
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
);

CREATE TABLE Billing (
    BillingID INT IDENTITY(1,1) PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    CONSTRAINT CK_BillAmount CHECK (Amount >= 0),
    FOREIGN KEY (VisitID) REFERENCES Visit(VisitID)
);
GO

CREATE TRIGGER VisitDateCheckInsert
ON Visit
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE VisitDate > CAST(GETDATE() AS DATE)
    )
    BEGIN
        THROW 50001, 'VisitDate cannot be in the future.', 1;
    END;
END;
GO

CREATE TRIGGER VisitDateCheckUpdate
ON Visit
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE VisitDate > CAST(GETDATE() AS DATE)
    )
    BEGIN
        THROW 50002, 'VisitDate cannot be in the future.', 1;
    END;
END;
GO

ALTER TABLE Patient
ADD insurance_id VARCHAR(40) NULL;

EXEC sp_rename 'dbo.Billing', 'VisitBilling';






