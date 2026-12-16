# CommerceIQ — Database Constraint Testing Report

## 1. Project Information

| Parameter          | Details                                               |
| ------------------ | ----------------------------------------------------- |
| Project Name       | CommerceIQ                                            |
| Project Type       | D2C E-Commerce & Inventory Database Management System |
| Developer          | Aniket Lahase                                         |
| Project Phase      | Day 2 — Physical Schema SQL                           |
| Testing Type       | Database Integrity and Constraint Testing             |
| Documentation Date | 16 December 2026                                      |
| Testing Method     | Manual SQL Testing and Metadata Validation            |

## 2. Testing Objectives

The objectives of database constraint testing are:

- Validate database structural integrity.
- Prevent duplicate primary and unique key values.
- Maintain referential integrity between related tables.
- Prevent invalid and missing mandatory data.
- Enforce business rules using CHECK constraints.
- Verify automatic default value assignments.
- Validate composite key uniqueness.
- Ensure safe test data cleanup using transactions and rollback.
- Establish a reliable database foundation before bulk data generation.

## 3. Database Testing Environment

| Component                  | Configuration              |
| -------------------------- | -------------------------- |
| Database Management System | MySQL Community Server     |
| MySQL Version              | 8.0.45                     |
| Database Name              | commerceiq                 |
| Storage Engine             | InnoDB                     |
| Character Set              | utf8mb4                    |
| Collation                  | utf8mb4_0900_ai_ci         |
| Operating System           | Windows                    |
| Database Tools             | MySQL CLI, MySQL Workbench |
| Development Environment    | Visual Studio Code         |
| Foreign Key Checks         | Enabled                    |
| Unique Checks              | Enabled                    |
| Autocommit                 | Enabled                    |

## 4. Database Schema Overview

| Database Object                 | Verified Count |
| ------------------------------- | -------------: |
| Business Modules                |              6 |
| Database Tables                 |             26 |
| Total Columns                   |            188 |
| Primary Key Constraints         |             26 |
| Foreign Key Constraints         |             30 |
| UNIQUE Constraints              |             11 |
| CHECK Constraints               |             26 |
| Total Key and CHECK Constraints |             93 |
| Composite Primary Keys          |              4 |
| Composite Foreign Keys          |              3 |
| Total Indexes                   |             60 |

## 5. Testing Methodology

### 5.1 Metadata Validation

Database metadata was inspected using MySQL INFORMATION_SCHEMA to verify table definitions, storage engines, columns, keys, constraints, and indexes.

### 5.2 Positive Testing

Valid records were inserted to verify that the database accepts data satisfying its defined constraints and business rules.

### 5.3 Negative Testing

Invalid records were submitted intentionally to verify that MySQL rejects operations violating database constraints.

### 5.4 Boundary Testing

Invalid inventory quantities and reserved stock exceeding available on-hand stock were tested to validate inventory-related business rules.

### 5.5 Default Value Testing

Selected records were inserted without explicitly providing optional or default-enabled columns to verify automatic value assignments.

### 5.6 Transaction-Based Testing

Temporary test records were managed using explicit transactions to isolate test operations and support safe cleanup.

Transaction commands used:

```sql
START TRANSACTION;

-- Execute constraint test operations.

ROLLBACK;
```

### 5.7 Post-Testing Validation

Database records were inspected after rollback to confirm that temporary test data had been removed.

A post-restart database health check was also performed to verify schema availability, constraint enforcement, and data cleanup.

## 6. Testing Scope and Limitations

- All 26 database tables were verified.
- All 93 primary key, foreign key, unique, and check constraints were verified through metadata inspection.
- All 26 CHECK constraints were confirmed as enforced.
- Representative functional tests were executed for the major constraint categories.
- Five of the 26 CHECK constraints were individually tested through invalid data operations.
- The remaining 21 CHECK constraints have not been individually functionally tested in the recorded test suite.
- Metadata verification does not constitute exhaustive functional testing.
- Concurrency, transaction isolation, performance benchmarking, and large-scale data validation are outside the scope of this report.

Detailed test cases and execution results are documented in the following sections.

## 7. Primary Key Constraint Testing

### 7.1 Test Case — Duplicate Primary Key

| Parameter           | Details                                |
| ------------------- | -------------------------------------- |
| Test Case ID        | TC-PK-001                              |
| Module              | Master Data                            |
| Table               | customers                              |
| Column              | customer_id                            |
| Constraint Type     | PRIMARY KEY                            |
| Test Type           | Positive and Negative Testing          |
| Objective           | Prevent duplicate customer identifiers |
| Expected Error Code | 1062                                   |
| Actual Error Code   | 1062                                   |
| Test Status         | PASS                                   |

### 7.2 Test SQL

The following SQL reproduces the previously executed primary key test using isolated test values.

```sql
START TRANSACTION;

-- Insert a valid customer.
INSERT INTO customers (full_name, email)
VALUES ('Primary Key Test', 'pk_test@example.com');

-- Capture the generated primary key.
SET @test_id = LAST_INSERT_ID();

-- Attempt to insert a duplicate primary key.
INSERT INTO customers (customer_id, full_name, email)
VALUES (
    @test_id,
    'Duplicate Primary Key Test',
    'pk_duplicate@example.com'
);

-- Remove temporary test records.
ROLLBACK;

-- Verify cleanup.
SELECT *
FROM customers
WHERE email IN (
    'pk_test@example.com',
    'pk_duplicate@example.com'
);
```

### 7.3 Expected Result

- The first customer insertion should succeed.
- MySQL should generate a unique customer identifier.
- The second insertion should fail because the primary key already exists.
- MySQL should return error code 1062.
- Temporary test records should be removed after rollback.

### 7.4 Actual Execution Result

| Operation                       | Observed Result                    | Status |
| ------------------------------- | ---------------------------------- | ------ |
| Valid customer insertion        | Record inserted successfully       | PASS   |
| Primary key generation          | Generated customer ID captured     | PASS   |
| Duplicate primary key insertion | Rejected by MySQL                  | PASS   |
| Error code validation           | Error 1062 — customers.PRIMARY     | PASS   |
| Transaction rollback            | Successfully executed              | PASS   |
| Cleanup verification            | No temporary test records remained | PASS   |

### 7.5 Business Impact

The primary key constraint ensures that every customer has a unique identifier. This protects customer identity and prevents ambiguity in related orders, addresses, and analytical records.

### 7.6 Conclusion

The PRIMARY KEY constraint successfully prevented duplicate customer identifiers in the executed representative test.

**Final Test Result: PASS**

---

## 8. UNIQUE Constraint Testing

### 8.1 Test Case — Duplicate Customer Email

| Parameter           | Details                                    |
| ------------------- | ------------------------------------------ |
| Test Case ID        | TC-UQ-001                                  |
| Module              | Master Data                                |
| Table               | customers                                  |
| Column              | email                                      |
| Constraint Type     | UNIQUE                                     |
| Test Type           | Positive and Negative Testing              |
| Objective           | Prevent duplicate customer email addresses |
| Expected Error Code | 1062                                       |
| Actual Error Code   | 1062                                       |
| Test Status         | PASS                                       |

### 8.2 Test SQL

The following SQL reproduces the previously executed unique constraint test using isolated test values.

```sql
START TRANSACTION;

-- Insert a customer with a unique email address.
INSERT INTO customers (full_name, email)
VALUES ('Unique Email Test', 'unique_test@example.com');

-- Attempt to insert another customer with the same email.
INSERT INTO customers (full_name, email)
VALUES ('Duplicate Email Test', 'unique_test@example.com');

-- Remove temporary test records.
ROLLBACK;

-- Verify cleanup.
SELECT *
FROM customers
WHERE email = 'unique_test@example.com';
```

