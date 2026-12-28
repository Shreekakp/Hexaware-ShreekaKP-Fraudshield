USE FraudShieldDB;
GO
SELECT * FROM Customer;
SELECT * FROM Card;
SELECT * FROM Merchant;
SELECT TOP 20 * FROM [Transaction];
SELECT * FROM FraudFlag;
SELECT * FROM RiskRule;
SELECT COUNT(*) AS TransactionCount FROM [Transaction];
GO

-- B. Constraint tests
USE FraudShieldDB;
GO

SET XACT_ABORT OFF;   -- a rejected row must not stop the script
BEGIN TRANSACTION;    -- everything is rolled back at the end

-- 1. UNIQUE (Email)
SELECT '1a. UNIQUE valid: new email, should be ACCEPTED' AS Test;
INSERT INTO Customer (FirstName, LastName, Email)
VALUES ('Test', 'Valid', 'test.valid@mail.com');

SELECT '1b. UNIQUE invalid: duplicate email, should be REJECTED (Msg 2627)' AS Test;
INSERT INTO Customer (FirstName, LastName, Email)
VALUES ('Test', 'Dup', 'aarav.sharma@mail.com');

-- 2. DEFAULT: valid = column omitted, invalid = explicit NULL into the NOT NULL column
SELECT '2a. DEFAULT valid: status columns omitted, should be ACCEPTED' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked)
VALUES (1, '4111-XXXX-XXXX-9999');
SELECT 'Card.Status' AS Col, Status AS Value FROM Card WHERE CardID = SCOPE_IDENTITY();

INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (1, 1, 499.99, SYSDATETIME());
SELECT 'Transaction.Status' AS Col, Status AS Value FROM [Transaction] WHERE TransactionID = SCOPE_IDENTITY();

INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt)
VALUES (1, 75.00, 'Default test', SYSDATETIME());
SELECT 'FraudFlag.ReviewStatus' AS Col, ReviewStatus AS Value FROM FraudFlag WHERE FlagID = SCOPE_IDENTITY();

INSERT INTO RiskRule (RuleName, Threshold)
VALUES ('Default test rule', 10.00);
SELECT 'RiskRule.Active' AS Col, Active AS Value FROM RiskRule WHERE RuleID = SCOPE_IDENTITY();

SELECT '2b. DEFAULT invalid: NULL card status, should be REJECTED (Msg 515)' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked, Status)
VALUES (1, '4111-XXXX-XXXX-6666', NULL);

SELECT '2c. DEFAULT invalid: NULL transaction status (Msg 515)' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt, Status)
VALUES (1, 1, 10.00, SYSDATETIME(), NULL);

SELECT '2d. DEFAULT invalid: NULL review status (Msg 515)' AS Test;
INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt, ReviewStatus)
VALUES (1, 50.00, 'Null status', SYSDATETIME(), NULL);

SELECT '2e. DEFAULT invalid: NULL Active (Msg 515)' AS Test;
INSERT INTO RiskRule (RuleName, Threshold, Active)
VALUES ('Null active rule', 10.00, NULL);

-- 3. CHECK
SELECT '3a. CHECK valid: amount 0.01, should be ACCEPTED' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (1, 1, 0.01, SYSDATETIME());

SELECT '3b. CHECK invalid: negative amount (Msg 547)' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (1, 1, -50.00, SYSDATETIME());

SELECT '3c. CHECK valid: risk score 100, should be ACCEPTED' AS Test;
INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt)
VALUES (1, 100.00, 'Boundary score', SYSDATETIME());

SELECT '3d. CHECK invalid: risk score 150 (Msg 547)' AS Test;
INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt)
VALUES (1, 150.00, 'Bad score', SYSDATETIME());

SELECT '3e. CHECK valid: card status Blocked, should be ACCEPTED' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked, Status)
VALUES (1, '4111-XXXX-XXXX-5555', 'Blocked');

SELECT '3f. CHECK invalid: card status Stolen (Msg 547)' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked, Status)
VALUES (1, '4111-XXXX-XXXX-8888', 'Stolen');

-- 4. FOREIGN KEY
SELECT '4a. FK valid: card for customer 2, should be ACCEPTED' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked)
VALUES (2, '4111-XXXX-XXXX-4444');

SELECT '4b. FK invalid: card for customer 9999 (Msg 547)' AS Test;
INSERT INTO Card (CustomerID, CardNumberMasked)
VALUES (9999, '4111-XXXX-XXXX-7777');

SELECT '4c. FK valid: transaction for card 2, merchant 2, should be ACCEPTED' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (2, 2, 10.00, SYSDATETIME());

SELECT '4d. FK invalid: transaction for card 9999 (Msg 547)' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (9999, 1, 10.00, SYSDATETIME());

SELECT '4e. FK invalid: transaction for merchant 9999 (Msg 547)' AS Test;
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt)
VALUES (1, 9999, 10.00, SYSDATETIME());

SELECT '4f. FK valid: flag for transaction 2, should be ACCEPTED' AS Test;
INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt)
VALUES (2, 50.00, 'FK valid test', SYSDATETIME());

SELECT '4g. FK invalid: flag for transaction 999999 (Msg 547)' AS Test;
INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt)
VALUES (999999, 50.00, 'Orphan', SYSDATETIME());

SELECT '4h. FK valid: delete a customer with no cards, should be ACCEPTED' AS Test;
DELETE FROM Customer WHERE Email = 'test.valid@mail.com';

SELECT '4i. FK invalid: delete a customer who still has cards (Msg 547)' AS Test;
DELETE FROM Customer WHERE CustomerID = 1;

ROLLBACK TRANSACTION;  -- sample data is left as it was
GO
