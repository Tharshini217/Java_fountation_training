-- Task 1
CREATE DATABASE IF NOT EXISTS retail_inventory;
USE retail_inventory;

DROP TABLE IF EXISTS original_inventory;
CREATE TABLE original_inventory (
    sku VARCHAR(20),
    product_name VARCHAR(100),
    category VARCHAR(100),
    supplier_name VARCHAR(100),
    supplier_phone VARCHAR(15),
    warehouse VARCHAR(100),
    quantity INT,
    reorder_level INT
);

INSERT INTO original_inventory
VALUES
('P101','Laptop','Electronics','ABC Suppliers','9876543210','Chennai',50,10),
('P102','Mouse','Accessories','XYZ Suppliers','9876543211','Madurai',100,20),
('P103','Keyboard','Accessories','ABC Suppliers','9876543210','Chennai',75,15),
('P104','Monitor','Electronics','ABC Suppliers','9876543210','Madurai',30,5);

SELECT * FROM original_inventory;

-- TASK 2

DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS warehouses;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100) NOT NULL,
    supplier_phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE warehouses (
    warehouse_id INT PRIMARY KEY AUTO_INCREMENT,
    warehouse_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    sku VARCHAR(20) NOT NULL UNIQUE,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    discontinued BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_product_category
    FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_product_supplier
    FOREIGN KEY (supplier_id)
    REFERENCES suppliers(supplier_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;


CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,

    CONSTRAINT uq_product_warehouse
    UNIQUE (product_id, warehouse_id),

    CONSTRAINT chk_quantity
    CHECK (quantity >= 0),

    CONSTRAINT chk_reorder
    CHECK (reorder_level >= 0),

    CONSTRAINT fk_inventory_product
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_inventory_warehouse
    FOREIGN KEY (warehouse_id)
    REFERENCES warehouses(warehouse_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

SHOW TABLES;

SHOW CREATE TABLE categories;
SHOW CREATE TABLE suppliers;
SHOW CREATE TABLE warehouses;
SHOW CREATE TABLE products;
SHOW CREATE TABLE inventory;

SELECT TABLE_NAME, ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retail_inventory';

-- Task 3

INSERT INTO categories (category_name)
VALUES
('Electronics'),
('Accessories'),
('Furniture'),
('Clothing'),
('Groceries'),
('Stationery'),
('Sports'),
('Home Appliances'),
('Toys'),
('Books');


INSERT INTO suppliers (supplier_name, supplier_phone)
VALUES
('ABC Suppliers', '9876543210'),
('XYZ Suppliers', '9876543211'),
('Global Traders', '9876543212'),
('Prime Distributors', '9876543213'),
('Smart Supplies', '9876543214'),
('Tech World', '9876543215'),
('City Wholesale', '9876543216'),
('Modern Suppliers', '9876543217'),
('Best Products', '9876543218'),
('National Traders', '9876543219');


INSERT INTO warehouses (warehouse_name)
VALUES
('Chennai Warehouse'),
('Madurai Warehouse'),
('Coimbatore Warehouse'),
('Trichy Warehouse'),
('Salem Warehouse'),
('Erode Warehouse'),
('Tirunelveli Warehouse'),
('Vellore Warehouse'),
('Thanjavur Warehouse'),
('Dindigul Warehouse');

INSERT INTO products
(sku, product_name, category_id, supplier_id)
VALUES
('P101', 'Laptop', 1, 1),
('P102', 'Mouse', 2, 2),
('P103', 'Keyboard', 2, 1),
('P104', 'Office Chair', 3, 3),
('P105', 'T Shirt', 4, 4),
('P106', 'Rice Bag', 5, 5),
('P107', 'Notebook', 6, 6),
('P108', 'Football', 7, 7),
('P109', 'Mixer Grinder', 8, 8),
('P110', 'Toy Car', 9, 9);

INSERT INTO inventory
(product_id, warehouse_id, quantity, reorder_level)
VALUES
(1, 1, 50, 10),
(2, 2, 100, 20),
(3, 3, 75, 15),
(4, 4, 30, 5),
(5, 5, 60, 10),
(6, 6, 90, 20),
(7, 7, 120, 25),
(8, 8, 40, 10),
(9, 9, 25, 5),
(10, 10, 80, 15);

SELECT * FROM categories;
SELECT * FROM suppliers;
SELECT * FROM warehouses;
SELECT * FROM products;
SELECT * FROM inventory;

SELECT COUNT(*) AS total_categories FROM categories;
SELECT COUNT(*) AS total_suppliers FROM suppliers;
SELECT COUNT(*) AS total_warehouses FROM warehouses;
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(*) AS total_inventory FROM inventory;

-- TASK 4

SELECT *
FROM suppliers
WHERE supplier_id = 1;


UPDATE suppliers
SET supplier_phone = '9998887770'
WHERE supplier_id = 1;

SELECT *
FROM suppliers
WHERE supplier_id = 1;

SELECT *
FROM products
WHERE sku = 'P110';

UPDATE products
SET discontinued = TRUE
WHERE sku = 'P110';

SELECT *
FROM products
WHERE sku = 'P110';

SELECT *
FROM inventory
WHERE product_id = 10;

DELETE FROM inventory
WHERE product_id = 10;

DELETE FROM products
WHERE sku = 'P110'
AND discontinued = TRUE;

SELECT *
FROM products
WHERE sku = 'P110';

SELECT *
FROM inventory
WHERE product_id = 10;

-- TASK 5

SHOW DATABASES;
USE information_schema;
SHOW TABLES;
SELECT
    TABLE_NAME,
    ENGINE,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retail_inventory';
USE mysql;
SHOW TABLES;
USE performance_schema;
SHOW TABLES;
USE sys;
SHOW TABLES;
USE retail_inventory;

SELECT 'categories' AS table_name, COUNT(*) AS total_rows
FROM categories

UNION ALL

SELECT 'suppliers', COUNT(*)
FROM suppliers

UNION ALL

SELECT 'warehouses', COUNT(*)
FROM warehouses

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'inventory', COUNT(*)
FROM inventory;