### 8.3 Expected Result

- The first customer insertion should succeed.
- The second insertion should fail because the email address already exists.
- MySQL should return error code 1062.
- Temporary test records should be removed after rollback.

### 8.4 Actual Execution Result

| Operation                 | Observed Result                                      | Status |
| ------------------------- | ---------------------------------------------------- | ------ |
| First customer insertion  | Record inserted successfully during the clean retest | PASS   |
| Duplicate email insertion | Rejected by MySQL                                    | PASS   |
| Error code validation     | Error 1062 — customers.email                         | PASS   |
| Transaction rollback      | Successfully executed                                | PASS   |
| Cleanup verification      | No temporary test records remained                   | PASS   |

### 8.5 Testing Observation and Resolution

During the initial testing attempt, a previously committed test customer already existed in the database.

The existing test record caused the initial insertion to fail with a duplicate email error.

The identified temporary test record was removed, and the test was repeated in a clean transaction.

The valid insertion succeeded, the duplicate insertion was rejected, and the transaction was rolled back successfully.

This observation demonstrates the importance of controlled test data and clean test environments.

### 8.6 Business Impact

The UNIQUE constraint on customer email addresses prevents multiple customer records from using the same email address. This supports consistent customer identification and reduces duplicate customer data.

### 8.7 Conclusion

The UNIQUE constraint successfully prevented duplicate customer email addresses in the executed representative test.

**Final Test Result: PASS**

---

### Constraint Coverage Note

The database contains 26 PRIMARY KEY constraints and 11 additional UNIQUE constraints. Their existence was verified through metadata inspection.

The test cases documented above represent functional testing of selected constraints and do not imply that every PRIMARY KEY and UNIQUE constraint has been individually tested.

## 9. Foreign Key Constraint Testing

### 9.1 Test Case — Invalid Customer Reference

| Parameter           | Details                                 |
| ------------------- | --------------------------------------- |
| Test Case ID        | TC-FK-001                               |
| Module              | Master Data                             |
| Child Table         | customer_addresses                      |
| Parent Table        | customers                               |
| Foreign Key Column  | customer_id                             |
| Referenced Column   | customer_id                             |
| Constraint Name     | fk_addresses_customer                   |
| Constraint Type     | FOREIGN KEY                             |
| Test Type           | Negative Testing                        |
| Objective           | Prevent orphan customer address records |
| Expected Error Code | 1452                                    |
| Actual Error Code   | 1452                                    |
| Test Status         | PASS                                    |

### 9.2 Test SQL

The following SQL reproduces the previously executed foreign key constraint test.

```sql
START TRANSACTION;

-- Generate a customer identifier that does not exist.
SET @invalid_customer_id = (
    SELECT COALESCE(MAX(customer_id), 0) + 1
    FROM customers
);

-- Attempt to insert an address for a nonexistent customer.
INSERT INTO customer_addresses (
    customer_id,
    address_type,
    address_line,
    city,
    state,
    postal_code,
    country
)
VALUES (
    @invalid_customer_id,
    'HOME',
    'Test Address',
    'Pune',
    'Maharashtra',
    '411001',
    'India'
);

-- Roll back the test transaction.
ROLLBACK;

-- Verify that no invalid address exists.
SELECT *
FROM customer_addresses
WHERE customer_id = @invalid_customer_id;
```

### 9.3 Expected Result

- The generated customer identifier should not exist in the customers table.
- The address insertion should fail.
- MySQL should return error code 1452.
- No orphan address record should be created.
- The cleanup verification query should return no records.

### 9.4 Actual Execution Result

| Operation                              | Observed Result                  | Status |
| -------------------------------------- | -------------------------------- | ------ |
| Invalid customer identifier generation | Successfully generated           | PASS   |
| Invalid address insertion              | Rejected by MySQL                | PASS   |
| Error code validation                  | Error 1452                       | PASS   |
| Constraint identification              | fk_addresses_customer            | PASS   |
| Transaction rollback                   | Successfully executed            | PASS   |
| Cleanup verification                   | No invalid address records found | PASS   |

### 9.5 Business Impact

The foreign key constraint ensures that every customer address belongs to an existing customer.

This prevents orphan records and maintains reliable relationships between customers, delivery addresses, and order processing operations.

### 9.6 Conclusion

The foreign key constraint successfully prevented the insertion of a customer address referencing a nonexistent customer.

**Final Test Result: PASS**

---

## 10. NOT NULL Constraint Testing

### 10.1 Test Case — Missing Customer Name

| Parameter           | Details                                  |
| ------------------- | ---------------------------------------- |
| Test Case ID        | TC-NN-001                                |
| Module              | Master Data                              |
| Table               | customers                                |
| Column              | full_name                                |
| Constraint Type     | NOT NULL                                 |
| Test Type           | Negative Testing                         |
| Objective           | Prevent missing mandatory customer names |
| Expected Error Code | 1048                                     |
| Actual Error Code   | 1048                                     |
| Test Status         | PASS                                     |

### 10.2 Test SQL

The following SQL reproduces the previously executed NOT NULL constraint test using an isolated test email address.

```sql
START TRANSACTION;

-- Attempt to insert a customer without a mandatory name.
INSERT INTO customers (
    full_name,
    email
)
VALUES (
    NULL,
    'not_null_test@example.com'
);

-- Roll back the test transaction.
ROLLBACK;

-- Verify that no invalid customer record exists.
SELECT *
FROM customers
WHERE email = 'not_null_test@example.com';
```

### 10.3 Expected Result

- MySQL should reject the insertion because full_name is mandatory.
- MySQL should return error code 1048.
- No customer record with a NULL full_name should be created.
- The cleanup verification query should return no records.

### 10.4 Actual Execution Result

| Operation             | Observed Result                 | Status |
| --------------------- | ------------------------------- | ------ |
| NULL value insertion  | Rejected by MySQL               | PASS   |
| Error code validation | Error 1048                      | PASS   |
| Column identification | full_name                       | PASS   |
| Transaction rollback  | Successfully executed           | PASS   |
| Cleanup verification  | No temporary test records found | PASS   |

### 10.5 Business Impact

The NOT NULL constraint ensures that mandatory customer information is provided during customer registration.

This supports reliable customer records, order management, customer communication, and reporting.

### 10.6 Design Limitation

The NOT NULL constraint prevents NULL values but does not automatically prevent empty strings or whitespace-only values.

Additional application-level validation or suitable database constraints may be required to enforce these business rules.

### 10.7 Conclusion

The NOT NULL constraint successfully prevented the insertion of a customer record containing a NULL value in the mandatory full_name column.

**Final Test Result: PASS**

---

### Constraint Coverage Note

All 30 foreign key constraints were verified through database metadata inspection.

The foreign key and NOT NULL tests documented above represent selected functional test cases. They do not establish exhaustive functional coverage of every foreign key or mandatory column in the database.

The SQL examples are reproducible test scripts rather than verbatim execution transcripts.

## 11. CHECK Constraint Testing

### 11.1 Testing Objective

CHECK constraints enforce database-level business rules by preventing invalid values from being inserted or updated.

CommerceIQ uses CHECK constraints to protect inventory quantities, financial values, order quantities, supplier information, shipment dates, purchase order quantities, demand forecasts, replenishment recommendations, and ETL processing statistics.

### 11.2 CHECK Constraint Metadata Validation

