USE BankTransferDB;
GO

WITH MonthlyStatement AS (
    SELECT
        txn_id,
        account_id,
        txn_type,
        amount,
        balance_after,
        txn_date,
        note,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY txn_date, txn_id
        ) AS txn_seq,
        LAG(balance_after) OVER (
            PARTITION BY account_id
            ORDER BY txn_date, txn_id
        ) AS previous_balance
    FROM dbo.AccountTransactions
    WHERE txn_date >= '2026-12-01'
      AND txn_date <  '2027-01-01'
)
SELECT
    account_id,
    txn_seq,
    txn_date,
    txn_type,
    amount,
    previous_balance,
    balance_after,
    (balance_after - COALESCE(previous_balance, balance_after)) AS net_delta,
    note
FROM MonthlyStatement
ORDER BY account_id, txn_seq;