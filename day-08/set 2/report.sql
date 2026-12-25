USE AirlineBookingDB;
GO

-- Task 3: RANK vs DENSE_RANK on tied fares
SELECT
    flight_id,
    passenger_name,
    fare,
    RANK()       OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_rank,
    DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_dense_rank
FROM dbo.Bookings
ORDER BY flight_id, fare DESC;

-- Task 4: CTE + running revenue per flight
WITH RankedBookings AS (
    SELECT
        flight_id,
        booking_id,
        passenger_name,
        fare,
        DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_dense_rank,
        SUM(fare) OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC, booking_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_flight_revenue
    FROM dbo.Bookings
)
SELECT *
FROM RankedBookings
ORDER BY flight_id, fare_dense_rank, booking_id;