DROP PROCEDURE IF EXISTS TransferFunds;
DELIMITER //

CREATE PROCEDURE TransferFunds(
    IN p_FromAccountID INT,
    IN p_ToAccountID INT,
    IN p_Amount DECIMAL(18,2),
    IN p_FailAfterDebit TINYINT(1),
    IN p_PostFee TINYINT(1),
    IN p_FailFee TINYINT(1)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_Amount IS NULL OR p_Amount <= 0 OR p_FromAccountID IS NULL OR p_ToAccountID IS NULL OR p_FromAccountID = p_ToAccountID THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid transfer details.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM Accounts
        WHERE AccountID = p_FromAccountID AND Status = 'Active' AND Balance >= p_Amount
        FOR UPDATE
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source account is inactive or has insufficient funds.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM Accounts
        WHERE AccountID = p_ToAccountID AND Status = 'Active'
        FOR UPDATE
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Destination account is inactive or missing.';
    END IF;

    UPDATE Accounts SET Balance = Balance - p_Amount
    WHERE AccountID = p_FromAccountID;

    IF p_FailAfterDebit = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deliberate failure after debit.';
    END IF;

    UPDATE Accounts SET Balance = Balance + p_Amount
    WHERE AccountID = p_ToAccountID;

    INSERT INTO AccountTransactions (AccountID, Amount, BalanceAfter, TransactionDate)
    SELECT AccountID, -p_Amount, Balance, NOW()
    FROM Accounts WHERE AccountID = p_FromAccountID;

    INSERT INTO AccountTransactions (AccountID, Amount, BalanceAfter, TransactionDate)
    SELECT AccountID, p_Amount, Balance, NOW()
    FROM Accounts WHERE AccountID = p_ToAccountID;

    IF p_PostFee = 1 THEN
        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            BEGIN
                ROLLBACK TO SAVEPOINT FeeSavepoint;
            END;

            SAVEPOINT FeeSavepoint;

            IF NOT EXISTS (
                SELECT 1 FROM Accounts WHERE AccountID = p_FromAccountID AND Balance >= 5
            ) THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient funds for fee.';
            END IF;

            UPDATE Accounts SET Balance = Balance - 5
            WHERE AccountID = p_FromAccountID;

            INSERT INTO AccountFees (AccountID, FeeAmount, FeeDate)
            VALUES (p_FromAccountID, 5, NOW());

            INSERT INTO AccountTransactions (AccountID, Amount, BalanceAfter, TransactionDate)
            SELECT AccountID, -5, Balance, NOW()
            FROM Accounts WHERE AccountID = p_FromAccountID;

            IF p_FailFee = 1 THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deliberate fee failure.';
            END IF;
        END;
    END IF;

    COMMIT;
END //

DELIMITER ;

SELECT AccountID, Balance, Status FROM Accounts WHERE AccountID IN (1, 2);
CALL TransferFunds(1, 2, 100, 0, 0, 0);
SELECT AccountID, Balance, Status FROM Accounts WHERE AccountID IN (1, 2);

DROP TEMPORARY TABLE IF EXISTS BeforeTransfer;
CREATE TEMPORARY TABLE BeforeTransfer (AccountID INT, Balance DECIMAL(18,2));
INSERT INTO BeforeTransfer SELECT AccountID, Balance FROM Accounts WHERE AccountID IN (1, 2);

DROP PROCEDURE IF EXISTS TestTransferFailure;
DELIMITER //
CREATE PROCEDURE TestTransferFailure()
BEGIN
    DECLARE v_msg TEXT;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        SELECT v_msg AS ErrorMessage;
    END;
    CALL TransferFunds(1, 2, 100, 1, 0, 0);
END //
DELIMITER ;

CALL TestTransferFailure();
DROP PROCEDURE IF EXISTS TestTransferFailure;

SELECT b.AccountID, b.Balance AS BalanceBefore, a.Balance AS BalanceAfter,
       CASE WHEN b.Balance = a.Balance THEN 'Unchanged' ELSE 'Changed' END AS RollbackResult
FROM BeforeTransfer b
JOIN Accounts a ON a.AccountID = b.AccountID;
DROP TEMPORARY TABLE IF EXISTS BeforeTransfer;

SELECT AccountID, Balance FROM Accounts WHERE AccountID IN (1, 2);
CALL TransferFunds(1, 2, 100, 0, 1, 1);
SELECT AccountID, Balance FROM Accounts WHERE AccountID IN (1, 2);

SET @MonthStart = '2026-12-01';
WITH StatementCTE AS (
    SELECT TransactionID, AccountID, TransactionDate, Amount, BalanceAfter,
           ROW_NUMBER() OVER (
               PARTITION BY AccountID ORDER BY TransactionDate, TransactionID
           ) AS RowNum,
           LAG(BalanceAfter) OVER (
               PARTITION BY AccountID ORDER BY TransactionDate, TransactionID
           ) AS PreviousBalance
    FROM AccountTransactions
)
SELECT TransactionID, AccountID, TransactionDate, Amount, BalanceAfter, RowNum, PreviousBalance
FROM StatementCTE
WHERE TransactionDate >= @MonthStart
  AND TransactionDate < DATE_ADD(@MonthStart, INTERVAL 1 MONTH)
ORDER BY AccountID, TransactionDate, TransactionID;

START TRANSACTION;
UPDATE Accounts SET Balance = Balance - 1 WHERE AccountID = 1 AND Balance >= 1;
SELECT SLEEP(15);
ROLLBACK;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT AccountID, Balance FROM Accounts WHERE AccountID = 1;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT AccountID, Balance FROM Accounts WHERE AccountID = 1;
SELECT SLEEP(15);
SELECT AccountID, Balance FROM Accounts WHERE AccountID = 1;
COMMIT;
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
