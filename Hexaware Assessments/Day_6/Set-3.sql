SET @today = '2026-01-31';

SELECT p.name, COALESCE(SUM(r.minutes), 0) AS minutes
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.id
LEFT JOIN call_records r ON r.subscriber_id = s.id
GROUP BY p.id, p.name
ORDER BY p.id;

SELECT s.id, SUM(r.data_gb) AS data_gb
FROM subscribers s
JOIN plans p ON p.id = s.plan_id
JOIN call_records r ON r.subscriber_id = s.id
GROUP BY s.id, p.data_limit
HAVING SUM(r.data_gb) > p.data_limit
ORDER BY s.id;

SELECT DATE_FORMAT(due_date, '%Y-%m') AS month,
       SUM(amount) AS revenue
FROM invoices
GROUP BY DATE_FORMAT(due_date, '%Y-%m')
ORDER BY month;

SELECT id, DATEDIFF(@today, due_date) AS days_overdue
FROM invoices
WHERE paid_date IS NULL
  AND DATEDIFF(@today, due_date) > 15
ORDER BY id;

SELECT s.id
FROM subscribers s
LEFT JOIN call_records r ON r.subscriber_id = s.id
WHERE r.subscriber_id IS NULL
ORDER BY s.id;

SELECT s.circle, ROUND(AVG(1.0 * COALESCE(i.total, 0)), 2) AS arpu
FROM subscribers s
LEFT JOIN (
    SELECT subscriber_id, SUM(amount) AS total
    FROM invoices
    GROUP BY subscriber_id
) i ON i.subscriber_id = s.id
GROUP BY s.circle
ORDER BY s.circle;

SELECT p.name, COUNT(s.id) AS subscribers
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.id
GROUP BY p.id, p.name
ORDER BY subscribers DESC, p.id;

SELECT s.id, COALESCE(SUM(r.data_gb), 0) AS data_gb
FROM subscribers s
LEFT JOIN call_records r ON r.subscriber_id = s.id
GROUP BY s.id
ORDER BY data_gb DESC, s.id
LIMIT 10;

SELECT CONCAT('INV-', id) AS invoice,
       CASE
           WHEN paid_date IS NOT NULL THEN 'Paid'
           WHEN due_date < @today THEN 'Overdue'
           ELSE 'Upcoming'
       END AS status,
       DATEDIFF(due_date, @today) AS days_to_due
FROM invoices
ORDER BY id;

SELECT SUM(r.data_gb) AS total,
       AVG(r.data_gb) AS average_observed,
       AVG(COALESCE(r.data_gb, 0)) AS average_with_zero
FROM subscribers s
LEFT JOIN (
    SELECT subscriber_id, SUM(data_gb) AS data_gb
    FROM call_records
    GROUP BY subscriber_id
) r ON r.subscriber_id = s.id;
