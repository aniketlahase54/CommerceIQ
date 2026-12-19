-- CommerceIQ Day 4 | Full pre-transfer validation | MySQL 8
-- Dedicated session. Uses core definitions only, never compares to the 1M core rows.
-- Expected outputs: 18 counts, 18 PK checks, 22 relationships, 84 fields, 9 unique keys, 6 event types.
-- Stop on any error, REVIEW, or incomplete coverage.
USE commerceiq_staging_full;
START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
-- 1. Independent counts after the bulk load committed.
WITH counts AS (
SELECT 'customers' AS tbl, 100000 AS expected_rows, COUNT(*) AS actual_rows FROM `customers`
UNION ALL
SELECT 'customer_addresses' AS tbl, 150000 AS expected_rows, COUNT(*) AS actual_rows FROM `customer_addresses`
UNION ALL
SELECT 'categories' AS tbl, 50 AS expected_rows, COUNT(*) AS actual_rows FROM `categories`
UNION ALL
SELECT 'brands' AS tbl, 100 AS expected_rows, COUNT(*) AS actual_rows FROM `brands`
UNION ALL
SELECT 'products' AS tbl, 5000 AS expected_rows, COUNT(*) AS actual_rows FROM `products`
UNION ALL
SELECT 'product_variants' AS tbl, 10000 AS expected_rows, COUNT(*) AS actual_rows FROM `product_variants`
UNION ALL
SELECT 'suppliers' AS tbl, 500 AS expected_rows, COUNT(*) AS actual_rows FROM `suppliers`
UNION ALL
SELECT 'warehouses' AS tbl, 10 AS expected_rows, COUNT(*) AS actual_rows FROM `warehouses`
UNION ALL
SELECT 'supplier_products' AS tbl, 15000 AS expected_rows, COUNT(*) AS actual_rows FROM `supplier_products`
UNION ALL
SELECT 'orders' AS tbl, 500000 AS expected_rows, COUNT(*) AS actual_rows FROM `orders`
UNION ALL
SELECT 'order_items' AS tbl, 1500000 AS expected_rows, COUNT(*) AS actual_rows FROM `order_items`
UNION ALL
SELECT 'payments' AS tbl, 500000 AS expected_rows, COUNT(*) AS actual_rows FROM `payments`
UNION ALL
SELECT 'shipments' AS tbl, 450000 AS expected_rows, COUNT(*) AS actual_rows FROM `shipments`
UNION ALL
SELECT 'returns' AS tbl, 50000 AS expected_rows, COUNT(*) AS actual_rows FROM `returns`
UNION ALL
SELECT 'inventory' AS tbl, 100000 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory`
UNION ALL
SELECT 'purchase_orders' AS tbl, 20000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_orders`
UNION ALL
SELECT 'purchase_order_items' AS tbl, 100000 AS expected_rows, COUNT(*) AS actual_rows FROM `purchase_order_items`
UNION ALL
SELECT 'inventory_movements' AS tbl, 2000000 AS expected_rows, COUNT(*) AS actual_rows FROM `inventory_movements`
)
SELECT *, SUM(actual_rows) OVER () AS total_rows,
       IF(expected_rows = actual_rows, 'PASS', 'REVIEW') AS result
FROM counts ORDER BY tbl;

