CREATE DATABASE HospitalAssignment;
USE HospitalAssignment;
CREATE TABLE Department (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(100) UNIQUE NOT NULL
);
CREATE TABLE Doctor (
    DoctorID INT AUTO_INCREMENT PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID)
);
CREATE TABLE Patient (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);
CREATE TABLE Visit (
    VisitID INT AUTO_INCREMENT PRIMARY KEY,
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
    BillingID INT AUTO_INCREMENT PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    CONSTRAINT CK_BillAmount CHECK (Amount >= 0),
    FOREIGN KEY (VisitID) REFERENCES Visit(VisitID)
);
DELIMITER //
CREATE TRIGGER VisitDateCheckInsert
BEFORE INSERT ON Visit
FOR EACH ROW
BEGIN
    IF NEW.VisitDate > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VisitDate cannot be in the future.';
    END IF;
END //
CREATE TRIGGER VisitDateCheckUpdate
BEFORE UPDATE ON Visit
FOR EACH ROW
BEGIN
    IF NEW.VisitDate > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VisitDate cannot be in the future.';
    END IF;
END //
DELIMITER ;

ALTER TABLE Patient
ADD COLUMN insurance_id VARCHAR(40) NULL;

RENAME TABLE Billing TO VisitBilling;






