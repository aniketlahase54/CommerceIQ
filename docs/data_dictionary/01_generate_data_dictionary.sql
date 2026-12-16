-- ============================================================
-- Project: CommerceIQ
-- Module: Database Documentation
-- File: 01_generate_data_dictionary.sql
-- Purpose: Extract complete physical database metadata
-- Database: MySQL 8.0
-- ============================================================
USE commerceiq;

-- ============================================================
-- SECTION 01: DATABASE INFORMATION
-- ============================================================
SELECT
    SCHEMA_NAME AS database_name,
    DEFAULT_CHARACTER_SET_NAME AS character_set,
    DEFAULT_COLLATION_NAME AS collation_name,
    VERSION () AS mysql_version
FROM
    information_schema.SCHEMATA
WHERE
    SCHEMA_NAME = DATABASE ();

-- ============================================================
-- SECTION 02: DATABASE SUMMARY
-- ============================================================
SELECT
    DATABASE () AS database_name,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.TABLES
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND TABLE_TYPE = 'BASE TABLE'
    ) AS total_tables,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.COLUMNS
        WHERE
            TABLE_SCHEMA = DATABASE ()
    ) AS total_columns,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
    ) AS total_constraints;

-- ============================================================
-- SECTION 03: TABLE-LEVEL DATA DICTIONARY
-- ============================================================
SELECT
    t.TABLE_NAME AS table_name,
    CASE
        WHEN t.TABLE_NAME IN (
            'customers',
            'customer_addresses',
            'categories',
            'brands',
            'products',
            'product_variants',
            'suppliers',
            'warehouses',
            'supplier_products'
        ) THEN 'Master Data'
        WHEN t.TABLE_NAME IN (
            'orders',
            'order_items',
            'payments',
            'shipments',
            'returns',
            'purchase_orders',
            'purchase_order_items'
        ) THEN 'Transaction Data'
        WHEN t.TABLE_NAME IN ('inventory', 'inventory_movements') THEN 'Inventory Management'
        WHEN t.TABLE_NAME IN (
            'daily_sales_summary',
            'daily_inventory_summary',
            'customer_rfm_summary'
        ) THEN 'Analytics'
        WHEN t.TABLE_NAME IN (
            'demand_forecasts',
            'restock_recommendations',
            'model_registry'
        ) THEN 'Machine Learning'
        WHEN t.TABLE_NAME IN ('audit_logs', 'etl_job_logs') THEN 'System Management'
        ELSE 'Other'
    END AS business_module,
    t.ENGINE AS storage_engine,
    t.TABLE_COLLATION AS table_collation,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.COLUMNS c
        WHERE
            c.TABLE_SCHEMA = t.TABLE_SCHEMA
            AND c.TABLE_NAME = t.TABLE_NAME
    ) AS total_columns,
    CASE t.TABLE_NAME
        WHEN 'customers' THEN 'Stores customer profiles and contact details'
        WHEN 'customer_addresses' THEN 'Stores customer delivery and billing addresses'
        WHEN 'categories' THEN 'Stores product categories'
        WHEN 'brands' THEN 'Stores product brand information'
        WHEN 'products' THEN 'Stores product-level master information'
        WHEN 'product_variants' THEN 'Stores SKU-level product variations and prices'
        WHEN 'suppliers' THEN 'Stores supplier information'
        WHEN 'warehouses' THEN 'Stores warehouse locations and status'
        WHEN 'supplier_products' THEN 'Maps suppliers to product variants and supply terms'
        WHEN 'orders' THEN 'Stores customer order headers'
        WHEN 'order_items' THEN 'Stores individual items within customer orders'
        WHEN 'payments' THEN 'Stores payment and refund transactions'
        WHEN 'shipments' THEN 'Tracks order shipment and delivery information'
        WHEN 'returns' THEN 'Stores returned order items and refund details'
        WHEN 'inventory' THEN 'Maintains warehouse-wise SKU stock balances'
        WHEN 'inventory_movements' THEN 'Records stock and reservation movements'
        WHEN 'purchase_orders' THEN 'Stores supplier purchase order headers'
        WHEN 'purchase_order_items' THEN 'Stores ordered and received purchase quantities'
        WHEN 'daily_sales_summary' THEN 'Stores aggregated daily sales metrics'
        WHEN 'daily_inventory_summary' THEN 'Stores daily inventory snapshots'
        WHEN 'customer_rfm_summary' THEN 'Stores customer RFM segmentation metrics'
        WHEN 'demand_forecasts' THEN 'Stores predicted future product demand'
        WHEN 'restock_recommendations' THEN 'Stores inventory replenishment recommendations'
        WHEN 'model_registry' THEN 'Stores ML model versions and evaluation metrics'
        WHEN 'audit_logs' THEN 'Stores database change history'
        WHEN 'etl_job_logs' THEN 'Stores ETL execution status and processing metrics'
        ELSE 'Description pending'
    END AS business_description
