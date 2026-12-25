# Day 8 – Set 3: Retail Inventory Reservation Notes

## Deliverables
- `schema_and_seed.sql`: Idempotent `RetailInventoryDB` setup with `Products`, `Orders`, `OrderLines`, and `MonthlyProductSales`.
- `reservation.sql`: `dbo.usp_ReserveOrder` with atomic stock decrement (`stock_qty >= @Qty`), order/line inserts, rollback verification, and a correlated subquery for below-category-average stock.
- `rank_report.sql`: CTE + `ROW_NUMBER() OVER (PARTITION BY ...)` top-3 sales report and `LAG()` month-on-month sales delta.
- `stock_update.js`: MongoDB 8.0 atomic single-document conditional `$inc` stock reservation.

## Rollback Proof
- Requesting more units than available (for example, `20` units of `Monitor Arm` when `stock_qty = 5`) hits `@@ROWCOUNT = 0`, throws error `52001`, and rolls back the transaction so `Orders` count and `Products.stock_qty` stay unchanged.

## MongoDB: Single-Document Atomic Update vs. Multi-Document Transactions
- **Single-document atomic `$inc` (`stock_update.js`)**: Sufficient when all invariants live on one product document (`{ _id, stock_qty: { $gte: qty } }` with `$inc: { stock_qty: -qty }`). No multi-document transaction overhead is needed.
- **Multi-document transactions required**: Needed when reserving stock must stay atomic with inserting `orders` and `order_lines` documents, or when releasing stock and recording payment failure across separate collections.

## Execution Notes
- Execute `reservation.sql` and `rank_report.sql` in SSMS / VS Code MSSQL and archive outputs under `outputs/`.
- Capture `stock_update.js` results (`matchedCount`, `modifiedCount`) in `outputs/`.