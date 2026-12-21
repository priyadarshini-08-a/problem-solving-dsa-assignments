# Day 5 – Set 2: Bank Branch Accounts and Customer Activity
**SQL Server 2025 & MongoDB 8.0**

---

## 1. Normalisation to 3NF/BCNF, Keys & ER Diagram

### Key Identification
* **Candidate Keys (Original Sheet):** `AccountNumber` uniquely identifies each account row; `(CustomerID, BranchID, AccountType)` could act as a composite candidate key if customers hold at most one account type per branch, though `AccountNumber` is the simplest single-attribute key.
* **Composite Keys (Normalized Design):** `AccountTransactions (AccountID, TransactionID)` if modeling composite relationships. In our 3NF/BCNF schema, surrogate `IDENTITY` primary keys (`CustomerID`, `BranchID`, `RM_ID`, `AccountID`) are paired with natural `UNIQUE` constraints (`AccountNumber`, `BranchCode`, `Email`).

### Normalisation Steps
* **1NF:** Split compound fields (`address` into `StreetAddress, City, PinCode`; `last transaction text` into a separate `Transactions` table so multiple transactions do not overwrite one another).
* **2NF:** All non-key attributes depend on the entire primary key (no partial dependencies).
* **3NF & BCNF:** Remove transitive dependencies (`AccountNumber -> BranchID -> BranchName, City` and `AccountNumber -> RM_ID -> RMName, BranchID`). Every determinant in every table is a candidate key (satisfying BCNF):
  1. `Branches (BranchID, BranchCode, BranchName, City)`
  2. `RelationshipManagers (RM_ID, RMName, RMPhone, BranchID)`
  3. `Customers (CustomerID, FullName, Email, Phone, StreetAddress, City, PinCode)`
  4. `Accounts (AccountID, AccountNumber, CustomerID, BranchID, RM_ID, AccountType, Balance, OpenedDate, Status)`
  5. `Transactions (TransactionID, AccountID, TransactionText, Amount, TransactionDate)`

### Entity-Relationship (ER) Diagram
```text
+------------------+       +-------------------------+       +------------------+
|     Branches     |       |   RelationshipManagers  |       |    Customers     |
+------------------+       +-------------------------+       +------------------+
| PK BranchID      |──1:N──| PK RM_ID                |       | PK CustomerID    |
| UQ BranchCode    |       |    RMName               |       |    FullName      |
|    BranchName    |       |    RMPhone              |       | UQ Email         |
|    City          |       | FK BranchID             |       |    Phone         |
+------------------+       +-------------------------+       |    StreetAddress |
         |                              |                    |    City, PinCode |
        1:N                            1:N                   +------------------+
         |                              |                             |
         +---------------+--------------+                             |
                         |                                           1:N
                         v                                            |
              +-----------------------------------+                   |
              |             Accounts              |<------------------+
              +-----------------------------------+
              | PK AccountID                      |
              | UQ AccountNumber                  |
              | FK CustomerID, BranchID, RM_ID    |
              |    AccountType                    |
              |    Balance                        |
              |    OpenedDate, Status             |
              +-----------------------------------+
                                |
                               1:N
                                |
                                v
              +-----------------------------------+
              |           Transactions            |
              +-----------------------------------+
              | PK TransactionID                  |
              | FK AccountID                      |
              |    TransactionText                |
              |    Amount, TransactionDate        |
              +-----------------------------------+
```

---

## 2. DROP vs. TRUNCATE vs. DELETE Summary

| Command | Category | Identity Column Effect | Rollback Behavior (SQL Server) |
| :--- | :--- | :--- | :--- |
| **`DELETE`** | DML | Preserves current identity counter | Supports `ROLLBACK` inside a transaction |
| **`TRUNCATE`** | DDL | Resets identity counter back to seed | Supports `ROLLBACK` inside a transaction |
| **`DROP`** | DDL | Removes table and identity metadata | Supports `ROLLBACK` inside a transaction |

---

## 3. Why Customer Activity Logs Are Better in MongoDB Than SQL Server
1. **Built-In Retention via Capped Collections:** MongoDB capped collections automatically overwrite the oldest log documents once the size or document cap is reached, eliminating manual `DELETE` cleanup jobs and table bloat in SQL Server.
2. **High-Throughput Append Writes:** Capped collections preserve insertion order on disk and avoid heavy B-tree index rebalancing and transaction-log overhead during burst login/clickstream traffic.
3. **Flexible Event Payloads:** Different customer events (`LOGIN`, `FUND_TRANSFER`, `PASSWORD_CHANGE`) carry different metadata fields (device info, IP, payee details), which fit naturally in JSON documents without sparse `NULL` columns or schema migrations.