FROM
    information_schema.TABLES t
WHERE
    t.TABLE_SCHEMA = DATABASE ()
    AND t.TABLE_TYPE = 'BASE TABLE'
ORDER BY
    business_module,
    t.TABLE_NAME;

-- ============================================================
-- SECTION 04: COLUMN-LEVEL DATA DICTIONARY
-- ============================================================
SELECT
    c.TABLE_NAME AS table_name,
    c.ORDINAL_POSITION AS column_position,
    c.COLUMN_NAME AS column_name,
    c.COLUMN_TYPE AS data_type,
    c.IS_NULLABLE AS is_nullable,
    c.COLUMN_DEFAULT AS default_value,
    COALESCE(
        (
            SELECT
                GROUP_CONCAT(
                    DISTINCT CASE tc.CONSTRAINT_TYPE
                        WHEN 'PRIMARY KEY' THEN 'PK'
                        WHEN 'FOREIGN KEY' THEN 'FK'
                        WHEN 'UNIQUE' THEN 'UNIQUE'
                    END SEPARATOR ', '
                )
            FROM
                information_schema.KEY_COLUMN_USAGE k
                INNER JOIN information_schema.TABLE_CONSTRAINTS tc ON k.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
                AND k.TABLE_NAME = tc.TABLE_NAME
                AND k.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
            WHERE
                k.TABLE_SCHEMA = c.TABLE_SCHEMA
                AND k.TABLE_NAME = c.TABLE_NAME
                AND k.COLUMN_NAME = c.COLUMN_NAME
                AND tc.CONSTRAINT_TYPE IN ('PRIMARY KEY', 'FOREIGN KEY', 'UNIQUE')
        ),
        'NONE'
    ) AS key_type,
    c.EXTRA AS extra_properties,
    c.CHARACTER_MAXIMUM_LENGTH AS max_length,
    c.NUMERIC_PRECISION AS numeric_precision,
    c.NUMERIC_SCALE AS numeric_scale,
    c.CHARACTER_SET_NAME AS character_set,
    c.COLLATION_NAME AS collation_name,
    COALESCE(
        NULLIF(c.COLUMN_COMMENT, ''),
        'Business description pending'
    ) AS column_description
FROM
    information_schema.COLUMNS c
WHERE
    c.TABLE_SCHEMA = DATABASE ()
ORDER BY
    c.TABLE_NAME,
    c.ORDINAL_POSITION;

-- ============================================================
-- SECTION 05: PRIMARY KEY DATA DICTIONARY
-- ============================================================
SELECT
    TABLE_NAME AS table_name,
    CONSTRAINT_NAME AS constraint_name,
    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY
            ORDINAL_POSITION SEPARATOR ', '
    ) AS primary_key_columns,
    COUNT(*) AS key_column_count,
    CASE
        WHEN COUNT(*) > 1 THEN 'Composite Primary Key'
        ELSE 'Single Column Primary Key'
    END AS primary_key_type
FROM
    information_schema.KEY_COLUMN_USAGE
WHERE
    TABLE_SCHEMA = DATABASE ()
    AND CONSTRAINT_NAME = 'PRIMARY'
GROUP BY
    TABLE_NAME,
    CONSTRAINT_NAME
ORDER BY
    TABLE_NAME;

-- ============================================================
-- SECTION 06: FOREIGN KEY RELATIONSHIPS
-- ============================================================
SELECT
    k.TABLE_NAME AS child_table,
    k.CONSTRAINT_NAME AS foreign_key_name,
    GROUP_CONCAT(
        k.COLUMN_NAME
        ORDER BY
            k.ORDINAL_POSITION SEPARATOR ', '
    ) AS child_columns,
    k.REFERENCED_TABLE_SCHEMA AS parent_schema,
    k.REFERENCED_TABLE_NAME AS parent_table,
    GROUP_CONCAT(
        k.REFERENCED_COLUMN_NAME
        ORDER BY
            k.ORDINAL_POSITION SEPARATOR ', '
    ) AS parent_columns,
    r.UPDATE_RULE AS on_update_rule,
    r.DELETE_RULE AS on_delete_rule
FROM
    information_schema.KEY_COLUMN_USAGE k
    INNER JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON k.CONSTRAINT_SCHEMA = r.CONSTRAINT_SCHEMA
    AND k.CONSTRAINT_NAME = r.CONSTRAINT_NAME
    AND k.TABLE_NAME = r.TABLE_NAME
WHERE
    k.TABLE_SCHEMA = DATABASE ()
    AND k.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY
    k.TABLE_NAME,
    k.CONSTRAINT_NAME,
    k.REFERENCED_TABLE_SCHEMA,
    k.REFERENCED_TABLE_NAME,
    r.UPDATE_RULE,
    r.DELETE_RULE
