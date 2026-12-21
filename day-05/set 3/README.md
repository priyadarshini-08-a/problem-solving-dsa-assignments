# Day 5 – Set 3: Hospital Patient Records and Clinical Notes
**SQL Server 2025 & MongoDB 8.0**

---

## 1. Three Key Assumptions
1. **Single Primary Doctor per Visit:** Each hospital visit is handled by one attending doctor (multi-doctor consultations are recorded as separate visit entries).
2. **One Consolidated Bill per Visit:** Each visit generates a single billing record (1:1 relationship between `Visits` and `Billing`), while payment statuses are tracked via the `PaymentStatus` column.
3. **Unstructured Clinical Notes in MongoDB:** Detailed free-text clinical notes, vitals, and lab observations are stored in MongoDB linked via `visitId`, while structured diagnosis summaries remain in SQL Server for reporting.

---

## 2. Normalisation to 3NF & ER Diagram

### Decomposition Steps
* **1NF (Atomic Columns & Primary Key):** Decompose compound `address` into atomic fields (`StreetAddress, City, PinCode`) and assign a unique `VisitID` to each patient visit so multiple visits per patient do not create repeating groups.
* **2NF (Remove Partial Dependencies):** Separate patient demographics (`PatientName, Phone, City`) and doctor details (`DoctorName, Specialization`) out of the visit sheet so they depend solely on `PatientID` and `DoctorID` rather than `VisitID`.
* **3NF (Remove Transitive Dependencies):** Extract `Department` from `Doctor` (`VisitID -> DoctorID -> DepartmentID -> DepartmentName`) and separate `Billing` (`VisitID -> BillID -> BillAmount, PaymentStatus`) to eliminate transitive dependencies:
  1. `Departments (DepartmentID, DepartmentName, FloorNumber)`
  2. `Doctors (DoctorID, DoctorName, Specialization, Phone, DepartmentID)`
  3. `Patients (PatientID, PatientName, Gender, Phone, StreetAddress, City, PinCode)`
  4. `Visits (VisitID, PatientID, DoctorID, VisitDate, Diagnosis, Prescription)`
  5. `Billing (BillID, VisitID, BillAmount, PaymentStatus, BilledDate)`

### Entity-Relationship (ER) Diagram
```text
+------------------+       +-------------------------+       +------------------+
|   Departments    |       |         Doctors         |       |     Patients     |
+------------------+       +-------------------------+       +------------------+
| PK DepartmentID  |──1:N──| PK DoctorID             |       | PK PatientID     |
| UQ DepartmentName|       |    DoctorName           |       |    PatientName   |
|    FloorNumber   |       |    Specialization       |       |    Gender, Phone |
+------------------+       |    Phone                |       |    StreetAddress |
                           | FK DepartmentID         |       |    City, PinCode |
                           +-------------------------+       +------------------+
                                        |                             |
                                       1:N                           1:N
                                        |                             |
                                        +--------------+--------------+
                                                       |
                                                       v
                                        +-----------------------------+
                                        |           Visits            |
                                        +-----------------------------+
                                        | PK VisitID                  |
                                        | FK PatientID, DoctorID      |
                                        |    VisitDate                |
                                        |    Diagnosis, Prescription  |
                                        +-----------------------------+
                                                       |
                                                      1:1
                                                       |
                                                       v
                                        +-----------------------------+
                                        |           Billing           |
                                        +-----------------------------+
                                        | PK BillID                   |
                                        | UQ/FK VisitID               |
                                        |    BillAmount               |
                                        |    PaymentStatus ('Open')   |
                                        |    BilledDate               |
                                        +-----------------------------+
```

---

## 3. Documented Effects of `ALTER TABLE` Operations
1. **`ALTER TABLE Patients ADD insurance_id VARCHAR(30) NULL;`**: Adds the new `insurance_id` column to the `Patients` table metadata and populates `NULL` for all existing records without locking or rewriting historical rows.
2. **`ALTER TABLE Billing DROP CONSTRAINT CHK_Billing_Status;`**: Removes the check constraint restricting `PaymentStatus` values so custom hospital billing statuses can be inserted.
3. **`EXEC sp_rename 'Billing', 'PatientBills';`**: Updates the table name in SQL Server system metadata from `Billing` to `PatientBills` while keeping all existing rows, indexes, and foreign key relationships (`FK_Billing_Visits`) intact.
