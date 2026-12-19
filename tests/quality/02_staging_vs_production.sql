-- ============================================================
-- Project     : CommerceIQ
-- Day         : 04 - Scale and Data Quality
-- Task        : Staging vs Production Validation
-- File        : 02_staging_vs_production.sql
-- Database    : MySQL 8.0
-- Purpose     : Compare exact source and target row counts
-- ============================================================

USE commerceiq;

-- ============================================================
-- 1. Compare all 18 staging and production tables
-- ============================================================

WITH row_comparison AS
(
    -- MASTER DATA

    SELECT
        1 AS id,
        'customers' AS table_name,

        (SELECT COUNT(*)
         FROM commerceiq_staging.customers) AS staging_rows,

        (SELECT COUNT(*)
         FROM commerceiq.customers) AS production_rows

    UNION ALL

    SELECT
        2, 'customer_addresses',
        (SELECT COUNT(*) FROM commerceiq_staging.customer_addresses),
        (SELECT COUNT(*) FROM commerceiq.customer_addresses)

    UNION ALL

    SELECT
        3, 'categories',
        (SELECT COUNT(*) FROM commerceiq_staging.categories),
        (SELECT COUNT(*) FROM commerceiq.categories)

    UNION ALL

    SELECT
        4, 'brands',
        (SELECT COUNT(*) FROM commerceiq_staging.brands),
        (SELECT COUNT(*) FROM commerceiq.brands)

    UNION ALL

    SELECT
        5, 'products',
        (SELECT COUNT(*) FROM commerceiq_staging.products),
        (SELECT COUNT(*) FROM commerceiq.products)

    UNION ALL

    SELECT
        6, 'product_variants',
        (SELECT COUNT(*) FROM commerceiq_staging.product_variants),
        (SELECT COUNT(*) FROM commerceiq.product_variants)

    UNION ALL

    SELECT
        7, 'suppliers',
        (SELECT COUNT(*) FROM commerceiq_staging.suppliers),
        (SELECT COUNT(*) FROM commerceiq.suppliers)

    UNION ALL

    SELECT
        8, 'warehouses',
        (SELECT COUNT(*) FROM commerceiq_staging.warehouses),
        (SELECT COUNT(*) FROM commerceiq.warehouses)

    UNION ALL

    SELECT
        9, 'supplier_products',
        (SELECT COUNT(*) FROM commerceiq_staging.supplier_products),
        (SELECT COUNT(*) FROM commerceiq.supplier_products)

    -- TRANSACTION DATA

    UNION ALL

    SELECT
        10, 'orders',
        (SELECT COUNT(*) FROM commerceiq_staging.orders),
        (SELECT COUNT(*) FROM commerceiq.orders)

    UNION ALL

    SELECT
        11, 'order_items',
        (SELECT COUNT(*) FROM commerceiq_staging.order_items),
        (SELECT COUNT(*) FROM commerceiq.order_items)

    UNION ALL

    SELECT
        12, 'payments',
        (SELECT COUNT(*) FROM commerceiq_staging.payments),
        (SELECT COUNT(*) FROM commerceiq.payments)

    UNION ALL

    SELECT
        13, 'shipments',
        (SELECT COUNT(*) FROM commerceiq_staging.shipments),
        (SELECT COUNT(*) FROM commerceiq.shipments)

    UNION ALL

    SELECT
        14, 'returns',
        (SELECT COUNT(*) FROM commerceiq_staging.`returns`),
        (SELECT COUNT(*) FROM commerceiq.`returns`)

    UNION ALL

    SELECT
        15, 'purchase_orders',
        (SELECT COUNT(*) FROM commerceiq_staging.purchase_orders),
        (SELECT COUNT(*) FROM commerceiq.purchase_orders)

    UNION ALL

    SELECT
        16, 'purchase_order_items',
        (SELECT COUNT(*) FROM commerceiq_staging.purchase_order_items),
        (SELECT COUNT(*) FROM commerceiq.purchase_order_items)

    -- INVENTORY DATA

    UNION ALL

    SELECT
        17, 'inventory',
        (SELECT COUNT(*) FROM commerceiq_staging.inventory),
        (SELECT COUNT(*) FROM commerceiq.inventory)

    UNION ALL

    SELECT
        18, 'inventory_movements',
        (SELECT COUNT(*) FROM commerceiq_staging.inventory_movements),
        (SELECT COUNT(*) FROM commerceiq.inventory_movements)
),

-- ============================================================
-- 2. Calculate grand total and mismatched table count
-- ============================================================

comparison_report AS
(
    SELECT
        id,
        table_name,
        staging_rows,
        production_rows,

        CASE
            WHEN staging_rows <> production_rows THEN 1
            ELSE 0
        END AS mismatch_count

    FROM row_comparison

    UNION ALL

    SELECT
        19,
        'GRAND TOTAL',
        SUM(staging_rows),
        SUM(production_rows),
        SUM(staging_rows <> production_rows)

    FROM row_comparison
)

-- ============================================================
-- 3. Generate reconciliation report
-- ============================================================

SELECT
    id,
    table_name,
    staging_rows,
    production_rows,

    staging_rows - production_rows AS row_difference,

    ROUND(
        production_rows * 100.0 / NULLIF(staging_rows, 0),
        2
    ) AS row_count_ratio_pct,

    mismatch_count,

    CASE
        WHEN id = 19 AND mismatch_count > 0
            THEN 'FAIL - TABLE MISMATCH'

        WHEN staging_rows = 0 AND production_rows = 0
            THEN 'REVIEW - BOTH EMPTY'

        WHEN staging_rows = production_rows
            THEN 'PASS'

        WHEN staging_rows > production_rows
            THEN 'FAIL - FEWER TARGET ROWS'

        ELSE 'FAIL - EXTRA TARGET ROWS'
    END AS validation_status

FROM comparison_report

ORDER BY id;

-- ============================================================
-- 4. Verify validation timestamp
-- ============================================================

SELECT
    NOW() AS validation_timestamp,
    DATABASE() AS current_database,
    @@foreign_key_checks AS foreign_key_checks;

-- ============================================================
-- 5. Review existing ETL job logs
-- ============================================================

SELECT *
FROM commerceiq.etl_job_logs
LIMIT 10;