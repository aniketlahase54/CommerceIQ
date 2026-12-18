-- =====================================================
-- CommerceIQ - Day 3
-- Transfer validated staging data to production
-- Source: commerceiq_staging
-- Target: commerceiq
-- Expected tables: 18
-- Expected records: 100000
-- MySQL 8.0
-- =====================================================

-- Prerequisites:
-- 1. Staging validation completed successfully.
-- 2. Target operational tables must be empty.
-- 3. Execute in a dedicated session.
-- 4. Stop execution on SQL errors and roll back.
-- 5. No concurrent writes during initial ingestion.

USE commerceiq;

SET SESSION FOREIGN_KEY_CHECKS = 1;
SET SESSION UNIQUE_CHECKS = 1;

START TRANSACTION;

-- =====================================================
-- SECTION 1: MASTER DATA
-- Expected records: 5770
-- =====================================================

-- 1. Customers
INSERT INTO commerceiq.customers
(customer_id, full_name, email, phone, created_at)
SELECT
    customer_id, full_name, email, phone, created_at
FROM commerceiq_staging.customers;


-- 2. Customer Addresses
INSERT INTO commerceiq.customer_addresses
(address_id, customer_id, address_type, address_line,
 city, state, postal_code, country, is_default)
SELECT
    address_id, customer_id, address_type, address_line,
    city, state, postal_code, country, is_default
FROM commerceiq_staging.customer_addresses;


-- 3. Categories
INSERT INTO commerceiq.categories
(category_id, category_name, description, created_at)
SELECT
    category_id, category_name, description, created_at
FROM commerceiq_staging.categories;


-- 4. Brands
INSERT INTO commerceiq.brands
(brand_id, brand_name, description, created_at)
SELECT
    brand_id, brand_name, description, created_at
FROM commerceiq_staging.brands;


-- 5. Products
INSERT INTO commerceiq.products
(product_id, category_id, brand_id, product_name,
 description, is_active, created_at)
SELECT
    product_id, category_id, brand_id, product_name,
    description, is_active, created_at
FROM commerceiq_staging.products;


-- 6. Product Variants
INSERT INTO commerceiq.product_variants
(variant_id, product_id, sku, size, color,
 cost_price, selling_price, is_active)
SELECT
    variant_id, product_id, sku, size, color,
    cost_price, selling_price, is_active
FROM commerceiq_staging.product_variants;


-- 7. Suppliers
INSERT INTO commerceiq.suppliers
(supplier_id, supplier_name, email, phone,
 city, state, created_at)
SELECT
    supplier_id, supplier_name, email, phone,
    city, state, created_at
FROM commerceiq_staging.suppliers;


-- 8. Warehouses
INSERT INTO commerceiq.warehouses
(warehouse_id, warehouse_name, address_line,
 city, state, postal_code, is_active)
SELECT
    warehouse_id, warehouse_name, address_line,
    city, state, postal_code, is_active
FROM commerceiq_staging.warehouses;


-- 9. Supplier Products
INSERT INTO commerceiq.supplier_products
(supplier_id, variant_id, supply_price,
 lead_time_days, minimum_order_quantity)
SELECT
    supplier_id, variant_id, supply_price,
    lead_time_days, minimum_order_quantity
FROM commerceiq_staging.supplier_products;


-- =====================================================
-- SECTION 2: HISTORICAL DATA
-- Expected records: 94230
-- =====================================================

-- 10. Orders
INSERT INTO commerceiq.orders
(order_id, customer_id, address_id, request_id,
 order_date, status, total_amount)
SELECT
    order_id, customer_id, address_id, request_id,
    order_date, status, total_amount
FROM commerceiq_staging.orders;


-- 11. Order Items
INSERT INTO commerceiq.order_items
(order_item_id, order_id, variant_id, warehouse_id,
 quantity, unit_price, discount_amount)
SELECT
    order_item_id, order_id, variant_id, warehouse_id,
    quantity, unit_price, discount_amount
FROM commerceiq_staging.order_items;


-- 12. Payments
INSERT INTO commerceiq.payments
(payment_id, order_id, transaction_reference,
 payment_method, payment_type, amount, status, payment_date)
SELECT
    payment_id, order_id, transaction_reference,
    payment_method, payment_type, amount, status, payment_date
FROM commerceiq_staging.payments;


-- 13. Shipments
INSERT INTO commerceiq.shipments
(shipment_id, order_id, warehouse_id, tracking_number,
 courier_name, shipment_date, delivery_date, status)
SELECT
    shipment_id, order_id, warehouse_id, tracking_number,
    courier_name, shipment_date, delivery_date, status
FROM commerceiq_staging.shipments;


-- 14. Returns
INSERT INTO commerceiq.`returns`
(return_id, order_item_id, quantity, reason,
 item_condition, refund_amount, return_date, status)
SELECT
    return_id, order_item_id, quantity, reason,
    item_condition, refund_amount, return_date, status
FROM commerceiq_staging.`returns`;


-- 15. Inventory
INSERT INTO commerceiq.inventory
(warehouse_id, variant_id, on_hand,
 reserved, safety_stock, updated_at)
SELECT
    warehouse_id, variant_id, on_hand,
    reserved, safety_stock, updated_at
FROM commerceiq_staging.inventory;


-- 16. Purchase Orders
INSERT INTO commerceiq.purchase_orders
(purchase_order_id, supplier_id, warehouse_id,
 order_date, expected_delivery_date, status, total_amount)
SELECT
    purchase_order_id, supplier_id, warehouse_id,
    order_date, expected_delivery_date, status, total_amount
