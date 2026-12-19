-- CommerceIQ Day 4 | MySQL 8.0.45 | ONE-TIME local 1M -> 5,500,660 refresh.
-- Run ONLY in a fresh mysql --batch --skip-reconnect session via stdin.
-- Never use --force, SOURCE or an editor that continues on errors.
-- Stop all other writers. Requires the verified restore and validated staging snapshot.
-- Any error before COMMIT stops the batch. Disconnect rolls back InnoDB data.
-- Auto-increment counters can advance even on rollback. No permanent DDL.
USE commerceiq;
SET SESSION foreign_key_checks=1, unique_checks=1, sql_safe_updates=0;
CREATE TEMPORARY TABLE refresh_guard (
  step_name VARCHAR(100) PRIMARY KEY,
  observed BIGINT NOT NULL,
  expected BIGINT NOT NULL,
  CHECK (observed = expected)
) ENGINE=InnoDB;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SET @started = NOW(6);
INSERT INTO refresh_guard SELECT 'InnoDB tables', COUNT(*), 70
FROM information_schema.tables WHERE table_schema IN
('commerceiq','commerceiq_restore_1m','commerceiq_staging_full') AND engine='InnoDB';
INSERT INTO refresh_guard SELECT 'triggers', COUNT(*), 0
FROM information_schema.triggers WHERE trigger_schema='commerceiq';
INSERT INTO refresh_guard SELECT 'external references', COUNT(*), 0
FROM information_schema.key_column_usage WHERE referenced_table_schema='commerceiq'
AND table_schema <> 'commerceiq';
INSERT INTO refresh_guard SELECT 'prior successful refresh', COUNT(*), 1
FROM commerceiq.etl_job_logs WHERE job_id=4 AND job_name='day04_core_refresh_1m'
AND rows_processed=1000000 AND status='SUCCESS';
INSERT INTO refresh_guard SELECT 'prior full load', COUNT(*), 0
FROM commerceiq.etl_job_logs WHERE job_name='day04_core_refresh_full' AND status='SUCCESS';
-- Dependent analytic outputs must be empty. Preserve system tables.

INSERT INTO refresh_guard SELECT 'customer_rfm_summary', COUNT(*), 0 FROM commerceiq.customer_rfm_summary;
INSERT INTO refresh_guard SELECT 'daily_inventory_summary', COUNT(*), 0 FROM commerceiq.daily_inventory_summary;
INSERT INTO refresh_guard SELECT 'daily_sales_summary', COUNT(*), 0 FROM commerceiq.daily_sales_summary;
INSERT INTO refresh_guard SELECT 'demand_forecasts', COUNT(*), 0 FROM commerceiq.demand_forecasts;
INSERT INTO refresh_guard SELECT 'restock_recommendations', COUNT(*), 0 FROM commerceiq.restock_recommendations;
INSERT INTO refresh_guard SELECT 'original customers', COUNT(*), 20000 FROM commerceiq.`customers`;
INSERT INTO refresh_guard SELECT 'backup customers', COUNT(*), 20000 FROM commerceiq_restore_1m.`customers`;
INSERT INTO refresh_guard SELECT 'source customers', COUNT(*), 100000 FROM commerceiq_staging_full.`customers`;
INSERT INTO refresh_guard
SELECT 'backup differences customers', COUNT(*), 0
FROM commerceiq_restore_1m.`customers` x LEFT JOIN commerceiq.`customers` y ON x.`customer_id` = y.`customer_id`
WHERE y.`customer_id` IS NULL OR NOT (
    (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`full_name` AS BINARY) <=> CAST(y.`full_name` AS BINARY))
    AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
    AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original customer_addresses', COUNT(*), 30000 FROM commerceiq.`customer_addresses`;
