USE retail_inventory;


-- TASK 1: TRANSACTION - STOCK UPDATE AND ORDER INSERT

DROP PROCEDURE IF EXISTS place_order;

DELIMITER //

CREATE PROCEDURE place_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_unit_price DECIMAL(10,2)
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_stock INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT quantity INTO v_stock
    FROM inventory
    WHERE product_id = p_product_id
      AND warehouse_id = 1
    FOR UPDATE;

    IF v_stock IS NULL OR p_quantity <= 0 OR v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock. Order cancelled.';
    END IF;

    UPDATE inventory
    SET quantity = quantity - p_quantity
    WHERE product_id = p_product_id
      AND warehouse_id = 1;

    INSERT INTO orders(customer_id, order_date)
    VALUES(p_customer_id, CURDATE());

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items(order_id, product_id, quantity, unit_price)
    VALUES(v_order_id, p_product_id, p_quantity, p_unit_price);

    COMMIT;

    SELECT 'Order placed successfully' AS message,
           v_order_id AS order_id;
END //

DELIMITER ;


-- SUCCESSFUL ORDER TEST

CALL place_order(1, 1, 1, 50000.00);


-- CHECK STOCK

SELECT product_id, warehouse_id, quantity
FROM inventory
WHERE product_id = 1
AND warehouse_id = 1;


-- CHECK CREATED ORDER

SELECT *
FROM orders
ORDER BY order_id DESC
LIMIT 5;


-- CHECK ORDER ITEMS

SELECT *
FROM order_items
ORDER BY order_item_id DESC
LIMIT 5;


-- TASK 2: CORRELATED SUBQUERY
-- PRODUCTS WITH STOCK BELOW CATEGORY AVERAGE

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    i.quantity AS stock
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.warehouse_id = 1
AND i.quantity < (
    SELECT AVG(i2.quantity)
    FROM products p2
    JOIN inventory i2
        ON p2.product_id = i2.product_id
    WHERE p2.category_id = p.category_id
      AND i2.warehouse_id = 1
);


-- TASK 3: CTE + ROW_NUMBER + PARTITION BY
-- TOP THREE PRODUCTS BY SALES IN EACH CATEGORY

WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category_id,
        SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.category_id
),
ranked_products AS (
    SELECT
        product_id,
        product_name,
        category_id,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY total_sales DESC, product_id
        ) AS sales_rank
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE sales_rank <= 3
ORDER BY category_id, sales_rank;


-- TASK 4: LEAD AND LAG
-- MONTH-ON-MONTH SALES CHANGE FOR EACH PRODUCT

WITH monthly_sales AS (
    SELECT
        oi.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    GROUP BY
        oi.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    product_id,
    product_name,
    sales_month,
    total_sales,

    LAG(total_sales) OVER (
        PARTITION BY product_id
        ORDER BY sales_month
    ) AS previous_month_sales,

    LEAD(total_sales) OVER (
        PARTITION BY product_id
        ORDER BY sales_month
    ) AS next_month_sales,

    total_sales - LAG(total_sales) OVER (
        PARTITION BY product_id
        ORDER BY sales_month
    ) AS month_on_month_change

FROM monthly_sales
ORDER BY product_id, sales_month;


-- TASK 5: ACID DEMONSTRATION
-- NON-TRANSACTIONAL TABLE: MYISAM

DROP TABLE IF EXISTS stock_test_myisam;

CREATE TABLE stock_test_myisam (
    product_id INT PRIMARY KEY,
    quantity INT
) ENGINE = MyISAM;

INSERT INTO stock_test_myisam
VALUES (1, 10);

START TRANSACTION;

UPDATE stock_test_myisam
SET quantity = quantity - 2
WHERE product_id = 1;

ROLLBACK;

-- MYISAM DOES NOT SUPPORT ROLLBACK

SELECT * FROM stock_test_myisam;


-- TRANSACTIONAL TABLE: INNODB

DROP TABLE IF EXISTS stock_test_innodb;

CREATE TABLE stock_test_innodb (
    product_id INT PRIMARY KEY,
    quantity INT
) ENGINE = InnoDB;

INSERT INTO stock_test_innodb
VALUES (1, 10);

START TRANSACTION;

UPDATE stock_test_innodb
SET quantity = quantity - 2
WHERE product_id = 1;

ROLLBACK;


SELECT * FROM stock_test_innodb;