The following read-only SQL query retrieves CHECK constraint definitions and their enforcement status.

```sql
SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    cc.CHECK_CLAUSE,
    tc.ENFORCED
FROM information_schema.TABLE_CONSTRAINTS AS tc
INNER JOIN information_schema.CHECK_CONSTRAINTS AS cc
    ON tc.CONSTRAINT_SCHEMA = cc.CONSTRAINT_SCHEMA
    AND tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE tc.TABLE_SCHEMA = 'commerceiq'
    AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME;
```

### 11.3 Metadata Validation Results

| Verification Parameter         | Expected | Actual | Status |
| ------------------------------ | -------: | -----: | ------ |
| Total CHECK constraints        |       26 |     26 | PASS   |
| Enforced CHECK constraints     |       26 |     26 | PASS   |
| Non-enforced CHECK constraints |        0 |      0 | PASS   |

### 11.4 CHECK Constraint Register

| No. | Table                   | Constraint Name               | Business Rule                         | Functional Test Status  |
| --: | ----------------------- | ----------------------------- | ------------------------------------- | ----------------------- |
|   1 | demand_forecasts        | chk_demand_forecasts_1        | predicted_demand >= 0                 | Not individually tested |
|   2 | etl_job_logs            | chk_etl_job_logs_1            | rows_processed >= 0                   | PASS                    |
|   3 | inventory               | chk_inventory_1               | on_hand >= 0                          | PASS                    |
|   4 | inventory               | chk_inventory_2               | reserved >= 0                         | PASS                    |
|   5 | inventory               | chk_inventory_3               | safety_stock >= 0                     | PASS                    |
|   6 | inventory               | chk_inventory_4               | reserved <= on_hand                   | PASS                    |
|   7 | order_items             | chk_order_items_1             | quantity > 0                          | Not individually tested |
|   8 | order_items             | chk_order_items_2             | unit_price >= 0                       | Not individually tested |
|   9 | order_items             | chk_order_items_3             | discount_amount >= 0                  | Not individually tested |
|  10 | orders                  | chk_orders_1                  | total_amount >= 0                     | Not individually tested |
|  11 | payments                | chk_payments_1                | amount >= 0                           | Not individually tested |
|  12 | product_variants        | chk_product_variants_1        | cost_price >= 0                       | Not individually tested |
|  13 | product_variants        | chk_product_variants_2        | selling_price >= 0                    | Not individually tested |
|  14 | purchase_order_items    | chk_purchase_order_items_1    | ordered_quantity > 0                  | Not individually tested |
|  15 | purchase_order_items    | chk_purchase_order_items_2    | received_quantity >= 0                | Not individually tested |
|  16 | purchase_order_items    | chk_purchase_order_items_3    | received_quantity <= ordered_quantity | Not individually tested |
|  17 | purchase_order_items    | chk_purchase_order_items_4    | unit_cost >= 0                        | Not individually tested |
|  18 | purchase_orders         | chk_purchase_orders_1         | total_amount >= 0                     | Not individually tested |
|  19 | restock_recommendations | chk_restock_recommendations_1 | recommended_quantity >= 0             | Not individually tested |
|  20 | restock_recommendations | chk_restock_recommendations_2 | safety_stock >= 0                     | Not individually tested |
|  21 | returns                 | chk_returns_1                 | quantity > 0                          | Not individually tested |
|  22 | returns                 | chk_returns_2                 | refund_amount >= 0                    | Not individually tested |
|  23 | shipments               | chk_shipments_1               | delivery_date >= shipment_date        | Not individually tested |
|  24 | supplier_products       | chk_supplier_products_1       | supply_price >= 0                     | Not individually tested |
|  25 | supplier_products       | chk_supplier_products_2       | lead_time_days >= 0                   | Not individually tested |
|  26 | supplier_products       | chk_supplier_products_3       | minimum_order_quantity > 0            | Not individually tested |

All constraints listed above were verified through metadata inspection and confirmed as enforced.

---

### 11.5 Test Case — Negative ETL Rows Processed

| Parameter           | Details             |
| ------------------- | ------------------- |
| Test Case ID        | TC-CHK-001          |
| Module              | System Management   |
| Table               | etl_job_logs        |
| Column              | rows_processed      |
| Constraint Name     | chk_etl_job_logs_1  |
| Business Rule       | rows_processed >= 0 |
| Expected Error Code | 3819                |
| Actual Error Code   | 3819                |
| Test Status         | PASS                |

#### Reproducible Test SQL

```sql
START TRANSACTION;

-- Positive test: valid processed row count.
INSERT INTO etl_job_logs (
    job_name,
    started_at,
    rows_processed,
    status
)
VALUES (
    'CHECK_TEST_VALID',
    NOW(),
    100,
    'SUCCESS'
);

-- Negative test: invalid processed row count.
INSERT INTO etl_job_logs (
    job_name,
    started_at,
    rows_processed,
    status
)
VALUES (
    'CHECK_TEST_INVALID',
    NOW(),
    -100,
    'SUCCESS'
);

ROLLBACK;

-- Verify test data cleanup.
SELECT *
FROM etl_job_logs
WHERE job_name IN (
    'CHECK_TEST_VALID',
    'CHECK_TEST_INVALID'
);
```

#### Expected and Actual Results

| Operation                  | Expected Result    | Actual Result      | Status |
| -------------------------- | ------------------ | ------------------ | ------ |
| Insert 100 processed rows  | Accepted           | Accepted           | PASS   |
| Insert -100 processed rows | Rejected           | Rejected           | PASS   |
| Error code                 | 3819               | 3819               | PASS   |
| Violated constraint        | chk_etl_job_logs_1 | chk_etl_job_logs_1 | PASS   |
| Rollback cleanup           | No test records    | No test records    | PASS   |

#### Business Impact

The constraint prevents negative ETL processing statistics and protects the accuracy of data pipeline monitoring and operational reports.

**Final Test Result: PASS**

---

### 11.6 Inventory CHECK Constraint Test Setup

Inventory constraint testing requires valid warehouse and product variant references.

The previously executed test transaction created temporary records in the following tables:

- categories
- brands
- products
- product_variants
- warehouses
- inventory

The valid inventory fixture contained:

| Column                     | Test Value |
| -------------------------- | ---------: |
| on_hand                    |        100 |
| reserved                   |         20 |
| safety_stock               |         10 |
| Calculated available stock |         80 |

The following SQL provides a reproducible setup for the inventory CHECK constraint tests.

Execute the setup and subsequent inventory tests within the same MySQL session and transaction in an isolated development database.

```sql
START TRANSACTION;

SET @test_token = REPLACE(UUID(), '-', '');

INSERT INTO categories (category_name)
VALUES (CONCAT('CHECK_CAT_', @test_token));

SET @category_id = LAST_INSERT_ID();

INSERT INTO brands (brand_name)
VALUES (CONCAT('CHECK_BRAND_', @test_token));

SET @brand_id = LAST_INSERT_ID();

INSERT INTO products (
    category_id,
    brand_id,
    product_name
)
VALUES (
    @category_id,
    @brand_id,
    'Inventory CHECK Test Product'
);

SET @product_id = LAST_INSERT_ID();

INSERT INTO product_variants (
    product_id,
    sku,
    size,
    color,
    cost_price,
    selling_price
)
VALUES (
    @product_id,
    CONCAT('CHECK_', @test_token),
    'M',
    'Black',
    300.00,
    500.00
);

SET @variant_id = LAST_INSERT_ID();

INSERT INTO warehouses (
    warehouse_name,
    city
)
VALUES (
    'Inventory CHECK Test Warehouse',
    'Pune'
);

SET @warehouse_id = LAST_INSERT_ID();

INSERT INTO inventory (
    warehouse_id,
    variant_id,
    on_hand,
    reserved,
    safety_stock
)
VALUES (
    @warehouse_id,
    @variant_id,
    100,
    20,
    10
);
```

