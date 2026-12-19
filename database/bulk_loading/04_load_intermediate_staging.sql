-- CommerceIQ Day 4 | 1M isolated staging only | MySQL 8.0.45
-- Run via mysql --batch --skip-reconnect with redirected stdin, NEVER --force or SOURCE.
-- A failed statement must stop the client. Disconnect rolls back uncommitted InnoDB rows.
-- Schema and empty table DDL persist. No concurrent writes or concurrent loader runs.
-- LIKE copies column/index definitions, not foreign keys. Validate relationships separately.
CREATE DATABASE IF NOT EXISTS commerceiq_staging_1m CHARACTER SET utf8mb4;
USE commerceiq_staging_1m;
SET SESSION foreign_key_checks = 1;
SET SESSION unique_checks = 1;
CREATE TABLE IF NOT EXISTS `customers` LIKE commerceiq_staging.`customers`;
CREATE TABLE IF NOT EXISTS `customer_addresses` LIKE commerceiq_staging.`customer_addresses`;
CREATE TABLE IF NOT EXISTS `categories` LIKE commerceiq_staging.`categories`;
CREATE TABLE IF NOT EXISTS `brands` LIKE commerceiq_staging.`brands`;
CREATE TABLE IF NOT EXISTS `products` LIKE commerceiq_staging.`products`;
CREATE TABLE IF NOT EXISTS `product_variants` LIKE commerceiq_staging.`product_variants`;
CREATE TABLE IF NOT EXISTS `suppliers` LIKE commerceiq_staging.`suppliers`;
CREATE TABLE IF NOT EXISTS `warehouses` LIKE commerceiq_staging.`warehouses`;
CREATE TABLE IF NOT EXISTS `supplier_products` LIKE commerceiq_staging.`supplier_products`;
CREATE TABLE IF NOT EXISTS `orders` LIKE commerceiq_staging.`orders`;
CREATE TABLE IF NOT EXISTS `order_items` LIKE commerceiq_staging.`order_items`;
CREATE TABLE IF NOT EXISTS `payments` LIKE commerceiq_staging.`payments`;
CREATE TABLE IF NOT EXISTS `shipments` LIKE commerceiq_staging.`shipments`;
CREATE TABLE IF NOT EXISTS `returns` LIKE commerceiq_staging.`returns`;
CREATE TABLE IF NOT EXISTS `inventory` LIKE commerceiq_staging.`inventory`;
CREATE TABLE IF NOT EXISTS `purchase_orders` LIKE commerceiq_staging.`purchase_orders`;
CREATE TABLE IF NOT EXISTS `purchase_order_items` LIKE commerceiq_staging.`purchase_order_items`;
CREATE TABLE IF NOT EXISTS `inventory_movements` LIKE commerceiq_staging.`inventory_movements`;

-- Abort on unexpected engines or any pre-existing rows. Never clear a previous run.
CREATE TEMPORARY TABLE load_guard (
    phase VARCHAR(40) PRIMARY KEY,
    ok_flag INT NOT NULL CHECK (ok_flag = 1)
) ENGINE=InnoDB;
CREATE TEMPORARY TABLE load_checks (
    tbl VARCHAR(64) PRIMARY KEY,
    expected_rows BIGINT NOT NULL,
    loaded_rows BIGINT NOT NULL,
    conditions_found INT NOT NULL,
    CHECK (loaded_rows = expected_rows AND conditions_found = 0)
) ENGINE=InnoDB;

INSERT INTO load_guard
SELECT 'engine', COUNT(*) = 18 AND SUM(ENGINE = 'InnoDB') = 18
FROM information_schema.tables WHERE table_schema = 'commerceiq_staging_1m';

