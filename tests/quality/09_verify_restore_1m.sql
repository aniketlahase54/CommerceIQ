-- Day 4. Dedicated read-only MySQL 8 session after restoring the 1M snapshot.
-- Expects job 4 alone and seven empty supporting tables. REVIEW means investigate.
-- Count every table. Compare fields by PK for core and ETL, including NULLs.
START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
SELECT table_schema, COUNT(*) AS base_tables, SUM(engine='InnoDB') AS innodb_tables
FROM information_schema.tables
WHERE table_schema IN ('commerceiq','commerceiq_restore_1m') AND table_type='BASE TABLE'
GROUP BY table_schema;
SELECT constraint_type, SUM(table_schema='commerceiq') AS original_count,
 SUM(table_schema='commerceiq_restore_1m') AS restored_count
FROM information_schema.table_constraints
WHERE table_schema IN ('commerceiq','commerceiq_restore_1m')
GROUP BY constraint_type ORDER BY constraint_type;
WITH restore_results AS (
SELECT 'customers' AS tbl, 20000 AS planned, (SELECT COUNT(*) FROM commerceiq.`customers`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`customers`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`customers` x LEFT JOIN commerceiq.`customers` y ON x.`customer_id`=y.`customer_id`
     WHERE y.`customer_id` IS NULL OR NOT ((CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
       AND (CAST(x.`full_name` AS BINARY) <=> CAST(y.`full_name` AS BINARY))
       AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
       AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
       AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'customer_addresses' AS tbl, 30000 AS planned, (SELECT COUNT(*) FROM commerceiq.`customer_addresses`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`customer_addresses`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`customer_addresses` x LEFT JOIN commerceiq.`customer_addresses` y ON x.`address_id`=y.`address_id`
     WHERE y.`address_id` IS NULL OR NOT ((CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
       AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
       AND (CAST(x.`address_type` AS BINARY) <=> CAST(y.`address_type` AS BINARY))
       AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
       AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
       AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
       AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
       AND (CAST(x.`country` AS BINARY) <=> CAST(y.`country` AS BINARY))
       AND (CAST(x.`is_default` AS BINARY) <=> CAST(y.`is_default` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'categories' AS tbl, 50 AS planned, (SELECT COUNT(*) FROM commerceiq.`categories`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`categories`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`categories` x LEFT JOIN commerceiq.`categories` y ON x.`category_id`=y.`category_id`
     WHERE y.`category_id` IS NULL OR NOT ((CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
       AND (CAST(x.`category_name` AS BINARY) <=> CAST(y.`category_name` AS BINARY))
       AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
       AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'brands' AS tbl, 100 AS planned, (SELECT COUNT(*) FROM commerceiq.`brands`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`brands`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`brands` x LEFT JOIN commerceiq.`brands` y ON x.`brand_id`=y.`brand_id`
     WHERE y.`brand_id` IS NULL OR NOT ((CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
       AND (CAST(x.`brand_name` AS BINARY) <=> CAST(y.`brand_name` AS BINARY))
       AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
       AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'products' AS tbl, 1000 AS planned, (SELECT COUNT(*) FROM commerceiq.`products`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`products`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`products` x LEFT JOIN commerceiq.`products` y ON x.`product_id`=y.`product_id`
     WHERE y.`product_id` IS NULL OR NOT ((CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
       AND (CAST(x.`category_id` AS BINARY) <=> CAST(y.`category_id` AS BINARY))
       AND (CAST(x.`brand_id` AS BINARY) <=> CAST(y.`brand_id` AS BINARY))
       AND (CAST(x.`product_name` AS BINARY) <=> CAST(y.`product_name` AS BINARY))
       AND (CAST(x.`description` AS BINARY) <=> CAST(y.`description` AS BINARY))
       AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY))
       AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'product_variants' AS tbl, 2000 AS planned, (SELECT COUNT(*) FROM commerceiq.`product_variants`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`product_variants`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`product_variants` x LEFT JOIN commerceiq.`product_variants` y ON x.`variant_id`=y.`variant_id`
     WHERE y.`variant_id` IS NULL OR NOT ((CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`product_id` AS BINARY) <=> CAST(y.`product_id` AS BINARY))
       AND (CAST(x.`sku` AS BINARY) <=> CAST(y.`sku` AS BINARY))
       AND (CAST(x.`size` AS BINARY) <=> CAST(y.`size` AS BINARY))
       AND (CAST(x.`color` AS BINARY) <=> CAST(y.`color` AS BINARY))
       AND (CAST(x.`cost_price` AS BINARY) <=> CAST(y.`cost_price` AS BINARY))
       AND (CAST(x.`selling_price` AS BINARY) <=> CAST(y.`selling_price` AS BINARY))
       AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'suppliers' AS tbl, 100 AS planned, (SELECT COUNT(*) FROM commerceiq.`suppliers`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`suppliers`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`suppliers` x LEFT JOIN commerceiq.`suppliers` y ON x.`supplier_id`=y.`supplier_id`
     WHERE y.`supplier_id` IS NULL OR NOT ((CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
       AND (CAST(x.`supplier_name` AS BINARY) <=> CAST(y.`supplier_name` AS BINARY))
       AND (CAST(x.`email` AS BINARY) <=> CAST(y.`email` AS BINARY))
       AND (CAST(x.`phone` AS BINARY) <=> CAST(y.`phone` AS BINARY))
       AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
       AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
       AND (CAST(x.`created_at` AS BINARY) <=> CAST(y.`created_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'warehouses' AS tbl, 10 AS planned, (SELECT COUNT(*) FROM commerceiq.`warehouses`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`warehouses`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`warehouses` x LEFT JOIN commerceiq.`warehouses` y ON x.`warehouse_id`=y.`warehouse_id`
     WHERE y.`warehouse_id` IS NULL OR NOT ((CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`warehouse_name` AS BINARY) <=> CAST(y.`warehouse_name` AS BINARY))
       AND (CAST(x.`address_line` AS BINARY) <=> CAST(y.`address_line` AS BINARY))
       AND (CAST(x.`city` AS BINARY) <=> CAST(y.`city` AS BINARY))
       AND (CAST(x.`state` AS BINARY) <=> CAST(y.`state` AS BINARY))
       AND (CAST(x.`postal_code` AS BINARY) <=> CAST(y.`postal_code` AS BINARY))
       AND (CAST(x.`is_active` AS BINARY) <=> CAST(y.`is_active` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'supplier_products' AS tbl, 3000 AS planned, (SELECT COUNT(*) FROM commerceiq.`supplier_products`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`supplier_products`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`supplier_products` x LEFT JOIN commerceiq.`supplier_products` y ON x.`supplier_id`=y.`supplier_id` AND x.`variant_id`=y.`variant_id`
     WHERE y.`supplier_id` IS NULL OR NOT ((CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
       AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`supply_price` AS BINARY) <=> CAST(y.`supply_price` AS BINARY))
       AND (CAST(x.`lead_time_days` AS BINARY) <=> CAST(y.`lead_time_days` AS BINARY))
       AND (CAST(x.`minimum_order_quantity` AS BINARY) <=> CAST(y.`minimum_order_quantity` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'orders' AS tbl, 60000 AS planned, (SELECT COUNT(*) FROM commerceiq.`orders`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`orders`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`orders` x LEFT JOIN commerceiq.`orders` y ON x.`order_id`=y.`order_id`
     WHERE y.`order_id` IS NULL OR NOT ((CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
       AND (CAST(x.`customer_id` AS BINARY) <=> CAST(y.`customer_id` AS BINARY))
       AND (CAST(x.`address_id` AS BINARY) <=> CAST(y.`address_id` AS BINARY))
       AND (CAST(x.`request_id` AS BINARY) <=> CAST(y.`request_id` AS BINARY))
       AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
       AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'order_items' AS tbl, 180000 AS planned, (SELECT COUNT(*) FROM commerceiq.`order_items`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`order_items`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`order_items` x LEFT JOIN commerceiq.`order_items` y ON x.`order_item_id`=y.`order_item_id`
     WHERE y.`order_item_id` IS NULL OR NOT ((CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
       AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
       AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
       AND (CAST(x.`unit_price` AS BINARY) <=> CAST(y.`unit_price` AS BINARY))
       AND (CAST(x.`discount_amount` AS BINARY) <=> CAST(y.`discount_amount` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'payments' AS tbl, 60000 AS planned, (SELECT COUNT(*) FROM commerceiq.`payments`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`payments`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`payments` x LEFT JOIN commerceiq.`payments` y ON x.`payment_id`=y.`payment_id`
     WHERE y.`payment_id` IS NULL OR NOT ((CAST(x.`payment_id` AS BINARY) <=> CAST(y.`payment_id` AS BINARY))
       AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
       AND (CAST(x.`transaction_reference` AS BINARY) <=> CAST(y.`transaction_reference` AS BINARY))
       AND (CAST(x.`payment_method` AS BINARY) <=> CAST(y.`payment_method` AS BINARY))
       AND (CAST(x.`payment_type` AS BINARY) <=> CAST(y.`payment_type` AS BINARY))
       AND (CAST(x.`amount` AS BINARY) <=> CAST(y.`amount` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
       AND (CAST(x.`payment_date` AS BINARY) <=> CAST(y.`payment_date` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'shipments' AS tbl, 54000 AS planned, (SELECT COUNT(*) FROM commerceiq.`shipments`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`shipments`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`shipments` x LEFT JOIN commerceiq.`shipments` y ON x.`shipment_id`=y.`shipment_id`
     WHERE y.`shipment_id` IS NULL OR NOT ((CAST(x.`shipment_id` AS BINARY) <=> CAST(y.`shipment_id` AS BINARY))
       AND (CAST(x.`order_id` AS BINARY) <=> CAST(y.`order_id` AS BINARY))
       AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`tracking_number` AS BINARY) <=> CAST(y.`tracking_number` AS BINARY))
       AND (CAST(x.`courier_name` AS BINARY) <=> CAST(y.`courier_name` AS BINARY))
       AND (CAST(x.`shipment_date` AS BINARY) <=> CAST(y.`shipment_date` AS BINARY))
       AND (CAST(x.`delivery_date` AS BINARY) <=> CAST(y.`delivery_date` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'returns' AS tbl, 6000 AS planned, (SELECT COUNT(*) FROM commerceiq.`returns`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`returns`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`returns` x LEFT JOIN commerceiq.`returns` y ON x.`return_id`=y.`return_id`
     WHERE y.`return_id` IS NULL OR NOT ((CAST(x.`return_id` AS BINARY) <=> CAST(y.`return_id` AS BINARY))
       AND (CAST(x.`order_item_id` AS BINARY) <=> CAST(y.`order_item_id` AS BINARY))
       AND (CAST(x.`quantity` AS BINARY) <=> CAST(y.`quantity` AS BINARY))
       AND (CAST(x.`reason` AS BINARY) <=> CAST(y.`reason` AS BINARY))
       AND (CAST(x.`item_condition` AS BINARY) <=> CAST(y.`item_condition` AS BINARY))
       AND (CAST(x.`refund_amount` AS BINARY) <=> CAST(y.`refund_amount` AS BINARY))
       AND (CAST(x.`return_date` AS BINARY) <=> CAST(y.`return_date` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'inventory' AS tbl, 20000 AS planned, (SELECT COUNT(*) FROM commerceiq.`inventory`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`inventory`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`inventory` x LEFT JOIN commerceiq.`inventory` y ON x.`warehouse_id`=y.`warehouse_id` AND x.`variant_id`=y.`variant_id`
     WHERE y.`warehouse_id` IS NULL OR NOT ((CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`on_hand` AS BINARY) <=> CAST(y.`on_hand` AS BINARY))
       AND (CAST(x.`reserved` AS BINARY) <=> CAST(y.`reserved` AS BINARY))
       AND (CAST(x.`safety_stock` AS BINARY) <=> CAST(y.`safety_stock` AS BINARY))
       AND (CAST(x.`updated_at` AS BINARY) <=> CAST(y.`updated_at` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'purchase_orders' AS tbl, 4000 AS planned, (SELECT COUNT(*) FROM commerceiq.`purchase_orders`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`purchase_orders`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`purchase_orders` x LEFT JOIN commerceiq.`purchase_orders` y ON x.`purchase_order_id`=y.`purchase_order_id`
     WHERE y.`purchase_order_id` IS NULL OR NOT ((CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
       AND (CAST(x.`supplier_id` AS BINARY) <=> CAST(y.`supplier_id` AS BINARY))
       AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`order_date` AS BINARY) <=> CAST(y.`order_date` AS BINARY))
       AND (CAST(x.`expected_delivery_date` AS BINARY) <=> CAST(y.`expected_delivery_date` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
       AND (CAST(x.`total_amount` AS BINARY) <=> CAST(y.`total_amount` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'purchase_order_items' AS tbl, 20000 AS planned, (SELECT COUNT(*) FROM commerceiq.`purchase_order_items`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`purchase_order_items`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`purchase_order_items` x LEFT JOIN commerceiq.`purchase_order_items` y ON x.`purchase_order_item_id`=y.`purchase_order_item_id`
     WHERE y.`purchase_order_item_id` IS NULL OR NOT ((CAST(x.`purchase_order_item_id` AS BINARY) <=> CAST(y.`purchase_order_item_id` AS BINARY))
       AND (CAST(x.`purchase_order_id` AS BINARY) <=> CAST(y.`purchase_order_id` AS BINARY))
       AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`ordered_quantity` AS BINARY) <=> CAST(y.`ordered_quantity` AS BINARY))
       AND (CAST(x.`received_quantity` AS BINARY) <=> CAST(y.`received_quantity` AS BINARY))
       AND (CAST(x.`unit_cost` AS BINARY) <=> CAST(y.`unit_cost` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'inventory_movements' AS tbl, 539740 AS planned, (SELECT COUNT(*) FROM commerceiq.`inventory_movements`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`inventory_movements`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`inventory_movements` x LEFT JOIN commerceiq.`inventory_movements` y ON x.`movement_id`=y.`movement_id`
     WHERE y.`movement_id` IS NULL OR NOT ((CAST(x.`movement_id` AS BINARY) <=> CAST(y.`movement_id` AS BINARY))
       AND (CAST(x.`warehouse_id` AS BINARY) <=> CAST(y.`warehouse_id` AS BINARY))
       AND (CAST(x.`variant_id` AS BINARY) <=> CAST(y.`variant_id` AS BINARY))
       AND (CAST(x.`movement_type` AS BINARY) <=> CAST(y.`movement_type` AS BINARY))
       AND (CAST(x.`quantity_change` AS BINARY) <=> CAST(y.`quantity_change` AS BINARY))
       AND (CAST(x.`reserved_change` AS BINARY) <=> CAST(y.`reserved_change` AS BINARY))
       AND (CAST(x.`reference_type` AS BINARY) <=> CAST(y.`reference_type` AS BINARY))
       AND (CAST(x.`reference_id` AS BINARY) <=> CAST(y.`reference_id` AS BINARY))
       AND (CAST(x.`movement_date` AS BINARY) <=> CAST(y.`movement_date` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'etl_job_logs' AS tbl, 1 AS planned, (SELECT COUNT(*) FROM commerceiq.`etl_job_logs`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`etl_job_logs`) AS restored_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`etl_job_logs` x LEFT JOIN commerceiq.`etl_job_logs` y ON x.`job_id`=y.`job_id`
     WHERE y.`job_id` IS NULL OR NOT ((CAST(x.`job_id` AS BINARY) <=> CAST(y.`job_id` AS BINARY))
       AND (CAST(x.`job_name` AS BINARY) <=> CAST(y.`job_name` AS BINARY))
       AND (CAST(x.`started_at` AS BINARY) <=> CAST(y.`started_at` AS BINARY))
       AND (CAST(x.`completed_at` AS BINARY) <=> CAST(y.`completed_at` AS BINARY))
       AND (CAST(x.`rows_processed` AS BINARY) <=> CAST(y.`rows_processed` AS BINARY))
       AND (CAST(x.`status` AS BINARY) <=> CAST(y.`status` AS BINARY))
       AND (CAST(x.`watermark` AS BINARY) <=> CAST(y.`watermark` AS BINARY))
       AND (CAST(x.`error_message` AS BINARY) <=> CAST(y.`error_message` AS BINARY)))) AS unmatched_rows
UNION ALL
SELECT 'audit_logs' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`audit_logs`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`audit_logs`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'customer_rfm_summary' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`customer_rfm_summary`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`customer_rfm_summary`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'daily_inventory_summary' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`daily_inventory_summary`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`daily_inventory_summary`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'daily_sales_summary' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`daily_sales_summary`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`daily_sales_summary`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'demand_forecasts' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`demand_forecasts`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`demand_forecasts`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'model_registry' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`model_registry`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`model_registry`) AS restored_rows,
    0 AS unmatched_rows
UNION ALL
SELECT 'restock_recommendations' AS tbl, 0 AS planned, (SELECT COUNT(*) FROM commerceiq.`restock_recommendations`) AS original_rows,
    (SELECT COUNT(*) FROM commerceiq_restore_1m.`restock_recommendations`) AS restored_rows,
    0 AS unmatched_rows
)
SELECT *, IF(planned=original_rows AND original_rows=restored_rows AND unmatched_rows=0,'PASS','REVIEW') AS result
FROM restore_results ORDER BY tbl;
SELECT job_id, job_name, rows_processed, status
FROM commerceiq_restore_1m.etl_job_logs WHERE job_id=4;
COMMIT;
