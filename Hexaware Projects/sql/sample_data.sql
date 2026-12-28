USE FraudShieldDB;
GO

INSERT INTO Customer (FirstName, LastName, Email) VALUES 
('Aarav','Sharma','aarav.sharma@mail.com'),
('Priya','Nair','priya.nair@mail.com'), 
('Karthik','Iyer','karthik.iyer@mail.com'),
('Meena','Krishnan','meena.k@mail.com'), 
('Rohan','Verma','rohan.verma@mail.com'),
('Sneha','Reddy','sneha.reddy@mail.com'), 
('Vikram','Singh','vikram.singh@mail.com'),
('Divya','Menon','divya.menon@mail.com'), 
('Arjun','Patel','arjun.patel@mail.com'),
('Lakshmi','Rao','lakshmi.rao@mail.com');

INSERT INTO Card (CustomerID, CardNumberMasked, Status) VALUES 
(1,'4111-XXXX-XXXX-1001','Active'),
(1,'5500-XXXX-XXXX-1002','Active'), 
(2,'4111-XXXX-XXXX-2001','Active'),
(3,'5500-XXXX-XXXX-3001','Active'), 
(4,'4111-XXXX-XXXX-4001','Blocked'),
(5,'5500-XXXX-XXXX-5001','Active'), 
(6,'4111-XXXX-XXXX-6001','Active'),
(7,'5500-XXXX-XXXX-7001','Active'), 
(8,'4111-XXXX-XXXX-8001','Expired'),
(9,'5500-XXXX-XXXX-9001','Active'), 
(10,'4111-XXXX-XXXX-0001','Active'),
(10,'5500-XXXX-XXXX-0002','Active');

INSERT INTO Merchant (MerchantName, Category) VALUES 
('QuickMart Online','Grocery'),
('SkyHigh Airlines','Travel'),
('TechBazaar','Electronics'), 
('FashionHub','Apparel'),
('StreamFlix','Entertainment'),
('FuelUp Station','Fuel'), 
('MediCare Pharmacy','Healthcare'),
('GameZone','Gaming'),
('BookNest','Books'),
('HomeDecor Plus','Home');

-- Insert 250 transactions
WITH seq (n) AS (
    SELECT 1 
    UNION ALL 
    SELECT n + 1 FROM seq WHERE n < 250
)
INSERT INTO [Transaction] (CardID, MerchantID, Amount, OccurredAt, Status)
SELECT 
    1 + (n * 7) % 12, 
    1 + (n * 3) % 10, 
    ROUND(50.0 + ((n * 137) % 9950) + (n % 100) / 100.0, 2), 
    DATEADD(MICROSECOND, n * 1013, DATEADD(SECOND, n * 3517, CAST('2026-12-01 08:00:00.000000' AS DATETIME2(6)))), 
    CHOOSE(1 + n % 4, 'Approved','Approved','Declined','Pending')
FROM seq
OPTION (MAXRECURSION 250);

INSERT INTO FraudFlag (TransactionID, RiskScore, Reason, FlaggedAt, ReviewStatus) VALUES 
(5, 82.50,'Velocity: 6 txns in 60s','2026-12-02 10:00:00.123456','Pending'), 
(12,91.00,'Amount above threshold','2026-12-02 11:30:00.000001','Escalated'), 
(23,77.25,'Velocity: 5 txns in 60s','2026-12-03 09:15:00.500000','Approved'), 
(38,64.00,'New merchant, high amount','2026-12-03 14:45:10.000000','Rejected'), 
(47,88.75,'Geo mismatch','2026-12-04 08:20:00.250000','Pending'), 
(59,95.10,'Velocity + amount spike','2026-12-04 16:05:00.000000','Escalated'), 
(73,70.00,'Unusual category','2026-12-05 12:00:00.000000','Pending'), 
(88,83.40,'Amount above threshold','2026-12-05 18:10:00.900000','Approved'), 
(101,59.90,'Repeated small amounts','2026-12-06 07:55:00.000000','Rejected'), 
(120,92.30,'Velocity: 8 txns in 60s','2026-12-06 21:30:00.000000','Pending'), 
(150,66.60,'New device','2026-12-07 11:10:00.000000','Pending'), 
(199,97.00,'Card testing pattern','2026-12-09 11:00:00.000000','Escalated');

INSERT INTO RiskRule (RuleName, Threshold, Active) VALUES 
('Max txns per 60s per card',5.00,1),
('Max txns per 10min per card',15.00,1), 
('High single amount',5000.00,1),
('Daily spend limit per card',20000.00,1), 
('Auto-block score',90.00,1),
('Manual review score',60.00,1), 
('Max distinct merchants per hour',8.00,1),
('Night-time amount limit',2000.00,0), 
('Foreign merchant limit',3000.00,0),
('Rapid small-amount testing',1.00,1);
GO