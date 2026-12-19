# CommerceIQ — System Architecture

## 1. Overview

CommerceIQ is a SQL-first D2C e-commerce and inventory management
system designed to process transactional data, manage warehouse
inventory, perform business analytics and support demand forecasting.

The system follows a layered architecture with MySQL as the central
data management and business logic platform.

## 2. High-Level Architecture

```mermaid
flowchart TD

    USER[Customer / Administrator]
    UI[React Frontend]
    API[Django REST Framework]
    DB[(MySQL 8.0 - InnoDB)]
    ETL[Python Data Pipeline]
    CSV[Generated CSV Datasets]
    STG[(Staging Database)]
    ML[Demand Forecasting]
    ANALYTICS[SQL Analytics and Summaries]

    USER --> UI
    UI <-->|REST API - JSON| API
    API <-->|Parameterized SQL and Procedures| DB

    ETL --> CSV
    CSV --> STG
    STG -->|Validated Bulk Loading| DB

    DB --> ANALYTICS
    ANALYTICS --> ML
    ML -->|Forecast Results| DB
```

## 3. Technology Stack

| Layer            | Technology            | Responsibility                       |
| ---------------- | --------------------- | ------------------------------------ |
| Database         | MySQL 8.0             | Relational data management           |
| Storage Engine   | InnoDB                | Transactions and row-level locking   |
| Database Design  | MySQL Workbench       | Physical database modelling          |
| Backend          | Django REST Framework | REST APIs and authentication         |
| Frontend         | React                 | User interfaces                      |
| Data Engineering | Python                | Synthetic data generation            |
| Data Processing  | NumPy, Pandas         | Data preparation and validation      |
| Synthetic Data   | Faker                 | Realistic customer and business data |
| Machine Learning | Scikit-learn          | Demand forecasting                   |
| API Testing      | Postman               | Endpoint verification                |
| Version Control  | Git and GitHub        | Source code management               |

## 4. Database Architecture

The database contains 26 tables across six functional modules.

| Module                        | Tables |
| ----------------------------- | -----: |
| Master Data                   |      9 |
| Transaction Data              |      7 |
| Inventory Management          |      2 |
| Business Analytics            |      3 |
| Forecasting and Replenishment |      2 |
| System and Monitoring         |      3 |
| Total                         |     26 |

### Master Data

- customers
- customer_addresses
- categories
- brands
- products
- product_variants
- suppliers
- warehouses
- supplier_products

### Transaction Data

- orders
- order_items
- payments
- shipments
- returns
- purchase_orders
- purchase_order_items

### Inventory Management

- inventory
- inventory_movements

### Business Analytics

- daily_sales_summary
- daily_inventory_summary
- customer_rfm_summary

### Forecasting and Replenishment

- demand_forecasts
- restock_recommendations

### System and Monitoring

- audit_logs
- etl_job_logs
- model_registry

## 5. Data Engineering Architecture

```mermaid
flowchart TD

    A[Generation Rules]
    B[Python Data Generators]
    C[CSV Datasets]
    D[MySQL Staging Tables]
    E{Validation Passed?}
    F[Transactional Core Refresh]
    G[(CommerceIQ Database)]
    H[Data Quality Checks]
    I[Business Reconciliation]
    J[Storage and ETL Reports]
    K[Investigate and Correct Data]

    A --> B
    B --> C
    C --> D
    D --> E
    E -->|Yes| F
    E -->|No| K
    K --> B
    F --> G
    G --> H
    H --> I
    I --> J
```

### Dataset Scaling

| Profile      | Core Records |
| ------------ | -----------: |
| Validation   |      100,000 |
| Intermediate |    1,000,000 |
| Full         |    5,500,660 |

The full dataset contains synthetic historical business data covering
2024 and 2025.

Generated datasets are excluded from version control.
Reusable generation and loading scripts are maintained in Git.

## 6. Order Processing Architecture

The following diagram describes the planned transactional workflow.

```mermaid
flowchart TD

    A[Order Request]
    B[Validate Input and Request ID]
    C[Start Transaction]
    D[Lock Inventory Rows]
    E{Sufficient Stock?}
    F[Create Order and Order Items]
    G[Update Inventory]
    H[Record Inventory Movement]
    I[Commit Transaction]
    J[Rollback Transaction]
    K[Return Response]

    A --> B
    B --> C
    C --> D
    D --> E
    E -->|Yes| F
    E -->|No| J
    F --> G
    G --> H
    H --> I
    I --> K
    J --> K
```

The implementation will use database transactions, row-level locks,
idempotency checks and exception handling to prevent overselling
and inconsistent inventory updates.

## 7. Analytics Architecture

The analytical layer will support:

- Sales and revenue analysis
- Monthly and yearly revenue growth
- Customer lifetime revenue
- RFM customer segmentation
- Customer cohort analysis
- Product and category rankings
- Inventory turnover
- Dead stock identification
- Supplier lead-time analysis
- Product return analysis
- Rolling sales averages

Advanced SQL techniques will include CTEs, recursive CTEs,
correlated subqueries and window functions.

## 8. Demand Forecasting Architecture

```mermaid
flowchart TD

    A[(Historical Sales and Inventory)]
    B[SQL Feature Engineering]
    C[Chronological Data Split]
    D[Moving Average Baseline]
    E[HistGradientBoostingRegressor]
    F[Model Evaluation]
    G[Seven-Day Demand Forecast]
    H[(Demand Forecasts)]
    I[SQL Replenishment Logic]
    J[(Restock Recommendations)]

    A --> B
    B --> C
    C --> D
    C --> E
    D --> F
    E --> F
    F --> G
    G --> H
    H --> I
    I --> J
```

### Forecasting Requirements

- Top 100–200 product variants
- Daily demand prediction
- Seven-day forecasting horizon
- Chronological model validation
- Data leakage prevention
- MAE, RMSE and WAPE evaluation

### Replenishment Logic

Reorder Point = Lead-Time Demand + Safety Stock

Inventory Position = On-Hand Stock + On-Order Stock - Reserved Stock

Restock Quantity = MAX(0, Target Stock - Inventory Position)

## 9. Database Engineering Principles

- Third Normal Form (3NF)
- Primary and foreign key integrity
- Unique and check constraints
- ACID-compliant transactions
- Controlled inventory modifications
- Row-level locking
- Idempotent order processing
- Index-based query optimization
- Execution plan analysis
- Incremental ETL
- Audit logging
- Least-privilege database access
- Backup and recovery testing

## 10. Implementation Status

| Component                           | Status      |
| ----------------------------------- | ----------- |
| Database architecture               | Implemented |
| Physical database schema            | Implemented |
| Synthetic data generation           | Implemented |
| Bulk data ingestion                 | Implemented |
| Dataset scaling                     | Implemented |
| Data quality validation             | Implemented |
| Business reconciliation             | Implemented |
| Advanced SQL analytics              | Planned     |
| Stored procedures and triggers      | Planned     |
| Transaction and concurrency testing | Planned     |
| Indexing and optimization           | Planned     |
| Partitioning                        | Planned     |
| Database automation and security    | Planned     |
| Django REST APIs                    | Planned     |
| React frontend                      | Planned     |
| Demand forecasting                  | Planned     |

## 11. Project Scope

CommerceIQ is a single-node, locally developed portfolio prototype.

The project prioritizes relational database engineering, realistic
business workflows, data integrity, query performance and
reproducible experiments.

All business records are synthetic. Financial transactions are simulated.
Forecasting results will be evaluated using synthetic historical data.
