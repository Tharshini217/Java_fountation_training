USE retail_inventory;

DROP VIEW IF EXISTS vw_order_summary;
DROP VIEW IF EXISTS vw_low_stock;

CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    c.customer_name,
    o.order_date,
    COUNT(oi.order_item_id) AS total_items,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS order_total
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    c.customer_name,
    o.order_date;

CREATE VIEW vw_low_stock AS
SELECT
    inventory_id,
    product_id,
    warehouse_id,
    quantity,
    reorder_level
FROM inventory
WHERE quantity <= reorder_level
WITH CHECK OPTION;

SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;

UPDATE vw_low_stock
SET quantity = reorder_level
WHERE inventory_id = (
    SELECT inventory_id
    FROM (
        SELECT inventory_id
        FROM inventory
        WHERE quantity <= reorder_level
        LIMIT 1
    ) AS temp
);

DROP PROCEDURE IF EXISTS sp_place_order;

DELIMITER //

CREATE PROCEDURE sp_place_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_warehouse_id INT,
    IN p_quantity INT,
    IN p_unit_price DECIMAL(10,2),
    OUT p_order_number INT
)
BEGIN
    DECLARE v_stock INT DEFAULT NULL;
    DECLARE v_order_id INT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_stock = NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_order_number = NULL;

    START TRANSACTION;

    IF p_quantity <= 0 OR p_unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity or price';
    END IF;

    SELECT quantity INTO v_stock
    FROM inventory
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product stock record not found';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock. Order cancelled.';
    END IF;

    UPDATE inventory
    SET quantity = quantity - p_quantity
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;

    INSERT INTO orders(customer_id, order_date)
    VALUES(p_customer_id, CURDATE());

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items(
        order_id,
        product_id,
        quantity,
        unit_price
    )
    VALUES(
        v_order_id,
        p_product_id,
        p_quantity,
        p_unit_price
    );

    SET p_order_number = v_order_id;

    COMMIT;
END //

DELIMITER ;

SET @order_no = NULL;

CALL sp_place_order(1, 1, 1, 1, 50000.00, @order_no);

SELECT @order_no AS generated_order_number;

SELECT *
FROM inventory
WHERE product_id = 1
AND warehouse_id = 1;

SELECT *
FROM orders
WHERE order_id = @order_no;

SELECT *
FROM order_items
WHERE order_id = @order_no;

DROP FUNCTION IF EXISTS fn_order_total_with_tax;

DELIMITER //

CREATE FUNCTION fn_order_total_with_tax(
    p_order_id INT
)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);

    SELECT COALESCE(SUM(quantity * unit_price), 0)
    INTO v_total
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN ROUND(v_total * 1.18, 2);
END //

DELIMITER ;

SELECT
    order_id,
    fn_order_total_with_tax(order_id) AS total_with_tax
FROM orders;

CREATE TABLE IF NOT EXISTS order_followups (
    followup_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL UNIQUE,
    followup_date DATE NOT NULL,
    followup_note VARCHAR(255),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

DROP PROCEDURE IF EXISTS sp_pending_order_cursor;

DELIMITER //

CREATE PROCEDURE sp_pending_order_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_order_id INT;

    DECLARE order_cursor CURSOR FOR
        SELECT o.order_id
        FROM orders o
        WHERE o.order_date < CURDATE() - INTERVAL 3 DAY
        AND NOT EXISTS (
            SELECT 1
            FROM payments p
            WHERE p.order_id = o.order_id
        );

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN order_cursor;

    read_loop: LOOP
        FETCH order_cursor INTO v_order_id;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT IGNORE INTO order_followups(
            order_id,
            followup_date,
            followup_note
        )
        VALUES(
            v_order_id,
            CURDATE(),
            'Follow up required: order pending for more than 3 days'
        );
    END LOOP;

    CLOSE order_cursor;
END //

DELIMITER ;

CALL sp_pending_order_cursor();

SELECT * FROM order_followups;

INSERT IGNORE INTO order_followups(
    order_id,
    followup_date,
    followup_note
)
SELECT
    o.order_id,
    CURDATE(),
    'Follow up required: order pending for more than 3 days'
FROM orders o
WHERE o.order_date < CURDATE() - INTERVAL 3 DAY
AND NOT EXISTS (
    SELECT 1
    FROM payments p
    WHERE p.order_id = o.order_id
);

SELECT * FROM order_followups;

DROP PROCEDURE IF EXISTS sp_check_stock;

DELIMITER //

CREATE PROCEDURE sp_check_stock(
    IN p_product_id INT,
    IN p_warehouse_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_stock = NULL;

    SELECT quantity INTO v_stock
    FROM inventory
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;

    IF v_stock IS NULL OR p_quantity <= 0 OR v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Business Error: Stock unavailable';
    ELSE
        SELECT 'Stock available' AS message;
    END IF;
END //

DELIMITER ;

CALL sp_check_stock(1, 1, 1);

SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;
SELECT * FROM order_followups;