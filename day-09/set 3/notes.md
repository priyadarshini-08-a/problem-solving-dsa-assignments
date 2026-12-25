# Set 3 – Telecom Low-Balance Follow-up

- **Views (`views.sql`)**: `vw_prepaid_subscribers` hides `POSTPAID` rows from queries; `vw_recharge_summary` aggregates recharge counts and totals.
- **Procedure & Functions (`procedures.sql`)**: `usp_Recharge` validates plan/amount, updates balance and history in a transaction, and returns `@NewBalance`. `fn_ValidityDaysLeft` returns remaining days; `fn_LastFiveRecharges` returns a subscriber's latest 5 recharges.
- **Cursor vs. Set-Based Timing (`cursor.sql`)**: Both insert low-balance alerts for `PREPAID` users under 50 units; compare `CPU time` and `elapsed time` from `SET STATISTICS TIME ON` in the Messages tab (set-based scales better).
- **MongoDB View (`mongo_view.js`)**: `vw_unread_notifications_per_subscriber` aggregates unread counts per subscriber on read.