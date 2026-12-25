# Day 7 – Set 1: Logistics Shipment Analysis (Join & Lookup Notes)

## Join Type Rationale (Task 1)
- **INNER JOIN (delayed shipments, shipment totals, event counts, origin/destination hub pairs):** Used when only rows with valid matches across tables should appear.
- **LEFT JOIN + `IS NULL` (hubs with no outbound shipments, carriers with no shipments, customers with zero shipments):** Preserves all parent rows and surfaces missing child links.
- **FULL OUTER JOIN (hubs vs. shipments vs. carriers reconciliation):** Keeps unmatched rows from both sides during audits.
- **SELF JOIN (employees with supervisors, peer pairs under the same supervisor):** Joins `Employees` to itself using role aliases (`e`/`m` or `a`/`b`).

## Subquery & Rewrite Notes (Tasks 2–4)
- **IN / EXISTS / ANY / ALL:** `EXISTS` / `NOT EXISTS` handles relational division (customers who shipped to every hub) cleanly without row inflation; in T-SQL, `MIN`/`MAX` subqueries are often clearer than `ANY`/`ALL`.
- **Rewrites (Task 3):** Joining `Carriers` directly is more readable when selecting carrier columns; `LEFT JOIN ... IS NULL` or `NOT EXISTS` is clearer for anti-joins.
- **Nested Subquery (Task 4):** Per-hub second-highest shipping cost filters below each hub's `MAX(shipping_cost)` and aggregates the next maximum.

## MongoDB 8.0 `$lookup` vs. Embedding (Task 5)
- **Use `$lookup`** when collections are queried independently, grow unbounded (e.g., customer shipment history), or reference shared master entities (e.g., carriers).
- **Embed** when child records are bounded in size and almost always read together with the parent document.