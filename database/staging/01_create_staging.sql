-- =====================================================
-- Project: CommerceIQ
-- Day 3: Task 4 - Bulk Loading
-- Purpose: Create typed staging database and tables
-- =====================================================

CREATE DATABASE IF NOT EXISTS commerceiq_staging
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_ai_ci;


-- =====================================================
-- MODULE 1: MASTER DATA
-- =====================================================

CREATE TABLE IF NOT EXISTS commerceiq_staging.customers
LIKE commerceiq.customers;

CREATE TABLE IF NOT EXISTS commerceiq_staging.customer_addresses
LIKE commerceiq.customer_addresses;

CREATE TABLE IF NOT EXISTS commerceiq_staging.categories
LIKE commerceiq.categories;

CREATE TABLE IF NOT EXISTS commerceiq_staging.brands
LIKE commerceiq.brands;

CREATE TABLE IF NOT EXISTS commerceiq_staging.products
LIKE commerceiq.products;

CREATE TABLE IF NOT EXISTS commerceiq_staging.product_variants
LIKE commerceiq.product_variants;

CREATE TABLE IF NOT EXISTS commerceiq_staging.suppliers
LIKE commerceiq.suppliers;

CREATE TABLE IF NOT EXISTS commerceiq_staging.warehouses
LIKE commerceiq.warehouses;

CREATE TABLE IF NOT EXISTS commerceiq_staging.supplier_products
LIKE commerceiq.supplier_products;


-- =====================================================
-- MODULE 2: TRANSACTION DATA
-- =====================================================

CREATE TABLE IF NOT EXISTS commerceiq_staging.orders
LIKE commerceiq.orders;

CREATE TABLE IF NOT EXISTS commerceiq_staging.order_items
LIKE commerceiq.order_items;

CREATE TABLE IF NOT EXISTS commerceiq_staging.payments
LIKE commerceiq.payments;

CREATE TABLE IF NOT EXISTS commerceiq_staging.shipments
LIKE commerceiq.shipments;

CREATE TABLE IF NOT EXISTS commerceiq_staging.returns
LIKE commerceiq.returns;

CREATE TABLE IF NOT EXISTS commerceiq_staging.purchase_orders
LIKE commerceiq.purchase_orders;

CREATE TABLE IF NOT EXISTS commerceiq_staging.purchase_order_items
LIKE commerceiq.purchase_order_items;


-- =====================================================
-- MODULE 3: INVENTORY DATA
-- =====================================================

CREATE TABLE IF NOT EXISTS commerceiq_staging.inventory
LIKE commerceiq.inventory;

CREATE TABLE IF NOT EXISTS commerceiq_staging.inventory_movements
LIKE commerceiq.inventory_movements;


-- =====================================================
-- VALIDATION
-- =====================================================

SELECT
    TABLE_SCHEMA AS database_name,
    COUNT(*) AS total_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA IN ('commerceiq', 'commerceiq_staging')
AND TABLE_TYPE = 'BASE TABLE'
GROUP BY TABLE_SCHEMA;


SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'commerceiq_staging'
AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


-- Restore operational database context
USE commerceiq;