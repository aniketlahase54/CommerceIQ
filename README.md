# CommerceIQ

### D2C E-Commerce & Inventory Database Management System

**SQL-First Database Engineering | MySQL | Python | Django | React | Machine Learning**

CommerceIQ is a SQL-first portfolio project designed to simulate the database operations of a Direct-to-Consumer (D2C) e-commerce business.

The project focuses on relational database engineering, transactional integrity, inventory management, scalable data processing, query optimization, business analytics and machine learning-based demand forecasting.

## Project Status

**Under Development — Physical Database Schema Implemented**

The database architecture, physical schema, data dictionary and representative constraint testing have been completed. Synthetic data generation, advanced SQL implementation, performance benchmarking, full-stack integration and machine learning are planned for subsequent development phases.

## Database at a Glance

| Database Metric                  |     Current Result |
| -------------------------------- | -----------------: |
| Database Management System       |       MySQL 8.0.45 |
| Storage Engine                   |             InnoDB |
| Character Set                    |            utf8mb4 |
| Collation                        | utf8mb4_0900_ai_ci |
| Business Modules                 |                  6 |
| Total Tables                     |                 26 |
| Core Operational Tables          |                 18 |
| Analytics, ML and System Tables  |                  8 |
| Total Columns                    |                188 |
| Primary Keys                     |                 26 |
| Foreign Keys                     |                 30 |
| UNIQUE Constraints               |                 11 |
| CHECK Constraints                |                 26 |
| Total Key and CHECK Constraints  |                 93 |
| Total Indexes                    |                 60 |
| Representative Test Cases Passed |              13/13 |

All 26 tables use the InnoDB storage engine, and all 26 CHECK constraints are enforced.

## Business Problem

E-commerce businesses require reliable database systems to manage customers, products, orders, payments, shipments, inventory and procurement.

CommerceIQ aims to address the following engineering challenges:

- Maintaining consistent and accurate business data.
- Managing inventory across multiple warehouses.
- Preventing overselling through transactional inventory operations.
- Processing large volumes of historical transaction data.
- Improving query performance through indexing and optimization.
- Supporting business intelligence and analytical reporting.
- Forecasting product demand and recommending inventory replenishment.

## Project Architecture

The planned end-to-end architecture consists of:

**React Frontend → Django REST API → MySQL Database**

The MySQL database will also support Python-based data pipelines, analytical processing and machine learning workflows.

| Architecture Layer | Responsibility                          | Status             |
| ------------------ | --------------------------------------- | ------------------ |
| Database           | Relational storage and data integrity   | Schema implemented |
| Data Pipeline      | Synthetic data generation and ingestion | Planned            |
| Analytics          | Business reporting and analytical SQL   | Planned            |
| Backend            | REST APIs and business logic            | Planned            |
| Frontend           | User interface and dashboards           | Planned            |
| Machine Learning   | Demand forecasting and replenishment    | Planned            |

## Technology Stack

| Component               | Technology                    | Status             |
| ----------------------- | ----------------------------- | ------------------ |
| Database                | MySQL 8.0.45, InnoDB          | Implemented        |
| Database Modelling      | MySQL Workbench               | Implemented        |
| Database Language       | SQL                           | Schema implemented |
| Version Control         | Git and GitHub                | In use             |
| Development Environment | Visual Studio Code            | In use             |
| Backend                 | Python, Django REST Framework | Planned            |
| Frontend                | React, HTML, CSS, Bootstrap   | Planned            |
| Data Generation         | Faker, NumPy, Pandas          | Planned            |
| Machine Learning        | Scikit-learn                  | Planned            |
| API Testing             | Postman                       | Planned            |

## Database Modules

The relational database is organized into six functional modules.

### 1. Master Data — 9 Tables

- customers
- customer_addresses
- categories
- brands
- products
- product_variants
- suppliers
- warehouses
- supplier_products

### 2. Transaction Data — 7 Tables

- orders
- order_items
- payments
- shipments
- returns
- purchase_orders
- purchase_order_items

### 3. Inventory Management — 2 Tables

- inventory
- inventory_movements

### 4. Analytics — 3 Tables

- daily_sales_summary
- daily_inventory_summary
- customer_rfm_summary

### 5. Machine Learning — 3 Tables

- model_registry
- demand_forecasts
- restock_recommendations

### 6. System Management — 2 Tables

- audit_logs
- etl_job_logs

## Database Design

The physical database schema incorporates:

- Relational database normalization.
- Primary and foreign key relationships.
- Composite primary and foreign keys.
- UNIQUE constraints for business identifiers.
- CHECK constraints for domain and quantity validation.
- NOT NULL and DEFAULT column definitions.
- DECIMAL data types for financial values.
- InnoDB transactional storage.
- UTF-8 compatible character encoding.
- Supporting indexes for relational access.

Inventory constraints enforce non-negative stock quantities and prevent reserved stock from exceeding available on-hand stock.