FROM commerceiq_staging.purchase_orders;


-- 17. Purchase Order Items
INSERT INTO commerceiq.purchase_order_items
(purchase_order_item_id, purchase_order_id, variant_id,
 ordered_quantity, received_quantity, unit_cost)
SELECT
    purchase_order_item_id, purchase_order_id, variant_id,
    ordered_quantity, received_quantity, unit_cost
FROM commerceiq_staging.purchase_order_items;


-- 18. Inventory Movements
INSERT INTO commerceiq.inventory_movements
(movement_id, warehouse_id, variant_id, movement_type,
 quantity_change, reserved_change, reference_type,
 reference_id, movement_date)
SELECT
    movement_id, warehouse_id, variant_id, movement_type,
    quantity_change, reserved_change, reference_type,
    reference_id, movement_date
FROM commerceiq_staging.inventory_movements;


-- =====================================================
-- SECTION 3: RECORD COUNT RECONCILIATION
-- =====================================================

WITH record_counts AS (

    SELECT 'customers' AS table_name,
        (SELECT COUNT(*) FROM commerceiq_staging.customers) AS staging_count,
        (SELECT COUNT(*) FROM commerceiq.customers) AS main_count,
        2000 AS expected_count

    UNION ALL
    SELECT 'customer_addresses',
        (SELECT COUNT(*) FROM commerceiq_staging.customer_addresses),
        (SELECT COUNT(*) FROM commerceiq.customer_addresses),
        3000

    UNION ALL
    SELECT 'categories',
        (SELECT COUNT(*) FROM commerceiq_staging.categories),
        (SELECT COUNT(*) FROM commerceiq.categories),
        50

    UNION ALL
    SELECT 'brands',
        (SELECT COUNT(*) FROM commerceiq_staging.brands),
        (SELECT COUNT(*) FROM commerceiq.brands),
        100

    UNION ALL
    SELECT 'products',
        (SELECT COUNT(*) FROM commerceiq_staging.products),
        (SELECT COUNT(*) FROM commerceiq.products),
        100

    UNION ALL
    SELECT 'product_variants',
        (SELECT COUNT(*) FROM commerceiq_staging.product_variants),
        (SELECT COUNT(*) FROM commerceiq.product_variants),
        200

    UNION ALL
    SELECT 'suppliers',
        (SELECT COUNT(*) FROM commerceiq_staging.suppliers),
        (SELECT COUNT(*) FROM commerceiq.suppliers),
        10

    UNION ALL
    SELECT 'warehouses',
        (SELECT COUNT(*) FROM commerceiq_staging.warehouses),
        (SELECT COUNT(*) FROM commerceiq.warehouses),
        10

    UNION ALL
    SELECT 'supplier_products',
        (SELECT COUNT(*) FROM commerceiq_staging.supplier_products),
        (SELECT COUNT(*) FROM commerceiq.supplier_products),
        300

    UNION ALL
    SELECT 'orders',
        (SELECT COUNT(*) FROM commerceiq_staging.orders),
        (SELECT COUNT(*) FROM commerceiq.orders),
        6000

    UNION ALL
    SELECT 'order_items',
        (SELECT COUNT(*) FROM commerceiq_staging.order_items),
        (SELECT COUNT(*) FROM commerceiq.order_items),
        18000

    UNION ALL
    SELECT 'payments',
        (SELECT COUNT(*) FROM commerceiq_staging.payments),
        (SELECT COUNT(*) FROM commerceiq.payments),
        6000

    UNION ALL
    SELECT 'shipments',
        (SELECT COUNT(*) FROM commerceiq_staging.shipments),
        (SELECT COUNT(*) FROM commerceiq.shipments),
        5400

    UNION ALL
    SELECT 'returns',
        (SELECT COUNT(*) FROM commerceiq_staging.`returns`),
        (SELECT COUNT(*) FROM commerceiq.`returns`),
        600

    UNION ALL
    SELECT 'inventory',
        (SELECT COUNT(*) FROM commerceiq_staging.inventory),
        (SELECT COUNT(*) FROM commerceiq.inventory),
        2000

    UNION ALL
    SELECT 'inventory_movements',
        (SELECT COUNT(*) FROM commerceiq_staging.inventory_movements),
        (SELECT COUNT(*) FROM commerceiq.inventory_movements),
        53830

    UNION ALL
    SELECT 'purchase_orders',
        (SELECT COUNT(*) FROM commerceiq_staging.purchase_orders),
        (SELECT COUNT(*) FROM commerceiq.purchase_orders),
        400

    UNION ALL
    SELECT 'purchase_order_items',
        (SELECT COUNT(*) FROM commerceiq_staging.purchase_order_items),
        (SELECT COUNT(*) FROM commerceiq.purchase_order_items),
        2000
)

SELECT
    table_name,
    staging_count,
    main_count,
    expected_count,
    CASE
        WHEN staging_count = main_count
         AND main_count = expected_count
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status,
    SUM(main_count) OVER () AS total_main_records
FROM record_counts;


-- =====================================================
-- SECTION 4: TRANSACTION CONTROL
-- =====================================================

-- Acceptance criteria:
-- 1. All 18 tables must return PASS.
-- 2. Total main records must equal 100000.
-- 3. No SQL errors or unexpected warnings.
-- 4. Foreign key and unique checks must remain enabled.
-- 5. Complete post-ingestion validation in this session.

SELECT
    DATABASE() AS active_database,
    @@foreign_key_checks AS foreign_key_checks,
    @@unique_checks AS unique_checks;

-- Execute exactly one statement manually after review.
-- COMMIT;
-- ROLLBACK;
