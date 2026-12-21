SET @today = '2026-01-31';
SELECT p.name, SUM(i.quantity * i.unit_price) AS revenue
FROM products p
JOIN order_items i ON i.product_id = p.id
GROUP BY p.id, p.name
ORDER BY revenue DESC, p.id
LIMIT 5;

SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
       SUM(i.quantity * i.unit_price) AS sales
FROM orders o
JOIN order_items i ON i.order_id = o.id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

SELECT c.name, COUNT(*) AS orders
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name
HAVING COUNT(*) > 3
ORDER BY c.id;

SELECT city, ROUND(AVG(1.0 * basket), 2) AS average_basket
FROM (
    SELECT o.id, c.city, SUM(i.quantity * i.unit_price) AS basket
    FROM orders o
    JOIN customers c ON c.id = o.customer_id
    JOIN order_items i ON i.order_id = o.id
    GROUP BY o.id, c.city
) b
GROUP BY city
ORDER BY city;

SELECT o.id
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id
WHERE p.order_id IS NULL
ORDER BY o.id;

SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL
ORDER BY c.id;

SELECT p.category,
       ROUND(SUM(i.quantity * i.unit_price), 2) AS revenue,
       ROUND(100.0 * SUM(i.quantity * i.unit_price) / 
            (SELECT SUM(quantity * unit_price) FROM order_items), 2) AS pct
FROM products p
JOIN order_items i ON i.product_id = p.id
GROUP BY p.category
ORDER BY p.category;

SELECT o.order_date, SUM(i.quantity * i.unit_price) AS sales
FROM orders o
JOIN order_items i ON i.order_id = o.id
GROUP BY o.order_date
ORDER BY sales DESC, o.order_date
LIMIT 1;

SELECT CONCAT(UPPER(c.name), ' - Order ', o.id, ' - ', DATE_FORMAT(o.order_date, '%d %b %Y')) AS label,
       DATEDIFF(@today, o.order_date) AS days_ago,
       ROUND(SUM(i.quantity * i.unit_price), 2) AS total
FROM orders o
JOIN customers c ON c.id = o.customer_id
JOIN order_items i ON i.order_id = o.id
GROUP BY c.name, o.id, o.order_date
ORDER BY o.id;

SELECT COUNT(*) AS rows_count,
       COUNT(p.amount) AS paid_count,
       AVG(p.amount) AS average_paid
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id;
