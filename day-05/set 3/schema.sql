CREATE DATABASE HospitalRecordsDB;
GO

USE HospitalRecordsDB;
GO

-- 1. Departments
CREATE TABLE Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    FloorNumber INT NOT NULL CHECK (FloorNumber >= 0)
);

-- 2. Doctors
CREATE TABLE Doctors (
    DoctorID INT IDENTITY(100,1) PRIMARY KEY,
    DoctorName VARCHAR(150) NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    DepartmentID INT NOT NULL,
    CONSTRAINT FK_Doctors_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON UPDATE CASCADE ON DELETE NO ACTION
);

-- 3. Patients
CREATE TABLE Patients (
    PatientID INT IDENTITY(1000,1) PRIMARY KEY,
    PatientName VARCHAR(150) NOT NULL,
    Gender VARCHAR(15) NOT NULL CHECK (Gender IN ('Male', 'Female', 'Other')),
    Phone VARCHAR(15) NOT NULL,
    StreetAddress VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    PinCode VARCHAR(10) NOT NULL
);

-- 4. Visits (Valid visit dates cannot be in the future)
CREATE TABLE Visits (
    VisitID INT IDENTITY(5000,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    Diagnosis VARCHAR(250) NOT NULL,
    Prescription VARCHAR(500) NULL,
    CONSTRAINT CHK_Valid_VisitDate CHECK (VisitDate <= CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Visits_Patients FOREIGN KEY (PatientID)
        REFERENCES Patients(PatientID) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Visits_Doctors FOREIGN KEY (DoctorID)
        REFERENCES Doctors(DoctorID) ON UPDATE CASCADE ON DELETE NO ACTION
);

-- 5. Billing (Non-negative bill amounts & DEFAULT status 'Open')
CREATE TABLE Billing (
    BillID INT IDENTITY(9000,1) PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    BillAmount DECIMAL(12,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Open',
    BilledDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT CHK_NonNegative_Bill CHECK (BillAmount >= 0),
    CONSTRAINT CHK_Billing_Status CHECK (PaymentStatus IN ('Open', 'Paid', 'Insurance Pending', 'Cancelled')),
    CONSTRAINT FK_Billing_Visits FOREIGN KEY (VisitID)
        REFERENCES Visits(VisitID) ON UPDATE CASCADE ON DELETE CASCADE
);
GO
