-- =========================================================
-- Project   : CommerceIQ
-- Day       : 04 - Scale and Data Quality
-- Task      : Baseline Record Count Verification
-- Database  : MySQL 8.0
-- Purpose   : Capture exact row counts before scaling
-- =========================================================

USE commerceiq;

-- =========================================================
-- 1. Exact record counts for all 18 core tables
-- =========================================================

WITH baseline_counts AS
(
    -- Master Data

    SELECT
        1 AS id,
        'customers' AS table_name,
        COUNT(*) AS actual_rows,
        100000 AS target_rows
    FROM customers

    UNION ALL

    SELECT 2, 'customer_addresses', COUNT(*), 150000
    FROM customer_addresses

    UNION ALL

    SELECT 3, 'categories', COUNT(*), 50
    FROM categories

    UNION ALL

    SELECT 4, 'brands', COUNT(*), 100
    FROM brands

    UNION ALL

    SELECT 5, 'products', COUNT(*), 5000
    FROM products

    UNION ALL

    SELECT 6, 'product_variants', COUNT(*), 10000
    FROM product_variants

    UNION ALL

    SELECT 7, 'suppliers', COUNT(*), 500
    FROM suppliers

    UNION ALL

    SELECT 8, 'warehouses', COUNT(*), 10
    FROM warehouses

    UNION ALL

    SELECT 9, 'supplier_products', COUNT(*), 15000
    FROM supplier_products

    -- Transaction Data

    UNION ALL

    SELECT 10, 'orders', COUNT(*), 500000
    FROM orders

    UNION ALL

    SELECT 11, 'order_items', COUNT(*), 1500000
    FROM order_items

    UNION ALL

    SELECT 12, 'payments', COUNT(*), 500000
    FROM payments

    UNION ALL

    SELECT 13, 'shipments', COUNT(*), 450000
    FROM shipments

    UNION ALL

    SELECT 14, 'returns', COUNT(*), 50000
    FROM `returns`

    UNION ALL

    SELECT 15, 'purchase_orders', COUNT(*), 20000
    FROM purchase_orders

    UNION ALL

    SELECT 16, 'purchase_order_items', COUNT(*), 100000
    FROM purchase_order_items

    -- Inventory Data

    UNION ALL

    SELECT 17, 'inventory', COUNT(*), 100000
    FROM inventory

    UNION ALL

    SELECT 18, 'inventory_movements', COUNT(*), 2000000
    FROM inventory_movements
),

-- Calculate grand total

combined_counts AS
(
    SELECT
        id,
        table_name,
        actual_rows,
        target_rows
    FROM baseline_counts

    UNION ALL

    SELECT
        19,
        'GRAND TOTAL',
        SUM(actual_rows),
        SUM(target_rows)
    FROM baseline_counts
)

-- =========================================================
-- 2. Generate baseline comparison report
-- =========================================================

SELECT
    id,
    table_name,
    actual_rows,
    target_rows,

    target_rows - actual_rows AS target_gap,

    ROUND(
        actual_rows * 100.0 / NULLIF(target_rows, 0),
        2
    ) AS completion_percentage,

    CASE
        WHEN actual_rows = 0
            THEN 'EMPTY'

        WHEN actual_rows < target_rows
            THEN 'BELOW TARGET'

        WHEN actual_rows = target_rows
            THEN 'TARGET MET'

        ELSE 'ABOVE TARGET'
    END AS load_status

FROM combined_counts

ORDER BY id;

-- =========================================================
-- 3. Capture verification timestamp
-- =========================================================

SELECT
    NOW() AS baseline_verification_time,
    DATABASE() AS database_name;