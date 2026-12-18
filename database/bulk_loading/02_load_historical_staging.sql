-- =====================================================
-- CommerceIQ - Day 3
-- Bulk Loading: Historical Data into Staging
-- Expected records: 94230
-- Prerequisite: Master data successfully loaded
-- Run only against empty historical staging tables
-- =====================================================

USE commerceiq_staging;

START TRANSACTION;

-- 1. Orders
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, address_id, request_id,
 order_date, status, total_amount);


-- 2. Order Items
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_item_id, order_id, variant_id, warehouse_id,
 quantity, unit_price, discount_amount);


-- 3. Payments
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/payments.csv'
INTO TABLE payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(payment_id, order_id, transaction_reference,
 payment_method, payment_type, amount, status, payment_date);


-- 4. Shipments
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/shipments.csv'
INTO TABLE shipments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(shipment_id, order_id, warehouse_id, tracking_number,
 courier_name, shipment_date, delivery_date, status);


-- 5. Returns
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/returns.csv'
INTO TABLE `returns`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(return_id, order_item_id, quantity, reason,
 item_condition, refund_amount, return_date, status);


-- 6. Inventory
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/inventory.csv'
INTO TABLE inventory
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(warehouse_id, variant_id, on_hand,
 reserved, safety_stock, updated_at);


-- 7. Purchase Orders
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/purchase_orders.csv'
INTO TABLE purchase_orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(purchase_order_id, supplier_id, warehouse_id,
 order_date, expected_delivery_date, status, total_amount);


-- 8. Purchase Order Items
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/purchase_order_items.csv'
INTO TABLE purchase_order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(purchase_order_item_id, purchase_order_id, variant_id,
 ordered_quantity, received_quantity, unit_cost);


-- 9. Inventory Movements
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/inventory_movements.csv'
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


-- =====================================================
-- Record Count Validation
-- =====================================================

WITH validation_counts AS (
    SELECT 'orders' AS table_name,
           COUNT(*) AS actual_count,
           6000 AS expected_count
    FROM orders

    UNION ALL
    SELECT 'order_items', COUNT(*), 18000
    FROM order_items

    UNION ALL
    SELECT 'payments', COUNT(*), 6000
    FROM payments

    UNION ALL
    SELECT 'shipments', COUNT(*), 5400
    FROM shipments

    UNION ALL
    SELECT 'returns', COUNT(*), 600
    FROM `returns`

    UNION ALL
    SELECT 'inventory', COUNT(*), 2000
    FROM inventory

    UNION ALL
    SELECT 'inventory_movements', COUNT(*), 53830
    FROM inventory_movements

    UNION ALL
    SELECT 'purchase_orders', COUNT(*), 400
    FROM purchase_orders

    UNION ALL
    SELECT 'purchase_order_items', COUNT(*), 2000
    FROM purchase_order_items
)
SELECT
    table_name,
    expected_count,
    actual_count,
    CASE
        WHEN actual_count = expected_count THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM validation_counts;


-- Total historical records

SELECT
    (SELECT COUNT(*) FROM orders) +
    (SELECT COUNT(*) FROM order_items) +
    (SELECT COUNT(*) FROM payments) +
    (SELECT COUNT(*) FROM shipments) +
    (SELECT COUNT(*) FROM `returns`) +
    (SELECT COUNT(*) FROM inventory) +
    (SELECT COUNT(*) FROM inventory_movements) +
    (SELECT COUNT(*) FROM purchase_orders) +
    (SELECT COUNT(*) FROM purchase_order_items)
    AS total_historical_records;


-- Transaction control
-- Execute COMMIT manually in the same session only when
-- all nine validations pass and no load errors occurred.
-- Otherwise execute ROLLBACK.

-- COMMIT;
-- ROLLBACK;