Transaction-level overselling prevention and concurrent inventory updates will be implemented and tested in later phases.

## Entity Relationship Diagram

The database design is documented using initial and physical Entity Relationship Diagrams.

- [Initial ER Diagram](docs/erd/commerceiq_initial_erd.pdf)
- [Physical ER Diagram](docs/erd/commerceiq_physical_erd.pdf)
- [MySQL Workbench Physical Model](docs/erd/commerceiq_physical_model.mwb)
- [Initial Database Model](docs/erd/commerceiq_model.mwb)

The physical ERD was reverse-engineered from the implemented MySQL database.

## Planned Project Scale

| Deliverable                        |                    Target |
| ---------------------------------- | ------------------------: |
| Core Operational Tables            |                        18 |
| Analytics, ML and System Tables    |                         8 |
| Total Database Tables              |                        26 |
| Synthetic Core Records             | Approximately 5.5 million |
| Historical Data Period             |                 24 months |
| Advanced Analytical Queries        |                     20–25 |
| Stored Procedures                  |                         6 |
| Stored Functions                   |                         3 |
| Triggers                           |                         3 |
| Views                              |                         5 |
| Summary Tables                     |                         3 |
| Benchmarking Scenarios             |                        10 |
| REST API Endpoints                 |                        11 |
| Frontend Screens                   |                         4 |
| Evaluated Demand Forecasting Model |                         1 |

The record counts, analytical features, application components and forecasting model represent planned deliverables rather than completed implementations.

## Engineering Objectives

- Maintain relational integrity and normalization.
- Prevent overselling using ACID transactions and concurrency control.
- Implement scalable synthetic data generation and bulk ingestion.
- Optimize query performance using indexing and partitioning.
- Evaluate performance through reproducible benchmarking experiments.
- Automate analytical summaries and incremental ETL.
- Implement database security and operational auditing.
- Forecast SKU-level demand and recommend inventory replenishment.

## Repository Structure

The repository is organized into dedicated directories for database engineering, documentation, data pipelines, application development and machine learning.

| Directory         | Purpose                                                        |
| ----------------- | -------------------------------------------------------------- |
| database/         | Schema, queries, procedures, triggers and database engineering |
| docs/             | Requirements, architecture, ER diagrams and data dictionary    |
| data_pipeline/    | Synthetic data generation, loading and business rules          |
| benchmarks/       | Benchmark queries, execution plans and performance results     |
| backend/          | Django REST API implementation                                 |
| frontend/         | React application                                              |
| machine_learning/ | Features, model training, evaluation and prediction            |
| tests/            | Quality, transaction, concurrency and API testing              |
| tools/            | Supporting development utilities                               |
| seed_data/        | Seed data resources                                            |

## Getting Started

### Prerequisites

- MySQL Server 8.0
- MySQL Workbench or MySQL Command Line Client
- Git
- Visual Studio Code or another SQL-compatible editor

### 1. Clone the Repository

```bash
git clone https://github.com/aniketlahase54/CommerceIQ.git
cd CommerceIQ
```

### 2. Connect to MySQL

```bash
mysql -u root -p
```

Enter the MySQL password when prompted.

If the MySQL executable is not available in the system PATH, use its installed executable path or MySQL Workbench.

### 3. Create the Database Schema

From the MySQL command-line client, execute the schema script using the appropriate local repository path:

```sql
SOURCE database/schema/01_create_schema.sql;
```

Alternatively, open the SQL file in MySQL Workbench and execute it against a development MySQL server.

Review the schema script before execution. Do not execute database initialization scripts against production databases.

### 4. Verify the Database

```sql
USE commerceiq;

SELECT DATABASE();

SHOW TABLES;

SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'commerceiq'
  AND table_type = 'BASE TABLE';
```

Expected table count: **26**

### 5. Generate Schema Metadata

Execute the metadata extraction script after creating the database:

```sql
SOURCE docs/data_dictionary/01_generate_data_dictionary.sql;
```

This script extracts database metadata, column definitions, key constraints, CHECK constraints and index information from MySQL.

## Data Dictionary

The project includes a detailed data dictionary covering:

- All 26 database tables.
- All 188 database columns.
- Business descriptions and data types.
- Nullability and default values.
- Primary and foreign key relationships.
- UNIQUE and CHECK constraints.
- Index definitions.
- Business rules and design considerations.

Resources:

- [CommerceIQ Data Dictionary](docs/data_dictionary/commerceiq_data_dictionary.md)
- [Metadata Generation Script](docs/data_dictionary/01_generate_data_dictionary.sql)
- [Exported Schema Metadata](docs/data_dictionary/schema_metadata.txt)

The documented column names, data types, nullability and normalized default values were compared against the extracted database metadata.

## Testing and Validation

The implemented database schema has undergone metadata verification and representative functional constraint testing.

