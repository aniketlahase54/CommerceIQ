-- CommerceIQ | Day 4 | MySQL 8.0 | Run in a fresh session while ingestion is idle.
-- Requires SELECT on both schemas. No writes to tables. Run the whole file.
-- The 18 tables should already have passed the 100K baseline comparison.
-- Review any errors or empty reports. This script does not write ETL history.
USE commerceiq;

-- 1. Staging PK issues = NULL keys plus duplicate surplus. An empty table needs review.
WITH checks_by_rule AS (
    SELECT 'brands' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `brand_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `brand_id`) AS issues
    FROM commerceiq_staging.`brands`
    UNION ALL
    SELECT 'categories' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `category_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `category_id`) AS issues
    FROM commerceiq_staging.`categories`
    UNION ALL
    SELECT 'customer_addresses' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `address_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `address_id`) AS issues
    FROM commerceiq_staging.`customer_addresses`
    UNION ALL
    SELECT 'customers' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `customer_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `customer_id`) AS issues
    FROM commerceiq_staging.`customers`
    UNION ALL
    SELECT 'inventory' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `warehouse_id` IS NULL OR `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `warehouse_id`, `variant_id`) AS issues
    FROM commerceiq_staging.`inventory`
    UNION ALL
    SELECT 'inventory_movements' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `movement_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `movement_id`) AS issues
    FROM commerceiq_staging.`inventory_movements`
    UNION ALL
    SELECT 'order_items' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `order_item_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `order_item_id`) AS issues
    FROM commerceiq_staging.`order_items`
    UNION ALL
    SELECT 'orders' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `order_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `order_id`) AS issues
    FROM commerceiq_staging.`orders`
    UNION ALL
    SELECT 'payments' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `payment_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `payment_id`) AS issues
    FROM commerceiq_staging.`payments`
    UNION ALL
    SELECT 'product_variants' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `variant_id`) AS issues
    FROM commerceiq_staging.`product_variants`
    UNION ALL
    SELECT 'products' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `product_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `product_id`) AS issues
    FROM commerceiq_staging.`products`
    UNION ALL
    SELECT 'purchase_order_items' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `purchase_order_item_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `purchase_order_item_id`) AS issues
    FROM commerceiq_staging.`purchase_order_items`
    UNION ALL
    SELECT 'purchase_orders' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `purchase_order_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `purchase_order_id`) AS issues
    FROM commerceiq_staging.`purchase_orders`
    UNION ALL
    SELECT 'returns' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `return_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `return_id`) AS issues
    FROM commerceiq_staging.`returns`
    UNION ALL
    SELECT 'shipments' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `shipment_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `shipment_id`) AS issues
    FROM commerceiq_staging.`shipments`
    UNION ALL
    SELECT 'supplier_products' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `supplier_id` IS NULL OR `variant_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `supplier_id`, `variant_id`) AS issues
    FROM commerceiq_staging.`supplier_products`
    UNION ALL
    SELECT 'suppliers' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `supplier_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `supplier_id`) AS issues
    FROM commerceiq_staging.`suppliers`
    UNION ALL
    SELECT 'warehouses' AS rule_name, COUNT(*) AS row_total,
           COUNT(CASE WHEN `warehouse_id` IS NULL THEN 1 END) AS null_keys,
           COUNT(*) - COUNT(DISTINCT `warehouse_id`) AS issues
    FROM commerceiq_staging.`warehouses`
)
SELECT *, CASE WHEN row_total > 0 AND issues = 0 THEN 'PASS' ELSE 'REVIEW' END AS result
FROM checks_by_rule ORDER BY issues DESC, rule_name;

