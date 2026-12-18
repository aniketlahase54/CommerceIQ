-- ============================================================
-- CommerceIQ
-- Benchmark B01 - Data Ingestion Performance
-- File: B01_01_create_benchmark.sql
-- Purpose: Create an isolated ingestion benchmark environment
-- Database: MySQL 8.0
-- ============================================================

-- 1. Create isolated benchmark database

CREATE DATABASE IF NOT EXISTS commerceiq_benchmark
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci
    DEFAULT ENCRYPTION = 'N';

USE commerceiq_benchmark;

-- 2. Create benchmark target table

CREATE TABLE IF NOT EXISTS ingestion_customers (
    customer_id BIGINT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (customer_id),
    UNIQUE KEY email (email)

) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

-- 3. Verify benchmark environment

SELECT
    VERSION() AS mysql_version,
    @@autocommit AS autocommit,
    @@innodb_buffer_pool_size AS buffer_pool_bytes,
    @@innodb_flush_log_at_trx_commit AS flush_at_commit,
    @@sync_binlog AS sync_binlog,
    @@foreign_key_checks AS foreign_key_checks,
    @@unique_checks AS unique_checks;

-- 4. Verify table structure and indexes

SHOW CREATE TABLE ingestion_customers;

SHOW INDEX FROM ingestion_customers;

-- 5. Check current record count

SELECT COUNT(*) AS total_records
FROM ingestion_customers;

-- ============================================================
-- Benchmark execution order
-- 01. B01_01_create_benchmark.sql
-- 02. B01_02_individual_insert.sql
-- 03. B01_03_batch_insert.sql
-- 04. B01_04_bulk_loading.sql
-- ============================================================
