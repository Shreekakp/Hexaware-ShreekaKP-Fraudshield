SET @today = '2026-01-31';
SELECT id, end_date
FROM policies
WHERE end_date >= @today AND end_date <= DATE_ADD(@today, INTERVAL 30 DAY)
ORDER BY id;

SELECT product, SUM(premium) AS premium
FROM policies
GROUP BY product
ORDER BY product;

SELECT c.name, COUNT(*) AS policies
FROM customers c
JOIN policies p ON p.customer_id = c.id
WHERE p.status = 'Active'
GROUP BY c.id, c.name
HAVING COUNT(*) > 1
ORDER BY c.id;

SELECT p.product,
       ROUND(100.0 * SUM(COALESCE(c.amount, 0)) / NULLIF(SUM(p.premium), 0), 2) AS pct
FROM policies p
LEFT JOIN (
    SELECT policy_id, SUM(amount) AS amount
    FROM claims
    GROUP BY policy_id
) c ON c.policy_id = p.id
GROUP BY p.product
ORDER BY p.product;

SELECT p.id
FROM policies p
LEFT JOIN claims c ON c.policy_id = p.id
WHERE c.id IS NULL
ORDER BY p.id;

SELECT CASE
           WHEN c.age < 35 THEN 'Under 35'
           WHEN c.age < 60 THEN '35-59'
           ELSE '60+'
       END AS band,
       ROUND(AVG(1.0 * p.premium), 2) AS average_premium
FROM policies p
JOIN customers c ON c.id = p.customer_id
GROUP BY CASE
             WHEN c.age < 35 THEN 'Under 35'
             WHEN c.age < 60 THEN '35-59'
             ELSE '60+'
         END
ORDER BY band;

SELECT DATE_FORMAT(start_date, '%Y-%m') AS month,
       COUNT(*) AS policies
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY month;

SELECT agent, SUM(premium) AS premium
FROM policies
GROUP BY agent
ORDER BY premium DESC, agent
LIMIT 5;

SELECT CONCAT('POL-***', id) AS masked,
       CASE
           WHEN DATEDIFF(@today, start_date) < 365 THEN 'Under 1 year'
           ELSE '1 year or more'
       END AS band
FROM policies
ORDER BY id;

SELECT customer_id, COUNT(*) AS policies
FROM policies
WHERE status = 'Active'
GROUP BY customer_id
HAVING COUNT(*) > 1;