-- 2. Compare keys in both directions and non-key values under MySQL column collations. Interpret after section 1 passes.
WITH checks_by_rule AS (
    SELECT 'brands' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`brands` x
          LEFT JOIN commerceiq.`brands` y ON x.`brand_id` = y.`brand_id` WHERE y.`brand_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`brands` y
          LEFT JOIN commerceiq_staging.`brands` x ON x.`brand_id` = y.`brand_id` WHERE x.`brand_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`brands` x
          JOIN commerceiq.`brands` y ON x.`brand_id` = y.`brand_id`
          WHERE NOT (x.`brand_name` <=> y.`brand_name` AND x.`description` <=> y.`description` AND x.`created_at` <=> y.`created_at`)) d
    UNION ALL
    SELECT 'categories' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`categories` x
          LEFT JOIN commerceiq.`categories` y ON x.`category_id` = y.`category_id` WHERE y.`category_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`categories` y
          LEFT JOIN commerceiq_staging.`categories` x ON x.`category_id` = y.`category_id` WHERE x.`category_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`categories` x
          JOIN commerceiq.`categories` y ON x.`category_id` = y.`category_id`
          WHERE NOT (x.`category_name` <=> y.`category_name` AND x.`description` <=> y.`description` AND x.`created_at` <=> y.`created_at`)) d
    UNION ALL
    SELECT 'customer_addresses' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`customer_addresses` x
          LEFT JOIN commerceiq.`customer_addresses` y ON x.`address_id` = y.`address_id` WHERE y.`address_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`customer_addresses` y
          LEFT JOIN commerceiq_staging.`customer_addresses` x ON x.`address_id` = y.`address_id` WHERE x.`address_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`customer_addresses` x
          JOIN commerceiq.`customer_addresses` y ON x.`address_id` = y.`address_id`
          WHERE NOT (x.`customer_id` <=> y.`customer_id` AND x.`address_type` <=> y.`address_type` AND x.`address_line` <=> y.`address_line` AND x.`city` <=> y.`city` AND x.`state` <=> y.`state` AND x.`postal_code` <=> y.`postal_code` AND x.`country` <=> y.`country` AND x.`is_default` <=> y.`is_default`)) d
    UNION ALL
    SELECT 'customers' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`customers` x
          LEFT JOIN commerceiq.`customers` y ON x.`customer_id` = y.`customer_id` WHERE y.`customer_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`customers` y
          LEFT JOIN commerceiq_staging.`customers` x ON x.`customer_id` = y.`customer_id` WHERE x.`customer_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`customers` x
          JOIN commerceiq.`customers` y ON x.`customer_id` = y.`customer_id`
          WHERE NOT (x.`full_name` <=> y.`full_name` AND x.`email` <=> y.`email` AND x.`phone` <=> y.`phone` AND x.`created_at` <=> y.`created_at`)) d
    UNION ALL
    SELECT 'inventory' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`inventory` x
          LEFT JOIN commerceiq.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id` WHERE y.`warehouse_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`inventory` y
          LEFT JOIN commerceiq_staging.`inventory` x ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id` WHERE x.`warehouse_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`inventory` x
          JOIN commerceiq.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id`
          WHERE NOT (x.`on_hand` <=> y.`on_hand` AND x.`reserved` <=> y.`reserved` AND x.`safety_stock` <=> y.`safety_stock` AND x.`updated_at` <=> y.`updated_at`)) d
    UNION ALL
    SELECT 'inventory_movements' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`inventory_movements` x
          LEFT JOIN commerceiq.`inventory_movements` y ON x.`movement_id` = y.`movement_id` WHERE y.`movement_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`inventory_movements` y
          LEFT JOIN commerceiq_staging.`inventory_movements` x ON x.`movement_id` = y.`movement_id` WHERE x.`movement_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`inventory_movements` x
          JOIN commerceiq.`inventory_movements` y ON x.`movement_id` = y.`movement_id`
          WHERE NOT (x.`warehouse_id` <=> y.`warehouse_id` AND x.`variant_id` <=> y.`variant_id` AND x.`movement_type` <=> y.`movement_type` AND x.`quantity_change` <=> y.`quantity_change` AND x.`reserved_change` <=> y.`reserved_change` AND x.`reference_type` <=> y.`reference_type` AND x.`reference_id` <=> y.`reference_id` AND x.`movement_date` <=> y.`movement_date`)) d
    UNION ALL
    SELECT 'order_items' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`order_items` x
          LEFT JOIN commerceiq.`order_items` y ON x.`order_item_id` = y.`order_item_id` WHERE y.`order_item_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`order_items` y
          LEFT JOIN commerceiq_staging.`order_items` x ON x.`order_item_id` = y.`order_item_id` WHERE x.`order_item_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`order_items` x
          JOIN commerceiq.`order_items` y ON x.`order_item_id` = y.`order_item_id`
          WHERE NOT (x.`order_id` <=> y.`order_id` AND x.`variant_id` <=> y.`variant_id` AND x.`warehouse_id` <=> y.`warehouse_id` AND x.`quantity` <=> y.`quantity` AND x.`unit_price` <=> y.`unit_price` AND x.`discount_amount` <=> y.`discount_amount`)) d
    UNION ALL
    SELECT 'orders' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`orders` x
          LEFT JOIN commerceiq.`orders` y ON x.`order_id` = y.`order_id` WHERE y.`order_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`orders` y
          LEFT JOIN commerceiq_staging.`orders` x ON x.`order_id` = y.`order_id` WHERE x.`order_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`orders` x
          JOIN commerceiq.`orders` y ON x.`order_id` = y.`order_id`
          WHERE NOT (x.`customer_id` <=> y.`customer_id` AND x.`address_id` <=> y.`address_id` AND x.`request_id` <=> y.`request_id` AND x.`order_date` <=> y.`order_date` AND x.`status` <=> y.`status` AND x.`total_amount` <=> y.`total_amount`)) d
    UNION ALL
    SELECT 'payments' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`payments` x
          LEFT JOIN commerceiq.`payments` y ON x.`payment_id` = y.`payment_id` WHERE y.`payment_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`payments` y
          LEFT JOIN commerceiq_staging.`payments` x ON x.`payment_id` = y.`payment_id` WHERE x.`payment_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`payments` x
          JOIN commerceiq.`payments` y ON x.`payment_id` = y.`payment_id`
          WHERE NOT (x.`order_id` <=> y.`order_id` AND x.`transaction_reference` <=> y.`transaction_reference` AND x.`payment_method` <=> y.`payment_method` AND x.`payment_type` <=> y.`payment_type` AND x.`amount` <=> y.`amount` AND x.`status` <=> y.`status` AND x.`payment_date` <=> y.`payment_date`)) d
    UNION ALL
    SELECT 'product_variants' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`product_variants` x
          LEFT JOIN commerceiq.`product_variants` y ON x.`variant_id` = y.`variant_id` WHERE y.`variant_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`product_variants` y
          LEFT JOIN commerceiq_staging.`product_variants` x ON x.`variant_id` = y.`variant_id` WHERE x.`variant_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`product_variants` x
          JOIN commerceiq.`product_variants` y ON x.`variant_id` = y.`variant_id`
          WHERE NOT (x.`product_id` <=> y.`product_id` AND x.`sku` <=> y.`sku` AND x.`size` <=> y.`size` AND x.`color` <=> y.`color` AND x.`cost_price` <=> y.`cost_price` AND x.`selling_price` <=> y.`selling_price` AND x.`is_active` <=> y.`is_active`)) d
    UNION ALL
    SELECT 'products' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`products` x
          LEFT JOIN commerceiq.`products` y ON x.`product_id` = y.`product_id` WHERE y.`product_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`products` y
          LEFT JOIN commerceiq_staging.`products` x ON x.`product_id` = y.`product_id` WHERE x.`product_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`products` x
          JOIN commerceiq.`products` y ON x.`product_id` = y.`product_id`
          WHERE NOT (x.`category_id` <=> y.`category_id` AND x.`brand_id` <=> y.`brand_id` AND x.`product_name` <=> y.`product_name` AND x.`description` <=> y.`description` AND x.`is_active` <=> y.`is_active` AND x.`created_at` <=> y.`created_at`)) d
    UNION ALL
    SELECT 'purchase_order_items' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`purchase_order_items` x
          LEFT JOIN commerceiq.`purchase_order_items` y ON x.`purchase_order_item_id` = y.`purchase_order_item_id` WHERE y.`purchase_order_item_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`purchase_order_items` y
          LEFT JOIN commerceiq_staging.`purchase_order_items` x ON x.`purchase_order_item_id` = y.`purchase_order_item_id` WHERE x.`purchase_order_item_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`purchase_order_items` x
          JOIN commerceiq.`purchase_order_items` y ON x.`purchase_order_item_id` = y.`purchase_order_item_id`
          WHERE NOT (x.`purchase_order_id` <=> y.`purchase_order_id` AND x.`variant_id` <=> y.`variant_id` AND x.`ordered_quantity` <=> y.`ordered_quantity` AND x.`received_quantity` <=> y.`received_quantity` AND x.`unit_cost` <=> y.`unit_cost`)) d
    UNION ALL
    SELECT 'purchase_orders' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`purchase_orders` x
          LEFT JOIN commerceiq.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id` WHERE y.`purchase_order_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`purchase_orders` y
          LEFT JOIN commerceiq_staging.`purchase_orders` x ON x.`purchase_order_id` = y.`purchase_order_id` WHERE x.`purchase_order_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`purchase_orders` x
          JOIN commerceiq.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id`
          WHERE NOT (x.`supplier_id` <=> y.`supplier_id` AND x.`warehouse_id` <=> y.`warehouse_id` AND x.`order_date` <=> y.`order_date` AND x.`expected_delivery_date` <=> y.`expected_delivery_date` AND x.`status` <=> y.`status` AND x.`total_amount` <=> y.`total_amount`)) d
    UNION ALL
    SELECT 'returns' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`returns` x
          LEFT JOIN commerceiq.`returns` y ON x.`return_id` = y.`return_id` WHERE y.`return_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`returns` y
          LEFT JOIN commerceiq_staging.`returns` x ON x.`return_id` = y.`return_id` WHERE x.`return_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`returns` x
          JOIN commerceiq.`returns` y ON x.`return_id` = y.`return_id`
          WHERE NOT (x.`order_item_id` <=> y.`order_item_id` AND x.`quantity` <=> y.`quantity` AND x.`reason` <=> y.`reason` AND x.`item_condition` <=> y.`item_condition` AND x.`refund_amount` <=> y.`refund_amount` AND x.`return_date` <=> y.`return_date` AND x.`status` <=> y.`status`)) d
    UNION ALL
    SELECT 'shipments' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`shipments` x
          LEFT JOIN commerceiq.`shipments` y ON x.`shipment_id` = y.`shipment_id` WHERE y.`shipment_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`shipments` y
          LEFT JOIN commerceiq_staging.`shipments` x ON x.`shipment_id` = y.`shipment_id` WHERE x.`shipment_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`shipments` x
          JOIN commerceiq.`shipments` y ON x.`shipment_id` = y.`shipment_id`
          WHERE NOT (x.`order_id` <=> y.`order_id` AND x.`warehouse_id` <=> y.`warehouse_id` AND x.`tracking_number` <=> y.`tracking_number` AND x.`courier_name` <=> y.`courier_name` AND x.`shipment_date` <=> y.`shipment_date` AND x.`delivery_date` <=> y.`delivery_date` AND x.`status` <=> y.`status`)) d
    UNION ALL
    SELECT 'supplier_products' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`supplier_products` x
          LEFT JOIN commerceiq.`supplier_products` y ON x.`supplier_id` = y.`supplier_id` AND x.`variant_id` = y.`variant_id` WHERE y.`supplier_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`supplier_products` y
          LEFT JOIN commerceiq_staging.`supplier_products` x ON x.`supplier_id` = y.`supplier_id` AND x.`variant_id` = y.`variant_id` WHERE x.`supplier_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`supplier_products` x
          JOIN commerceiq.`supplier_products` y ON x.`supplier_id` = y.`supplier_id` AND x.`variant_id` = y.`variant_id`
          WHERE NOT (x.`supply_price` <=> y.`supply_price` AND x.`lead_time_days` <=> y.`lead_time_days` AND x.`minimum_order_quantity` <=> y.`minimum_order_quantity`)) d
    UNION ALL
    SELECT 'suppliers' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`suppliers` x
          LEFT JOIN commerceiq.`suppliers` y ON x.`supplier_id` = y.`supplier_id` WHERE y.`supplier_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`suppliers` y
          LEFT JOIN commerceiq_staging.`suppliers` x ON x.`supplier_id` = y.`supplier_id` WHERE x.`supplier_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`suppliers` x
          JOIN commerceiq.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
          WHERE NOT (x.`supplier_name` <=> y.`supplier_name` AND x.`email` <=> y.`email` AND x.`phone` <=> y.`phone` AND x.`city` <=> y.`city` AND x.`state` <=> y.`state` AND x.`created_at` <=> y.`created_at`)) d
    UNION ALL
    SELECT 'warehouses' AS rule_name, m.missing_core, e.extra_core, d.changed_rows,
           m.missing_core + e.extra_core + d.changed_rows AS issues
    FROM (SELECT COUNT(*) AS missing_core FROM commerceiq_staging.`warehouses` x
          LEFT JOIN commerceiq.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id` WHERE y.`warehouse_id` IS NULL) m
    CROSS JOIN (SELECT COUNT(*) AS extra_core FROM commerceiq.`warehouses` y
          LEFT JOIN commerceiq_staging.`warehouses` x ON x.`warehouse_id` = y.`warehouse_id` WHERE x.`warehouse_id` IS NULL) e
    CROSS JOIN (SELECT COUNT(*) AS changed_rows FROM commerceiq_staging.`warehouses` x
          JOIN commerceiq.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
          WHERE NOT (x.`warehouse_name` <=> y.`warehouse_name` AND x.`address_line` <=> y.`address_line` AND x.`city` <=> y.`city` AND x.`state` <=> y.`state` AND x.`postal_code` <=> y.`postal_code` AND x.`is_active` <=> y.`is_active`)) d
)
SELECT *, CASE WHEN issues = 0 THEN 'PASS' ELSE 'REVIEW' END AS result
FROM checks_by_rule ORDER BY issues DESC, rule_name;