The valid inventory fixture was successfully created during the original testing session.

The setup above uses generated test identifiers to make the documented reproduction less susceptible to duplicate test values.

---

### 11.7 Test Case — Negative On-Hand Stock

| Parameter           | Details              |
| ------------------- | -------------------- |
| Test Case ID        | TC-CHK-002           |
| Module              | Inventory Management |
| Table               | inventory            |
| Column              | on_hand              |
| Constraint Name     | chk_inventory_1      |
| Business Rule       | on_hand >= 0         |
| Expected Error Code | 3819                 |
| Actual Error Code   | 3819                 |
| Test Status         | PASS                 |

#### Reproducible Test SQL

```sql
UPDATE inventory
SET on_hand = -1,
    reserved = 0
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Expected Result

MySQL must reject negative on-hand inventory.

#### Actual Result

MySQL rejected the invalid inventory operation with error code 3819 and identified chk_inventory_1 as the violated constraint.

#### Business Impact

Physical inventory quantities cannot be represented as negative stock under the defined business rule.

**Final Test Result: PASS**

---

### 11.8 Test Case — Negative Reserved Stock

| Parameter           | Details              |
| ------------------- | -------------------- |
| Test Case ID        | TC-CHK-003           |
| Module              | Inventory Management |
| Table               | inventory            |
| Column              | reserved             |
| Constraint Name     | chk_inventory_2      |
| Business Rule       | reserved >= 0        |
| Expected Error Code | 3819                 |
| Actual Error Code   | 3819                 |
| Test Status         | PASS                 |

#### Reproducible Test SQL

```sql
UPDATE inventory
SET reserved = -1
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Expected Result

MySQL must reject negative reserved inventory quantities.

#### Actual Result

MySQL rejected the invalid inventory operation with error code 3819 and identified chk_inventory_2 as the violated constraint.

#### Business Impact

The constraint prevents invalid reservation quantities and protects available stock calculations.

**Final Test Result: PASS**

---

### 11.9 Test Case — Negative Safety Stock

| Parameter           | Details              |
| ------------------- | -------------------- |
| Test Case ID        | TC-CHK-004           |
| Module              | Inventory Management |
| Table               | inventory            |
| Column              | safety_stock         |
| Constraint Name     | chk_inventory_3      |
| Business Rule       | safety_stock >= 0    |
| Expected Error Code | 3819                 |
| Actual Error Code   | 3819                 |
| Test Status         | PASS                 |

#### Reproducible Test SQL

```sql
UPDATE inventory
SET safety_stock = -1
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Expected Result

MySQL must reject negative safety stock quantities.

#### Actual Result

MySQL rejected the invalid inventory operation with error code 3819 and identified chk_inventory_3 as the violated constraint.

#### Business Impact

The constraint protects minimum stock buffer calculations and replenishment planning.

**Final Test Result: PASS**

---

### 11.10 Test Case — Reserved Stock Exceeding On-Hand Stock

| Parameter           | Details              |
| ------------------- | -------------------- |
| Test Case ID        | TC-CHK-005           |
| Module              | Inventory Management |
| Table               | inventory            |
| Columns             | reserved, on_hand    |
| Constraint Name     | chk_inventory_4      |
| Business Rule       | reserved <= on_hand  |
| Expected Error Code | 3819                 |
| Actual Error Code   | 3819                 |
| Test Status         | PASS                 |

#### Reproducible Test SQL

```sql
UPDATE inventory
SET reserved = 101
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Expected Result

MySQL must reject reserved stock exceeding the existing on-hand quantity of 100 units.

#### Actual Result

MySQL rejected the invalid inventory operation with error code 3819 and identified chk_inventory_4 as the violated constraint.

#### Business Impact

The constraint prevents the database from storing a reserved quantity greater than physical stock.

This provides a database-level safeguard against invalid inventory reservations.

However, this constraint alone does not establish complete protection against concurrent overselling. Transaction management, atomic inventory updates, and concurrency testing are also required.

**Final Test Result: PASS**

---

### 11.11 Inventory Integrity Verification

The following query verifies that rejected inventory operations do not modify the original valid record.

```sql
SELECT
    warehouse_id,
    variant_id,
    on_hand,
    reserved,
    safety_stock,
    on_hand - reserved AS available_stock
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Actual Observed Inventory Values

| Parameter       | Expected | Actual | Status |
| --------------- | -------: | -----: | ------ |
| On-hand stock   |      100 |    100 | PASS   |
| Reserved stock  |       20 |     20 | PASS   |
| Safety stock    |       10 |     10 | PASS   |
| Available stock |       80 |     80 | PASS   |

The original valid inventory record remained unchanged after the rejected operations.

### 11.12 Transaction Rollback and Cleanup

```sql
ROLLBACK;

SELECT
    'categories' AS table_name,
    COUNT(*) AS remaining_test_records
FROM categories
WHERE category_id = @category_id

UNION ALL

SELECT
    'brands',
    COUNT(*)
FROM brands
WHERE brand_id = @brand_id

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM products
WHERE product_id = @product_id

UNION ALL

SELECT
    'product_variants',
    COUNT(*)
FROM product_variants
WHERE variant_id = @variant_id

UNION ALL

SELECT
    'warehouses',
    COUNT(*)
FROM warehouses
WHERE warehouse_id = @warehouse_id

UNION ALL

SELECT
    'inventory',
    COUNT(*)
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

#### Actual Cleanup Results

| Table            | Remaining Test Records | Status |
| ---------------- | ---------------------: | ------ |
| categories       |                      0 | PASS   |
| brands           |                      0 | PASS   |
| products         |                      0 | PASS   |
| product_variants |                      0 | PASS   |
| warehouses       |                      0 | PASS   |
| inventory        |                      0 | PASS   |

All temporary inventory testing records were successfully removed during the original testing session.

### 11.13 CHECK Constraint Testing Summary

| Metric                                           | Result |
| ------------------------------------------------ | -----: |
| Total CHECK constraints                          |     26 |
| Metadata-verified constraints                    |     26 |
| Enforced constraints                             |     26 |
| Individually functionally tested constraints     |      5 |
| Passed functional test cases                     |      5 |
| Failed functional test cases                     |      0 |
| Constraints not individually functionally tested |     21 |
| Metadata verification coverage                   |   100% |
| Individual functional constraint coverage        | 19.23% |

### 11.14 Conclusion and Limitations

All 26 CHECK constraints were verified through database metadata inspection and confirmed as enforced.

All five recorded representative CHECK constraint tests produced the expected results.

Invalid inventory operations were rejected, the original valid inventory values remained unchanged, and temporary testing records were successfully removed.

The remaining 21 CHECK constraints require additional individual functional tests before exhaustive CHECK constraint testing coverage can be claimed.

The SQL examples in this section are reproducible equivalents of the previously executed tests. Generated fixture identifiers and selected invalid values are documentation choices and are not presented as verbatim historical execution transcripts.

**Representative CHECK Constraint Testing Result: PASS**

**Exhaustive Functional Testing Coverage: Not Yet Achieved**

---

## 12. DEFAULT Value Testing

### 12.1 Testing Objective

