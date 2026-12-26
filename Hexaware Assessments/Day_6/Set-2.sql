CREATE DATABASE Day06Insurance;
GO

USE Day06Insurance;
GO

DECLARE @today DATE = '2026-01-31';

CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    date_of_birth DATE
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100)
);

CREATE TABLE policies (
    policy_id INT PRIMARY KEY,
    policy_number VARCHAR(30) UNIQUE,
    customer_id INT REFERENCES customers(id),
    agent_id INT REFERENCES agents(agent_id),
    product_name VARCHAR(100),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20)
);

CREATE TABLE premiums (
    premium_id INT PRIMARY KEY,
    policy_id INT REFERENCES policies(policy_id),
    amount DECIMAL(12,2),
    paid_date DATE
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    policy_id INT REFERENCES policies(policy_id),
    claim_date DATE,
    settlement_date DATE NULL,
    status VARCHAR(30),
    damage_category VARCHAR(50),
    claim_amount DECIMAL(12,2)
);

INSERT INTO customers VALUES
(1,'Ravi','1990-05-12'),
(2,'Priya','1995-08-20'),
(3,'Arun','1985-03-15'),
(4,'Divya','2000-11-10'),
(5,'Kiran','1970-06-25');

INSERT INTO agents VALUES
(1,'Anand'),
(2,'Meena'),
(3,'Rahul');

INSERT INTO policies VALUES
(1,'POL1001',1,1,'Health','2025-01-01',DATEADD(DAY,15,@today),'Active'),
(2,'POL1002',1,2,'Life','2024-06-01',DATEADD(YEAR,2,@today),'Active'),
(3,'POL1003',2,1,'Health','2025-02-01',DATEADD(DAY,25,@today),'Active'),
(4,'POL1004',3,3,'Vehicle','2023-03-01',DATEADD(YEAR,1,@today),'Active'),
(5,'POL1005',4,2,'Life','2024-04-01',DATEADD(DAY,-10,@today),'Expired'),
(6,'POL1006',5,3,'Vehicle','2025-05-01',DATEADD(DAY,60,@today),'Active');

INSERT INTO premiums VALUES
(1,1,12000,'2026-01-02'),
(2,2,18000,'2026-01-03'),
(3,3,15000,'2026-01-04'),
(4,4,22000,'2026-01-05'),
(5,5,16000,'2026-01-06'),
(6,6,20000,'2026-01-07');

INSERT INTO claims VALUES
(1,1,'2026-01-01','2026-01-05','Settled','Medical',5000),
(2,3,'2026-01-03','2026-01-10','Settled','Medical',7000),
(3,4,'2026-01-06',NULL,'Pending','Accident',12000),
(4,4,'2026-01-08','2026-01-15','Settled','Vehicle Damage',9000);

SELECT
    policy_number,
    product_name,
    end_date,
    DATEDIFF(DAY, @today, end_date) AS days_remaining
FROM policies
WHERE end_date > @today
  AND end_date <= DATEADD(DAY,30,@today)
  AND status = 'Active'
ORDER BY end_date;

SELECT
    p.product_name,
    SUM(pr.amount) AS premium_collected
FROM policies p
JOIN premiums pr ON pr.policy_id = p.policy_id
GROUP BY p.product_name
ORDER BY premium_collected DESC;

SELECT
    c.id,
    c.name,
    COUNT(p.policy_id) AS active_policies
FROM customers c
JOIN policies p ON p.customer_id = c.id
WHERE p.status = 'Active'
GROUP BY c.id, c.name
HAVING COUNT(p.policy_id) > 1;

SELECT
    p.product_name,
    COUNT(cl.claim_id) AS total_claims,
    COUNT(DISTINCT p.policy_id) AS total_policies,
    ROUND(
        100.0 * COUNT(cl.claim_id) /
        NULLIF(COUNT(DISTINCT p.policy_id),0),
        2
    ) AS claims_per_100_policies
FROM policies p
LEFT JOIN claims cl ON cl.policy_id = p.policy_id
GROUP BY p.product_name
ORDER BY p.product_name;

SELECT
    p.policy_id,
    p.policy_number,
    p.product_name
FROM policies p
LEFT JOIN claims cl ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

WITH age_bands AS (
    SELECT
        p.policy_id,
        CASE
            WHEN a.age_years < 30 THEN 'Under 30'
            WHEN a.age_years < 50 THEN '30-49'
            ELSE '50+'
        END AS age_band
    FROM policies p
    JOIN customers c ON c.id = p.customer_id
    CROSS APPLY (
        SELECT DATEDIFF(YEAR,c.date_of_birth,@today)
            - CASE
                WHEN DATEADD(
                    YEAR,
                    DATEDIFF(YEAR,c.date_of_birth,@today),
                    c.date_of_birth
                ) > @today THEN 1
                ELSE 0
              END AS age_years
    ) a
)
SELECT
    a.age_band,
    ROUND(AVG(pr.amount),2) AS average_premium
FROM age_bands a
JOIN premiums pr ON pr.policy_id = a.policy_id
GROUP BY a.age_band
ORDER BY a.age_band;

SELECT
    CONVERT(CHAR(7),start_date,120) AS policy_month,
    COUNT(*) AS new_policies
FROM policies
GROUP BY CONVERT(CHAR(7),start_date,120)
ORDER BY policy_month;

SELECT TOP 5
    a.agent_id,
    a.agent_name,
    SUM(pr.amount) AS total_premium
FROM agents a
JOIN policies p ON p.agent_id = a.agent_id
JOIN premiums pr ON pr.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC, a.agent_id;

SELECT
    policy_id,
    CONCAT('****',RIGHT(policy_number,3)) AS masked_policy_number,
    DATEDIFF(DAY,start_date,@today) AS policy_age_days,
    CASE
        WHEN DATEDIFF(DAY,start_date,@today) < 365
            THEN 'Less than 1 year'
        WHEN DATEDIFF(DAY,start_date,@today) < 1095
            THEN '1 to 3 years'
        ELSE '3 years or more'
    END AS policy_age_band,
    DATEADD(DAY,30,start_date) AS thirty_days_after_start
FROM policies
ORDER BY policy_id;
