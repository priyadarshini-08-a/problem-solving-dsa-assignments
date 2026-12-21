USE HospitalRecordsDB;
GO

-- ==========================================================
-- TASK 3: ALTER TABLE OPERATIONS & DOCUMENTED EFFECTS
-- ==========================================================

-- 1. ADD COLUMN: Adds 'insurance_id' as a nullable column to existing Patients rows without data loss.
ALTER TABLE Patients
ADD insurance_id VARCHAR(30) NULL;

-- 2. DROP CONSTRAINT: Drops the Billing status check constraint to allow custom workflow statuses.
ALTER TABLE Billing
DROP CONSTRAINT CHK_Billing_Status;

-- 3. RENAME TABLE: Renames 'Billing' to 'PatientBills' using sp_rename (metadata-only update; FKs remain intact).
EXEC sp_rename 'Billing', 'PatientBills';
GO

-- ==========================================================
-- TASK 4A: INSERT SAMPLE DATA
-- ==========================================================

INSERT INTO Departments (DepartmentName, FloorNumber) VALUES
('Cardiology', 2),
('Orthopedics', 3),
('Neurology', 4),
('General Medicine', 1);

INSERT INTO Doctors (DoctorName, Specialization, Phone, DepartmentID) VALUES
('Dr. Arvind Swaminathan', 'Interventional Cardiologist', '9840100001', 1),
('Dr. Kavitha Rajan', 'Cardiac Electrophysiologist', '9840100002', 1),
('Dr. Suresh Babu', 'Orthopedic Surgeon', '9840100003', 2),
('Dr. Nithya Menon', 'Neurologist', '9840100004', 3),
('Dr. Pradeep Kumar', 'Internal Medicine Specialist', '9840100005', 4);

INSERT INTO Patients (PatientName, Gender, Phone, StreetAddress, City, PinCode, insurance_id) VALUES
('Ramesh Natarajan', 'Male', '9840200001', '14 Luz Church Road, Mylapore', 'Chennai', '600004', 'STAR-99101'),
('Lakshmi Narayanan', 'Female', '9840200002', '22 Adyar Bridge Road', 'Chennai', '600020', 'HDFC-88202'),
('Senthil Velan', 'Male', '9840200003', '9 Anna Salai, Teynampet', 'Chennai', '600018', NULL),
('Anitha Krishnan', 'Female', '9840200004', '51 Velachery Main Road', 'Chennai', '600042', 'ICICI-77303'),
('Karthik Subramanian', 'Male', '9840200005', '88 OMR, Sholinganallur', 'Chennai', '600119', NULL);

INSERT INTO Visits (PatientID, DoctorID, VisitDate, Diagnosis, Prescription) VALUES
(1000, 100, '2026-12-03', 'Hypertension Stage 1', 'Telmisartan 40mg once daily'),
(1001, 102, '2026-12-10', 'Lumbar Disc Strain', 'Aceclofenac 100mg + Physiotherapy'),
(1002, 104, '2026-12-15', 'Viral Upper Respiratory Infection', 'Paracetamol 650mg SOS + Steam inhalation'),
(1003, 101, '2026-11-22', 'Atrial Fibrillation Follow-up', 'Apixaban 5mg twice daily'),
(1004, 103, '2026-12-18', 'Chronic Migraine', 'Sumatriptan 50mg as needed');

INSERT INTO PatientBills (VisitID, BillAmount, PaymentStatus) VALUES
(5000, 2500.00, 'Paid'),
(5001, 4200.00, DEFAULT), -- Uses DEFAULT 'Open'
(5002, 850.00,  'Paid'),
(5003, 6000.00, 'Insurance Pending'),
(5004, 1800.00, DEFAULT); -- Uses DEFAULT 'Open'

-- ==========================================================
-- TASK 4B: UPDATE, DELETE & RETRIEVAL WITH WHERE & LIKE
-- ==========================================================

-- Update bill status after payment collection
UPDATE PatientBills
SET PaymentStatus = 'Paid'
WHERE VisitID = 5001;

-- Delete an unpaid bill entry created in error (demonstrating DELETE with WHERE)
DELETE FROM PatientBills
WHERE VisitID = 5004 AND PaymentStatus = 'Open';

-- Query 1: Retrieve patients who visited in December 2026
SELECT 
    p.PatientID,
    p.PatientName,
    p.insurance_id,
    v.VisitDate,
    v.Diagnosis,
    d.DoctorName
FROM Visits v
JOIN Patients p ON v.PatientID = p.PatientID
JOIN Doctors d ON v.DoctorID = d.DoctorID
WHERE v.VisitDate >= '2026-12-01' 
  AND v.VisitDate <= '2026-12-31';

-- Query 2: Retrieve doctors belonging to departments matching 'Cardio%' using LIKE
SELECT 
    d.DoctorID,
    d.DoctorName,
    d.Specialization,
    dept.DepartmentName,
    dept.FloorNumber
FROM Doctors d
JOIN Departments dept ON d.DepartmentID = dept.DepartmentID
WHERE dept.DepartmentName LIKE 'Cardio%';
GO
