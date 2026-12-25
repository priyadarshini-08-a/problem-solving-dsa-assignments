USE AirlineBookingDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BookSeat
    @FlightId      INT,
    @SeatNo        NVARCHAR(10),
    @PassengerName NVARCHAR(100),
    @Fare          DECIMAL(10, 2),
    @IsolationMode NVARCHAR(20) = N'SERIALIZABLE'
AS
BEGIN
    SET NOCOUNT ON;

    IF @IsolationMode = N'SERIALIZABLE'
        SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    ELSE
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @SeatId INT, @Status NVARCHAR(20);

        SELECT @SeatId = seat_id, @Status = status
        FROM dbo.Seats WITH (UPDLOCK, ROWLOCK)
        WHERE flight_id = @FlightId AND seat_no = @SeatNo;

        IF @SeatId IS NULL
            THROW 51001, N'Seat does not exist.', 1;

        IF @Status <> N'AVAILABLE'
            THROW 51002, N'Seat is already booked.', 1;

        UPDATE dbo.Seats
        SET status = N'BOOKED'
        WHERE seat_id = @SeatId;

        INSERT INTO dbo.Bookings (flight_id, seat_id, passenger_name, fare)
        VALUES (@FlightId, @SeatId, @PassengerName, @Fare);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

-- Task 2 simulation: open two SSMS/VS Code query tabs and run both at the same time:
-- Session A: EXEC dbo.usp_BookSeat 1, N'12A', N'Passenger A', 7400.00, N'SERIALIZABLE';
-- Session B: EXEC dbo.usp_BookSeat 1, N'12A', N'Passenger B', 7400.00, N'SERIALIZABLE';