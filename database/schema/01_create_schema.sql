-- =====================================================
-- Project: CommerceIQ
-- Day 2: Physical Database Schema
-- Database: MySQL 8.0
-- Total Tables: 26
-- Core Tables: 18
-- Analytics and System Tables: 8
-- Purpose: Initialize database and create all 26 physical tables
-- Run on a fresh database; do not rerun over existing tables.
-- No DROP statements; DDL commits implicitly.
-- =====================================================
CREATE DATABASE IF NOT EXISTS commerceiq
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE commerceiq;

-- =====================================================
-- MODULE 1: CUSTOMER MANAGEMENT
-- =====================================================
-- 01. Customers
CREATE TABLE
    customers (
        customer_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        full_name VARCHAR(150) NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        phone VARCHAR(20),
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- 02. Customer Addresses
CREATE TABLE
    customer_addresses (
        address_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        customer_id BIGINT NOT NULL,
        address_type VARCHAR(20) NOT NULL,
        address_line VARCHAR(255) NOT NULL,
        city VARCHAR(100) NOT NULL,
        state VARCHAR(100) NOT NULL,
        postal_code VARCHAR(10) NOT NULL,
        country VARCHAR(100) NOT NULL,
        is_default BOOLEAN NOT NULL DEFAULT FALSE,
        CONSTRAINT fk_addresses_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
        UNIQUE KEY uq_address_customer (customer_id, address_id)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 2: PRODUCT CATALOG
-- =====================================================
-- 03. Categories
CREATE TABLE
    categories (
        category_id INT AUTO_INCREMENT PRIMARY KEY,
        category_name VARCHAR(100) NOT NULL UNIQUE,
        description TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- 04. Brands
CREATE TABLE
    brands (
        brand_id INT AUTO_INCREMENT PRIMARY KEY,
        brand_name VARCHAR(100) NOT NULL UNIQUE,
        description TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- 05. Products
CREATE TABLE
    products (
        product_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        category_id INT NOT NULL,
        brand_id INT NOT NULL,
        product_name VARCHAR(200) NOT NULL,
        description TEXT,
        is_active BOOLEAN DEFAULT TRUE,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories (category_id),
        CONSTRAINT fk_products_brand FOREIGN KEY (brand_id) REFERENCES brands (brand_id)
    ) ENGINE = InnoDB;

-- 06. Product Variants
CREATE TABLE
    product_variants (
        variant_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        product_id BIGINT NOT NULL,
        sku VARCHAR(50) NOT NULL UNIQUE,
        size VARCHAR(30),
        color VARCHAR(50),
        cost_price DECIMAL(12, 2) NOT NULL,
        selling_price DECIMAL(12, 2) NOT NULL,
        is_active BOOLEAN DEFAULT TRUE,
        CONSTRAINT fk_variants_product FOREIGN KEY (product_id) REFERENCES products (product_id),
        CONSTRAINT chk_product_variants_1 CHECK (cost_price >= 0),
        CONSTRAINT chk_product_variants_2 CHECK (selling_price >= 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 3: SUPPLIER AND WAREHOUSE
-- =====================================================
-- 07. Suppliers
CREATE TABLE
    suppliers (
        supplier_id INT AUTO_INCREMENT PRIMARY KEY,
        supplier_name VARCHAR(150) NOT NULL,
        email VARCHAR(255),
        phone VARCHAR(20),
        city VARCHAR(100),
        state VARCHAR(100),
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- 08. Warehouses
CREATE TABLE
    warehouses (
        warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
        warehouse_name VARCHAR(150) NOT NULL,
        address_line VARCHAR(255),
        city VARCHAR(100) NOT NULL,
        state VARCHAR(100),
        postal_code VARCHAR(10),
        is_active BOOLEAN DEFAULT TRUE
    ) ENGINE = InnoDB;

-- 09. Supplier Products
-- Junction table: Suppliers <-> Product Variants
CREATE TABLE
    supplier_products (
        supplier_id INT NOT NULL,
        variant_id BIGINT NOT NULL,
        supply_price DECIMAL(12, 2) NOT NULL,
        lead_time_days INT NOT NULL,
        minimum_order_quantity INT DEFAULT 1,
        PRIMARY KEY (supplier_id, variant_id),
        CONSTRAINT fk_supplier_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id),
        CONSTRAINT fk_supplier_products_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id),
        CONSTRAINT chk_supplier_products_1 CHECK (supply_price >= 0),
        CONSTRAINT chk_supplier_products_2 CHECK (lead_time_days >= 0),
        CONSTRAINT chk_supplier_products_3 CHECK (minimum_order_quantity > 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 4: SALES AND ORDER MANAGEMENT
-- =====================================================
-- 10. Orders
CREATE TABLE
    orders (
        order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        customer_id BIGINT NOT NULL,
        address_id BIGINT NOT NULL,
        request_id VARCHAR(100) NOT NULL UNIQUE,
        order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
        total_amount DECIMAL(12, 2) NOT NULL DEFAULT 0,
        CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
        CONSTRAINT fk_orders_customer_address FOREIGN KEY (customer_id, address_id) REFERENCES customer_addresses (customer_id, address_id),
        CONSTRAINT chk_orders_1 CHECK (total_amount >= 0)
    ) ENGINE = InnoDB;

-- 11. Order Items
CREATE TABLE
    order_items (
        order_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        order_id BIGINT NOT NULL,
        variant_id BIGINT NOT NULL,
        warehouse_id INT NOT NULL,
        quantity INT NOT NULL,
        unit_price DECIMAL(12, 2) NOT NULL,
        discount_amount DECIMAL(12, 2) DEFAULT 0,
        CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
        CONSTRAINT fk_order_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id),
        CONSTRAINT fk_order_items_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses (warehouse_id),
        CONSTRAINT chk_order_items_1 CHECK (quantity > 0),
        CONSTRAINT chk_order_items_2 CHECK (unit_price >= 0),
        CONSTRAINT chk_order_items_3 CHECK (discount_amount >= 0)
    ) ENGINE = InnoDB;

-- 12. Payments
CREATE TABLE
    payments (
        payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        order_id BIGINT NOT NULL,
        transaction_reference VARCHAR(100) UNIQUE,
        payment_method VARCHAR(30) NOT NULL,
        payment_type VARCHAR(20) NOT NULL DEFAULT 'PAYMENT',
        amount DECIMAL(12, 2) NOT NULL,
        status VARCHAR(30) NOT NULL,
        payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
        CONSTRAINT chk_payments_1 CHECK (amount >= 0)
    ) ENGINE = InnoDB;

-- 13. Shipments
CREATE TABLE
    shipments (
        shipment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        order_id BIGINT NOT NULL,
        warehouse_id INT NOT NULL,
        tracking_number VARCHAR(100) UNIQUE,
        courier_name VARCHAR(100),
        shipment_date DATETIME,
        delivery_date DATETIME,
        status VARCHAR(30) NOT NULL,
        CONSTRAINT fk_shipments_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
        CONSTRAINT fk_shipments_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses (warehouse_id),
        UNIQUE KEY uq_shipment_order_warehouse (order_id, warehouse_id),
        CONSTRAINT chk_shipments_1 CHECK (delivery_date >= shipment_date)
    ) ENGINE = InnoDB;

-- 14. Returns
CREATE TABLE
    returns (
        return_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        order_item_id BIGINT NOT NULL,
        quantity INT NOT NULL,
        reason VARCHAR(255),
        item_condition VARCHAR(30),
        refund_amount DECIMAL(12, 2) DEFAULT 0,
        return_date DATETIME DEFAULT CURRENT_TIMESTAMP,
        status VARCHAR(30) NOT NULL,
        CONSTRAINT fk_returns_order_item FOREIGN KEY (order_item_id) REFERENCES order_items (order_item_id),
        CONSTRAINT chk_returns_1 CHECK (quantity > 0),
        CONSTRAINT chk_returns_2 CHECK (refund_amount >= 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 5: INVENTORY MANAGEMENT
-- =====================================================
-- 15. Inventory
-- Composite PK: warehouse_id + variant_id
CREATE TABLE
    inventory (
        warehouse_id INT NOT NULL,
        variant_id BIGINT NOT NULL,
        on_hand INT NOT NULL DEFAULT 0,
        reserved INT NOT NULL DEFAULT 0,
        safety_stock INT NOT NULL DEFAULT 0,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (warehouse_id, variant_id),
        CONSTRAINT fk_inventory_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses (warehouse_id),
        CONSTRAINT fk_inventory_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id),
        CONSTRAINT chk_inventory_1 CHECK (on_hand >= 0),
        CONSTRAINT chk_inventory_2 CHECK (reserved >= 0),
        CONSTRAINT chk_inventory_3 CHECK (safety_stock >= 0),
        CONSTRAINT chk_inventory_4 CHECK (reserved <= on_hand)
    ) ENGINE = InnoDB;

-- 16. Inventory Movements
CREATE TABLE
    inventory_movements (
        movement_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        warehouse_id INT NOT NULL,
        variant_id BIGINT NOT NULL,
        movement_type VARCHAR(30) NOT NULL,
        quantity_change INT NOT NULL DEFAULT 0,
        reserved_change INT NOT NULL DEFAULT 0,
        reference_type VARCHAR(30),
        reference_id BIGINT,
        movement_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_movements_inventory FOREIGN KEY (warehouse_id, variant_id) REFERENCES inventory (warehouse_id, variant_id)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 6: PROCUREMENT
-- =====================================================
-- 17. Purchase Orders
CREATE TABLE
    purchase_orders (
        purchase_order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        supplier_id INT NOT NULL,
        warehouse_id INT NOT NULL,
        order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
        expected_delivery_date DATE,
        status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
        total_amount DECIMAL(12, 2) DEFAULT 0,
        CONSTRAINT fk_purchase_orders_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id),
        CONSTRAINT fk_purchase_orders_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses (warehouse_id),
        CONSTRAINT chk_purchase_orders_1 CHECK (total_amount >= 0)
    ) ENGINE = InnoDB;

-- 18. Purchase Order Items
CREATE TABLE
    purchase_order_items (
        purchase_order_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        purchase_order_id BIGINT NOT NULL,
        variant_id BIGINT NOT NULL,
        ordered_quantity INT NOT NULL,
        received_quantity INT NOT NULL DEFAULT 0,
        unit_cost DECIMAL(12, 2) NOT NULL,
        CONSTRAINT fk_po_items_purchase_order FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders (purchase_order_id),
        CONSTRAINT fk_po_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id),
        CONSTRAINT chk_purchase_order_items_1 CHECK (ordered_quantity > 0),
        CONSTRAINT chk_purchase_order_items_2 CHECK (received_quantity >= 0),
        CONSTRAINT chk_purchase_order_items_3 CHECK (received_quantity <= ordered_quantity),
        CONSTRAINT chk_purchase_order_items_4 CHECK (unit_cost >= 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 7: BUSINESS ANALYTICS
-- =====================================================
-- 19. Daily Sales Summary
CREATE TABLE
    daily_sales_summary (
        sales_date DATE NOT NULL,
        variant_id BIGINT NOT NULL,
        total_orders INT DEFAULT 0,
        units_sold INT DEFAULT 0,
        revenue DECIMAL(18, 2) DEFAULT 0,
        total_cost DECIMAL(18, 2) DEFAULT 0,
        units_returned INT DEFAULT 0,
        PRIMARY KEY (sales_date, variant_id),
        CONSTRAINT fk_sales_summary_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id)
    ) ENGINE = InnoDB;

-- 20. Daily Inventory Summary
CREATE TABLE
    daily_inventory_summary (
        snapshot_date DATE NOT NULL,
        warehouse_id INT NOT NULL,
        variant_id BIGINT NOT NULL,
        opening_stock INT DEFAULT 0,
        stock_received INT DEFAULT 0,
        stock_dispatched INT DEFAULT 0,
        closing_stock INT DEFAULT 0,
        reserved_stock INT DEFAULT 0,
        PRIMARY KEY (snapshot_date, warehouse_id, variant_id),
        CONSTRAINT fk_inventory_summary_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses (warehouse_id),
        CONSTRAINT fk_inventory_summary_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id)
    ) ENGINE = InnoDB;

-- 21. Customer RFM Summary
CREATE TABLE
    customer_rfm_summary (
        customer_id BIGINT PRIMARY KEY,
        recency INT NOT NULL,
        frequency INT NOT NULL,
        monetary DECIMAL(18, 2) NOT NULL,
        r_score INT,
        f_score INT,
        m_score INT,
        segment VARCHAR(50),
        calculated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_rfm_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 8: MACHINE LEARNING AND REPLENISHMENT
-- =====================================================
-- 22. Model Registry
-- Created before demand_forecasts for FK dependency
CREATE TABLE
    model_registry (
        model_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        model_name VARCHAR(100) NOT NULL,
        model_version VARCHAR(30) NOT NULL,
        training_date DATETIME,
        mae DECIMAL(15, 6),
        rmse DECIMAL(15, 6),
        wape DECIMAL(15, 6),
        model_path VARCHAR(255),
        is_active BOOLEAN DEFAULT FALSE,
        UNIQUE KEY uq_model_version (model_name, model_version)
    ) ENGINE = InnoDB;

-- 23. Demand Forecasts
CREATE TABLE
    demand_forecasts (
        forecast_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        model_id BIGINT NOT NULL,
        variant_id BIGINT NOT NULL,
        forecast_date DATE NOT NULL,
        predicted_demand DECIMAL(12, 2) NOT NULL,
        generated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_forecasts_model FOREIGN KEY (model_id) REFERENCES model_registry (model_id),
        CONSTRAINT fk_forecasts_variant FOREIGN KEY (variant_id) REFERENCES product_variants (variant_id),
        UNIQUE KEY uq_forecast_prediction (model_id, variant_id, forecast_date, generated_at),
        CONSTRAINT chk_demand_forecasts_1 CHECK (predicted_demand >= 0)
    ) ENGINE = InnoDB;

-- 24. Restock Recommendations
CREATE TABLE
    restock_recommendations (
        recommendation_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        warehouse_id INT NOT NULL,
        variant_id BIGINT NOT NULL,
        model_id BIGINT NOT NULL,
        predicted_lead_time_demand DECIMAL(12, 2),
        safety_stock INT NOT NULL,
        reorder_point INT NOT NULL,
        inventory_position INT NOT NULL,
        recommended_quantity INT NOT NULL,
        status VARCHAR(30) DEFAULT 'PENDING',
        generated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_restock_inventory FOREIGN KEY (warehouse_id, variant_id) REFERENCES inventory (warehouse_id, variant_id),
        CONSTRAINT fk_restock_model FOREIGN KEY (model_id) REFERENCES model_registry (model_id),
        CONSTRAINT chk_restock_recommendations_1 CHECK (recommended_quantity >= 0),
        CONSTRAINT chk_restock_recommendations_2 CHECK (safety_stock >= 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- MODULE 9: SYSTEM AND AUDIT
-- =====================================================
-- 25. Audit Logs
CREATE TABLE
    audit_logs (
        audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        table_name VARCHAR(100) NOT NULL,
        record_id VARCHAR(100),
        operation VARCHAR(20) NOT NULL,
        old_data JSON,
        new_data JSON,
        changed_by VARCHAR(100),
        changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- 26. ETL Job Logs
CREATE TABLE
    etl_job_logs (
        job_id BIGINT AUTO_INCREMENT PRIMARY KEY,
        job_name VARCHAR(150) NOT NULL,
        started_at DATETIME NOT NULL,
        completed_at DATETIME,
        rows_processed BIGINT DEFAULT 0,
        status VARCHAR(30) NOT NULL,
        watermark DATETIME,
        error_message TEXT,
        CONSTRAINT chk_etl_job_logs_1 CHECK (rows_processed >= 0)
    ) ENGINE = InnoDB;

-- =====================================================
-- END OF PHYSICAL SCHEMA SCRIPT
-- Total: 26 Tables
-- =====================================================
-- Read-only validation: expected 26 base tables, all InnoDB.
SELECT DATABASE() AS active_database;
SHOW CREATE DATABASE commerceiq;
SELECT COUNT(*) AS table_count FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'commerceiq' AND TABLE_TYPE = 'BASE TABLE';
SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'commerceiq' AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
SELECT CONSTRAINT_TYPE, COUNT(*) AS constraint_count
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'commerceiq' GROUP BY CONSTRAINT_TYPE;