-- 3. Orphan rows in staging. Composite relationships are checked as a pair.
WITH checks_by_rule AS (
    SELECT 'customer_addresses -> customers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`customer_addresses` x LEFT JOIN commerceiq_staging.`customers` y ON x.`customer_id` = y.`customer_id`
    WHERE x.`customer_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'inventory -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`inventory` x LEFT JOIN commerceiq_staging.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'inventory -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`inventory` x LEFT JOIN commerceiq_staging.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'inventory_movements -> inventory' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`inventory_movements` x LEFT JOIN commerceiq_staging.`inventory` y ON x.`warehouse_id` = y.`warehouse_id` AND x.`variant_id` = y.`variant_id`
    WHERE x.`warehouse_id` IS NOT NULL AND x.`variant_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'order_items -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`order_items` x LEFT JOIN commerceiq_staging.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'order_items -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`order_items` x LEFT JOIN commerceiq_staging.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'order_items -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`order_items` x LEFT JOIN commerceiq_staging.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'orders -> customers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`orders` x LEFT JOIN commerceiq_staging.`customers` y ON x.`customer_id` = y.`customer_id`
    WHERE x.`customer_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'orders -> customer_addresses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`orders` x LEFT JOIN commerceiq_staging.`customer_addresses` y ON x.`customer_id` = y.`customer_id` AND x.`address_id` = y.`address_id`
    WHERE x.`customer_id` IS NOT NULL AND x.`address_id` IS NOT NULL AND y.`customer_id` IS NULL
    UNION ALL
    SELECT 'payments -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`payments` x LEFT JOIN commerceiq_staging.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'product_variants -> products' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`product_variants` x LEFT JOIN commerceiq_staging.`products` y ON x.`product_id` = y.`product_id`
    WHERE x.`product_id` IS NOT NULL AND y.`product_id` IS NULL
    UNION ALL
    SELECT 'products -> brands' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`products` x LEFT JOIN commerceiq_staging.`brands` y ON x.`brand_id` = y.`brand_id`
    WHERE x.`brand_id` IS NOT NULL AND y.`brand_id` IS NULL
    UNION ALL
    SELECT 'products -> categories' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`products` x LEFT JOIN commerceiq_staging.`categories` y ON x.`category_id` = y.`category_id`
    WHERE x.`category_id` IS NOT NULL AND y.`category_id` IS NULL
    UNION ALL
    SELECT 'purchase_order_items -> purchase_orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`purchase_order_items` x LEFT JOIN commerceiq_staging.`purchase_orders` y ON x.`purchase_order_id` = y.`purchase_order_id`
    WHERE x.`purchase_order_id` IS NOT NULL AND y.`purchase_order_id` IS NULL
    UNION ALL
    SELECT 'purchase_order_items -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`purchase_order_items` x LEFT JOIN commerceiq_staging.`product_variants` y ON x.`variant_id` = y.`variant_id`
    WHERE x.`variant_id` IS NOT NULL AND y.`variant_id` IS NULL
    UNION ALL
    SELECT 'purchase_orders -> suppliers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`purchase_orders` x LEFT JOIN commerceiq_staging.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
    WHERE x.`supplier_id` IS NOT NULL AND y.`supplier_id` IS NULL
    UNION ALL
    SELECT 'purchase_orders -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`purchase_orders` x LEFT JOIN commerceiq_staging.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'returns -> order_items' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`returns` x LEFT JOIN commerceiq_staging.`order_items` y ON x.`order_item_id` = y.`order_item_id`
    WHERE x.`order_item_id` IS NOT NULL AND y.`order_item_id` IS NULL
    UNION ALL
    SELECT 'shipments -> orders' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`shipments` x LEFT JOIN commerceiq_staging.`orders` y ON x.`order_id` = y.`order_id`
    WHERE x.`order_id` IS NOT NULL AND y.`order_id` IS NULL
    UNION ALL
    SELECT 'shipments -> warehouses' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`shipments` x LEFT JOIN commerceiq_staging.`warehouses` y ON x.`warehouse_id` = y.`warehouse_id`
    WHERE x.`warehouse_id` IS NOT NULL AND y.`warehouse_id` IS NULL
    UNION ALL
    SELECT 'supplier_products -> suppliers' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`supplier_products` x LEFT JOIN commerceiq_staging.`suppliers` y ON x.`supplier_id` = y.`supplier_id`
    WHERE x.`supplier_id` IS NOT NULL AND y.`supplier_id` IS NULL
    UNION ALL
    SELECT 'supplier_products -> product_variants' AS rule_name, COUNT(*) AS issues
    FROM commerceiq_staging.`supplier_products` x LEFT JOIN commerceiq_staging.`product_variants` y ON x.`variant_id` = y.`variant_id`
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
    'SELECT ''', c.TABLE_NAME, '.', c.COLUMN_NAME, ''' AS required_field, COUNT(*) AS null_rows FROM commerceiq_staging.`',
    c.TABLE_NAME, '` WHERE `', c.COLUMN_NAME, '` IS NULL')
    ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION SEPARATOR ' UNION ALL ')
