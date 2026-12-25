# Day 7 – Set 3: Retail Returns and Refunds (Join & Subquery Notes)

## Join & Subquery Choices (Tasks 1–4)
- **Joins (Task 1):** `INNER JOIN` links valid returns/refunds; `LEFT JOIN` + `NULLIF` guards return-rate division; `NOT EXISTS` reliably finds stores with zero refunds without double-join leakage; `SELF JOIN` maps employees to managers.
- **`NOT IN` NULL Pitfall & Fix (Task 2):** In SQL Server's three-valued logic, `NOT IN` against a subquery containing even one `NULL` evaluates to `UNKNOWN` and returns zero rows. `NOT EXISTS` avoids this safely.
- **Regional Comparisons (Task 3):** Comparing a store's refund total against peers in the same `region` (`store_id <> s.store_id`) highlights regional outliers.
- **Nested Subqueries (Task 4):** Supports multi-stage aggregations (products above average product refund; customers tied to the top-returned category).

## MongoDB 8.0 `$lookup` vs. SQL Server Joins (Task 5)
- **SQL Server Joins** excel at ACID, normalized multi-table reporting (`Products`, `OrderItems`, `Returns`, `Refunds`) with cost-based join reordering.
- **MongoDB `$lookup`** fits semi-structured enrichment (attaching `returnsFeedback` to return/store aggregations) where schema flexibility matters more than complex multi-way relational joins.