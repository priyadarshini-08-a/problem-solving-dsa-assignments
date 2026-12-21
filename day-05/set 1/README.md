# Day 5 – Databases, Normalisation and Data Definition
**Set 1 – Retail Inventory and Product Reviews (SQL Server 2025 & MongoDB 8.0)**

---

## 1. Normalisation to 3NF, Anomalies & ER Diagram

### Original Spreadsheet Anomalies
Storing all attributes in one flat table (`SKU, product_name, category, supplier_name, supplier_phone, warehouse, quantity, reorder_level`) causes three anomalies:
* **Insertion Anomaly:** You cannot record a new supplier or warehouse unless they are tied to an existing product SKU.
* **Update Anomaly:** Updating a supplier's phone number requires editing multiple product rows; missing even one row causes inconsistent data.
* **Deletion Anomaly:** Deleting the last product supplied by a vendor wipes out that supplier's contact details completely.

### Normalisation Steps
* **1NF (Atomic Values & Composite Key):** Ensure atomic values in every cell and identify rows using `(SKU, WarehouseID)`.
* **2NF (Remove Partial Dependencies):** `product_name`, `category`, `supplier_name`, `supplier_phone`, and `reorder_level` depend only on `SKU`, while `warehouse_name` depends only on `WarehouseID`. Split into `Products`, `Warehouses`, and `Inventory`.
* **3NF (Remove Transitive Dependencies):** `supplier_phone` depends on `supplier_name` (`SKU -> SupplierID -> SupplierPhone`), and `category` is extracted into a lookup table to eliminate repeating strings.
  * `Categories (CategoryID, CategoryName)`
  * `Suppliers (SupplierID, SupplierName, SupplierPhone)`
  * `Warehouses (WarehouseID, WarehouseName, City)`
  * `Products (SKU, ProductName, CategoryID, SupplierID, ReorderLevel, IsDiscontinued)`
  * `Inventory (InventoryID, SKU, WarehouseID, Quantity)`

### Entity-Relationship (ER) Diagram
```text
+------------------+       +-------------------------+       +------------------+
|    Categories    |       |        Products         |       |    Suppliers     |
+------------------+       +-------------------------+       +------------------+
| PK CategoryID    |──1:N──| PK SKU                  |──N:1──| PK SupplierID    |
|    CategoryName  |       |    ProductName          |       |    SupplierName  |
+------------------+       | FK CategoryID           |       |    SupplierPhone |
                           | FK SupplierID           |       +------------------+
                           |    ReorderLevel         |
                           |    IsDiscontinued       |
                           +-------------------------+
                                        |
                                       1:N
                                        |
                           +-------------------------+       +------------------+
                           |        Inventory        |       |    Warehouses    |
                           +-------------------------+       +------------------+
                           | PK InventoryID          |──N:1──| PK WarehouseID   |
                           | FK SKU                  |       |    WarehouseName |
                           | FK WarehouseID          |       |    City          |
                           |    Quantity             |       +------------------+
                           +-------------------------+
```

---

## 2. MongoDB 8.0 Data Placement Justification
* **Product Reviews (`reviews`):** Belongs in MongoDB because customer reviews contain unstructured free text, optional media/tags, and nested attributes that vary across products without requiring relational joins.
* **Search Activity (`search_activity`):** Belongs in MongoDB because high-frequency clickstream and search filter logs have dynamic schemas and benefit from high-throughput append writes.

---

## 3. SQL Server 2025 vs. MongoDB 8.0 Comparison

| Feature / Operation | SQL Server 2025 | MongoDB 8.0 |
| :--- | :--- | :--- |
| **Storage Structure** | Database → Tables → Rows & Columns | Database → Collections → BSON Documents |
| **Schema Definition** | Rigid upfront DDL (`CREATE TABLE`, `CHECK`, `FOREIGN KEY`) | Schema-flexible by default; enforced via `$jsonSchema` |
| **Insert Records** | `INSERT INTO Table VALUES (...)` | `db.collection.insertMany()` |
| **Retrieve Records** | `SELECT cols FROM Table WHERE condition` | `db.collection.find({ filter }, { projection })` |
| **Modify Records** | `UPDATE Table SET col = val WHERE condition` | `db.collection.updateOne({ filter }, { $set: {...} })` |
| **Remove Records** | `DELETE FROM Table WHERE condition` | `db.collection.deleteOne({ filter })` |
| **Data Integrity** | Enforced via Foreign Keys & `ON DELETE CASCADE` | Application-level references (`sku`) & embedded arrays |
