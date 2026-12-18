-- =====================================================
-- CommerceIQ - Day 3
-- Bulk Loading: Master Data into Staging
-- Expected records: 5770
-- =====================================================

USE commerceiq_staging;

START TRANSACTION;

-- 1. Customers
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, full_name, email, phone, created_at);


-- 2. Customer Addresses
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/customer_addresses.csv'
INTO TABLE customer_addresses
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(address_id, customer_id, address_type, address_line,
 city, state, postal_code, country, is_default);


-- 3. Categories
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/categories.csv'
INTO TABLE categories
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(category_id, category_name, description, created_at);


-- 4. Brands
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/brands.csv'
INTO TABLE brands
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(brand_id, brand_name, description, created_at);


-- 5. Products
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, category_id, brand_id, product_name,
 description, is_active, created_at);


-- 6. Product Variants
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/product_variants.csv'
INTO TABLE product_variants
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(variant_id, product_id, sku, size, color,
 cost_price, selling_price, is_active);


-- 7. Suppliers
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/suppliers.csv'
INTO TABLE suppliers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(supplier_id, supplier_name, email, phone,
 city, state, created_at);


-- 8. Warehouses
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/warehouses.csv'
INTO TABLE warehouses
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(warehouse_id, warehouse_name, address_line,
 city, state, postal_code, is_active);


-- 9. Supplier Products
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/supplier_products.csv'
INTO TABLE supplier_products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(supplier_id, variant_id, supply_price,
 lead_time_days, minimum_order_quantity);


-- =====================================================
-- Verify imported master data
-- =====================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM customers

UNION ALL
SELECT 'customer_addresses', COUNT(*) FROM customer_addresses

UNION ALL
SELECT 'categories', COUNT(*) FROM categories

UNION ALL
SELECT 'brands', COUNT(*) FROM brands

UNION ALL
SELECT 'products', COUNT(*) FROM products

UNION ALL
SELECT 'product_variants', COUNT(*) FROM product_variants

UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers

UNION ALL
SELECT 'warehouses', COUNT(*) FROM warehouses

UNION ALL
SELECT 'supplier_products', COUNT(*) FROM supplier_products;


-- Do not commit until counts and import warnings are verified.
-- COMMIT;
-- ROLLBACK;