| Validation                         | Result          |
| ---------------------------------- | --------------- |
| Database table count               | 26/26 passed    |
| Column metadata verification       | 188/188 matched |
| Primary key metadata               | 26/26 verified  |
| Foreign key metadata               | 30/30 verified  |
| UNIQUE constraint metadata         | 11/11 verified  |
| CHECK constraint metadata          | 26/26 verified  |
| CHECK constraint enforcement       | 26/26 enabled   |
| Index metadata                     | 60/60 verified  |
| Representative functional tests    | 13/13 passed    |
| Post-restart database health check | Passed          |

### Functional Testing Coverage

| Test Category         | Test Cases | Result   |
| --------------------- | ---------: | -------- |
| Primary Key           |          1 | PASS     |
| UNIQUE                |          1 | PASS     |
| Foreign Key           |          1 | PASS     |
| NOT NULL              |          1 | PASS     |
| CHECK                 |          5 | PASS     |
| DEFAULT               |          3 | PASS     |
| Composite Primary Key |          1 | PASS     |
| **Total**             |     **13** | **PASS** |

Testing included invalid data rejection, duplicate key prevention, default value verification and transaction rollback.

The representative tests passed successfully. However, they do not constitute exhaustive functional testing of every constraint, concurrency scenario or production workload.

- [Constraint Testing Report](tests/quality/constraint_testing_report.md)

## Development Roadmap

| Phase                                 | Days  | Status      |
| ------------------------------------- | ----- | ----------- |
| Database Architecture and Schema      | 1–2   | Implemented |
| Synthetic Data and Quality            | 3–4   | Planned     |
| Advanced SQL and Transactions         | 5–7   | Planned     |
| Database Performance Optimization     | 8–10  | Planned     |
| Automation and Security               | 11    | Planned     |
| Full Stack Integration                | 12–14 | Planned     |
| Machine Learning and Final Validation | 14–15 | Planned     |

## Current Progress

### Completed

- [x] Requirement analysis
- [x] Business workflow documentation
- [x] Entity and relationship planning
- [x] Repository structure and Git setup
- [x] Initial 26-table ER diagram
- [x] Physical database schema
- [x] Database constraints and supporting indexes
- [x] Schema metadata extraction and verification
- [x] Representative constraint testing
- [x] Physical ER diagram
- [x] Data dictionary documentation
- [x] Constraint testing report

### Upcoming

- [ ] Final Day 2 repository commit and push
- [ ] Synthetic data generation
- [ ] Bulk data loading
- [ ] Data quality validation
- [ ] Advanced analytical SQL
- [ ] Stored procedures, functions and triggers
- [ ] Transaction and concurrency management
- [ ] Performance benchmarking
- [ ] Indexing and partitioning experiments
- [ ] Incremental ETL and automation
- [ ] Database security implementation
- [ ] Django REST API integration
- [ ] React frontend integration
- [ ] Demand forecasting
- [ ] Inventory replenishment recommendations
- [ ] Final system testing

## Project Documentation

| Document                   | Link                                                       |
| -------------------------- | ---------------------------------------------------------- |
| Project Requirements       | [View](docs/requirements.md)                               |
| Business Workflows         | [View](docs/business_workflows.md)                         |
| Entities and Relationships | [View](docs/entities_relationships.md)                     |
| Naming Conventions         | [View](docs/naming_conventions.md)                         |
| Database Schema            | [View](database/schema/01_create_schema.sql)               |
| Initial ER Diagram         | [View](docs/erd/commerceiq_initial_erd.pdf)                |
| Physical ER Diagram        | [View](docs/erd/commerceiq_physical_erd.pdf)               |
| Physical Workbench Model   | [View](docs/erd/commerceiq_physical_model.mwb)             |
| Data Dictionary            | [View](docs/data_dictionary/commerceiq_data_dictionary.md) |
| Schema Metadata            | [View](docs/data_dictionary/schema_metadata.txt)           |
| Constraint Testing Report  | [View](tests/quality/constraint_testing_report.md)         |

## Security and Configuration

Environment-specific configuration should be maintained separately from source code.

- Use `.env.example` as the environment configuration template.
- Store actual credentials in a local `.env` file.
- Never commit passwords, secret keys or authentication tokens.
- Exclude temporary files, backups and generated artifacts through `.gitignore`.
- Use a development database for schema initialization and testing.

## Project Scope

CommerceIQ is an educational portfolio prototype intended to demonstrate practical database engineering and full-stack development skills.

The project is designed to use synthetic business data and simulated payment processing. It is not intended for production commerce or real financial transactions.

Performance improvements will be evaluated using actual benchmarking experiments. No unmeasured performance improvements or machine learning accuracy claims are presented.

## Author

**Aniket Lahase**

Bachelor of Engineering — Computer Engineering

[GitHub Profile](https://github.com/aniketlahase54)

---

**CommerceIQ — Building a SQL-first foundation for scalable e-commerce operations.**