-- 2. Staging PK issues = NULL keys plus duplicate surplus. An empty table needs review.
WITH checks_by_rule AS (
    SELECT 'brands' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `brand_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `brand_id`) AS issues
    FROM commerceiq_staging_full.`brands`
    UNION ALL
    SELECT 'categories' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `category_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `category_id`) AS issues
    FROM commerceiq_staging_full.`categories`
    UNION ALL
    SELECT 'customer_addresses' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `address_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `address_id`) AS issues
    FROM commerceiq_staging_full.`customer_addresses`
    UNION ALL
    SELECT 'customers' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `customer_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `customer_id`) AS issues
    FROM commerceiq_staging_full.`customers`
    UNION ALL
    SELECT 'inventory' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `warehouse_id` IS NULL OR `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `warehouse_id`, `variant_id`) AS issues
    FROM commerceiq_staging_full.`inventory`
    UNION ALL
    SELECT 'inventory_movements' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `movement_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `movement_id`) AS issues
    FROM commerceiq_staging_full.`inventory_movements`
    UNION ALL
    SELECT 'order_items' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `order_item_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `order_item_id`) AS issues
    FROM commerceiq_staging_full.`order_items`
    UNION ALL
    SELECT 'orders' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `order_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `order_id`) AS issues
    FROM commerceiq_staging_full.`orders`
    UNION ALL
    SELECT 'payments' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `payment_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `payment_id`) AS issues
    FROM commerceiq_staging_full.`payments`
    UNION ALL
    SELECT 'product_variants' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `variant_id`) AS issues
    FROM commerceiq_staging_full.`product_variants`
    UNION ALL
    SELECT 'products' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `product_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `product_id`) AS issues
    FROM commerceiq_staging_full.`products`
    UNION ALL
    SELECT 'purchase_order_items' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `purchase_order_item_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `purchase_order_item_id`) AS issues
    FROM commerceiq_staging_full.`purchase_order_items`
    UNION ALL
    SELECT 'purchase_orders' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `purchase_order_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `purchase_order_id`) AS issues
    FROM commerceiq_staging_full.`purchase_orders`
    UNION ALL
    SELECT 'returns' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `return_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `return_id`) AS issues
    FROM commerceiq_staging_full.`returns`
    UNION ALL
    SELECT 'shipments' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `shipment_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `shipment_id`) AS issues
    FROM commerceiq_staging_full.`shipments`
    UNION ALL
    SELECT 'supplier_products' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `supplier_id` IS NULL OR `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `supplier_id`, `variant_id`) AS issues
    FROM commerceiq_staging_full.`supplier_products`
    UNION ALL
    SELECT 'suppliers' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `supplier_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `supplier_id`) AS issues
    FROM commerceiq_staging_full.`suppliers`
    UNION ALL
    SELECT 'warehouses' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `warehouse_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `warehouse_id`) AS issues
    FROM commerceiq_staging_full.`warehouses`
)
SELECT *, CASE WHEN row_total > 0 AND issues = 0 THEN 'PASS' ELSE 'REVIEW' END AS result
FROM checks_by_rule ORDER BY issues DESC, rule_name;

-- 3. Orphan rows in staging. Composite relationships are checked as a pair.
WITH checks_by_rule AS (
    SELECT 'customer_addresses -> customers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`customer_addresses` x LEFT JOIN commerceiq_staging_full.`customers` y ON x.`customer_id` = y.`customer_id`
    WHERE x.`customer_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'inventory -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`inventory` x LEFT JOIN commerceiq_staging_full.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'inventory -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`inventory` x LEFT JOIN commerceiq_staging_full.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'inventory_movements -> inventory' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`inventory_movements` x LEFT JOIN commerceiq_staging_full.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id`
    WHERE x.`warehouse_id` IS NOT NULL AND x.`variant_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'order_items -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`order_items` x LEFT JOIN commerceiq_staging_full.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'order_items -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`order_items` x LEFT JOIN commerceiq_staging_full.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'order_items -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`order_items` x LEFT JOIN commerceiq_staging_full.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'orders -> customers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`orders` x LEFT JOIN commerceiq_staging_full.`customers` y ON x.`customer_id` = y.`customer_id`
    WHERE x.`customer_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'orders -> customer_addresses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`orders` x LEFT JOIN commerceiq_staging_full.`customer_addresses` y ON x.`customer_id` = y.`customer_id` AND x.`address_id` = y.`address_id`
    WHERE x.`customer_id` IS NOT NULL AND x.`address_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'payments -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`payments` x LEFT JOIN commerceiq_staging_full.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'product_variants -> products' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`product_variants` x LEFT JOIN commerceiq_staging_full.`products` y ON x.`product_id` = y.`product_id`
    WHERE x.`product_id` IS NOT NULL AND y.`product_id` IS NULL
    UNION ALL
    SELECT 'products -> brands' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`products` x LEFT JOIN commerceiq_staging_full.`brands` y ON x.`brand_id` = y.`brand_id`
    WHERE x.`brand_id` IS NOT NULL AND y.`brand_id` IS NULL
    UNION ALL
    SELECT 'products -> categories' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`products` x LEFT JOIN commerceiq_staging_full.`categories` y ON x.`category_id` = y.`category_id`
    WHERE x.`category_id` IS NOT NULL AND y.`category_id` IS NULL
    UNION ALL
    SELECT 'purchase_order_items -> purchase_orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`purchase_order_items` x LEFT JOIN commerceiq_staging_full.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id`
    WHERE x.`purchase_order_id` IS NOT NULL AND y.`purchase_order_id` IS NULL
    UNION ALL
    SELECT 'purchase_order_items -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`purchase_order_items` x LEFT JOIN commerceiq_staging_full.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'purchase_orders -> suppliers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`purchase_orders` x LEFT JOIN commerceiq_staging_full.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
    WHERE x.`supplier_id` IS NOT NULL AND y.`supplier_id` IS NULL
    UNION ALL
    SELECT 'purchase_orders -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`purchase_orders` x LEFT JOIN commerceiq_staging_full.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'returns -> order_items' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`returns` x LEFT JOIN commerceiq_staging_full.`order_items` y ON x.`order_item_id` = y.`order_item_id`
    WHERE x.`order_item_id` IS NOT NULL AND y.`order_item_id` IS NULL
    UNION ALL
    SELECT 'shipments -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`shipments` x LEFT JOIN commerceiq_staging_full.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'shipments -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`shipments` x LEFT JOIN commerceiq_staging_full.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'supplier_products -> suppliers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`supplier_products` x LEFT JOIN commerceiq_staging_full.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
    WHERE x.`supplier_id` IS NOT NULL AND y.`supplier_id` IS NULL
    UNION ALL
    SELECT 'supplier_products -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging_full.`supplier_products` x LEFT JOIN commerceiq_staging_full.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
)
SELECT *, CASE WHEN issues = 0 THEN 'PASS' ELSE 'REVIEW' END AS result
FROM checks_by_rule ORDER BY issues DESC, rule_name;

