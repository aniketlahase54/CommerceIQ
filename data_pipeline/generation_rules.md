# CommerceIQ — Synthetic Data Generation Rules

## 1. Objective

Generate realistic, reproducible, and relationally consistent synthetic e-commerce data for database testing, performance benchmarking, business analytics, and machine learning.

## 2. Technology Stack

- Python 3.14.2
- Faker 40.69.0
- NumPy 2.4.1
- Pandas 2.3.3
- MySQL 8.0
- CSV-based bulk loading

## 3. Data Generation Rules

### Customer Data

- Generate realistic customer profiles.
- Maintain unique customer email addresses.
- Simulate repeat and occasional customers.

### Product Data

- Maintain valid category, brand, and variant relationships.
- Generate valid product prices and unique identifiers.
- Simulate unequal product popularity.

### Historical Transactions

- Generate 24 months of historical data.
- Simulate seasonal demand and promotional variations.
- Maintain chronological consistency between business events.

### Inventory

- Prevent negative available stock.
- Maintain consistency between inventory balances and movements.
- Respect warehouse and product variant relationships.

### Supplier Data

- Maintain valid supplier-product relationships.
- Simulate realistic supplier lead times.

### Orders and Returns

- Reference existing customers and product variants.
- Maintain valid order totals and quantities.
- Generate returns against eligible order items.

## 4. Data Integrity

- Primary key uniqueness
- Foreign key consistency
- NOT NULL constraint compliance
- UNIQUE constraint compliance
- CHECK constraint compliance
- Valid business relationships

## 5. Reproducibility

Use a configurable fixed random seed for Faker and NumPy.

Proposed default seed: 42.

## 6. Data Generation Strategy

- Generate master data before dependent transactions.
- Generate large datasets in configurable batches.
- Export generated records into CSV files.
- Load records according to foreign key dependencies.
- Validate data before and after ingestion.

## 7. Validation and Benchmarking

- Record counts
- Duplicate detection
- Orphan record detection
- Invalid business values
- Ingestion execution time
- Records loaded per second
- Import errors and warnings

## 8. Security and Version Control

- Use synthetic data only.
- Never hardcode database credentials.
- Exclude generated large CSV datasets from Git.
- Maintain reusable generation scripts and documentation.

## 9. Acceptance Criteria

Generated datasets must satisfy database constraints, business rules, referential integrity, and reproducibility requirements before large-scale ingestion.
