# CommerceIQ — Entities and Relationships

## 1. Database Overview

- Database engine: MySQL 8.0
- Storage engine: InnoDB
- Core operational tables: 18
- Analytics and system tables: 8
- Total planned tables: 26
- Target core records: 5,500,660
- Operational normalization target: 3NF

## 2. Core Entities

| Table                | Target Rows | Proposed Primary Key     |
| -------------------- | ----------: | ------------------------ |
| customers            |      100000 | customer_id              |
| customer_addresses   |      150000 | address_id               |
| categories           |          50 | category_id              |
| brands               |         100 | brand_id                 |
| products             |        5000 | product_id               |
| product_variants     |       10000 | variant_id               |
| suppliers            |         500 | supplier_id              |
| warehouses           |          10 | warehouse_id             |
| supplier_products    |       15000 | supplier_id, variant_id  |
| orders               |      500000 | order_id                 |
| order_items          |     1500000 | order_item_id            |
| payments             |      500000 | payment_id               |
| shipments            |      450000 | shipment_id              |
| returns              |       50000 | return_id                |
| inventory            |      100000 | warehouse_id, variant_id |
| inventory_movements  |     2000000 | movement_id              |
| purchase_orders      |       20000 | purchase_order_id        |
| purchase_order_items |      100000 | purchase_order_item_id   |

## 3. Analytics and System Entities

| Table                   | Proposed Primary Key                    |
| ----------------------- | --------------------------------------- |
| daily_sales_summary     | sales_date, variant_id                  |
| daily_inventory_summary | snapshot_date, warehouse_id, variant_id |
| customer_rfm_summary    | customer_id                             |
| demand_forecasts        | forecast_id                             |
| restock_recommendations | recommendation_id                       |
| audit_logs              | audit_id                                |
| etl_job_logs            | job_id                                  |
| model_registry          | model_id                                |

## 4. Proposed Relationships

- Customers to customer addresses: One-to-Many
- Customers to orders: One-to-Many
- Customer addresses to orders: One-to-Many
- Categories to products: One-to-Many
- Brands to products: One-to-Many
- Products to product variants: One-to-Many
- Orders to order items: One-to-Many
- Orders to payments: One-to-Many
- Orders to shipments: One-to-Many
- Order items to returns: One-to-Many
- Product variants to order items: One-to-Many
- Suppliers to product variants: Many-to-Many via supplier_products
- Warehouses to product variants: Many-to-Many via inventory
- Warehouses to inventory movements: One-to-Many
- Product variants to inventory movements: One-to-Many
- Suppliers to purchase orders: One-to-Many
- Warehouses to purchase orders: One-to-Many
- Purchase orders to purchase order items: One-to-Many
- Product variants to purchase order items: One-to-Many
- Warehouses to shipments: One-to-Many
- Customers to current RFM summary: One-to-Zero-or-One
- Product variants to sales summaries: One-to-Many
- Warehouses and variants to inventory summaries: One-to-Many
- Product variants to demand forecasts: One-to-Many
- Model registry to demand forecasts: One-to-Many
- Warehouses and variants to restock recommendations: One-to-Many

## 5. Key Design Strategy

- Use surrogate identifiers for major business entities.
- Use unique business identifiers such as SKU codes.
- Use composite keys for inventory and supplier-SKU mappings.
- Use foreign keys to maintain referential integrity.
- Define additional unique constraints to prevent duplicate business operations.
- Preserve historical transaction prices.

## 6. Normalization Strategy

- Follow First, Second and Third Normal Form for operational tables.
- Separate product information from sellable variants.
- Resolve Many-to-Many relationships using junction tables.
- Separate customer, order, payment and shipment information.
- Maintain inventory balances and stock movement history separately.
- Use persistent analytical summary tables for reporting performance.

## 7. Design Validation

- Every entity has a proposed primary key.
- All operational relationships have identifiable parent and child entities.
- Every warehouse-SKU combination must be unique.
- Every supplier-SKU combination must be unique.
- Order addresses must belong to the corresponding customer.
- Returns must reference valid purchased items.
- Inventory must not become negative.
- Duplicate forecasts and summary records must be prevented.

## 8. Design Status

This is a proposed logical entity and relationship design based on the CommerceIQ project planner. Final attributes, data types, constraints, relationship optionality and physical schema will be finalized during the ERD and physical schema assignments.
