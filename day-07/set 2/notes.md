# Day 7 – Set 2: Bank Loan Portfolio (Join & Lookup Notes)

## Join Selection Rationale (Task 1)
- **INNER JOIN (overdue loans, multi-branch borrowers, repayments per loan, high-value loans):** Restricts output to active, matching records.
- **LEFT JOIN + `IS NULL` (branches with no loans, loans with no repayments):** Detects missing relationships without dropping parent rows.
- **SELF JOIN (guarantors who are also borrowers):** Matches `guarantor_id` back to `customer_id` within `Loans`.
- **FULL OUTER JOIN (customers vs. loans audit):** Exposes both unlinked customers and orphan loan records.

## Subquery Choices (Tasks 2–4)
- **Correlated vs. Uncorrelated (Task 2):** Correlated subqueries evaluate per-branch averages dynamically; uncorrelated subqueries compute a single bank-wide baseline.
- **EXISTS / NOT EXISTS (Task 3):** Checks active loan existence and absence of repayments in the last 60 days using `DATEADD(DAY, -60, CAST(GETDATE() AS DATE))` without duplicate-row or `NULL` pitfalls.
- **Nested Subquery (Task 4):** Computes each branch's maximum loan in a derived table, averages those maximums, and filters branches above that threshold.

## MongoDB 8.0 `$lookup` Notes (Task 5)
- Pipeline `$lookup` with `let` + `pipeline` + `$sort` + `$limit: 1` retrieves only the latest repayment per loan before unwinding, avoiding pulling full repayment arrays when only the last payment matters.