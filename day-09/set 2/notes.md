# Set 2 – Insurance Premium Processing

- **View (`views.sql`)**: `vw_policy_due` shows active policies due in 30 days with customer details while hiding sensitive fields.
- **Procedure & Functions (`procedures.sql`)**: `usp_RenewPolicy` checks active status and no pending claim, recalculates premium, and writes an audit row inside a transaction. `fn_PremiumWithNoClaimDiscount` applies NCD as a scalar; `fn_AgentRenewalQuotes` returns renewal quotes per agent.
- **Cursor vs. Set-Based (`cursor.sql`)**: The cursor marks overdue policies `LAPSED` and logs each one; the `UPDATE ... OUTPUT ... INTO` rewrite lapses and audits them in one set-based operation.
- **MongoDB View (`mongo_view.js`)**: `vw_unresolved_complaints` filters `customerCommunications` to unresolved complaints as a read-only aggregation view.