ORDER BY
    k.TABLE_NAME,
    k.CONSTRAINT_NAME;

-- ============================================================
-- SECTION 07: UNIQUE CONSTRAINT DATA DICTIONARY
-- ============================================================
SELECT
    tc.TABLE_NAME AS table_name,
    tc.CONSTRAINT_NAME AS constraint_name,
    GROUP_CONCAT(
        k.COLUMN_NAME
        ORDER BY
            k.ORDINAL_POSITION SEPARATOR ', '
    ) AS unique_columns,
    COUNT(*) AS key_column_count
FROM
    information_schema.TABLE_CONSTRAINTS tc
    INNER JOIN information_schema.KEY_COLUMN_USAGE k ON tc.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA
    AND tc.TABLE_NAME = k.TABLE_NAME
    AND tc.CONSTRAINT_NAME = k.CONSTRAINT_NAME
WHERE
    tc.TABLE_SCHEMA = DATABASE ()
    AND tc.CONSTRAINT_TYPE = 'UNIQUE'
GROUP BY
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME
ORDER BY
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME;

-- ============================================================
-- SECTION 08: CHECK CONSTRAINT DATA DICTIONARY
-- ============================================================
SELECT
    tc.TABLE_NAME AS table_name,
    tc.CONSTRAINT_NAME AS constraint_name,
    cc.CHECK_CLAUSE AS validation_rule,
    tc.ENFORCED AS is_enforced
FROM
    information_schema.TABLE_CONSTRAINTS tc
    INNER JOIN information_schema.CHECK_CONSTRAINTS cc ON tc.CONSTRAINT_SCHEMA = cc.CONSTRAINT_SCHEMA
    AND tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE
    tc.TABLE_SCHEMA = DATABASE ()
    AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME;

-- ============================================================
-- SECTION 09: INDEX DATA DICTIONARY
-- ============================================================
SELECT
    s.TABLE_NAME AS table_name,
    s.INDEX_NAME AS index_name,
    GROUP_CONCAT(
        COALESCE(s.COLUMN_NAME, s.`EXPRESSION`)
        ORDER BY
            s.SEQ_IN_INDEX SEPARATOR ', '
    ) AS indexed_columns,
    CASE
        WHEN s.NON_UNIQUE = 0 THEN 'UNIQUE'
        ELSE 'NON-UNIQUE'
    END AS uniqueness,
    s.INDEX_TYPE AS index_type,
    s.IS_VISIBLE AS is_visible
FROM
    information_schema.STATISTICS AS s
WHERE
    s.TABLE_SCHEMA = DATABASE ()
GROUP BY
    s.TABLE_NAME,
    s.INDEX_NAME,
    s.NON_UNIQUE,
    s.INDEX_TYPE,
    s.IS_VISIBLE
ORDER BY
    s.TABLE_NAME,
    s.INDEX_NAME;

-- ============================================================
-- SECTION 10: FINAL VALIDATION
-- ============================================================
WITH
    dictionary_checks AS (
        SELECT
            'Total Tables' AS validation_name,
            COUNT(*) AS actual_count,
            26 AS expected_count
        FROM
            information_schema.TABLES
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND TABLE_TYPE = 'BASE TABLE'
        UNION ALL
        SELECT
            'Primary Keys',
            COUNT(*),
            26
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND CONSTRAINT_TYPE = 'PRIMARY KEY'
        UNION ALL
        SELECT
            'Foreign Keys',
            COUNT(*),
            30
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND CONSTRAINT_TYPE = 'FOREIGN KEY'
        UNION ALL
        SELECT
            'Unique Constraints',
            COUNT(*),
            11
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND CONSTRAINT_TYPE = 'UNIQUE'
        UNION ALL
        SELECT
            'Check Constraints',
            COUNT(*),
            26
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND CONSTRAINT_TYPE = 'CHECK'
        UNION ALL
        SELECT
            'Enforced Check Constraints',
            COUNT(*),
            26
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
            AND CONSTRAINT_TYPE = 'CHECK'
            AND ENFORCED = 'YES'
        UNION ALL
        SELECT
            'Total Constraints',
            COUNT(*),
            93
        FROM
            information_schema.TABLE_CONSTRAINTS
        WHERE
            TABLE_SCHEMA = DATABASE ()
    )
SELECT
    validation_name,
    actual_count,
    expected_count,
    CASE
        WHEN actual_count = expected_count THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_result
FROM
    dictionary_checks;

-- ============================================================
-- END OF DATA DICTIONARY EXTRACTION
-- ============================================================
SELECT
    'CommerceIQ Data Dictionary Extraction Finished' AS message;
