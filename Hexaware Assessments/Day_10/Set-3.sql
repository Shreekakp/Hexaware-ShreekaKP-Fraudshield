IF DB_ID('Day10_Set3') IS NULL CREATE DATABASE Day10_Set3;
GO
USE Day10_Set3;
GO

DROP TRIGGER IF EXISTS dbo.trg_Admissions_CapacityAndAudit;
DROP TABLE IF EXISTS dbo.admission_audit, dbo.Admissions, dbo.Wards;
GO

CREATE TABLE dbo.Wards
(
    WardID INT PRIMARY KEY,
    WardName VARCHAR(60) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity >= 0)
);

CREATE TABLE dbo.Admissions
(
    AdmissionID INT PRIMARY KEY,
    PatientName VARCHAR(80) NOT NULL,
    WardID INT NOT NULL REFERENCES dbo.Wards(WardID),
    AdmissionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.admission_audit
(
    AuditID INT IDENTITY PRIMARY KEY,
    ActionType VARCHAR(10) NOT NULL,
    AdmissionID INT NOT NULL,
    OldPatientName VARCHAR(80) NULL,
    NewPatientName VARCHAR(80) NULL,
    OldWardID INT NULL,
    NewWardID INT NULL,
    ChangedAt DATETIME2 NOT NULL,
    ChangedBy SYSNAME NOT NULL
);
GO

INSERT dbo.Wards VALUES (1,'North',2),(2,'South',3);
INSERT dbo.Admissions(AdmissionID,PatientName,WardID)
VALUES (100,'Patient A',1);
GO

CREATE TRIGGER dbo.trg_Admissions_CapacityAndAudit
ON dbo.Admissions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.Wards w
        JOIN
        (
            SELECT WardID FROM inserted
            UNION
            SELECT WardID FROM deleted
        ) affected ON affected.WardID = w.WardID
        CROSS APPLY
        (
            SELECT COUNT(*) AS Occupied
            FROM dbo.Admissions a
            WHERE a.WardID = w.WardID
        ) occupancy
        WHERE occupancy.Occupied > w.Capacity
    )
        THROW 53001,
              'Admission blocked: ward capacity would be exceeded.',
              1;

    -- Audit updates
    INSERT dbo.admission_audit
        (ActionType, AdmissionID, OldPatientName, NewPatientName,
         OldWardID, NewWardID, ChangedAt, ChangedBy)
    SELECT 'UPDATE', i.AdmissionID, d.PatientName, i.PatientName,
           d.WardID, i.WardID, SYSDATETIME(), ORIGINAL_LOGIN()
    FROM inserted i
    JOIN deleted d ON d.AdmissionID = i.AdmissionID;

    -- Audit inserts
    INSERT dbo.admission_audit
        (ActionType, AdmissionID, NewPatientName, NewWardID,
         ChangedAt, ChangedBy)
    SELECT 'INSERT', i.AdmissionID, i.PatientName, i.WardID,
           SYSDATETIME(), ORIGINAL_LOGIN()
    FROM inserted i
    LEFT JOIN deleted d ON d.AdmissionID = i.AdmissionID
    WHERE d.AdmissionID IS NULL;

    -- Audit deletes
    INSERT dbo.admission_audit
        (ActionType, AdmissionID, OldPatientName, OldWardID,
         ChangedAt, ChangedBy)
    SELECT 'DELETE', d.AdmissionID, d.PatientName, d.WardID,
           SYSDATETIME(), ORIGINAL_LOGIN()
    FROM deleted d
    LEFT JOIN inserted i ON i.AdmissionID = d.AdmissionID
    WHERE i.AdmissionID IS NULL;
END;
GO
-- Ward 1 has capacity 2 and currently has one admission.
-- This two-row insert would exceed capacity, so the whole statement fails.
BEGIN TRY
    INSERT dbo.Admissions(AdmissionID, PatientName, WardID)
    VALUES (101,'Patient B',1),
           (102,'Patient C',1);
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ExpectedError;
END CATCH;

SELECT * FROM dbo.Admissions WHERE WardID = 1;
SELECT * FROM dbo.admission_audit ORDER BY AuditID;