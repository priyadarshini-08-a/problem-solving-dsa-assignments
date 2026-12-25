# Day 8 – Set 2: Airline Seat Booking Notes

## Deliverables
- `schema_and_seed.sql`: Idempotent `AirlineBookingDB` setup with `Flights`, `Seats` (unique `(flight_id, seat_no)`), and `Bookings`.
- `booking_transaction.sql`: `dbo.usp_BookSeat` checking availability, updating seat status, and inserting the booking atomically with `UPDLOCK, ROWLOCK` and `TRY...CATCH`.
- `ranking_report.sql`: Passenger fare rankings (`RANK` vs. `DENSE_RANK`) plus a CTE with `SUM() OVER` running revenue per flight.
- `booking_txn.js`: MongoDB 8.0 session transaction combining conditional `findOneAndUpdate` on `seats` with `insertOne` on `bookings`.

## Observed Concurrency Behaviour
- **Under `READ COMMITTED` (without locking hints)**: Concurrent sessions can both read `AVAILABLE`, causing double bookings or race conditions. With `UPDLOCK, ROWLOCK` in `usp_BookSeat`, the second session waits until the first commits or rolls back, then sees `BOOKED` and fails with `Seat is already booked.`
- **Under `SERIALIZABLE`**: Enforces stricter range/key locking to prevent phantom reads and concurrent conflicts on the same seat; one session succeeds and the other either receives the availability error or a retryable deadlock (`1205`).

## `RANK()` vs. `DENSE_RANK()` on Tied Fares
- **`RANK()`**: Leaves gaps after ties (for example, `1, 1, 3` on Flight `AI-501` where two passengers share `8500.00`).
- **`DENSE_RANK()`**: Keeps consecutive rank numbers without gaps (`1, 1, 2`), which pairs cleanly with CTE filtering and running-total reporting.

## Execution Notes
- Test two-session contention by executing `dbo.usp_BookSeat` for seat `12A` in two SSMS / VS Code MSSQL tabs simultaneously.
- Save SQL result grids and Compass/shell output under `outputs/`.