DEFAULT values improve data consistency by automatically assigning predefined values when applicable columns are omitted during record insertion.

The objective of this testing is to verify automatic value assignments for selected customer, warehouse, and ETL job records.

### 12.2 Test Case — Customer Automatic Values

| Parameter            | Details                    |
| -------------------- | -------------------------- |
| Test Case ID         | TC-DEF-001                 |
| Module               | Master Data                |
| Table                | customers                  |
| Tested Columns       | phone, created_at          |
| Test Type            | Positive Testing           |
| Expected Phone Value | NULL                       |
| Expected Timestamp   | Current database timestamp |
| Test Status          | PASS                       |

#### Reproducible Test SQL

```sql
START TRANSACTION;

SET @test_email = CONCAT(
    'default_',
    REPLACE(UUID(), '-', ''),
    '@example.com'
);

-- Omit phone and created_at.
INSERT INTO customers (
    full_name,
    email
)
VALUES (
    'Default Value Test Customer',
    @test_email
);

SET @test_customer_id = LAST_INSERT_ID();

SELECT
    customer_id,
    full_name,
    email,
    phone,
    created_at,
    CASE
        WHEN phone IS NULL THEN 'PASS'
        ELSE 'FAIL'
    END AS phone_test,
    CASE
        WHEN created_at IS NOT NULL THEN 'PASS'
        ELSE 'FAIL'
    END AS timestamp_test
FROM customers
WHERE customer_id = @test_customer_id;

ROLLBACK;

SELECT COUNT(*) AS remaining_test_records
FROM customers
WHERE customer_id = @test_customer_id;
```

#### Actual Execution Results

| Parameter              | Expected                | Actual              | Status |
| ---------------------- | ----------------------- | ------------------- | ------ |
| Customer insertion     | Successful              | Successful          | PASS   |
| phone                  | NULL                    | NULL                | PASS   |
| created_at             | Automatically generated | 2026-12-14 14:01:02 | PASS   |
| Remaining test records | 0                       | 0                   | PASS   |

The recorded post-restart health check generated customer ID 11.

The generated identifier and timestamp are historical execution results and may differ when the test is reproduced.

#### Business Impact

Automatic creation timestamps support customer registration tracking, historical analysis, and auditing.

Nullable optional phone information allows customer records to be created when a phone number is unavailable.

The phone column is nullable with an implicit NULL default. This is distinct from an explicitly configured non-NULL default.

**Final Test Result: PASS**

---

### 12.3 Test Case — Warehouse Active Status

| Parameter          | Details     |
| ------------------ | ----------- |
| Test Case ID       | TC-DEF-002  |
| Module             | Master Data |
| Table              | warehouses  |
| Tested Column      | is_active   |
| Default Definition | TRUE        |
| Expected Value     | 1           |
| Actual Value       | 1           |
| Test Status        | PASS        |

#### Reproducible Test SQL

```sql
START TRANSACTION;

-- Omit the is_active column.
INSERT INTO warehouses (
    warehouse_name,
    city
)
VALUES (
    'Default Value Test Warehouse',
    'Pune'
);

SET @test_warehouse_id = LAST_INSERT_ID();

SELECT
    warehouse_id,
    warehouse_name,
    is_active,
    CASE
        WHEN is_active = 1 THEN 'PASS'
        ELSE 'FAIL'
    END AS default_test
FROM warehouses
WHERE warehouse_id = @test_warehouse_id;

ROLLBACK;

SELECT COUNT(*) AS remaining_test_records
FROM warehouses
WHERE warehouse_id = @test_warehouse_id;
```

#### Actual Execution Results

| Parameter              | Expected   | Actual     | Status |
| ---------------------- | ---------- | ---------- | ------ |
| Warehouse insertion    | Successful | Successful | PASS   |
| is_active              | 1          | 1          | PASS   |
| Remaining test records | 0          | 0          | PASS   |

The recorded post-restart health check generated warehouse ID 3.

#### Business Impact

New warehouses are active by default unless a different value is explicitly provided.

This simplifies warehouse registration and supports consistent operational status management.

In MySQL, BOOLEAN is represented as TINYINT(1), and TRUE is represented numerically as 1.

**Final Test Result: PASS**

---

### 12.4 Test Case — ETL Rows Processed Default

| Parameter          | Details           |
| ------------------ | ----------------- |
| Test Case ID       | TC-DEF-003        |
| Module             | System Management |
| Table              | etl_job_logs      |
| Tested Column      | rows_processed    |
| Default Definition | 0                 |
| Expected Value     | 0                 |
| Actual Value       | 0                 |
| Test Status        | PASS              |

#### Reproducible Test SQL

```sql
START TRANSACTION;

-- Omit rows_processed.
INSERT INTO etl_job_logs (
    job_name,
    started_at,
    status
)
VALUES (
    'Default Value Test ETL Job',
    NOW(),
    'SUCCESS'
);

SET @test_job_id = LAST_INSERT_ID();

SELECT
    job_id,
    job_name,
    rows_processed,
    CASE
        WHEN rows_processed = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS default_test
FROM etl_job_logs
WHERE job_id = @test_job_id;

ROLLBACK;

SELECT COUNT(*) AS remaining_test_records
FROM etl_job_logs
WHERE job_id = @test_job_id;
```

#### Actual Execution Results

| Parameter              | Expected   | Actual     | Status |
| ---------------------- | ---------- | ---------- | ------ |
| ETL job insertion      | Successful | Successful | PASS   |
| rows_processed         | 0          | 0          | PASS   |
| Remaining test records | 0          | 0          | PASS   |

The recorded post-restart health check generated ETL job ID 3.

#### Business Impact

The default value initializes ETL processing statistics to zero when no processed row count is provided.

This supports consistent data pipeline monitoring and reporting.

**Final Test Result: PASS**

---

### 12.5 DEFAULT Testing Summary

| Test Case                 | Tested Column  | Expected          | Actual              | Status |
| ------------------------- | -------------- | ----------------- | ------------------- | ------ |
| Customer automatic values | phone          | NULL              | NULL                | PASS   |
| Customer automatic values | created_at     | Current timestamp | Generated timestamp | PASS   |
| Warehouse active status   | is_active      | 1                 | 1                   | PASS   |
| ETL processing statistics | rows_processed | 0                 | 0                   | PASS   |

| Metric                               | Result |
| ------------------------------------ | -----: |
| Documented test cases                |      3 |
| Verified automatic value assignments |      4 |
| Passed test cases                    |      3 |
| Failed test cases                    |      0 |

### 12.6 Testing Limitations

The documented tests represent selected default and automatic value assignments.

They do not establish exhaustive functional coverage of every default-enabled column in the database.

The original health check used a shared transaction. The SQL examples above use separate transactions for independent reproduction.

These examples are reproducible equivalents rather than verbatim historical execution transcripts.

**Representative DEFAULT Testing Result: PASS**

---

## 13. Composite Primary Key Testing

### 13.1 Testing Objective

Composite primary keys ensure that a combination of multiple columns uniquely identifies a database record.

The objective of this test is to verify that duplicate warehouse and product variant combinations cannot exist in the inventory table.

### 13.2 Composite Primary Key Register

| No. | Table                   | Primary Key Columns                     | Metadata Status | Functional Test Status  |
| --: | ----------------------- | --------------------------------------- | --------------- | ----------------------- |
|   1 | supplier_products       | supplier_id, variant_id                 | PASS            | Not individually tested |
|   2 | inventory               | warehouse_id, variant_id                | PASS            | PASS                    |
|   3 | daily_sales_summary     | sales_date, variant_id                  | PASS            | Not individually tested |
|   4 | daily_inventory_summary | snapshot_date, warehouse_id, variant_id | PASS            | Not individually tested |

