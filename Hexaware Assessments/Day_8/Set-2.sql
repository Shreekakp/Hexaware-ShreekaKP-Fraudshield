CREATE DATABASE Day08Airline;
GO

USE Day08Airline;
GO

CREATE TABLE Flights (
    FlightID INT PRIMARY KEY,
    FlightNumber VARCHAR(20) NOT NULL
);

CREATE TABLE Seats (
    SeatID INT PRIMARY KEY,
    FlightID INT NOT NULL REFERENCES Flights(FlightID),
    SeatNumber VARCHAR(10) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    UNIQUE (FlightID,SeatNumber)
);

CREATE TABLE Passengers (
    PassengerID INT PRIMARY KEY,
    PassengerName VARCHAR(100) NOT NULL
);

CREATE TABLE Bookings (
    BookingID INT IDENTITY(1,1) PRIMARY KEY,
    SeatID INT NOT NULL UNIQUE REFERENCES Seats(SeatID),
    PassengerID INT NOT NULL REFERENCES Passengers(PassengerID),
    Fare DECIMAL(12,2) NOT NULL CHECK (Fare > 0),
    BookingDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO Flights VALUES
(1,'AI101'),(2,'SG202');

INSERT INTO Seats VALUES
(1,1,'1A','Available'),
(2,1,'1B','Available'),
(3,1,'2A','Available'),
(4,1,'2B','Available'),
(5,2,'1A','Available'),
(6,2,'1B','Available');

INSERT INTO Passengers VALUES
(1,'Ravi'),(2,'Priya'),(3,'Arun'),(4,'Divya');
GO

CREATE PROCEDURE BookSeat
    @SeatID INT,
    @PassengerID INT,
    @Fare DECIMAL(12,2),
    @Pause BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status VARCHAR(20);

        SELECT @Status = Status
        FROM Seats WITH (UPDLOCK,HOLDLOCK)
        WHERE SeatID = @SeatID;

        IF @Status IS NULL
            THROW 50011, 'Seat not found.', 1;

        IF @Status <> 'Available'
            THROW 50012, 'Seat is already booked.', 1;

        IF @Fare IS NULL OR @Fare <= 0
            THROW 50013, 'Invalid fare.', 1;

        IF @Pause = 1
            WAITFOR DELAY '00:00:15';

        INSERT INTO Bookings (SeatID,PassengerID,Fare)
        VALUES (@SeatID,@PassengerID,@Fare);

        UPDATE Seats
        SET Status = 'Booked'
        WHERE SeatID = @SeatID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

EXEC BookSeat 1,1,5000;
EXEC BookSeat 2,2,5000;
EXEC BookSeat 3,3,6500;
EXEC BookSeat 5,4,4000;

SELECT * FROM Seats;
SELECT * FROM Bookings;

SELECT
    f.FlightNumber,
    p.PassengerName,
    s.SeatNumber,
    b.Fare,
    RANK() OVER (
        PARTITION BY f.FlightID
        ORDER BY b.Fare DESC
    ) AS FareRank,
    DENSE_RANK() OVER (
        PARTITION BY f.FlightID
        ORDER BY b.Fare DESC
    ) AS DenseFareRank
FROM Bookings b
JOIN Seats s ON b.SeatID = s.SeatID
JOIN Flights f ON s.FlightID = f.FlightID
JOIN Passengers p ON b.PassengerID = p.PassengerID
ORDER BY f.FlightID,b.Fare DESC,b.BookingID;

WITH RankedBookings AS (
    SELECT
        b.BookingID,
        f.FlightID,
        f.FlightNumber,
        p.PassengerName,
        b.Fare,
        RANK() OVER (
            PARTITION BY f.FlightID
            ORDER BY b.Fare DESC
        ) AS FareRank,
        DENSE_RANK() OVER (
            PARTITION BY f.FlightID
            ORDER BY b.Fare DESC
        ) AS DenseFareRank
    FROM Bookings b
    JOIN Seats s ON b.SeatID = s.SeatID
    JOIN Flights f ON s.FlightID = f.FlightID
    JOIN Passengers p ON b.PassengerID = p.PassengerID
)
SELECT
    FlightNumber,
    PassengerName,
    Fare,
    FareRank,
    DenseFareRank,
    SUM(Fare) OVER (
        PARTITION BY FlightID
        ORDER BY Fare DESC,BookingID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningRevenue
FROM RankedBookings
ORDER BY FlightID,Fare DESC,BookingID;