INTO @null_sql
FROM information_schema.COLUMNS c
JOIN information_schema.TABLES t ON t.TABLE_SCHEMA = 'commerceiq_staging'
 AND t.TABLE_NAME = c.TABLE_NAME
WHERE c.TABLE_SCHEMA = 'commerceiq' AND c.IS_NULLABLE = 'NO'
 AND c.TABLE_NAME REGEXP '^[a-zA-Z0-9_]+$' AND c.COLUMN_NAME REGEXP '^[a-zA-Z0-9_]+$';

SET @null_sql = CONCAT('SELECT COUNT(*) AS fields_checked, SUM(null_rows) AS null_cells, GROUP_CONCAT(IF(null_rows > 0, required_field, NULL)) AS affected_fields, CASE WHEN SUM(null_rows) = 0 THEN ''PASS'' ELSE ''REVIEW'' END AS result FROM (', @null_sql, ') n');
PREPARE check_required FROM @null_sql;
EXECUTE check_required;
DEALLOCATE PREPARE check_required;

SELECT GROUP_CONCAT(CONCAT(
    'SELECT ''', tbl, '.', idx, ''' AS business_key, COUNT(*) AS duplicate_groups FROM (SELECT 1 AS marker FROM commerceiq_staging.`',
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
    JOIN information_schema.TABLES st ON st.TABLE_SCHEMA = 'commerceiq_staging' AND st.TABLE_NAME = k.TABLE_NAME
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
