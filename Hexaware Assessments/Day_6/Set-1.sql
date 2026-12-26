CREATE DATABASE Day06Retail;
GO

USE Day06Retail;
GO

CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE products (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(100)
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_date DATE
);

CREATE TABLE order_items (
    id INT PRIMARY KEY,
    order_id INT REFERENCES orders(id),
    product_id INT REFERENCES products(id),
    quantity INT,
    unit_price DECIMAL(12,2)
);

CREATE TABLE payments (
    id INT PRIMARY KEY,
    order_id INT REFERENCES orders(id),
    amount DECIMAL(12,2)
);

INSERT INTO customers VALUES
(1,'Ravi','Chennai'),
(2,'Priya','Bangalore'),
(3,'Arun','Chennai'),
(4,'Divya','Mumbai'),
(5,'Kiran','Hyderabad');

INSERT INTO products VALUES
(1,'Laptop','Electronics'),
(2,'Mouse','Electronics'),
(3,'Book','Books'),
(4,'Chair','Furniture'),
(5,'Desk','Furniture'),
(6,'Pen','Books');

INSERT INTO orders VALUES
(101,1,'2026-01-01'),
(102,1,'2026-01-05'),
(103,1,'2026-01-10'),
(104,1,'2026-01-15'),
(105,2,'2026-02-01'),
(106,2,'2026-02-10'),
(107,3,'2026-02-15'),
(108,4,'2026-03-01');

INSERT INTO order_items VALUES
(1,101,1,1,50000),
(2,101,2,2,500),
(3,102,3,3,300),
(4,103,4,1,5000),
(5,104,5,1,8000),
(6,105,1,2,50000),
(7,106,2,3,500),
(8,107,3,5,300),
(9,108,6,10,20);

INSERT INTO payments VALUES
(1,101,51000),
(2,102,900),
(3,103,5000),
(4,105,100000),
(5,106,1500),
(6,107,1500),
(7,108,NULL);

SELECT TOP 5
    p.name,
    SUM(i.quantity * i.unit_price) AS revenue
FROM products p
JOIN order_items i ON i.product_id = p.id
GROUP BY p.id, p.name
ORDER BY revenue DESC, p.id;

SELECT
    CONVERT(CHAR(7), o.order_date, 120) AS sales_month,
    SUM(i.quantity * i.unit_price) AS sales
FROM orders o
JOIN order_items i ON i.order_id = o.id
GROUP BY CONVERT(CHAR(7), o.order_date, 120)
ORDER BY sales_month;

SELECT
    c.id,
    c.name,
    COUNT(o.id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name
HAVING COUNT(o.id) > 3
ORDER BY c.id;

SELECT
    city,
    ROUND(AVG(CAST(basket AS DECIMAL(18,2))), 2) AS average_basket
FROM (
    SELECT
        o.id,
        c.city,
        SUM(i.quantity * i.unit_price) AS basket
    FROM orders o
    JOIN customers c ON c.id = o.customer_id
    JOIN order_items i ON i.order_id = o.id
    GROUP BY o.id, c.city
) b
GROUP BY city
ORDER BY city;

SELECT o.id AS unpaid_order_id
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id
WHERE p.order_id IS NULL
   OR p.amount IS NULL
ORDER BY o.id;

SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL
ORDER BY c.id;

SELECT
    p.category,
    ROUND(SUM(i.quantity * i.unit_price), 2) AS revenue,
    ROUND(
        100.0 * SUM(i.quantity * i.unit_price) /
        NULLIF((SELECT SUM(quantity * unit_price) FROM order_items), 0),
        2
    ) AS revenue_percentage
FROM products p
JOIN order_items i ON i.product_id = p.id
GROUP BY p.category
ORDER BY p.category;

SELECT TOP 1
    o.order_date,
    SUM(i.quantity * i.unit_price) AS sales
FROM orders o
JOIN order_items i ON i.order_id = o.id
GROUP BY o.order_date
ORDER BY sales DESC, o.order_date;

DECLARE @today DATE = '2026-01-31';

SELECT
    CONCAT(
        UPPER(c.name),
        ' - Order ',
        o.id,
        ' - ',
        FORMAT(o.order_date, 'dd MMM yyyy', 'en-US')
    ) AS order_label,
    DATEDIFF(DAY, o.order_date, @today) AS days_ago,
    ROUND(SUM(i.quantity * i.unit_price), 2) AS total
FROM orders o
JOIN customers c ON c.id = o.customer_id
JOIN order_items i ON i.order_id = o.id
GROUP BY c.name, o.id, o.order_date
ORDER BY o.id;

SELECT
    COUNT(*) AS rows_count,
    COUNT(p.amount) AS paid_count,
    AVG(p.amount) AS average_paid
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id;