### 13.3 Test Case — Duplicate Inventory Composite Key

| Parameter           | Details                       |
| ------------------- | ----------------------------- |
| Test Case ID        | TC-CPK-001                    |
| Module              | Inventory Management          |
| Table               | inventory                     |
| Constraint Type     | Composite PRIMARY KEY         |
| Key Columns         | warehouse_id, variant_id      |
| Test Type           | Positive and Negative Testing |
| Expected Error Code | 1062                          |
| Actual Error Code   | 1062                          |
| Test Status         | PASS                          |

### 13.4 Test Prerequisites

The inventory test requires valid warehouse and product variant records.

The original composite primary key test was executed using the same temporary inventory fixture as the inventory CHECK constraint tests.

To reproduce this test independently:

1. Execute the inventory fixture setup documented in Section 11.6.
2. Keep the transaction open.
3. Confirm that the valid inventory record exists.
4. Execute the duplicate insertion documented below.
5. Verify the original inventory record.
6. Roll back the transaction and verify cleanup.

### 13.5 Original Inventory Fixture

| Column       | Original Test Value |
| ------------ | ------------------: |
| warehouse_id |                   1 |
| variant_id   |                   1 |
| on_hand      |                 100 |
| reserved     |                  20 |
| safety_stock |                  10 |

The original test used warehouse ID 1 and variant ID 1. Generated identifiers may differ during subsequent executions.

### 13.6 Reproducible Test SQL

Execute the following statements after creating the inventory fixture described in Section 11.6.

```sql
-- Verify the existing inventory record.
SELECT
    warehouse_id,
    variant_id,
    on_hand,
    reserved,
    safety_stock
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;

-- Attempt to insert a duplicate composite key.
INSERT INTO inventory (
    warehouse_id,
    variant_id,
    on_hand,
    reserved,
    safety_stock
)
VALUES (
    @warehouse_id,
    @variant_id,
    200,
    30,
    15
);

-- Verify that the original record remains unchanged.
SELECT
    warehouse_id,
    variant_id,
    on_hand,
    reserved,
    safety_stock,
    on_hand - reserved AS available_stock
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;

-- Verify that only one matching inventory record exists.
SELECT COUNT(*) AS matching_records
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;

-- Remove all temporary fixture records.
ROLLBACK;

-- Verify inventory cleanup.
SELECT COUNT(*) AS remaining_test_records
FROM inventory
WHERE warehouse_id = @warehouse_id
    AND variant_id = @variant_id;
```

For complete fixture cleanup verification, use the table-level verification queries documented in Section 11.12.

### 13.7 Expected Results

- The original inventory record should be accepted.
- The duplicate warehouse and variant combination should be rejected.
- MySQL should return error code 1062.
- The original inventory quantities should remain unchanged.
- Only one inventory record should exist for the tested key combination before rollback.
- All temporary fixture records should be removed after rollback.

### 13.8 Actual Execution Results

| Operation                         | Observed Result       | Status |
| --------------------------------- | --------------------- | ------ |
| Valid inventory fixture           | Successfully created  | PASS   |
| Duplicate composite key insertion | Rejected by MySQL     | PASS   |
| Error code                        | 1062                  | PASS   |
| Violated key                      | inventory.PRIMARY     | PASS   |
| Duplicate key value               | 1-1                   | PASS   |
| Original on-hand stock            | 100                   | PASS   |
| Original reserved stock           | 20                    | PASS   |
| Original safety stock             | 10                    | PASS   |
| Original available stock          | 80                    | PASS   |
| Transaction rollback              | Successfully executed | PASS   |
| Temporary fixture cleanup         | No records remained   | PASS   |

The matching-record count query is included as an additional reproduction check. Its separate historical execution result is not asserted here.

### 13.9 Business Impact

The composite primary key ensures that each warehouse maintains a single inventory record for each product variant.

This prevents duplicate stock records and supports:

- Accurate warehouse-level inventory tracking.
- Reliable stock reservation calculations.
- Consistent inventory reporting.
- Correct inventory movement references.
- Reliable replenishment recommendations.

### 13.10 Composite Primary Key Testing Summary

| Metric                                                  | Result |
| ------------------------------------------------------- | -----: |
| Total composite primary keys                            |      4 |
| Metadata-verified composite primary keys                |      4 |
| Individually functionally tested composite primary keys |      1 |
| Passed functional test cases                            |      1 |
| Failed functional test cases                            |      0 |
| Remaining individually untested composite primary keys  |      3 |
| Metadata verification coverage                          |   100% |
| Individual functional constraint coverage               |    25% |

### 13.11 Conclusion and Limitations

The inventory composite primary key successfully rejected a duplicate warehouse and product variant combination.

The original inventory record remained unchanged, and the temporary test records were removed through transaction rollback.

The remaining three composite primary keys were verified through metadata inspection but have not been individually functionally tested in the recorded test suite.

Composite foreign keys are separate constraints and are not covered by this duplicate primary key test.

The documented SQL is a reproducible equivalent of the previously executed test rather than a verbatim historical execution transcript.

**Representative Composite Primary Key Testing Result: PASS**

---

## 14. Transaction Rollback and Test Data Cleanup

### 14.1 Testing Objective

The objective of transaction-based testing is to isolate temporary test operations, protect existing database records, and ensure that testing does not leave unwanted data in the development database.

CommerceIQ uses the InnoDB storage engine, which supports transactional data manipulation and rollback.

### 14.2 Transaction Testing Workflow

The following workflow was used during representative database constraint testing:

1. Start an explicit database transaction.
2. Create valid temporary test records where required.
3. Execute operations that intentionally violate database constraints.
4. Verify that MySQL rejects invalid operations.
5. Inspect existing valid records to confirm data integrity.
6. Roll back the transaction.
7. Verify that temporary test records have been removed.

### 14.3 Transaction Commands

```sql
START TRANSACTION;

-- Execute valid and invalid test operations.
-- Inspect constraint violations.
-- Verify existing record integrity.

ROLLBACK;
```

The SQL above illustrates the transaction workflow and is not a standalone functional test.

### 14.4 Actual Rollback Verification Results

| Testing Category              | Cleanup Result                                         | Status |
| ----------------------------- | ------------------------------------------------------ | ------ |
| Primary Key Testing           | Temporary customer records removed                     | PASS   |
| UNIQUE Testing                | Temporary customer records removed                     | PASS   |
| Foreign Key Testing           | No invalid address records remained                    | PASS   |
| NOT NULL Testing              | No invalid customer records remained                   | PASS   |
| ETL CHECK Testing             | Temporary ETL records removed                          | PASS   |
| Inventory CHECK Testing       | Temporary inventory fixtures removed                   | PASS   |
| DEFAULT Testing               | Temporary customer, warehouse, and ETL records removed | PASS   |
| Composite Primary Key Testing | Temporary inventory fixtures removed                   | PASS   |

### 14.5 Inventory Fixture Cleanup Verification

The inventory testing transaction created temporary records across six related tables.

The following cleanup results were observed after rollback.

| Table            | Remaining Test Records | Status |
| ---------------- | ---------------------: | ------ |
| categories       |                      0 | PASS   |
| brands           |                      0 | PASS   |
| products         |                      0 | PASS   |
| product_variants |                      0 | PASS   |
| warehouses       |                      0 | PASS   |
| inventory        |                      0 | PASS   |