-- 4. Report NULLs in required fields using the live production definitions.
-- 5. Check business keys from production UNIQUE constraints, including compound keys.
-- Only metadata supplies identifiers. No application data is interpolated.
SET @old_limit = @@SESSION.group_concat_max_len;
SET SESSION group_concat_max_len = 1048576;

SELECT GROUP_CONCAT(CONCAT(
    'SELECT ''', c.TABLE_NAME, '.', c.COLUMN_NAME, ''' AS required_field, COUNT(*) AS null_rows FROM commerceiq_staging_full.`',
    c.TABLE_NAME, '` WHERE `', c.COLUMN_NAME, '` IS NULL')
    ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION SEPARATOR ' UNION ALL ')
INTO @null_sql
FROM information_schema.COLUMNS c
JOIN information_schema.TABLES t ON t.TABLE_SCHEMA = 'commerceiq_staging_full'
 AND t.TABLE_NAME = c.TABLE_NAME
WHERE c.TABLE_SCHEMA = 'commerceiq' AND c.IS_NULLABLE = 'NO'
 AND c.TABLE_NAME REGEXP '^[a-zA-Z0-9_]+$' AND c.COLUMN_NAME REGEXP '^[a-zA-Z0-9_]+$';

SET @null_sql = CONCAT('SELECT COUNT(*) AS fields_checked, SUM(null_rows) AS null_cells, GROUP_CONCAT(IF(null_rows > 0, required_field, NULL)) AS affected_fields, CASE WHEN SUM(null_rows) = 0 THEN ''PASS'' ELSE ''REVIEW'' END AS result FROM (', @null_sql, ') n');
PREPARE check_required FROM @null_sql;
EXECUTE check_required;
DEALLOCATE PREPARE check_required;

SELECT GROUP_CONCAT(CONCAT(
    'SELECT ''', tbl, '.', idx, ''' AS business_key, COUNT(*) AS duplicate_groups FROM (SELECT 1 AS marker FROM commerceiq_staging_full.`',
    tbl, '` WHERE ', present_cols, ' GROUP BY ', key_cols, ' HAVING COUNT(*) > 1) g')
    ORDER BY tbl, idx SEPARATOR ' UNION ALL ')
INTO @unique_sql
FROM (
    SELECT k.TABLE_NAME AS tbl, k.CONSTRAINT_NAME AS idx,
           GROUP_CONCAT(CONCAT('`', k.COLUMN_NAME, '`') ORDER BY k.ORDINAL_POSITION) AS key_cols,
           GROUP_CONCAT(CONCAT('`', k.COLUMN_NAME, '` IS NOT NULL') ORDER BY k.ORDINAL_POSITION SEPARATOR ' AND ') AS present_cols
    FROM information_schema.KEY_COLUMN_USAGE k
    JOIN information_schema.TABLE_CONSTRAINTS tc ON tc.TABLE_SCHEMA = k.TABLE_SCHEMA
      AND tc.TABLE_NAME = k.TABLE_NAME AND tc.CONSTRAINT_NAME = k.CONSTRAINT_NAME
    JOIN information_schema.TABLES st ON st.TABLE_SCHEMA = 'commerceiq_staging_full' AND st.TABLE_NAME = k.TABLE_NAME
    WHERE k.TABLE_SCHEMA = 'commerceiq' AND tc.CONSTRAINT_TYPE = 'UNIQUE'
    GROUP BY k.TABLE_NAME, k.CONSTRAINT_NAME
    HAVING MIN(k.COLUMN_NAME REGEXP '^[a-zA-Z0-9_]+$') = 1
       AND tbl REGEXP '^[a-zA-Z0-9_]+$' AND idx REGEXP '^[a-zA-Z0-9_]+$'
) keys_to_check;

SET @unique_sql = CONCAT('SELECT *, CASE WHEN duplicate_groups = 0 THEN ''PASS'' ELSE ''REVIEW'' END AS result FROM (', @unique_sql, ') u ORDER BY duplicate_groups DESC, business_key');
PREPARE check_unique FROM @unique_sql;
EXECUTE check_unique;
DEALLOCATE PREPARE check_unique;
SET SESSION group_concat_max_len = @old_limit;

-- 6. Expected event counts for the full generator. The 18-table check also
-- checks the total, so unexpected types cannot silently replace expected rows.
WITH planned AS (
    SELECT 'OPENING_STOCK' AS kind, 100000 AS expected_rows
    UNION ALL SELECT 'PURCHASE_RECEIPT', 100000
    UNION ALL SELECT 'RESERVE', 330000
    UNION ALL SELECT 'CANCEL_RELEASE', 75000
    UNION ALL SELECT 'DISPATCH', 1350000
    UNION ALL SELECT 'RETURN_RESTOCK', 45000
), observed AS (
    SELECT movement_type, COUNT(*) AS actual_rows
    FROM commerceiq_staging_full.inventory_movements GROUP BY movement_type
)
SELECT kind, expected_rows, COALESCE(actual_rows,0) AS actual_rows,
       IF(actual_rows = expected_rows,'PASS','REVIEW') AS result
FROM planned LEFT JOIN observed ON BINARY movement_type = BINARY kind
ORDER BY kind;
COMMIT;
