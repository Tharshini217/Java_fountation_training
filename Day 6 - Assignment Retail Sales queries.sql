
-- TASK 1

USE retail_inventory;



CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
) ENGINE = InnoDB;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
) ENGINE = InnoDB;

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL UNIQUE,
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
) ENGINE = InnoDB;


-- TASK 2

INSERT INTO customers (customer_name, city)
VALUES
('Arun', 'Chennai'),
('Bala', 'Madurai'),
('Charan', 'Coimbatore'),
('Divya', 'Chennai'),
('Ezhil', 'Madurai');

INSERT INTO orders (customer_id, order_date)
VALUES
(1, '2026-01-10'),
(1, '2026-01-15'),
(1, '2026-02-05'),
(1, '2026-02-20'),
(2, '2026-01-12'),
(2, '2026-03-10'),
(3, '2026-03-10'),
(3, '2026-03-15');

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 2, 50000),
(1, 2, 3, 500),
(2, 3, 2, 1000),
(3, 4, 1, 5000),
(4, 5, 3, 800),
(5, 6, 2, 1500),
(6, 7, 5, 100),
(7, 8, 2, 1200),
(8, 1, 1, 50000);

INSERT INTO payments (order_id, payment_date, amount)
VALUES
(1, '2026-01-10', 101500),
(2, '2026-01-15', 2000),
(3, '2026-02-05', 5000),
(4, '2026-02-20', 2400),
(5, '2026-01-12', 3000),
(6, '2026-03-10', 500),
(7, '2026-03-10', 2400);


SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;


-- TASK 3


-- QUERY 1: TOP 5 PRODUCTS BY REVENUE

SELECT
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;


-- QUERY 2: MONTH-WISE SALES

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- QUERY 3: CUSTOMERS WITH MORE THAN 3 ORDERS

SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;


-- QUERY 4: AVERAGE BASKET VALUE PER CITY

SELECT
    c.city,
    ROUND(AVG(order_total), 2) AS average_basket_value
FROM customers c
JOIN (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi
    ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
) AS order_values
ON c.customer_id = order_values.customer_id
GROUP BY c.city;


-- QUERY 5: ORDERS WITHOUT PAYMENT

SELECT
    o.order_id,
    o.customer_id,
    o.order_date
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


-- QUERY 6: CUSTOMERS WITH NO ORDERS

SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- QUERY 7: PRODUCT CATEGORY REVENUE SHARE

SELECT
    cat.category_name,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 /
        (SELECT SUM(quantity * unit_price)
         FROM order_items),
        2
    ) AS revenue_percentage
FROM categories cat
JOIN products p
ON cat.category_id = p.category_id
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY cat.category_id, cat.category_name
ORDER BY category_revenue DESC;


-- QUERY 8: DAY WITH HIGHEST SALES

SELECT
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY total_sales DESC
LIMIT 1;


-- TASK 4


SELECT
    c.customer_id,
    UPPER(c.customer_name) AS customer_name,
    CONCAT('City: ', c.city) AS customer_city,
    DATE_FORMAT(MAX(o.order_date), '%d-%m-%Y') AS last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_order,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.city;


-- TASK 5


SELECT
    p.product_name,
    COUNT(*) AS count_star,
    COUNT(oi.unit_price) AS count_price,
    SUM(oi.unit_price) AS sum_price,
    AVG(oi.unit_price) AS average_price
FROM products p
LEFT JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;


-- TASK 6


-- WHERE EXAMPLE

SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
WHERE order_date >= '2026-01-01'
GROUP BY customer_id;


-- HAVING EXAMPLE

SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 3;


-- TASK 7


SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM products;
SELECT * FROM categories;
SELECT * FROM payments;