INSERT INTO refresh_guard SELECT 'backup customer_addresses', COUNT(*), 30000 FROM commerceiq_restore_1m.`customer_addresses`;
INSERT INTO refresh_guard SELECT 'source customer_addresses', COUNT(*), 150000 FROM commerceiq_staging_full.`customer_addresses`;
INSERT INTO refresh_guard
SELECT 'backup differences customer_addresses', COUNT(*), 0
FROM commerceiq_restore_1m.`customer_addresses` x LEFT JOIN commerceiq.`customer_addresses` y ON x.`address_id` = y.`address_id`
WHERE y.`address_id` IS NULL OR NOT (
    (CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
    AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`address_type` AS BINARY) <=> CAST(y.`address_type` AS BINARY))
    AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
    AND (CAST(x.`country` AS BINARY) <=> CAST(y.`country` AS BINARY))
    AND (CAST(x.`is_default` AS BINARY) <=> CAST(y.`is_default` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original categories', COUNT(*), 50 FROM commerceiq.`categories`;
INSERT INTO refresh_guard SELECT 'backup categories', COUNT(*), 50 FROM commerceiq_restore_1m.`categories`;
INSERT INTO refresh_guard SELECT 'source categories', COUNT(*), 50 FROM commerceiq_staging_full.`categories`;
INSERT INTO refresh_guard
SELECT 'backup differences categories', COUNT(*), 0
FROM commerceiq_restore_1m.`categories` x LEFT JOIN commerceiq.`categories` y ON x.`category_id` = y.`category_id`
WHERE y.`category_id` IS NULL OR NOT (
    (CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
    AND (CAST(x.`category_name` AS BINARY) <=> CAST(y.`category_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original brands', COUNT(*), 100 FROM commerceiq.`brands`;
INSERT INTO refresh_guard SELECT 'backup brands', COUNT(*), 100 FROM commerceiq_restore_1m.`brands`;
INSERT INTO refresh_guard SELECT 'source brands', COUNT(*), 100 FROM commerceiq_staging_full.`brands`;
INSERT INTO refresh_guard
SELECT 'backup differences brands', COUNT(*), 0
FROM commerceiq_restore_1m.`brands` x LEFT JOIN commerceiq.`brands` y ON x.`brand_id` = y.`brand_id`
WHERE y.`brand_id` IS NULL OR NOT (
    (CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
    AND (CAST(x.`brand_name` AS BINARY) <=> CAST(y.`brand_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original products', COUNT(*), 1000 FROM commerceiq.`products`;
INSERT INTO refresh_guard SELECT 'backup products', COUNT(*), 1000 FROM commerceiq_restore_1m.`products`;
INSERT INTO refresh_guard SELECT 'source products', COUNT(*), 5000 FROM commerceiq_staging_full.`products`;
INSERT INTO refresh_guard
SELECT 'backup differences products', COUNT(*), 0
FROM commerceiq_restore_1m.`products` x LEFT JOIN commerceiq.`products` y ON x.`product_id` = y.`product_id`
WHERE y.`product_id` IS NULL OR NOT (
    (CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
    AND (CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
    AND (CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
    AND (CAST(x.`product_name` AS BINARY) <=> CAST(y.`product_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original product_variants', COUNT(*), 2000 FROM commerceiq.`product_variants`;
INSERT INTO refresh_guard SELECT 'backup product_variants', COUNT(*), 2000 FROM commerceiq_restore_1m.`product_variants`;
INSERT INTO refresh_guard SELECT 'source product_variants', COUNT(*), 10000 FROM commerceiq_staging_full.`product_variants`;
INSERT INTO refresh_guard
SELECT 'backup differences product_variants', COUNT(*), 0
FROM commerceiq_restore_1m.`product_variants` x LEFT JOIN commerceiq.`product_variants` y ON x.`variant_id` = y.`variant_id`
WHERE y.`variant_id` IS NULL OR NOT (
    (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
    AND (CAST(x.`sku` AS BINARY) <=> CAST(y.`sku` AS BINARY))
    AND (CAST(x.`size` AS BINARY) <=> CAST(y.`size` AS BINARY))
    AND (CAST(x.`color` AS BINARY) <=> CAST(y.`color` AS BINARY))
    AND (CAST(x.`cost_price` AS BINARY) <=> CAST(y.`cost_price` AS BINARY))
    AND (CAST(x.`selling_price` AS BINARY) <=> CAST(y.`selling_price` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original suppliers', COUNT(*), 100 FROM commerceiq.`suppliers`;
INSERT INTO refresh_guard SELECT 'backup suppliers', COUNT(*), 100 FROM commerceiq_restore_1m.`suppliers`;
INSERT INTO refresh_guard SELECT 'source suppliers', COUNT(*), 500 FROM commerceiq_staging_full.`suppliers`;
INSERT INTO refresh_guard
SELECT 'backup differences suppliers', COUNT(*), 0
FROM commerceiq_restore_1m.`suppliers` x LEFT JOIN commerceiq.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
WHERE y.`supplier_id` IS NULL OR NOT (
    (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`supplier_name` AS BINARY) <=> CAST(y.`supplier_name` AS BINARY))
    AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
    AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original warehouses', COUNT(*), 10 FROM commerceiq.`warehouses`;
INSERT INTO refresh_guard SELECT 'backup warehouses', COUNT(*), 10 FROM commerceiq_restore_1m.`warehouses`;
INSERT INTO refresh_guard SELECT 'source warehouses', COUNT(*), 10 FROM commerceiq_staging_full.`warehouses`;
INSERT INTO refresh_guard
SELECT 'backup differences warehouses', COUNT(*), 0
FROM commerceiq_restore_1m.`warehouses` x LEFT JOIN commerceiq.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
WHERE y.`warehouse_id` IS NULL OR NOT (
    (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`warehouse_name` AS BINARY) <=> CAST(y.`warehouse_name` AS BINARY))
    AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original supplier_products', COUNT(*), 3000 FROM commerceiq.`supplier_products`;
INSERT INTO refresh_guard SELECT 'backup supplier_products', COUNT(*), 3000 FROM commerceiq_restore_1m.`supplier_products`;
INSERT INTO refresh_guard SELECT 'source supplier_products', COUNT(*), 15000 FROM commerceiq_staging_full.`supplier_products`;
INSERT INTO refresh_guard
SELECT 'backup differences supplier_products', COUNT(*), 0
FROM commerceiq_restore_1m.`supplier_products` x LEFT JOIN commerceiq.`supplier_products` y ON x.`supplier_id` = y.`supplier_id` AND x.`variant_id` = y.`variant_id`
WHERE y.`supplier_id` IS NULL OR NOT (
    (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`supply_price` AS BINARY) <=> CAST(y.`supply_price` AS BINARY))
    AND (CAST(x.`lead_time_days` AS BINARY) <=> CAST(y.`lead_time_days` AS BINARY))
    AND (CAST(x.`minimum_order_quantity` AS BINARY) <=> CAST(y.`minimum_order_quantity` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original orders', COUNT(*), 60000 FROM commerceiq.`orders`;
INSERT INTO refresh_guard SELECT 'backup orders', COUNT(*), 60000 FROM commerceiq_restore_1m.`orders`;
INSERT INTO refresh_guard SELECT 'source orders', COUNT(*), 500000 FROM commerceiq_staging_full.`orders`;
INSERT INTO refresh_guard
SELECT 'backup differences orders', COUNT(*), 0
FROM commerceiq_restore_1m.`orders` x LEFT JOIN commerceiq.`orders` y ON x.`order_id` = y.`order_id`
WHERE y.`order_id` IS NULL OR NOT (
    (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
    AND (CAST(x.`request_id` AS BINARY) <=> CAST(y.`request_id` AS BINARY))
    AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original order_items', COUNT(*), 180000 FROM commerceiq.`order_items`;
INSERT INTO refresh_guard SELECT 'backup order_items', COUNT(*), 180000 FROM commerceiq_restore_1m.`order_items`;
INSERT INTO refresh_guard SELECT 'source order_items', COUNT(*), 1500000 FROM commerceiq_staging_full.`order_items`;
INSERT INTO refresh_guard
SELECT 'backup differences order_items', COUNT(*), 0
FROM commerceiq_restore_1m.`order_items` x LEFT JOIN commerceiq.`order_items` y ON x.`order_item_id` = y.`order_item_id`
WHERE y.`order_item_id` IS NULL OR NOT (
    (CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
    AND (CAST(x.`unit_price` AS BINARY) <=> CAST(y.`unit_price` AS BINARY))
    AND (CAST(x.`discount_amount` AS BINARY) <=> CAST(y.`discount_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original payments', COUNT(*), 60000 FROM commerceiq.`payments`;
INSERT INTO refresh_guard SELECT 'backup payments', COUNT(*), 60000 FROM commerceiq_restore_1m.`payments`;
INSERT INTO refresh_guard SELECT 'source payments', COUNT(*), 500000 FROM commerceiq_staging_full.`payments`;
INSERT INTO refresh_guard
SELECT 'backup differences payments', COUNT(*), 0
FROM commerceiq_restore_1m.`payments` x LEFT JOIN commerceiq.`payments` y ON x.`payment_id` = y.`payment_id`
WHERE y.`payment_id` IS NULL OR NOT (
    (CAST(x.`payment_id` AS BINARY) <=> CAST(y.`payment_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`transaction_reference` AS BINARY) <=> CAST(y.`transaction_reference` AS BINARY))
    AND (CAST(x.`payment_method` AS BINARY) <=> CAST(y.`payment_method` AS BINARY))
    AND (CAST(x.`payment_type` AS BINARY) <=> CAST(y.`payment_type` AS BINARY))
    AND (CAST(x.`amount` AS BINARY) <=> CAST(y.`amount` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`payment_date` AS BINARY) <=> CAST(y.`payment_date` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original shipments', COUNT(*), 54000 FROM commerceiq.`shipments`;
INSERT INTO refresh_guard SELECT 'backup shipments', COUNT(*), 54000 FROM commerceiq_restore_1m.`shipments`;
INSERT INTO refresh_guard SELECT 'source shipments', COUNT(*), 450000 FROM commerceiq_staging_full.`shipments`;
INSERT INTO refresh_guard
SELECT 'backup differences shipments', COUNT(*), 0
FROM commerceiq_restore_1m.`shipments` x LEFT JOIN commerceiq.`shipments` y ON x.`shipment_id` = y.`shipment_id`
WHERE y.`shipment_id` IS NULL OR NOT (
    (CAST(x.`shipment_id` AS BINARY) <=> CAST(y.`shipment_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`tracking_number` AS BINARY) <=> CAST(y.`tracking_number` AS BINARY))
    AND (CAST(x.`courier_name` AS BINARY) <=> CAST(y.`courier_name` AS BINARY))
    AND (CAST(x.`shipment_date` AS BINARY) <=> CAST(y.`shipment_date` AS BINARY))
    AND (CAST(x.`delivery_date` AS BINARY) <=> CAST(y.`delivery_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original returns', COUNT(*), 6000 FROM commerceiq.`returns`;
INSERT INTO refresh_guard SELECT 'backup returns', COUNT(*), 6000 FROM commerceiq_restore_1m.`returns`;
INSERT INTO refresh_guard SELECT 'source returns', COUNT(*), 50000 FROM commerceiq_staging_full.`returns`;
INSERT INTO refresh_guard
SELECT 'backup differences returns', COUNT(*), 0
FROM commerceiq_restore_1m.`returns` x LEFT JOIN commerceiq.`returns` y ON x.`return_id` = y.`return_id`
WHERE y.`return_id` IS NULL OR NOT (
    (CAST(x.`return_id` AS BINARY) <=> CAST(y.`return_id` AS BINARY))
    AND (CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
    AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
    AND (CAST(x.`reason` AS BINARY) <=> CAST(y.`reason` AS BINARY))
    AND (CAST(x.`item_condition` AS BINARY) <=> CAST(y.`item_condition` AS BINARY))
    AND (CAST(x.`refund_amount` AS BINARY) <=> CAST(y.`refund_amount` AS BINARY))
    AND (CAST(x.`return_date` AS BINARY) <=> CAST(y.`return_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original inventory', COUNT(*), 20000 FROM commerceiq.`inventory`;
INSERT INTO refresh_guard SELECT 'backup inventory', COUNT(*), 20000 FROM commerceiq_restore_1m.`inventory`;
INSERT INTO refresh_guard SELECT 'source inventory', COUNT(*), 100000 FROM commerceiq_staging_full.`inventory`;
INSERT INTO refresh_guard
SELECT 'backup differences inventory', COUNT(*), 0
FROM commerceiq_restore_1m.`inventory` x LEFT JOIN commerceiq.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id`
WHERE y.`warehouse_id` IS NULL OR NOT (
    (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`on_hand` AS BINARY) <=> CAST(y.`on_hand` AS BINARY))
    AND (CAST(x.`reserved` AS BINARY) <=> CAST(y.`reserved` AS BINARY))
    AND (CAST(x.`safety_stock` AS BINARY) <=> CAST(y.`safety_stock` AS BINARY))
    AND (CAST(x.`updated_at` AS BINARY) <=> CAST(y.`updated_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original purchase_orders', COUNT(*), 4000 FROM commerceiq.`purchase_orders`;
INSERT INTO refresh_guard SELECT 'backup purchase_orders', COUNT(*), 4000 FROM commerceiq_restore_1m.`purchase_orders`;
INSERT INTO refresh_guard SELECT 'source purchase_orders', COUNT(*), 20000 FROM commerceiq_staging_full.`purchase_orders`;
INSERT INTO refresh_guard
SELECT 'backup differences purchase_orders', COUNT(*), 0
FROM commerceiq_restore_1m.`purchase_orders` x LEFT JOIN commerceiq.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id`
WHERE y.`purchase_order_id` IS NULL OR NOT (
    (CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
    AND (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
    AND (CAST(x.`expected_delivery_date` AS BINARY) <=> CAST(y.`expected_delivery_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original purchase_order_items', COUNT(*), 20000 FROM commerceiq.`purchase_order_items`;
INSERT INTO refresh_guard SELECT 'backup purchase_order_items', COUNT(*), 20000 FROM commerceiq_restore_1m.`purchase_order_items`;
INSERT INTO refresh_guard SELECT 'source purchase_order_items', COUNT(*), 100000 FROM commerceiq_staging_full.`purchase_order_items`;
INSERT INTO refresh_guard
SELECT 'backup differences purchase_order_items', COUNT(*), 0
FROM commerceiq_restore_1m.`purchase_order_items` x LEFT JOIN commerceiq.`purchase_order_items` y ON x.`purchase_order_item_id` = y.`purchase_order_item_id`
WHERE y.`purchase_order_item_id` IS NULL OR NOT (
    (CAST(x.`purchase_order_item_id` AS BINARY) <=> CAST(y.`purchase_order_item_id` AS BINARY))
    AND (CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`ordered_quantity` AS BINARY) <=> CAST(y.`ordered_quantity` AS BINARY))
    AND (CAST(x.`received_quantity` AS BINARY) <=> CAST(y.`received_quantity` AS BINARY))
    AND (CAST(x.`unit_cost` AS BINARY) <=> CAST(y.`unit_cost` AS BINARY)));
INSERT INTO refresh_guard SELECT 'original inventory_movements', COUNT(*), 539740 FROM commerceiq.`inventory_movements`;
INSERT INTO refresh_guard SELECT 'backup inventory_movements', COUNT(*), 539740 FROM commerceiq_restore_1m.`inventory_movements`;
INSERT INTO refresh_guard SELECT 'source inventory_movements', COUNT(*), 2000000 FROM commerceiq_staging_full.`inventory_movements`;
INSERT INTO refresh_guard
SELECT 'backup differences inventory_movements', COUNT(*), 0
FROM commerceiq_restore_1m.`inventory_movements` x LEFT JOIN commerceiq.`inventory_movements` y ON x.`movement_id` = y.`movement_id`
WHERE y.`movement_id` IS NULL OR NOT (
    (CAST(x.`movement_id` AS BINARY) <=> CAST(y.`movement_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`movement_type` AS BINARY) <=> CAST(y.`movement_type` AS BINARY))
    AND (CAST(x.`quantity_change` AS BINARY) <=> CAST(y.`quantity_change` AS BINARY))
    AND (CAST(x.`reserved_change` AS BINARY) <=> CAST(y.`reserved_change` AS BINARY))
    AND (CAST(x.`reference_type` AS BINARY) <=> CAST(y.`reference_type` AS BINARY))
    AND (CAST(x.`reference_id` AS BINARY) <=> CAST(y.`reference_id` AS BINARY))
    AND (CAST(x.`movement_date` AS BINARY) <=> CAST(y.`movement_date` AS BINARY)));
SELECT 'Baseline matches restore. Starting refresh.' AS preflight;
-- Children first. DELETE participates in the transaction.
DELETE FROM commerceiq.`inventory_movements`;
DELETE FROM commerceiq.`purchase_order_items`;
DELETE FROM commerceiq.`purchase_orders`;
DELETE FROM commerceiq.`inventory`;
DELETE FROM commerceiq.`returns`;
DELETE FROM commerceiq.`shipments`;
DELETE FROM commerceiq.`payments`;
DELETE FROM commerceiq.`order_items`;
DELETE FROM commerceiq.`orders`;
DELETE FROM commerceiq.`supplier_products`;
DELETE FROM commerceiq.`warehouses`;
DELETE FROM commerceiq.`suppliers`;
DELETE FROM commerceiq.`product_variants`;
DELETE FROM commerceiq.`products`;
DELETE FROM commerceiq.`brands`;
DELETE FROM commerceiq.`categories`;
DELETE FROM commerceiq.`customer_addresses`;
DELETE FROM commerceiq.`customers`;
-- Parents first. Preserve explicit IDs and all source fields.
INSERT INTO commerceiq.`customers` (`customer_id`, `full_name`, `email`, `phone`, `created_at`)
SELECT `customer_id`, `full_name`, `email`, `phone`, `created_at` FROM commerceiq_staging_full.`customers`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert customers', @r, 100000), ('conditions customers', @n, 0);
INSERT INTO commerceiq.`customer_addresses` (`address_id`, `customer_id`, `address_type`, `address_line`, `city`, `state`, `postal_code`, `country`, `is_default`)
SELECT `address_id`, `customer_id`, `address_type`, `address_line`, `city`, `state`, `postal_code`, `country`, `is_default` FROM commerceiq_staging_full.`customer_addresses`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert customer_addresses', @r, 150000), ('conditions customer_addresses', @n, 0);
INSERT INTO commerceiq.`categories` (`category_id`, `category_name`, `description`, `created_at`)
SELECT `category_id`, `category_name`, `description`, `created_at` FROM commerceiq_staging_full.`categories`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert categories', @r, 50), ('conditions categories', @n, 0);
INSERT INTO commerceiq.`brands` (`brand_id`, `brand_name`, `description`, `created_at`)
SELECT `brand_id`, `brand_name`, `description`, `created_at` FROM commerceiq_staging_full.`brands`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert brands', @r, 100), ('conditions brands', @n, 0);
INSERT INTO commerceiq.`products` (`product_id`, `category_id`, `brand_id`, `product_name`, `description`, `is_active`, `created_at`)
SELECT `product_id`, `category_id`, `brand_id`, `product_name`, `description`, `is_active`, `created_at` FROM commerceiq_staging_full.`products`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert products', @r, 5000), ('conditions products', @n, 0);
INSERT INTO commerceiq.`product_variants` (`variant_id`, `product_id`, `sku`, `size`, `color`, `cost_price`, `selling_price`, `is_active`)
SELECT `variant_id`, `product_id`, `sku`, `size`, `color`, `cost_price`, `selling_price`, `is_active` FROM commerceiq_staging_full.`product_variants`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert product_variants', @r, 10000), ('conditions product_variants', @n, 0);
INSERT INTO commerceiq.`suppliers` (`supplier_id`, `supplier_name`, `email`, `phone`, `city`, `state`, `created_at`)
SELECT `supplier_id`, `supplier_name`, `email`, `phone`, `city`, `state`, `created_at` FROM commerceiq_staging_full.`suppliers`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert suppliers', @r, 500), ('conditions suppliers', @n, 0);
INSERT INTO commerceiq.`warehouses` (`warehouse_id`, `warehouse_name`, `address_line`, `city`, `state`, `postal_code`, `is_active`)
SELECT `warehouse_id`, `warehouse_name`, `address_line`, `city`, `state`, `postal_code`, `is_active` FROM commerceiq_staging_full.`warehouses`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert warehouses', @r, 10), ('conditions warehouses', @n, 0);
INSERT INTO commerceiq.`supplier_products` (`supplier_id`, `variant_id`, `supply_price`, `lead_time_days`, `minimum_order_quantity`)
SELECT `supplier_id`, `variant_id`, `supply_price`, `lead_time_days`, `minimum_order_quantity` FROM commerceiq_staging_full.`supplier_products`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert supplier_products', @r, 15000), ('conditions supplier_products', @n, 0);
INSERT INTO commerceiq.`orders` (`order_id`, `customer_id`, `address_id`, `request_id`, `order_date`, `status`, `total_amount`)
SELECT `order_id`, `customer_id`, `address_id`, `request_id`, `order_date`, `status`, `total_amount` FROM commerceiq_staging_full.`orders`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert orders', @r, 500000), ('conditions orders', @n, 0);
INSERT INTO commerceiq.`order_items` (`order_item_id`, `order_id`, `variant_id`, `warehouse_id`, `quantity`, `unit_price`, `discount_amount`)
SELECT `order_item_id`, `order_id`, `variant_id`, `warehouse_id`, `quantity`, `unit_price`, `discount_amount` FROM commerceiq_staging_full.`order_items`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert order_items', @r, 1500000), ('conditions order_items', @n, 0);
INSERT INTO commerceiq.`payments` (`payment_id`, `order_id`, `transaction_reference`, `payment_method`, `payment_type`, `amount`, `status`, `payment_date`)
SELECT `payment_id`, `order_id`, `transaction_reference`, `payment_method`, `payment_type`, `amount`, `status`, `payment_date` FROM commerceiq_staging_full.`payments`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert payments', @r, 500000), ('conditions payments', @n, 0);
INSERT INTO commerceiq.`shipments` (`shipment_id`, `order_id`, `warehouse_id`, `tracking_number`, `courier_name`, `shipment_date`, `delivery_date`, `status`)
SELECT `shipment_id`, `order_id`, `warehouse_id`, `tracking_number`, `courier_name`, `shipment_date`, `delivery_date`, `status` FROM commerceiq_staging_full.`shipments`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert shipments', @r, 450000), ('conditions shipments', @n, 0);
INSERT INTO commerceiq.`returns` (`return_id`, `order_item_id`, `quantity`, `reason`, `item_condition`, `refund_amount`, `return_date`, `status`)
SELECT `return_id`, `order_item_id`, `quantity`, `reason`, `item_condition`, `refund_amount`, `return_date`, `status` FROM commerceiq_staging_full.`returns`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert returns', @r, 50000), ('conditions returns', @n, 0);
INSERT INTO commerceiq.`inventory` (`warehouse_id`, `variant_id`, `on_hand`, `reserved`, `safety_stock`, `updated_at`)
SELECT `warehouse_id`, `variant_id`, `on_hand`, `reserved`, `safety_stock`, `updated_at` FROM commerceiq_staging_full.`inventory`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert inventory', @r, 100000), ('conditions inventory', @n, 0);
INSERT INTO commerceiq.`purchase_orders` (`purchase_order_id`, `supplier_id`, `warehouse_id`, `order_date`, `expected_delivery_date`, `status`, `total_amount`)
SELECT `purchase_order_id`, `supplier_id`, `warehouse_id`, `order_date`, `expected_delivery_date`, `status`, `total_amount` FROM commerceiq_staging_full.`purchase_orders`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert purchase_orders', @r, 20000), ('conditions purchase_orders', @n, 0);
INSERT INTO commerceiq.`purchase_order_items` (`purchase_order_item_id`, `purchase_order_id`, `variant_id`, `ordered_quantity`, `received_quantity`, `unit_cost`)
SELECT `purchase_order_item_id`, `purchase_order_id`, `variant_id`, `ordered_quantity`, `received_quantity`, `unit_cost` FROM commerceiq_staging_full.`purchase_order_items`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert purchase_order_items', @r, 100000), ('conditions purchase_order_items', @n, 0);
INSERT INTO commerceiq.`inventory_movements` (`movement_id`, `warehouse_id`, `variant_id`, `movement_type`, `quantity_change`, `reserved_change`, `reference_type`, `reference_id`, `movement_date`)
SELECT `movement_id`, `warehouse_id`, `variant_id`, `movement_type`, `quantity_change`, `reserved_change`, `reference_type`, `reference_id`, `movement_date` FROM commerceiq_staging_full.`inventory_movements`;
GET DIAGNOSTICS @n = NUMBER, @r = ROW_COUNT;
INSERT INTO refresh_guard VALUES ('insert inventory_movements', @r, 2000000), ('conditions inventory_movements', @n, 0);
-- Equal counts plus unique source keys and a full source-to-target comparison.
INSERT INTO refresh_guard SELECT 'final customers', COUNT(*), 100000 FROM commerceiq.`customers`;
INSERT INTO refresh_guard
SELECT 'differences customers', COUNT(*), 0
FROM commerceiq_staging_full.`customers` x LEFT JOIN commerceiq.`customers` y ON x.`customer_id` = y.`customer_id`
WHERE y.`customer_id` IS NULL OR NOT (
    (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`full_name` AS BINARY) <=> CAST(y.`full_name` AS BINARY))
    AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
    AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final customer_addresses', COUNT(*), 150000 FROM commerceiq.`customer_addresses`;
INSERT INTO refresh_guard
SELECT 'differences customer_addresses', COUNT(*), 0
FROM commerceiq_staging_full.`customer_addresses` x LEFT JOIN commerceiq.`customer_addresses` y ON x.`address_id` = y.`address_id`
WHERE y.`address_id` IS NULL OR NOT (
    (CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
    AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`address_type` AS BINARY) <=> CAST(y.`address_type` AS BINARY))
    AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
    AND (CAST(x.`country` AS BINARY) <=> CAST(y.`country` AS BINARY))
    AND (CAST(x.`is_default` AS BINARY) <=> CAST(y.`is_default` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final categories', COUNT(*), 50 FROM commerceiq.`categories`;
INSERT INTO refresh_guard
SELECT 'differences categories', COUNT(*), 0
FROM commerceiq_staging_full.`categories` x LEFT JOIN commerceiq.`categories` y ON x.`category_id` = y.`category_id`
WHERE y.`category_id` IS NULL OR NOT (
    (CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
    AND (CAST(x.`category_name` AS BINARY) <=> CAST(y.`category_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final brands', COUNT(*), 100 FROM commerceiq.`brands`;
INSERT INTO refresh_guard
SELECT 'differences brands', COUNT(*), 0
FROM commerceiq_staging_full.`brands` x LEFT JOIN commerceiq.`brands` y ON x.`brand_id` = y.`brand_id`
WHERE y.`brand_id` IS NULL OR NOT (
    (CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
    AND (CAST(x.`brand_name` AS BINARY) <=> CAST(y.`brand_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final products', COUNT(*), 5000 FROM commerceiq.`products`;
INSERT INTO refresh_guard
SELECT 'differences products', COUNT(*), 0
FROM commerceiq_staging_full.`products` x LEFT JOIN commerceiq.`products` y ON x.`product_id` = y.`product_id`
WHERE y.`product_id` IS NULL OR NOT (
    (CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
    AND (CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
    AND (CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
    AND (CAST(x.`product_name` AS BINARY) <=> CAST(y.`product_name` AS BINARY))
    AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final product_variants', COUNT(*), 10000 FROM commerceiq.`product_variants`;
INSERT INTO refresh_guard
SELECT 'differences product_variants', COUNT(*), 0
FROM commerceiq_staging_full.`product_variants` x LEFT JOIN commerceiq.`product_variants` y ON x.`variant_id` = y.`variant_id`
WHERE y.`variant_id` IS NULL OR NOT (
    (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
    AND (CAST(x.`sku` AS BINARY) <=> CAST(y.`sku` AS BINARY))
    AND (CAST(x.`size` AS BINARY) <=> CAST(y.`size` AS BINARY))
    AND (CAST(x.`color` AS BINARY) <=> CAST(y.`color` AS BINARY))
    AND (CAST(x.`cost_price` AS BINARY) <=> CAST(y.`cost_price` AS BINARY))
    AND (CAST(x.`selling_price` AS BINARY) <=> CAST(y.`selling_price` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final suppliers', COUNT(*), 500 FROM commerceiq.`suppliers`;
INSERT INTO refresh_guard
SELECT 'differences suppliers', COUNT(*), 0
FROM commerceiq_staging_full.`suppliers` x LEFT JOIN commerceiq.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
WHERE y.`supplier_id` IS NULL OR NOT (
    (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`supplier_name` AS BINARY) <=> CAST(y.`supplier_name` AS BINARY))
    AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
    AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final warehouses', COUNT(*), 10 FROM commerceiq.`warehouses`;
INSERT INTO refresh_guard
SELECT 'differences warehouses', COUNT(*), 0
FROM commerceiq_staging_full.`warehouses` x LEFT JOIN commerceiq.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
WHERE y.`warehouse_id` IS NULL OR NOT (
    (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`warehouse_name` AS BINARY) <=> CAST(y.`warehouse_name` AS BINARY))
    AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
    AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
    AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
    AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
    AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final supplier_products', COUNT(*), 15000 FROM commerceiq.`supplier_products`;
INSERT INTO refresh_guard
SELECT 'differences supplier_products', COUNT(*), 0
FROM commerceiq_staging_full.`supplier_products` x LEFT JOIN commerceiq.`supplier_products` y ON x.`supplier_id` = y.`supplier_id` AND x.`variant_id` = y.`variant_id`
WHERE y.`supplier_id` IS NULL OR NOT (
    (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`supply_price` AS BINARY) <=> CAST(y.`supply_price` AS BINARY))
    AND (CAST(x.`lead_time_days` AS BINARY) <=> CAST(y.`lead_time_days` AS BINARY))
    AND (CAST(x.`minimum_order_quantity` AS BINARY) <=> CAST(y.`minimum_order_quantity` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final orders', COUNT(*), 500000 FROM commerceiq.`orders`;
INSERT INTO refresh_guard
SELECT 'differences orders', COUNT(*), 0
FROM commerceiq_staging_full.`orders` x LEFT JOIN commerceiq.`orders` y ON x.`order_id` = y.`order_id`
WHERE y.`order_id` IS NULL OR NOT (
    (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
    AND (CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
    AND (CAST(x.`request_id` AS BINARY) <=> CAST(y.`request_id` AS BINARY))
    AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final order_items', COUNT(*), 1500000 FROM commerceiq.`order_items`;
INSERT INTO refresh_guard
SELECT 'differences order_items', COUNT(*), 0
FROM commerceiq_staging_full.`order_items` x LEFT JOIN commerceiq.`order_items` y ON x.`order_item_id` = y.`order_item_id`
WHERE y.`order_item_id` IS NULL OR NOT (
    (CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
    AND (CAST(x.`unit_price` AS BINARY) <=> CAST(y.`unit_price` AS BINARY))
    AND (CAST(x.`discount_amount` AS BINARY) <=> CAST(y.`discount_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final payments', COUNT(*), 500000 FROM commerceiq.`payments`;
INSERT INTO refresh_guard
SELECT 'differences payments', COUNT(*), 0
FROM commerceiq_staging_full.`payments` x LEFT JOIN commerceiq.`payments` y ON x.`payment_id` = y.`payment_id`
WHERE y.`payment_id` IS NULL OR NOT (
    (CAST(x.`payment_id` AS BINARY) <=> CAST(y.`payment_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`transaction_reference` AS BINARY) <=> CAST(y.`transaction_reference` AS BINARY))
    AND (CAST(x.`payment_method` AS BINARY) <=> CAST(y.`payment_method` AS BINARY))
    AND (CAST(x.`payment_type` AS BINARY) <=> CAST(y.`payment_type` AS BINARY))
    AND (CAST(x.`amount` AS BINARY) <=> CAST(y.`amount` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`payment_date` AS BINARY) <=> CAST(y.`payment_date` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final shipments', COUNT(*), 450000 FROM commerceiq.`shipments`;
INSERT INTO refresh_guard
SELECT 'differences shipments', COUNT(*), 0
FROM commerceiq_staging_full.`shipments` x LEFT JOIN commerceiq.`shipments` y ON x.`shipment_id` = y.`shipment_id`
WHERE y.`shipment_id` IS NULL OR NOT (
    (CAST(x.`shipment_id` AS BINARY) <=> CAST(y.`shipment_id` AS BINARY))
    AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`tracking_number` AS BINARY) <=> CAST(y.`tracking_number` AS BINARY))
    AND (CAST(x.`courier_name` AS BINARY) <=> CAST(y.`courier_name` AS BINARY))
    AND (CAST(x.`shipment_date` AS BINARY) <=> CAST(y.`shipment_date` AS BINARY))
    AND (CAST(x.`delivery_date` AS BINARY) <=> CAST(y.`delivery_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final returns', COUNT(*), 50000 FROM commerceiq.`returns`;
INSERT INTO refresh_guard
SELECT 'differences returns', COUNT(*), 0
FROM commerceiq_staging_full.`returns` x LEFT JOIN commerceiq.`returns` y ON x.`return_id` = y.`return_id`
WHERE y.`return_id` IS NULL OR NOT (
    (CAST(x.`return_id` AS BINARY) <=> CAST(y.`return_id` AS BINARY))
    AND (CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
    AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
    AND (CAST(x.`reason` AS BINARY) <=> CAST(y.`reason` AS BINARY))
    AND (CAST(x.`item_condition` AS BINARY) <=> CAST(y.`item_condition` AS BINARY))
    AND (CAST(x.`refund_amount` AS BINARY) <=> CAST(y.`refund_amount` AS BINARY))
    AND (CAST(x.`return_date` AS BINARY) <=> CAST(y.`return_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final inventory', COUNT(*), 100000 FROM commerceiq.`inventory`;
INSERT INTO refresh_guard
SELECT 'differences inventory', COUNT(*), 0
FROM commerceiq_staging_full.`inventory` x LEFT JOIN commerceiq.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id`
WHERE y.`warehouse_id` IS NULL OR NOT (
    (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`on_hand` AS BINARY) <=> CAST(y.`on_hand` AS BINARY))
    AND (CAST(x.`reserved` AS BINARY) <=> CAST(y.`reserved` AS BINARY))
    AND (CAST(x.`safety_stock` AS BINARY) <=> CAST(y.`safety_stock` AS BINARY))
    AND (CAST(x.`updated_at` AS BINARY) <=> CAST(y.`updated_at` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final purchase_orders', COUNT(*), 20000 FROM commerceiq.`purchase_orders`;
INSERT INTO refresh_guard
SELECT 'differences purchase_orders', COUNT(*), 0
FROM commerceiq_staging_full.`purchase_orders` x LEFT JOIN commerceiq.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id`
WHERE y.`purchase_order_id` IS NULL OR NOT (
    (CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
    AND (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
    AND (CAST(x.`expected_delivery_date` AS BINARY) <=> CAST(y.`expected_delivery_date` AS BINARY))
    AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
    AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final purchase_order_items', COUNT(*), 100000 FROM commerceiq.`purchase_order_items`;
INSERT INTO refresh_guard
SELECT 'differences purchase_order_items', COUNT(*), 0
FROM commerceiq_staging_full.`purchase_order_items` x LEFT JOIN commerceiq.`purchase_order_items` y ON x.`purchase_order_item_id` = y.`purchase_order_item_id`
WHERE y.`purchase_order_item_id` IS NULL OR NOT (
    (CAST(x.`purchase_order_item_id` AS BINARY) <=> CAST(y.`purchase_order_item_id` AS BINARY))
    AND (CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`ordered_quantity` AS BINARY) <=> CAST(y.`ordered_quantity` AS BINARY))
    AND (CAST(x.`received_quantity` AS BINARY) <=> CAST(y.`received_quantity` AS BINARY))
    AND (CAST(x.`unit_cost` AS BINARY) <=> CAST(y.`unit_cost` AS BINARY)));
INSERT INTO refresh_guard SELECT 'final inventory_movements', COUNT(*), 2000000 FROM commerceiq.`inventory_movements`;
INSERT INTO refresh_guard
SELECT 'differences inventory_movements', COUNT(*), 0
FROM commerceiq_staging_full.`inventory_movements` x LEFT JOIN commerceiq.`inventory_movements` y ON x.`movement_id` = y.`movement_id`
WHERE y.`movement_id` IS NULL OR NOT (
    (CAST(x.`movement_id` AS BINARY) <=> CAST(y.`movement_id` AS BINARY))
    AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
    AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
    AND (CAST(x.`movement_type` AS BINARY) <=> CAST(y.`movement_type` AS BINARY))
    AND (CAST(x.`quantity_change` AS BINARY) <=> CAST(y.`quantity_change` AS BINARY))
    AND (CAST(x.`reserved_change` AS BINARY) <=> CAST(y.`reserved_change` AS BINARY))
    AND (CAST(x.`reference_type` AS BINARY) <=> CAST(y.`reference_type` AS BINARY))
    AND (CAST(x.`reference_id` AS BINARY) <=> CAST(y.`reference_id` AS BINARY))
    AND (CAST(x.`movement_date` AS BINARY) <=> CAST(y.`movement_date` AS BINARY)));
SELECT SUM(observed) INTO @processed FROM refresh_guard WHERE step_name LIKE 'final %';
INSERT INTO refresh_guard VALUES ('total', @processed, 5500660);
INSERT INTO commerceiq.etl_job_logs (job_name, started_at, completed_at, rows_processed, status)
VALUES ('day04_core_refresh_full', @started, NOW(6), @processed, 'SUCCESS');
SET @job = LAST_INSERT_ID();
INSERT INTO refresh_guard SELECT 'new ETL record', COUNT(*), 1
FROM commerceiq.etl_job_logs WHERE job_id=@job AND job_name='day04_core_refresh_full'
AND rows_processed=5500660 AND status='SUCCESS';
COMMIT;
SELECT SUBSTRING(step_name,7) AS core_table, observed AS actual_rows, expected AS expected_rows
FROM refresh_guard WHERE step_name LIKE 'final %' ORDER BY core_table;
SELECT job_id, job_name, rows_processed, status FROM commerceiq.etl_job_logs
WHERE job_id IN (4,@job) ORDER BY job_id;
SELECT 'COMMITTED' AS transfer_status, @job AS job_id, @processed AS core_rows,
       TIMESTAMPDIFF(MICROSECOND,@started,NOW(6))/1000000 AS elapsed_seconds;
