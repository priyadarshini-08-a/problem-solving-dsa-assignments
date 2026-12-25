# Day 8 – Set 1: Bank Funds Transfer Notes

## Deliverables
- `schema_and_seed.sql`: Idempotent `BankTransferDB` setup with `Accounts` and `AccountTransactions`.
- `transfer.sql`: `dbo.usp_TransferFunds` with `BEGIN TRAN`, `COMMIT`, `ROLLBACK`, `TRY...CATCH`, `THROW`, account/balance validation, `UPDLOCK`/`ROWLOCK`, deliberate failure test, and `SAVE TRAN sp_fee_posting`.
- `statement_cte.sql`: Monthly statement using a CTE with `ROW_NUMBER()` and `LAG()` for previous balance and net delta.
- `transaction.js`: MongoDB 8.0 multi-document transfer via `session.withTransaction()` using `db.getSiblingDB("bankTransferDB")`.

## Isolation Levels (READ COMMITTED vs. SNAPSHOT)
- **READ COMMITTED**: Reads only committed rows with short-lived read locks (or statement-level versioning under RCSI). Two reads inside the same transaction can observe different data (**non-repeatable reads**), so balance validation without `UPDLOCK` is vulnerable to lost updates.
- **SNAPSHOT**: Uses row versioning in `tempdb` so readers do not block writers and writers do not block readers. Transactions see a consistent point-in-time view, but concurrent writes to the same account still fail on commit with an update conflict (error `3960`).

## Rollback & Savepoint Behavior
- **Full rollback**: Transferring to a `FROZEN` account (`103`) after validation/debit checks triggers `THROW`, rolling back the entire transaction so balances remain unchanged.
- **Savepoint rollback**: When fee posting fails (`@SimulateFeeFailure = 1`), `ROLLBACK TRAN sp_fee_posting` reverts only the fee ledger/balance step while preserving the committed debit and credit transfer.

## MongoDB 8.0 Multi-Document Transaction Cost
- Requires a replica set (or `mongos` in sharded clusters).
- Generates extra oplog/metadata overhead and holds locks across participating documents until commit.
- Higher latency than single-document updates; use only when correctness spans multiple documents or collections.

## Execution Notes
- Run scripts in SSMS / VS Code MSSQL and save result sets under `outputs/`.
- For MongoDB outputs, run pipelines in Compass shell (or `mongosh` when on `PATH`) and record JSON/screenshots in `outputs/`.