All temporary inventory fixtures were successfully removed.

### 14.6 Post-Restart Health Check Cleanup

During the recorded post-restart health check, temporary records were created in three tables to validate default values and selected constraints.

The following cleanup results were observed after rollback.

| Table        | Remaining Test Records | Status |
| ------------ | ---------------------: | ------ |
| customers    |                      0 | PASS   |
| warehouses   |                      0 | PASS   |
| etl_job_logs |                      0 | PASS   |

### 14.7 Transaction Management Observations

- Explicit transactions supported safe temporary test data management.
- Rejected constraint operations did not modify the original valid inventory record.
- Rollback removed uncommitted test records.
- An earlier committed test customer required targeted deletion before repeating the UNIQUE constraint test.
- Rollback does not undo changes that have already been committed.
- AUTO_INCREMENT values consumed during testing may not be reused after rollback.
- Gaps in generated identifiers do not indicate a primary key integrity failure.
- MySQL DDL operations may cause implicit commits and should not be mixed into rollback-based data tests.

### 14.8 Transaction Testing Limitations

The recorded tests demonstrate representative rollback behaviour and test data cleanup.

They do not establish complete ACID compliance testing, transaction isolation guarantees, deadlock handling, or concurrent inventory reservation correctness.

These areas require dedicated transaction and concurrency tests.

**Representative Rollback and Cleanup Verification: PASS**

---

## 15. Post-Restart Database Health Check

### 15.1 Health Check Objective

A database health check was performed after restarting the development computer to verify database availability, schema persistence, constraint configuration, representative constraint behaviour, and temporary test data cleanup.

### 15.2 Database Environment Verification

| Parameter          | Expected           | Actual             | Status |
| ------------------ | ------------------ | ------------------ | ------ |
| MySQL Version      | 8.0.45             | 8.0.45             | PASS   |
| Active Database    | commerceiq         | commerceiq         | PASS   |
| Autocommit         | 1                  | 1                  | PASS   |
| Foreign Key Checks | 1                  | 1                  | PASS   |
| Unique Checks      | 1                  | 1                  | PASS   |
| Character Set      | utf8mb4            | utf8mb4            | PASS   |
| Collation          | utf8mb4_0900_ai_ci | utf8mb4_0900_ai_ci | PASS   |

### 15.3 Schema Structure Verification

| Database Object                 | Expected | Actual | Status |
| ------------------------------- | -------: | -----: | ------ |
| Database Tables                 |       26 |     26 | PASS   |
| InnoDB Tables                   |       26 |     26 | PASS   |
| Primary Key Constraints         |       26 |     26 | PASS   |
| Foreign Key Constraints         |       30 |     30 | PASS   |
| UNIQUE Constraints              |       11 |     11 | PASS   |
| CHECK Constraints               |       26 |     26 | PASS   |
| Total Key and CHECK Constraints |       93 |     93 | PASS   |
| Enforced CHECK Constraints      |       26 |     26 | PASS   |
| Non-enforced CHECK Constraints  |        0 |      0 | PASS   |

### 15.4 Reproducible Health Check Queries

The following read-only queries provide a reproducible subset of the original database health check.

#### Database Environment

```sql
SELECT
    VERSION() AS mysql_version,
    DATABASE() AS active_database,
    @@SESSION.autocommit AS autocommit_status,
    @@SESSION.foreign_key_checks AS foreign_key_checks,
    @@SESSION.unique_checks AS unique_checks;
```

#### Database Character Set and Collation

```sql
SELECT
    SCHEMA_NAME,
    DEFAULT_CHARACTER_SET_NAME,
    DEFAULT_COLLATION_NAME
FROM information_schema.SCHEMATA
WHERE SCHEMA_NAME = 'commerceiq';
```

#### Database Table Count

```sql
SELECT COUNT(*) AS total_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'commerceiq'
    AND TABLE_TYPE = 'BASE TABLE';
```

#### Storage Engine Verification

```sql
SELECT
    ENGINE,
    COUNT(*) AS table_count
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'commerceiq'
    AND TABLE_TYPE = 'BASE TABLE'
GROUP BY ENGINE;
```

#### Constraint Count Verification

```sql
SELECT
    CONSTRAINT_TYPE,
    COUNT(*) AS constraint_count
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'commerceiq'
GROUP BY CONSTRAINT_TYPE
ORDER BY CONSTRAINT_TYPE;
```

#### CHECK Constraint Enforcement

```sql
SELECT
    ENFORCED,
    COUNT(*) AS constraint_count
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'commerceiq'
    AND CONSTRAINT_TYPE = 'CHECK'
GROUP BY ENFORCED;
```

### 15.5 Database Record Count Verification

Exact record counts were inspected for all 26 tables during the recorded post-restart health check, before temporary health check fixtures were inserted.

| No. | Table                   | Actual Record Count |
| --: | ----------------------- | ------------------: |
|   1 | audit_logs              |                   0 |
|   2 | brands                  |                   0 |
|   3 | categories              |                   0 |
|   4 | customer_addresses      |                   0 |
|   5 | customer_rfm_summary    |                   0 |
|   6 | customers               |                   0 |
|   7 | daily_inventory_summary |                   0 |
|   8 | daily_sales_summary     |                   0 |
|   9 | demand_forecasts        |                   0 |
|  10 | etl_job_logs            |                   0 |
|  11 | inventory               |                   0 |
|  12 | inventory_movements     |                   0 |
|  13 | model_registry          |                   0 |
|  14 | order_items             |                   0 |
|  15 | orders                  |                   0 |
|  16 | payments                |                   0 |
|  17 | product_variants        |                   0 |
|  18 | products                |                   0 |
|  19 | purchase_order_items    |                   0 |
|  20 | purchase_orders         |                   0 |
|  21 | restock_recommendations |                   0 |
|  22 | returns                 |                   0 |
|  23 | shipments               |                   0 |
|  24 | supplier_products       |                   0 |
|  25 | suppliers               |                   0 |
|  26 | warehouses              |                   0 |

**Total Records at the Recorded Pre-Test Check: 0**

All 26 tables were empty at the recorded pre-test verification stage.

This result applies to the Day 2 development database before synthetic data generation. Empty tables are not a general requirement for a healthy production database.

### 15.6 Representative Post-Restart Functional Verification

| Test Operation                      | Expected               | Actual                 | Status |
| ----------------------------------- | ---------------------- | ---------------------- | ------ |
| Customer phone omitted              | NULL                   | NULL                   | PASS   |
| Customer creation timestamp omitted | Generated timestamp    | Generated timestamp    | PASS   |
| Warehouse active status omitted     | 1                      | 1                      | PASS   |
| ETL rows processed omitted          | 0                      | 0                      | PASS   |
| Duplicate customer email            | Error 1062             | Error 1062             | PASS   |
| Negative ETL rows processed         | Error 3819             | Error 3819             | PASS   |
| Transaction rollback                | Successful             | Successful             | PASS   |
| Temporary fixture cleanup           | Zero remaining records | Zero remaining records | PASS   |

These checks repeat selected behaviours documented in earlier sections and are not counted as additional unique functional test cases.

### 15.7 Health Check Conclusion

The database remained accessible after the development computer was restarted.

The recorded health check confirmed the expected schema structure, InnoDB storage engine configuration, key and CHECK constraint counts, CHECK constraint enforcement, and representative functional behaviour.

Temporary health check records were removed successfully.

**Recorded Post-Restart Database Health Check: PASS**

---

## 16. Consolidated Constraint Testing Summary

### 16.1 Functional Test Case Register