START TRANSACTION;
INSERT INTO load_guard SELECT 'empty staging', SUM(actual_rows) = 0 FROM (
SELECT 'customers' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `customers`
UNION ALL
SELECT 'customer_addresses' AS tbl, 30000 AS expected_rows, COUNT(*) AS actual_rows FROM `customer_addresses`
UNION ALL
SELECT 'categories' AS tbl, 50 AS expected_rows, COUNT(*) AS actual_rows FROM `categories`
UNION ALL
SELECT 'brands' AS tbl, 100 AS expected_rows, COUNT(*) AS actual_rows FROM `brands`
UNION ALL
SELECT 'products' AS tbl, 1000 AS expected_rows, COUNT(*) AS actual_rows FROM `products`
UNION ALL
SELECT 'product_variants' AS tbl, 2000 AS expected_rows, COUNT(*) AS actual_rows FROM `product_variants`
UNION ALL
SELECT 'suppliers' AS tbl, 100 AS expected_rows, COUNT(*) AS actual_rows FROM `suppliers`
UNION ALL
SELECT 'warehouses' AS tbl, 10 AS expected_rows, COUNT(*) AS actual_rows FROM `warehouses`
UNION ALL
SELECT 'supplier_products' AS tbl, 3000 AS expected_rows, COUNT(*) AS actual_rows FROM `supplier_products`
UNION ALL
SELECT 'orders' AS tbl, 60000 AS expected_rows, COUNT(*) AS actual_rows FROM `orders`
UNION ALL
SELECT 'order_items' AS tbl, 180000 AS expected_rows, COUNT(*) AS actual_rows FROM `order_items`
UNION ALL
SELECT 'payments' AS tbl, 60000 AS expected_rows, COUNT(*) AS actual_rows FROM `payments`
UNION ALL
SELECT 'shipments' AS tbl, 54000 AS expected_rows, COUNT(*) AS actual_rows FROM `shipments`
UNION ALL
SELECT 'returns' AS tbl, 6000 AS expected_rows, COUNT(*) AS actual_rows FROM `returns`
UNION ALL
SELECT 'inventory' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory`
UNION ALL
SELECT 'purchase_orders' AS tbl, 4000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_orders`
UNION ALL
SELECT 'purchase_order_items' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_order_items`
UNION ALL
SELECT 'inventory_movements' AS tbl, 539740 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory_movements`
) baseline;
SET @started = NOW(6);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, full_name, email, phone, created_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('customers', 20000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/customer_addresses.csv'
INTO TABLE customer_addresses
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(address_id, customer_id, address_type, address_line,
 city, state, postal_code, country, is_default);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('customer_addresses', 30000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/categories.csv'
INTO TABLE categories
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(category_id, category_name, description, created_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('categories', 50, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/brands.csv'
INTO TABLE brands
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(brand_id, brand_name, description, created_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('brands', 100, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, category_id, brand_id, product_name,
 description, is_active, created_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('products', 1000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/product_variants.csv'
INTO TABLE product_variants
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(variant_id, product_id, sku, size, color,
 cost_price, selling_price, is_active);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('product_variants', 2000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/suppliers.csv'
INTO TABLE suppliers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(supplier_id, supplier_name, email, phone,
 city, state, created_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('suppliers', 100, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/warehouses.csv'
INTO TABLE warehouses
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(warehouse_id, warehouse_name, address_line,
 city, state, postal_code, is_active);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('warehouses', 10, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/supplier_products.csv'
INTO TABLE supplier_products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(supplier_id, variant_id, supply_price,
 lead_time_days, minimum_order_quantity);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('supplier_products', 3000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, address_id, request_id,
 order_date, status, total_amount);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('orders', 60000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_item_id, order_id, variant_id, warehouse_id,
 quantity, unit_price, discount_amount);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('order_items', 180000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/payments.csv'
INTO TABLE payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(payment_id, order_id, transaction_reference,
 payment_method, payment_type, amount, status, payment_date);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('payments', 60000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/shipments.csv'
INTO TABLE shipments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(shipment_id, order_id, warehouse_id, tracking_number,
 courier_name, shipment_date, delivery_date, status);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('shipments', 54000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/returns.csv'
INTO TABLE `returns`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(return_id, order_item_id, quantity, reason,
 item_condition, refund_amount, return_date, status);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('returns', 6000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/inventory.csv'
INTO TABLE inventory
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(warehouse_id, variant_id, on_hand,
 reserved, safety_stock, updated_at);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('inventory', 20000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/purchase_orders.csv'
INTO TABLE purchase_orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(purchase_order_id, supplier_id, warehouse_id,
 order_date, expected_delivery_date, status, total_amount);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('purchase_orders', 4000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/purchase_order_items.csv'
INTO TABLE purchase_order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(purchase_order_item_id, purchase_order_id, variant_id,
 ordered_quantity, received_quantity, unit_cost);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('purchase_order_items', 20000, @loaded, @conditions);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_intermediate/inventory_movements.csv'
INTO TABLE inventory_movements
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(movement_id, warehouse_id, variant_id, movement_type,
 quantity_change, reserved_change, reference_type,
 reference_id, movement_date);
GET DIAGNOSTICS @conditions = NUMBER, @loaded = ROW_COUNT;
INSERT INTO load_checks VALUES ('inventory_movements', 539740, @loaded, @conditions);

-- Scan stored rows again independently before committing.
INSERT INTO load_guard
SELECT 'exact count per table', COUNT(*) = 18 AND SUM(actual_rows) = 1000000
    AND SUM(actual_rows <> expected_rows) = 0
FROM (
SELECT 'customers' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `customers`
UNION ALL
SELECT 'customer_addresses' AS tbl, 30000 AS expected_rows, COUNT(*) AS actual_rows FROM `customer_addresses`
UNION ALL
SELECT 'categories' AS tbl, 50 AS expected_rows, COUNT(*) AS actual_rows FROM `categories`
UNION ALL
SELECT 'brands' AS tbl, 100 AS expected_rows, COUNT(*) AS actual_rows FROM `brands`
UNION ALL
SELECT 'products' AS tbl, 1000 AS expected_rows, COUNT(*) AS actual_rows FROM `products`
UNION ALL
SELECT 'product_variants' AS tbl, 2000 AS expected_rows, COUNT(*) AS actual_rows FROM `product_variants`
UNION ALL
SELECT 'suppliers' AS tbl, 100 AS expected_rows, COUNT(*) AS actual_rows FROM `suppliers`
UNION ALL
SELECT 'warehouses' AS tbl, 10 AS expected_rows, COUNT(*) AS actual_rows FROM `warehouses`
UNION ALL
SELECT 'supplier_products' AS tbl, 3000 AS expected_rows, COUNT(*) AS actual_rows FROM `supplier_products`
UNION ALL
SELECT 'orders' AS tbl, 60000 AS expected_rows, COUNT(*) AS actual_rows FROM `orders`
UNION ALL
SELECT 'order_items' AS tbl, 180000 AS expected_rows, COUNT(*) AS actual_rows FROM `order_items`
UNION ALL
SELECT 'payments' AS tbl, 60000 AS expected_rows, COUNT(*) AS actual_rows FROM `payments`
UNION ALL
SELECT 'shipments' AS tbl, 54000 AS expected_rows, COUNT(*) AS actual_rows FROM `shipments`
UNION ALL
SELECT 'returns' AS tbl, 6000 AS expected_rows, COUNT(*) AS actual_rows FROM `returns`
UNION ALL
SELECT 'inventory' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory`
UNION ALL
SELECT 'purchase_orders' AS tbl, 4000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_orders`
UNION ALL
SELECT 'purchase_order_items' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_order_items`
UNION ALL
SELECT 'inventory_movements' AS tbl, 539740 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory_movements`
) verified;
INSERT INTO load_guard
SELECT 'all imports clean', COUNT(*) = 18 AND SUM(loaded_rows) = 1000000
    AND SUM(conditions_found) = 0 FROM load_checks;
COMMIT;

SELECT * FROM load_checks ORDER BY tbl;
SELECT DATABASE() AS staging_schema, COUNT(*) AS tables_loaded,
       SUM(loaded_rows) AS total_rows, SUM(conditions_found) AS import_conditions,
       TIMESTAMPDIFF(MICROSECOND, @started, NOW(6)) / 1000000 AS elapsed_seconds,
       'COMMITTED' AS load_status
FROM load_checks;
