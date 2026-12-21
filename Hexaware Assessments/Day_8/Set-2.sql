DROP PROCEDURE IF EXISTS BookSeat;
DELIMITER //

CREATE PROCEDURE BookSeat(
    IN p_FlightID INT,
    IN p_SeatNumber VARCHAR(10),
    IN p_PassengerID INT,
    IN p_Fare DECIMAL(18,2),
    IN p_UseSerializable TINYINT(1),
    IN p_Delay TINYINT(1)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_UseSerializable = 1 THEN
        SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    ELSE
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    END IF;

    START TRANSACTION;

    IF p_Fare IS NULL OR p_Fare <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid fare.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM Seats
        WHERE FlightID = p_FlightID
          AND SeatNumber = p_SeatNumber
          AND Status = 'Available'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat is unavailable.';
    END IF;

    IF p_Delay = 1 THEN
        DO SLEEP(10);
    END IF;

    INSERT INTO Bookings (FlightID, SeatNumber, PassengerID, Fare, BookingDate)
    VALUES (p_FlightID, p_SeatNumber, p_PassengerID, p_Fare, NOW());

    UPDATE Seats
    SET Status = 'Booked'
    WHERE FlightID = p_FlightID
      AND SeatNumber = p_SeatNumber
      AND Status = 'Available';

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat was already booked.';
    END IF;

    COMMIT;
    SELECT 'Booking successful' AS Result;
END //

DELIMITER ;

CALL BookSeat(1, '12A', 101, 5000, 0, 1);

CALL BookSeat(1, '12A', 102, 5000, 0, 0);

CALL BookSeat(1, '12B', 103, 6000, 1, 1);

CALL BookSeat(1, '12B', 104, 6000, 1, 0);

SELECT FlightID, SeatNumber, Status
FROM Seats
WHERE FlightID = 1;

SELECT b.BookingID, b.FlightID, b.PassengerID, p.PassengerName, b.Fare,
       RANK() OVER (PARTITION BY b.FlightID ORDER BY b.Fare DESC) AS FareRank,
       DENSE_RANK() OVER (PARTITION BY b.FlightID ORDER BY b.Fare DESC) AS DenseFareRank
FROM Bookings b
INNER JOIN Passengers p ON b.PassengerID = p.PassengerID
ORDER BY b.FlightID, b.Fare DESC, b.BookingID;

WITH BookingCTE AS (
    SELECT b.BookingID, b.FlightID, b.PassengerID, p.PassengerName, b.Fare,
           RANK() OVER (PARTITION BY b.FlightID ORDER BY b.Fare DESC) AS FareRank,
           DENSE_RANK() OVER (PARTITION BY b.FlightID ORDER BY b.Fare DESC) AS DenseFareRank
    FROM Bookings b
    INNER JOIN Passengers p ON b.PassengerID = p.PassengerID
)
SELECT BookingID, FlightID, PassengerID, PassengerName, Fare, FareRank, DenseFareRank,
       SUM(Fare) OVER (
           PARTITION BY FlightID
           ORDER BY Fare DESC, BookingID
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS RunningRevenue
FROM BookingCTE
ORDER BY FlightID, Fare DESC, BookingID;