| No. | Test Category         | Test Description                     | Expected Behaviour           | Actual Result            | Status |
| --: | --------------------- | ------------------------------------ | ---------------------------- | ------------------------ | ------ |
|   1 | PRIMARY KEY           | Duplicate customer identifier        | Error 1062                   | Error 1062               | PASS   |
|   2 | UNIQUE                | Duplicate customer email             | Error 1062                   | Error 1062               | PASS   |
|   3 | FOREIGN KEY           | Invalid customer reference           | Error 1452                   | Error 1452               | PASS   |
|   4 | NOT NULL              | Missing mandatory customer name      | Error 1048                   | Error 1048               | PASS   |
|   5 | CHECK                 | Negative ETL rows processed          | Error 3819                   | Error 3819               | PASS   |
|   6 | CHECK                 | Negative on-hand inventory           | Error 3819                   | Error 3819               | PASS   |
|   7 | CHECK                 | Negative reserved inventory          | Error 3819                   | Error 3819               | PASS   |
|   8 | CHECK                 | Negative safety stock                | Error 3819                   | Error 3819               | PASS   |
|   9 | CHECK                 | Reserved stock exceeds on-hand stock | Error 3819                   | Error 3819               | PASS   |
|  10 | DEFAULT               | Customer automatic values            | NULL and generated timestamp | Expected values assigned | PASS   |
|  11 | DEFAULT               | Warehouse active status              | 1                            | 1                        | PASS   |
|  12 | DEFAULT               | ETL rows processed                   | 0                            | 0                        | PASS   |
|  13 | Composite PRIMARY KEY | Duplicate inventory key combination  | Error 1062                   | Error 1062               | PASS   |

### 16.2 Test Case Statistics

| Test Category         | Documented Cases | Passed | Failed |
| --------------------- | ---------------: | -----: | -----: |
| PRIMARY KEY           |                1 |      1 |      0 |
| UNIQUE                |                1 |      1 |      0 |
| FOREIGN KEY           |                1 |      1 |      0 |
| NOT NULL              |                1 |      1 |      0 |
| CHECK                 |                5 |      5 |      0 |
| DEFAULT               |                3 |      3 |      0 |
| Composite PRIMARY KEY |                1 |      1 |      0 |
| Total                 |               13 |     13 |      0 |

Representative test pass rate:

Test Pass Rate = (Passed Test Cases / Documented Test Cases) × 100

Test Pass Rate = (13 / 13) × 100 = 100%

The pass rate represents the final outcomes of the 13 documented representative test cases. It is not a measure of exhaustive database constraint coverage.

The initial UNIQUE test setup issue was resolved before the successful retest.

### 16.3 Constraint Metadata and Functional Coverage

| Constraint Category | Total Constraints | Metadata Verified | Individually Functionally Tested | Remaining Individually Untested |
| ------------------- | ----------------: | ----------------: | -------------------------------: | ------------------------------: |
| PRIMARY KEY         |                26 |                26 |                                2 |                              24 |
| FOREIGN KEY         |                30 |                30 |                                1 |                              29 |
| UNIQUE              |                11 |                11 |                                1 |                              10 |
| CHECK               |                26 |                26 |                                5 |                              21 |
| Total               |                93 |                93 |                                9 |                              84 |

The two individually tested primary keys include the customers primary key and the inventory composite primary key.

Composite primary keys are a subset of primary keys and are not counted again in the total constraint count.

NOT NULL and DEFAULT tests are documented separately because they are column-level properties and are not included in the 93 key and CHECK constraint count.

### 16.4 Coverage Metrics

| Metric                                               | Result |
| ---------------------------------------------------- | -----: |
| Key and CHECK constraint metadata coverage           |   100% |
| Individual key and CHECK functional coverage         |  9.68% |
| Individual CHECK constraint functional coverage      | 19.23% |
| Individual composite primary key functional coverage |    25% |
| Documented representative test pass rate             |   100% |

Metadata coverage confirms the presence of expected constraint definitions.

Individual functional coverage measures how many distinct constraints were directly exercised by the recorded representative tests.

Test pass rate measures the outcomes of the documented test cases.

These metrics must not be interpreted as equivalent measures.

### 16.5 MySQL Error Code Reference

| Error Code | SQLSTATE | Description                                                             |
| ---------: | -------- | ----------------------------------------------------------------------- |
|       1062 | 23000    | Duplicate entry for a primary or unique key                             |
|       1452 | 23000    | Cannot add or update a child row because a foreign key constraint fails |
|       1048 | 23000    | A mandatory column cannot be NULL                                       |
|       3819 | HY000    | CHECK constraint violation                                              |

The numeric error codes were observed during the recorded tests. SQLSTATE values and descriptions are included as MySQL technical reference information.

---

## 17. Testing Limitations and Future Validation

### 17.1 Current Testing Limitations

The recorded Day 2 testing validates selected database integrity requirements but does not establish complete production readiness.

The following areas require additional validation:

- Individual functional testing of the remaining key and CHECK constraints.
- Exhaustive mandatory column and default value testing.
- Composite foreign key functional testing.
- Foreign key parent deletion and update behaviour.
- Additional positive, negative, and boundary-value tests.
- Concurrent inventory reservations and overselling prevention.
- Transaction isolation and deadlock handling.
- Large-scale synthetic data validation.
- Query performance and indexing benchmarks.
- Stored procedure and trigger integration testing.
- ETL pipeline and demand forecasting validation.

### 17.2 Documentation and Reproducibility

This report documents previously observed database test outcomes.

The SQL examples are reproducible equivalents of the original test operations rather than complete verbatim execution transcripts.

Some examples use generated identifiers, independent transactions, and additional verification queries to improve reproducibility.

The reconstructed scripts have not been independently rerun as a consolidated automated test suite.

All test scripts should be executed in an isolated development or testing database.

---

## 18. Final Testing Conclusion

The CommerceIQ Day 2 physical database schema underwent metadata validation and representative functional constraint testing.

The recorded results established the following:

- All 26 expected database tables were present.
- All 26 tables used the InnoDB storage engine.
- All 188 expected columns were verified through schema metadata.
- All 93 expected key and CHECK constraints were verified through metadata inspection.
- All 26 CHECK constraints were confirmed as enforced.
- All 60 expected indexes were verified through schema metadata.
- All 13 documented representative functional test cases achieved their expected final outcomes.
- Invalid primary key, unique key, foreign key, mandatory column, CHECK, and composite primary key operations were rejected.
- Selected automatic default values were assigned correctly.
- Temporary test records were successfully removed.
- The recorded post-restart database health check passed.

The database schema is suitable for proceeding to the planned synthetic data generation stage, subject to completion of the remaining Day 2 deliverables.

Additional functional, concurrency, integration, scalability, and performance testing remains necessary before production readiness can be established.

| Final Assessment                         | Result              |
| ---------------------------------------- | ------------------- |
| Schema Metadata Validation               | PASS                |
| Representative Functional Testing        | PASS                |
| Transaction Rollback Verification        | PASS                |
| Temporary Test Data Cleanup              | PASS                |
| Recorded Post-Restart Health Check       | PASS                |
| Exhaustive Constraint Functional Testing | Not Yet Complete    |
| Production Readiness                     | Not Yet Established |
| Day 2 Representative Constraint Testing  | PASS                |

---

**Project:** CommerceIQ

**Prepared By:** Aniket Lahase

**Project Phase:** Day 2 — Physical Schema SQL

**Documentation Date:** 16 December 2026

**End of Constraint Testing Report**
