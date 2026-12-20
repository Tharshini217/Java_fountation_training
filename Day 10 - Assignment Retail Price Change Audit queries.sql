USE retail_inventory;

DROP TABLE IF EXISTS price_audit;
DROP TABLE IF EXISTS product_price;

CREATE TABLE product_price (
    product_price_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL
) ENGINE = InnoDB;

INSERT INTO product_price
(product_name, cost_price, selling_price)
VALUES
('Laptop', 40000.00, 50000.00),
('Mouse', 200.00, 500.00),
('Keyboard', 500.00, 1000.00),
('Monitor', 5000.00, 8000.00),
('Printer', 6000.00, 9000.00);

CREATE TABLE price_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    product_price_id INT NOT NULL,
    product_name VARCHAR(100),
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_by VARCHAR(288),
    changed_at DATETIME(6)
) ENGINE = InnoDB;

DELIMITER //

CREATE TRIGGER trg_before_price_update
BEFORE UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF NEW.selling_price < NEW.cost_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Business Error: Selling price cannot be below cost price';
    END IF;
END //

CREATE TRIGGER trg_after_price_update
AFTER UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF NOT (OLD.selling_price <=> NEW.selling_price) THEN
        INSERT INTO price_audit (
            product_price_id,
            product_name,
            old_price,
            new_price,
            changed_by,
            changed_at
        )
        VALUES (
            OLD.product_price_id,
            NEW.product_name,
            OLD.selling_price,
            NEW.selling_price,
            USER(),
            NOW(6)
        );
    END IF;
END //

DELIMITER ;

SELECT * FROM product_price;

UPDATE product_price
SET selling_price = 52000.00
WHERE product_price_id = 1;

SELECT * FROM price_audit;

UPDATE product_price
SET selling_price = selling_price + 50
WHERE product_price_id IN (2, 3, 4);

SELECT * FROM price_audit;

SELECT * FROM product_price;

SELECT
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING,
    ACTION_STATEMENT
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'retail_inventory';

SELECT * FROM product_price
WHERE product_price_id = 1;

SELECT * FROM price_audit
WHERE product_price_id = 1;