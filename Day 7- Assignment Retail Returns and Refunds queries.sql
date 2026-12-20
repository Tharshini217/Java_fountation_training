
-- SET 3: RETAIL RETURNS AND REFUNDS

USE retail_inventory;

-- TASK 1: CREATE TABLES


CREATE TABLE stores (
    store_id INT PRIMARY KEY AUTO_INCREMENT,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    region VARCHAR(100)
) ENGINE = InnoDB;


CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    manager_id INT,
    store_id INT,
    FOREIGN KEY (manager_id)
    REFERENCES employees(employee_id),
    FOREIGN KEY (store_id)
    REFERENCES stores(store_id)
) ENGINE = InnoDB;


CREATE TABLE sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    store_id INT NOT NULL,
    employee_id INT NOT NULL,
    sale_date DATE NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (product_id)
    REFERENCES products(product_id),

    FOREIGN KEY (store_id)
    REFERENCES stores(store_id),

    FOREIGN KEY (employee_id)
    REFERENCES employees(employee_id)
) ENGINE = InnoDB;


CREATE TABLE returns (
    return_id INT PRIMARY KEY AUTO_INCREMENT,
    sale_id INT NOT NULL,
    return_date DATE NOT NULL,
    return_quantity INT NOT NULL,
    reason VARCHAR(200),

    FOREIGN KEY (sale_id)
    REFERENCES sales(sale_id)
) ENGINE = InnoDB;


CREATE TABLE refunds (
    refund_id INT PRIMARY KEY AUTO_INCREMENT,
    return_id INT UNIQUE,
    refund_date DATE,
    refund_amount DECIMAL(10,2),

    FOREIGN KEY (return_id)
    REFERENCES returns(return_id)
) ENGINE = InnoDB;


-- TASK 2: INSERT SAMPLE DATA


INSERT INTO stores (store_name, city, region)
VALUES
('Chennai Store', 'Chennai', 'South'),
('Madurai Store', 'Madurai', 'South'),
('Bangalore Store', 'Bangalore', 'South'),
('Mumbai Store', 'Mumbai', 'West');


INSERT INTO employees (employee_name, manager_id, store_id)
VALUES
('Arun', NULL, 1),
('Bala', 1, 1),
('Charan', NULL, 2),
('Divya', 3, 2),
('Ezhil', NULL, 3),
('Fathima', 5, 3);


INSERT INTO sales
(customer_id, product_id, store_id, employee_id, sale_date, quantity, unit_price)
VALUES
(1, 1, 1, 1, '2026-01-01', 10, 50000),
(2, 2, 1, 2, '2026-01-02', 20, 500),
(3, 3, 2, 3, '2026-01-03', 10, 1000),
(4, 4, 2, 4, '2026-01-04', 20, 5000),
(5, 5, 3, 5, '2026-01-05', 10, 800),
(1, 6, 3, 6, '2026-01-06', 20, 1500),
(2, 7, 4, 1, '2026-01-07', 10, 100),
(3, 8, 4, 2, '2026-01-08', 20, 1200),
(4, 1, 1, 1, '2026-01-09', 10, 50000),
(5, 2, 2, 3, '2026-01-10', 10, 500),
(1, 3, 3, 5, '2026-01-11', 10, 1000),
(2, 4, 4, 1, '2026-01-12', 10, 5000);


INSERT INTO returns
(sale_id, return_date, return_quantity, reason)
VALUES
(1, '2026-01-10', 2, 'Damaged product'),
(2, '2026-01-11', 5, 'Wrong product'),
(3, '2026-01-12', 2, 'Defective product'),
(4, '2026-01-13', 5, 'Damaged product'),
(5, '2026-01-14', 3, 'Wrong size'),
(6, '2026-01-15', 4, 'Damaged product'),
(7, '2026-01-16', 2, 'Defective product'),
(8, '2026-01-17', 5, 'Wrong product');


INSERT INTO refunds
(return_id, refund_date, refund_amount)
VALUES
(1, '2026-01-11', 100000),
(2, '2026-01-12', 2500),
(3, '2026-01-13', 2000),
(4, '2026-01-14', 25000),
(5, '2026-01-15', 2400),
(6, '2026-01-16', 6000),
(NULL, NULL, NULL);


SELECT * FROM stores;
SELECT * FROM employees;
SELECT * FROM sales;
SELECT * FROM returns;
SELECT * FROM refunds;


-- TASK 3: TEN REPORTING QUERIES


-- QUERY 1: PRODUCTS WITH RETURN RATE ABOVE 10 PERCENT

SELECT
    p.product_name,
    SUM(s.quantity) AS total_sold,
    COALESCE(SUM(r.return_quantity), 0) AS total_returned,
    ROUND(
        COALESCE(SUM(r.return_quantity), 0) * 100 /
        SUM(s.quantity),
        2
    ) AS return_rate
FROM products p
JOIN sales s
ON p.product_id = s.product_id
LEFT JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY p.product_id, p.product_name
HAVING return_rate > 10;


-- QUERY 2: CUSTOMERS WITH RETURNS BUT NO REFUND

SELECT DISTINCT
    c.customer_id,
    c.customer_name
FROM customers c
JOIN sales s
ON c.customer_id = s.customer_id
JOIN returns r
ON s.sale_id = r.sale_id
WHERE NOT EXISTS (
    SELECT 1
    FROM refunds rf
    WHERE rf.return_id = r.return_id
);


-- QUERY 3: STORES WITH HIGHEST REFUND VALUE

