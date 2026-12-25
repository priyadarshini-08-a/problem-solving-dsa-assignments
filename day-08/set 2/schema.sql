IF DB_ID(N'AirlineBookingDB') IS NULL
    CREATE DATABASE AirlineBookingDB;
GO

USE AirlineBookingDB;
GO

IF OBJECT_ID(N'dbo.Bookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Flights (
        flight_id INT PRIMARY KEY,
        flight_code NVARCHAR(20) NOT NULL
    );

    CREATE TABLE dbo.Seats (
        seat_id INT IDENTITY(1,1) PRIMARY KEY,
        flight_id INT NOT NULL REFERENCES dbo.Flights(flight_id),
        seat_no NVARCHAR(10) NOT NULL,
        status NVARCHAR(20) NOT NULL CHECK (status IN (N'AVAILABLE', N'BOOKED')),
        CONSTRAINT UQ_Flight_Seat UNIQUE (flight_id, seat_no)
    );

    CREATE TABLE dbo.Bookings (
        booking_id INT IDENTITY(1,1) PRIMARY KEY,
        flight_id INT NOT NULL REFERENCES dbo.Flights(flight_id),
        seat_id INT NOT NULL REFERENCES dbo.Seats(seat_id),
        passenger_name NVARCHAR(100) NOT NULL,
        fare DECIMAL(10, 2) NOT NULL,
        booked_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Flights)
BEGIN
    INSERT INTO dbo.Flights (flight_id, flight_code) VALUES (1, N'AI-501'), (2, N'6E-204');
    INSERT INTO dbo.Seats (flight_id, seat_no, status) VALUES
        (1, N'12A', N'AVAILABLE'), (1, N'12B', N'BOOKED'), (1, N'12C', N'BOOKED'), (1, N'12D', N'BOOKED'),
        (2, N'1A',  N'BOOKED'),    (2, N'1B',  N'BOOKED');
    INSERT INTO dbo.Bookings (flight_id, seat_id, passenger_name, fare) VALUES
        (1, 2, N'Ananya Rao',   8500.00),
        (1, 3, N'Karthik Iyer', 8500.00),
        (1, 4, N'Divya Menon',  6200.00),
        (2, 5, N'Vikram Shah', 12000.00),
        (2, 6, N'Priya Das',    9500.00);
END;
GO