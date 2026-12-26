CREATE DATABASE Day06Telecom;
GO

USE Day06Telecom;
GO

DECLARE @today DATE = '2026-01-31';

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(100),
    data_limit_mb DECIMAL(12,2)
);

CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(100),
    plan_id INT REFERENCES plans(plan_id),
    circle VARCHAR(100)
);

CREATE TABLE call_records (
    record_id INT PRIMARY KEY,
    subscriber_id INT REFERENCES subscribers(subscriber_id),
    usage_date DATE,
    call_minutes DECIMAL(10,2),
    data_mb DECIMAL(12,2)
);

CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    subscriber_id INT REFERENCES subscribers(subscriber_id),
    invoice_number VARCHAR(30) UNIQUE,
    invoice_date DATE,
    due_date DATE,
    amount DECIMAL(12,2),
    payment_status VARCHAR(20)
);

INSERT INTO plans VALUES
(1,'Basic',1024),
(2,'Standard',5120),
(3,'Premium',10240);

INSERT INTO subscribers VALUES
(1,'Asha',1,'Chennai'),
(2,'Ben',2,'Bangalore'),
(3,'Cara',3,'Chennai'),
(4,'Deepa',1,'Mumbai'),
(5,'Eshan',2,'Mumbai'),
(6,'Farah',1,'Chennai');

INSERT INTO call_records VALUES
(1,1,'2026-01-05',120,800),
(2,1,'2026-01-15',90,500),
(3,2,'2026-01-10',200,3000),
(4,2,'2026-01-20',150,2500),
(5,3,'2026-01-12',300,8000),
(6,4,'2026-01-18',60,700),
(7,5,'2026-02-05',180,4000);

INSERT INTO invoices VALUES
(1,1,'INV001','2026-01-01','2026-01-10',499,'Paid'),
(2,2,'INV002','2026-01-01','2026-01-12',799,'Unpaid'),
(3,3,'INV003','2026-01-02','2026-01-15',999,'Paid'),
(4,4,'INV004','2026-01-03','2026-01-20',499,'Unpaid'),
(5,5,'INV005','2026-02-01','2026-02-15',799,'Unpaid'),
(6,6,'INV006','2026-01-01','2026-01-10',499,'Paid');

SELECT
    p.plan_name,
    COALESCE(SUM(c.call_minutes),0) AS total_call_minutes
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY p.plan_id;

SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    SUM(c.data_mb) AS total_data_mb,
    p.data_limit_mb
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_mb
HAVING SUM(c.data_mb) > p.data_limit_mb
ORDER BY s.subscriber_id;

SELECT
    CONVERT(CHAR(7),invoice_date,120) AS revenue_month,
    SUM(amount) AS collected_revenue
FROM invoices
WHERE payment_status = 'Paid'
GROUP BY CONVERT(CHAR(7),invoice_date,120)
ORDER BY revenue_month;

SELECT
    invoice_number,
    subscriber_id,
    due_date,
    amount,
    DATEDIFF(DAY,due_date,@today) AS overdue_days
FROM invoices
WHERE payment_status = 'Unpaid'
  AND DATEDIFF(DAY,due_date,@today) > 15
ORDER BY overdue_days DESC;

SELECT
    s.subscriber_id,
    s.subscriber_name
FROM subscribers s
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
WHERE c.record_id IS NULL
ORDER BY s.subscriber_id;

WITH subscriber_revenue AS (
    SELECT
        s.subscriber_id,
        s.circle,
        COALESCE(
            SUM(CASE
                WHEN i.payment_status = 'Paid' THEN i.amount
                ELSE 0
            END),
            0
        ) AS revenue
    FROM subscribers s
    LEFT JOIN invoices i ON i.subscriber_id = s.subscriber_id
    GROUP BY s.subscriber_id, s.circle
)
SELECT
    circle,
    ROUND(AVG(CAST(revenue AS DECIMAL(18,2))),2) AS arpu
FROM subscriber_revenue
GROUP BY circle
ORDER BY circle;

SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC, p.plan_id;

SELECT TOP 10
    s.subscriber_id,
    s.subscriber_name,
    SUM(c.data_mb) AS total_data_mb
FROM subscribers s
JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_mb DESC, s.subscriber_id;

SELECT
    invoice_id,
    CONCAT(
        UPPER(invoice_number),
        ' - ',
        FORMAT(invoice_date,'dd MMM yyyy','en-US')
    ) AS formatted_invoice,
    due_date,
    CASE
        WHEN payment_status = 'Paid' THEN 'Paid'
        WHEN due_date < @today THEN 'Overdue'
        WHEN due_date = @today THEN 'Due today'
        ELSE 'Upcoming'
    END AS due_date_status
FROM invoices
ORDER BY invoice_id;

SELECT
    s.subscriber_id,
    s.subscriber_name,
    COUNT(*) AS joined_rows,
    COUNT(c.record_id) AS usage_records,
    SUM(c.call_minutes) AS total_minutes,
    AVG(c.call_minutes) AS average_minutes,
    COALESCE(SUM(c.call_minutes),0) AS total_minutes_with_zero,
    AVG(COALESCE(c.call_minutes,0)) AS average_with_zero
FROM subscribers s
LEFT JOIN call_records c ON c.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY s.subscriber_id;