SELECT
    st.store_name,
    SUM(rf.refund_amount) AS total_refunds
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
JOIN returns r
ON s.sale_id = r.sale_id
JOIN refunds rf
ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name
ORDER BY total_refunds DESC
LIMIT 1;


-- QUERY 4: EMPLOYEES AND THEIR MANAGERS

SELECT
    e.employee_name AS employee,
    m.employee_name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;


-- QUERY 5: STORES WITH NO RETURNS

SELECT
    st.store_name
FROM stores st
WHERE NOT EXISTS (
    SELECT 1
    FROM sales s
    JOIN returns r
    ON s.sale_id = r.sale_id
    WHERE s.store_id = st.store_id
);


-- QUERY 6: TOTAL RETURNS PER STORE

SELECT
    st.store_name,
    COUNT(r.return_id) AS total_returns,
    SUM(r.return_quantity) AS returned_quantity
FROM stores st
LEFT JOIN sales s
ON st.store_id = s.store_id
LEFT JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY st.store_id, st.store_name;


-- QUERY 7: CUSTOMERS WITH MORE THAN ONE RETURN

SELECT
    c.customer_name,
    COUNT(r.return_id) AS total_returns
FROM customers c
JOIN sales s
ON c.customer_id = s.customer_id
JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(r.return_id) > 1;


-- QUERY 8: REFUNDS GREATER THAN AVERAGE REFUND

SELECT
    refund_id,
    return_id,
    refund_amount
FROM refunds
WHERE refund_amount > (
    SELECT AVG(refund_amount)
    FROM refunds
);


-- QUERY 9: STORES WITH REFUNDS ABOVE REGIONAL AVERAGE

SELECT
    st.store_name,
    st.region,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
JOIN returns r
ON s.sale_id = r.sale_id
JOIN refunds rf
ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) > (
    SELECT AVG(regional_refund)
    FROM (
        SELECT
            st2.store_id,
            SUM(rf2.refund_amount) AS regional_refund
        FROM stores st2
        JOIN sales s2
        ON st2.store_id = s2.store_id
        JOIN returns r2
        ON s2.sale_id = r2.sale_id
        JOIN refunds rf2
        ON r2.return_id = rf2.return_id
        WHERE st2.region = st.region
        GROUP BY st2.store_id
    ) AS regional_data
);


-- QUERY 10: STORES WITH REFUNDS ABOVE REGIONAL STORES USING ANY

SELECT
    st.store_name,
    st.region,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
JOIN returns r
ON s.sale_id = r.sale_id
JOIN refunds rf
ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) > ANY (
    SELECT SUM(rf2.refund_amount)
    FROM stores st2
    JOIN sales s2
    ON st2.store_id = s2.store_id
    JOIN returns r2
    ON s2.sale_id = r2.sale_id
    JOIN refunds rf2
    ON r2.return_id = rf2.return_id
    WHERE st2.region = st.region
    AND st2.store_id <> st.store_id
    GROUP BY st2.store_id
);


-- TASK 4: NULL PITFALL WITH NOT IN


SELECT
    r.return_id
FROM returns r
WHERE r.return_id NOT IN (
    SELECT return_id
    FROM refunds
);



SELECT
    r.return_id
FROM returns r
WHERE NOT EXISTS (
    SELECT 1
    FROM refunds rf
    WHERE rf.return_id = r.return_id
);


-- TASK 5: ANY AND ALL


-- ANY: GREATER THAN AT LEAST ONE OTHER STORE'S REFUND

SELECT
    st.store_name,
    st.region,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
JOIN returns r
ON s.sale_id = r.sale_id
JOIN refunds rf
ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) > ANY (
    SELECT SUM(rf2.refund_amount)
    FROM stores st2
    JOIN sales s2
    ON st2.store_id = s2.store_id
    JOIN returns r2
    ON s2.sale_id = r2.sale_id
    JOIN refunds rf2
    ON r2.return_id = rf2.return_id
    WHERE st2.region = st.region
    AND st2.store_id <> st.store_id
    GROUP BY st2.store_id
);


-- ALL: GREATER THAN EVERY OTHER STORE'S REFUND

SELECT
    st.store_name,
    st.region,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
JOIN returns r
ON s.sale_id = r.sale_id
JOIN refunds rf
ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) > ALL (
    SELECT SUM(rf2.refund_amount)
    FROM stores st2
    JOIN sales s2
    ON st2.store_id = s2.store_id
    JOIN returns r2
    ON s2.sale_id = r2.sale_id
    JOIN refunds rf2
    ON r2.return_id = rf2.return_id
    WHERE st2.region = st.region
    AND st2.store_id <> st.store_id
    GROUP BY st2.store_id
);


-- TASK 6: TWO NESTED SUBQUERIES


-- NESTED QUERY 1: PRODUCTS WITH RETURNS ABOVE AVERAGE

SELECT
    product_name
FROM products
WHERE product_id IN (
    SELECT product_id
    FROM sales
    WHERE sale_id IN (
        SELECT sale_id
        FROM returns
    )
);


-- NESTED QUERY 2: CUSTOMERS WHO MADE HIGH-VALUE RETURNS

SELECT
    customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM sales
    WHERE sale_id IN (
        SELECT sale_id
        FROM returns
        WHERE return_quantity >= 4
    )
);



SELECT * FROM stores;
SELECT * FROM employees;
SELECT * FROM sales;
SELECT * FROM returns;
SELECT * FROM refunds;

