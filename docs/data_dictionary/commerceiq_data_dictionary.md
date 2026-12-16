# CommerceIQ — Database Data Dictionary

## 1. Introduction

CommerceIQ is a D2C E-Commerce and Inventory Database Management System designed to support customer management, product catalogues, order processing, payments, shipments, returns, inventory management, procurement, business analytics and machine learning-based demand forecasting.

## 2. Purpose

This data dictionary provides technical and business documentation of the CommerceIQ database, including:

- Table names and business purposes
- Column names and descriptions
- Data types and default values
- Primary and foreign keys
- Unique and CHECK constraints
- Table relationships
- Database indexes

## 3. Database Overview

| Parameter                  | Value              |
| -------------------------- | ------------------ |
| Database Name              | commerceiq         |
| Database Management System | MySQL              |
| MySQL Version              | 8.0.45             |
| Storage Engine             | InnoDB             |
| Character Set              | utf8mb4            |
| Collation                  | utf8mb4_0900_ai_ci |
| Total Tables               | 26                 |
| Total Columns              | 188                |
| Primary Keys               | 26                 |
| Foreign Keys               | 30                 |
| Unique Constraints         | 11                 |
| CHECK Constraints          | 26                 |
| Total Constraints          | 93                 |
| Total Indexes              | 60                 |

## 4. Business Modules

| Module               | Number of Tables |
| -------------------- | ---------------: |
| Master Data          |                9 |
| Transaction Data     |                7 |
| Inventory Management |                2 |
| Analytics            |                3 |
| Machine Learning     |                3 |
| System Management    |                2 |
| **Total**            |           **26** |

## 5. Documentation Conventions

| Term          | Meaning                                                               |
| ------------- | --------------------------------------------------------------------- |
| PK            | Primary Key                                                           |
| FK            | Foreign Key                                                           |
| UNIQUE        | Column or combination of columns participating in a unique constraint |
| NOT NULL      | Column cannot contain NULL values                                     |
| NULL          | Missing or unspecified value                                          |
| AI            | AUTO_INCREMENT                                                        |
| CHECK         | Database-level validation rule                                        |
| DEFAULT       | Default value applied when no value is supplied                       |
| Composite Key | Key consisting of multiple columns                                    |

## 6. Table-Level and Column-Level Documentation

### 6.1 Master Data Module

The Master Data Module maintains essential business entities used across CommerceIQ operations.

#### 6.1.1 customers

**Business Purpose:** Stores customer profiles and contact information required for customer identification, order processing and customer analytics.

**Storage Engine:** InnoDB

**Total Columns:** 5

| Column Name | Data Type    | Nullable | Default           | Key    | Business Description                                                     |
| ----------- | ------------ | -------- | ----------------- | ------ | ------------------------------------------------------------------------ |
| customer_id | BIGINT       | NO       | —                 | PK, AI | Unique system-generated identifier for each customer.                    |
| full_name   | VARCHAR(150) | NO       | —                 | —      | Full name of the customer.                                               |
| email       | VARCHAR(255) | NO       | —                 | UNIQUE | Unique email address used for customer identification and communication. |
| phone       | VARCHAR(20)  | YES      | NULL              | —      | Optional customer contact number.                                        |
| created_at  | DATETIME     | NO       | CURRENT_TIMESTAMP | —      | Date and time when the customer record was created.                      |

**Constraints:**

- PRIMARY KEY (customer_id)
- UNIQUE (email)
- NOT NULL (full_name, email, created_at)

**Relationships:**

| Related Table        | Relationship       | Foreign Key |
| -------------------- | ------------------ | ----------- |
| customer_addresses   | One-to-Many        | customer_id |
| orders               | One-to-Many        | customer_id |
| customer_rfm_summary | One-to-Zero-or-One | customer_id |

**Business Rules:**

- Every customer must have a unique customer ID.
- Duplicate customer email addresses are prohibited.
- Customer name and email are mandatory.
- Phone number is optional.
- Record creation time is automatically assigned when omitted

#### 6.1.2 customer_addresses

**Business Purpose:** Stores customer delivery and billing addresses required for order processing and shipment management.

**Storage Engine:** InnoDB

**Total Columns:** 9

| Column Name  | Data Type    | Nullable | Default | Key              | Business Description                                          |
| ------------ | ------------ | -------- | ------- | ---------------- | ------------------------------------------------------------- |
| address_id   | BIGINT       | NO       | —       | PK, AI, UNIQUE\* | Unique system-generated identifier for each address.          |
| customer_id  | BIGINT       | NO       | —       | FK, UNIQUE\*     | Identifies the customer who owns the address.                 |
| address_type | VARCHAR(20)  | NO       | —       | —                | Classifies the address according to its intended purpose.     |
| address_line | VARCHAR(255) | NO       | —       | —                | Detailed street and building address.                         |
| city         | VARCHAR(100) | NO       | —       | —                | City associated with the address.                             |
| state        | VARCHAR(100) | NO       | —       | —                | State or administrative region.                               |
| postal_code  | VARCHAR(10)  | NO       | —       | —                | Postal or ZIP code used for delivery.                         |
| country      | VARCHAR(100) | NO       | —       | —                | Country associated with the address.                          |
| is_default   | TINYINT(1)   | NO       | 0       | —                | Indicates whether the address is marked as a default address. |

**Constraints:**

- PRIMARY KEY (address_id)
- FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
- UNIQUE (customer_id, address_id)
- NOT NULL on all columns

**Relationships:**

| Related Table | Relationship | Foreign Key               |
| ------------- | ------------ | ------------------------- |
| customers     | Many-to-One  | customer_id               |
| orders        | One-to-Many  | (customer_id, address_id) |

**Business Rules:**

- Every address must belong to an existing customer.
- A customer can maintain multiple addresses.
- Address details are mandatory.
- New addresses are not marked as default unless explicitly specified.
- An order must reference an address belonging to the customer placing that order.
- Restricting a customer to a single default address requires additional validation.

**Design Rationale:**

- Separating customer addresses reduces data redundancy.
- VARCHAR is used for postal codes to preserve leading zeros and alphanumeric values.
- The composite unique constraint supports customer-specific address validation in the orders table.

---

#### 6.1.3 categories

**Business Purpose:** Maintains product categories used to organize the product catalogue and support category-level business analytics.

**Storage Engine:** InnoDB

**Total Columns:** 4

| Column Name   | Data Type    | Nullable | Default           | Key    | Business Description                                                 |
| ------------- | ------------ | -------- | ----------------- | ------ | -------------------------------------------------------------------- |
| category_id   | INT          | NO       | —                 | PK, AI | Unique system-generated identifier for each product category.        |
| category_name | VARCHAR(100) | NO       | —                 | UNIQUE | Unique name of the product category.                                 |
| description   | TEXT         | YES      | NULL              | —      | Optional description of the category and its product classification. |
| created_at    | DATETIME     | YES      | CURRENT_TIMESTAMP | —      | Date and time when the category record was created.                  |

**Constraints:**

- PRIMARY KEY (category_id)
- UNIQUE (category_name)
- NOT NULL (category_name)

**Relationships:**

| Related Table | Relationship | Foreign Key |
| ------------- | ------------ | ----------- |
| products      | One-to-Many  | category_id |

**Business Rules:**

- Each category must have a unique identifier.
- Duplicate category names are prohibited.
- Category descriptions are optional.
- A category can contain multiple products.
- Every product must reference an existing category.

**Design Rationale:**

- A separate category table avoids repeated category information in product records.
- INT provides sufficient identifier capacity for the planned category volume.
- Category-level classification supports sales reporting and product performance analysis.

---

#### 6.1.4 brands

**Business Purpose:** Maintains brand information associated with products in the CommerceIQ product catalogue.

**Storage Engine:** InnoDB

**Total Columns:** 4

| Column Name | Data Type    | Nullable | Default           | Key    | Business Description                               |
| ----------- | ------------ | -------- | ----------------- | ------ | -------------------------------------------------- |
| brand_id    | INT          | NO       | —                 | PK, AI | Unique system-generated identifier for each brand. |
| brand_name  | VARCHAR(100) | NO       | —                 | UNIQUE | Unique commercial name of the brand.               |
| description | TEXT         | YES      | NULL              | —      | Optional description of the brand.                 |
| created_at  | DATETIME     | YES      | CURRENT_TIMESTAMP | —      | Date and time when the brand record was created.   |

**Constraints:**

- PRIMARY KEY (brand_id)
- UNIQUE (brand_name)
- NOT NULL (brand_name)

**Relationships:**

| Related Table | Relationship | Foreign Key |
| ------------- | ------------ | ----------- |
| products      | One-to-Many  | brand_id    |

**Business Rules:**

- Each brand must have a unique identifier.
- Duplicate brand names are prohibited.
- Brand descriptions are optional.
- A brand can be associated with multiple products.
- Every product must reference an existing brand.

**Design Rationale:**

- Centralized brand information reduces data duplication.
- The foreign key relationship maintains referential integrity.
- Brand-level classification supports sales, revenue and product performance analysis.

---

#### 6.1.5 products

**Business Purpose:** Stores product-level master information, including product identity, category, brand, description and operational status.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name  | Data Type    | Nullable | Default           | Key    | Business Description                                  |
| ------------ | ------------ | -------- | ----------------- | ------ | ----------------------------------------------------- |
| product_id   | BIGINT       | NO       | —                 | PK, AI | Unique system-generated identifier for each product.  |
| category_id  | INT          | NO       | —                 | FK     | Identifies the category to which the product belongs. |
| brand_id     | INT          | NO       | —                 | FK     | Identifies the brand associated with the product.     |
| product_name | VARCHAR(200) | NO       | —                 | —      | Commercial name of the product.                       |
| description  | TEXT         | YES      | NULL              | —      | Detailed product information and characteristics.     |
| is_active    | TINYINT(1)   | YES      | 1                 | —      | Indicates whether the product is marked as active.    |
| created_at   | DATETIME     | YES      | CURRENT_TIMESTAMP | —      | Date and time when the product record was created.    |

**Constraints:**

- PRIMARY KEY (product_id)
- FOREIGN KEY (category_id) REFERENCES categories(category_id)
- FOREIGN KEY (brand_id) REFERENCES brands(brand_id)
- NOT NULL (category_id, brand_id, product_name)

**Relationships:**

| Related Table    | Relationship | Foreign Key |
| ---------------- | ------------ | ----------- |
| categories       | Many-to-One  | category_id |
| brands           | Many-to-One  | brand_id    |
| product_variants | One-to-Many  | product_id  |

**Business Rules:**

- Every product must belong to an existing category and brand.
- Product names are mandatory.
- A product can have multiple product variants.
- Products are marked as active by default when the status is omitted.
- Inactive products can be retained for historical reporting.
- Preventing inactive products from being sold requires additional operational validation.

**Design Rationale:**

- Product-level information is separated from SKU-level information.
- Category and brand foreign keys maintain referential integrity.
- The is_active flag supports logical deactivation without deleting historical product information.

---

#### 6.1.6 product_variants

**Business Purpose:** Maintains SKU-level product variations, pricing information and operational status required for inventory management, procurement and order processing.

**Storage Engine:** InnoDB

**Total Columns:** 8

| Column Name   | Data Type     | Nullable | Default | Key    | Business Description                                                   |
| ------------- | ------------- | -------- | ------- | ------ | ---------------------------------------------------------------------- |
| variant_id    | BIGINT        | NO       | —       | PK, AI | Unique system-generated identifier for each product variant.           |
| product_id    | BIGINT        | NO       | —       | FK     | Identifies the parent product associated with the variant.             |
| sku           | VARCHAR(50)   | NO       | —       | UNIQUE | Unique Stock Keeping Unit used to identify a sellable product variant. |
| size          | VARCHAR(30)   | YES      | NULL    | —      | Optional size or dimensional classification of the variant.            |
| color         | VARCHAR(50)   | YES      | NULL    | —      | Optional color classification of the variant.                          |
| cost_price    | DECIMAL(12,2) | NO       | —       | —      | Recorded unit cost of the product variant.                             |
| selling_price | DECIMAL(12,2) | NO       | —       | —      | Current unit selling price of the product variant.                     |
| is_active     | TINYINT(1)    | YES      | 1       | —      | Indicates whether the product variant is marked as active.             |

**Constraints:**

- PRIMARY KEY (variant_id)
- FOREIGN KEY (product_id) REFERENCES products(product_id)
- UNIQUE (sku)
- NOT NULL (product_id, sku, cost_price, selling_price)
- CHECK (cost_price >= 0)
- CHECK (selling_price >= 0)

**Relationships:**

| Related Table           | Relationship | Foreign Key |
| ----------------------- | ------------ | ----------- |
| products                | Many-to-One  | product_id  |
| supplier_products       | One-to-Many  | variant_id  |
| inventory               | One-to-Many  | variant_id  |
| order_items             | One-to-Many  | variant_id  |
| purchase_order_items    | One-to-Many  | variant_id  |
| daily_sales_summary     | One-to-Many  | variant_id  |
| daily_inventory_summary | One-to-Many  | variant_id  |
| demand_forecasts        | One-to-Many  | variant_id  |

**Business Rules:**

- Every variant must belong to an existing product.
- Each SKU must be unique.
- Cost price and selling price cannot be negative.
- Size and color are optional because not every product requires these attributes.
- Inventory is maintained at the product variant level.
- Variants are marked as active by default when the status is omitted.
- Historical order prices are maintained separately in order_items.

**Design Rationale:**

- SKU-level modeling supports multiple sellable variations of a product.
- DECIMAL is used instead of FLOAT to maintain exact monetary precision.
- Separating products and product variants reduces redundancy and supports accurate stock tracking.
- Selling price is not required to exceed cost price, allowing legitimate promotional or clearance pricing.

---

#### 6.1.7 suppliers

**Business Purpose:** Maintains supplier identity, contact details and location information required for procurement and inventory replenishment.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name   | Data Type    | Nullable | Default           | Key    | Business Description                                             |
| ------------- | ------------ | -------- | ----------------- | ------ | ---------------------------------------------------------------- |
| supplier_id   | INT          | NO       | —                 | PK, AI | Unique system-generated identifier for each supplier.            |
| supplier_name | VARCHAR(150) | NO       | —                 | —      | Commercial or registered name of the supplier.                   |
| email         | VARCHAR(255) | YES      | NULL              | —      | Optional supplier email address used for business communication. |
| phone         | VARCHAR(20)  | YES      | NULL              | —      | Optional supplier contact number.                                |
| city          | VARCHAR(100) | YES      | NULL              | —      | City where the supplier is located.                              |
| state         | VARCHAR(100) | YES      | NULL              | —      | State or administrative region of the supplier.                  |
| created_at    | DATETIME     | YES      | CURRENT_TIMESTAMP | —      | Date and time when the supplier record was created.              |

**Constraints:**

- PRIMARY KEY (supplier_id)
- NOT NULL (supplier_name)

**Relationships:**

| Related Table     | Relationship | Foreign Key |
| ----------------- | ------------ | ----------- |
| supplier_products | One-to-Many  | supplier_id |
| purchase_orders   | One-to-Many  | supplier_id |

**Business Rules:**

- Each supplier must have a unique supplier ID.
- Supplier name is mandatory.
- Contact and location information is optional under the current schema.
- A supplier can supply multiple product variants.
- A supplier can receive multiple purchase orders.
- Supplier-specific pricing and supply terms are maintained in supplier_products.

**Design Rationale:**

- Centralized supplier information avoids duplication across purchase orders.
- Separating supplier identity from supplier-specific product terms supports many-to-many relationships.
- Supplier names and email addresses are not individually unique under the current schema.

---

#### 6.1.8 warehouses

**Business Purpose:** Maintains warehouse locations and operational status for inventory storage, order fulfilment and procurement.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name    | Data Type    | Nullable | Default | Key    | Business Description                                               |
| -------------- | ------------ | -------- | ------- | ------ | ------------------------------------------------------------------ |
| warehouse_id   | INT          | NO       | —       | PK, AI | Unique system-generated identifier for each warehouse.             |
| warehouse_name | VARCHAR(150) | NO       | —       | —      | Business name or operational identifier of the warehouse.          |
| address_line   | VARCHAR(255) | YES      | NULL    | —      | Detailed physical address of the warehouse.                        |
| city           | VARCHAR(100) | NO       | —       | —      | City where the warehouse is located.                               |
| state          | VARCHAR(100) | YES      | NULL    | —      | State or administrative region of the warehouse.                   |
| postal_code    | VARCHAR(10)  | YES      | NULL    | —      | Postal code associated with the warehouse location.                |
| is_active      | TINYINT(1)   | YES      | 1       | —      | Indicates whether the warehouse is marked as operationally active. |

**Constraints:**

- PRIMARY KEY (warehouse_id)
- NOT NULL (warehouse_name, city)

**Relationships:**

| Related Table           | Relationship | Foreign Key  |
| ----------------------- | ------------ | ------------ |
| inventory               | One-to-Many  | warehouse_id |
| order_items             | One-to-Many  | warehouse_id |
| shipments               | One-to-Many  | warehouse_id |
| purchase_orders         | One-to-Many  | warehouse_id |
| daily_inventory_summary | One-to-Many  | warehouse_id |

**Business Rules:**

- Every warehouse must have a unique warehouse ID.
- Warehouse name and city are mandatory.
- A warehouse can store multiple product variants.
- Inventory quantities are maintained separately for each warehouse.
- A warehouse can fulfil multiple orders and receive multiple purchase orders.
- Warehouses are marked as active by default when the status is omitted.
- Preventing allocation to inactive warehouses requires additional operational validation.

**Design Rationale:**

- Separate warehouse records support multi-location inventory management.
- Warehouse-level stock tracking enables location-specific replenishment.
- The is_active flag supports operational deactivation while retaining historical transactions.

---

#### 6.1.9 supplier_products

**Business Purpose:** Acts as a junction table between suppliers and product variants while maintaining supplier-specific pricing, lead times and minimum order quantities.

**Storage Engine:** InnoDB

**Total Columns:** 5

| Column Name            | Data Type     | Nullable | Default | Key      | Business Description                                                            |
| ---------------------- | ------------- | -------- | ------- | -------- | ------------------------------------------------------------------------------- |
| supplier_id            | INT           | NO       | —       | PK\*, FK | Identifies the supplier providing the product variant.                          |
| variant_id             | BIGINT        | NO       | —       | PK\*, FK | Identifies the product variant supplied by the supplier.                        |
| supply_price           | DECIMAL(12,2) | NO       | —       | —        | Unit procurement price offered by the supplier for the variant.                 |
| lead_time_days         | INT           | NO       | —       | —        | Expected number of days required for the supplier to deliver the variant.       |
| minimum_order_quantity | INT           | YES      | 1       | —        | Minimum number of units expected to be purchased from the supplier in an order. |

**Constraints:**

- PRIMARY KEY (supplier_id, variant_id)
- FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- NOT NULL (supplier_id, variant_id, supply_price, lead_time_days)
- CHECK (supply_price >= 0)
- CHECK (lead_time_days >= 0)
- CHECK (minimum_order_quantity > 0)

**Relationships:**

| Related Table    | Relationship | Foreign Key |
| ---------------- | ------------ | ----------- |
| suppliers        | Many-to-One  | supplier_id |
| product_variants | Many-to-One  | variant_id  |

**Business Rules:**

- Every supplier-product mapping must reference an existing supplier and product variant.
- The same supplier-variant combination cannot be recorded more than once.
- A supplier can supply multiple product variants.
- A product variant can be supplied by multiple suppliers.
- Supply price cannot be negative.
- Lead time cannot be negative.
- Minimum order quantity must be positive when provided.
- The default minimum order quantity is one unit.
- Enforcing supplier-specific minimum order quantities during procurement requires additional transaction validation.

**Design Rationale:**

- The junction table resolves the many-to-many relationship between suppliers and product variants.
- A composite primary key prevents duplicate supplier-variant mappings.
- Supplier-specific supply prices support procurement cost comparisons.
- Lead time information supports demand forecasting and inventory replenishment decisions.
- Minimum order quantity supports supplier-specific purchasing requirements.

---

### 6.1.10 Master Data Module Summary

| Table Name         | Total Columns | Primary Key               | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| ------------------ | ------------: | ------------------------- | ----------------------: | -----------------: | ----------------: |
| customers          |             5 | customer_id               |                       0 |                  1 |                 0 |
| customer_addresses |             9 | address_id                |                       1 |                  1 |                 0 |
| categories         |             4 | category_id               |                       0 |                  1 |                 0 |
| brands             |             4 | brand_id                  |                       0 |                  1 |                 0 |
| products           |             7 | product_id                |                       2 |                  0 |                 0 |
| product_variants   |             8 | variant_id                |                       1 |                  1 |                 2 |
| suppliers          |             7 | supplier_id               |                       0 |                  0 |                 0 |
| warehouses         |             7 | warehouse_id              |                       0 |                  0 |                 0 |
| supplier_products  |             5 | (supplier_id, variant_id) |                       2 |                  0 |                 3 |
| **Total**          |        **56** | **9 Primary Keys**        |                   **6** |              **5** |             **5** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     9 |
| Total Columns                   |    56 |
| Primary Key Constraints         |     9 |
| Single Column Primary Keys      |     8 |
| Composite Primary Keys          |     1 |
| Foreign Key Constraints         |     6 |
| UNIQUE Constraints              |     5 |
| CHECK Constraints               |     5 |
| Total Key and CHECK Constraints |    25 |

**Key Documentation Notes:**

- PK\* indicates participation in a composite primary key.
- UNIQUE\* indicates participation in a composite unique constraint, not individual column uniqueness.
- AI represents AUTO_INCREMENT.
- A dash in the Default column indicates no explicit default value.
- Relationship cardinalities describe permitted relationships, not guaranteed existence of related records.
- MySQL represents BOOLEAN using TINYINT(1).
- Nullable columns may contain NULL even when a default value is defined.
- CHECK constraints on nullable

### 6.2 Transaction Data Module

The Transaction Data Module maintains operational business records related to customer orders, order items, payments, shipments, returns and supplier procurement.

All tables in this module use the InnoDB storage engine to support transactional operations and referential integrity.

#### 6.2.1 orders

**Business Purpose:** Stores customer order headers, order identification, delivery address, order status and total order value.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name  | Data Type     | Nullable | Default           | Key    | Business Description                                                  |
| ------------ | ------------- | -------- | ----------------- | ------ | --------------------------------------------------------------------- |
| order_id     | BIGINT        | NO       | —                 | PK, AI | Unique system-generated identifier for each customer order.           |
| customer_id  | BIGINT        | NO       | —                 | FK     | Identifies the customer placing the order.                            |
| address_id   | BIGINT        | NO       | —                 | FK\*   | Identifies the customer address associated with the order.            |
| request_id   | VARCHAR(100)  | NO       | —                 | UNIQUE | Unique request identifier used to support duplicate order prevention. |
| order_date   | DATETIME      | NO       | CURRENT_TIMESTAMP | —      | Date and time when the order was placed.                              |
| status       | VARCHAR(30)   | NO       | PENDING           | —      | Represents the current operational status of the order.               |
| total_amount | DECIMAL(12,2) | NO       | 0.00              | —      | Recorded total monetary value of the order.                           |

**Constraints:**

- PRIMARY KEY (order_id)
- FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
- FOREIGN KEY (customer_id, address_id) REFERENCES customer_addresses(customer_id, address_id)
- UNIQUE (request_id)
- CHECK (total_amount >= 0)
- NOT NULL on all columns

**Relationships:**

| Related Table      | Relationship | Foreign Key               |
| ------------------ | ------------ | ------------------------- |
| customers          | Many-to-One  | customer_id               |
| customer_addresses | Many-to-One  | (customer_id, address_id) |
| order_items        | One-to-Many  | order_id                  |
| payments           | One-to-Many  | order_id                  |
| shipments          | One-to-Many  | order_id                  |

**Business Rules:**

- Every order must belong to an existing customer.
- The selected address must belong to the customer placing the order.
- Each request ID must be unique.
- New orders have PENDING status by default.
- Total order amount cannot be negative.
- An order can contain multiple order items.
- An order can have multiple payment and shipment records.
- Order status transitions and total amount calculations require additional business logic.

**Design Rationale:**

- Order headers are separated from order items to support multiple products per order.
- The unique request ID supports idempotent order creation when implemented correctly in the application or stored procedure.
- Composite foreign keys prevent customers from using addresses belonging to other customers.
- DECIMAL maintains exact monetary precision.

---

#### 6.2.2 order_items

**Business Purpose:** Stores individual product variants purchased within customer orders, including quantities, warehouse allocation, historical selling prices and discounts.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name     | Data Type     | Nullable | Default | Key    | Business Description                                         |
| --------------- | ------------- | -------- | ------- | ------ | ------------------------------------------------------------ |
| order_item_id   | BIGINT        | NO       | —       | PK, AI | Unique system-generated identifier for each order line item. |
| order_id        | BIGINT        | NO       | —       | FK     | Identifies the customer order containing the item.           |
| variant_id      | BIGINT        | NO       | —       | FK     | Identifies the purchased product variant.                    |
| warehouse_id    | INT           | NO       | —       | FK     | Identifies the warehouse assigned to fulfil the order item.  |
| quantity        | INT           | NO       | —       | —      | Number of units purchased for the order item.                |
| unit_price      | DECIMAL(12,2) | NO       | —       | —      | Unit selling price recorded for the transaction.             |
| discount_amount | DECIMAL(12,2) | YES      | 0.00    | —      | Monetary discount recorded against the order item.           |

**Constraints:**

- PRIMARY KEY (order_item_id)
- FOREIGN KEY (order_id) REFERENCES orders(order_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
- CHECK (quantity > 0)
- CHECK (unit_price >= 0)
- CHECK (discount_amount >= 0)
- NOT NULL (order_id, variant_id, warehouse_id, quantity, unit_price)

**Relationships:**

| Related Table    | Relationship | Foreign Key   |
| ---------------- | ------------ | ------------- |
| orders           | Many-to-One  | order_id      |
| product_variants | Many-to-One  | variant_id    |
| warehouses       | Many-to-One  | warehouse_id  |
| returns          | One-to-Many  | order_item_id |

**Business Rules:**

- Every order item must belong to an existing order.
- Every order item must reference an existing product variant and warehouse.
- Purchased quantity must be greater than zero.
- Unit price cannot be negative.
- Discount amount cannot be negative when provided.
- Historical selling prices must remain independent of subsequent product price changes.
- Stock availability must be validated before order confirmation.
- Preventing overselling requires transactional inventory validation.
- Discount limits and order total calculations require additional business logic.

**Design Rationale:**

- Separating order headers and line items reduces redundancy.
- Historical unit prices preserve transaction accuracy.
- Warehouse allocation supports multi-warehouse order fulfilment.
- Variant-level references enable SKU-level sales analysis.
- Individual order item identifiers support item-level returns.

---

#### 6.2.3 payments

**Business Purpose:** Stores financial transactions associated with customer orders, including payment methods, payment references, refunds and transaction status.

**Storage Engine:** InnoDB

**Total Columns:** 8

| Column Name           | Data Type     | Nullable | Default           | Key    | Business Description                                                               |
| --------------------- | ------------- | -------- | ----------------- | ------ | ---------------------------------------------------------------------------------- |
| payment_id            | BIGINT        | NO       | —                 | PK, AI | Unique system-generated identifier for each financial transaction.                 |
| order_id              | BIGINT        | NO       | —                 | FK     | Identifies the customer order associated with the transaction.                     |
| transaction_reference | VARCHAR(100)  | YES      | NULL              | UNIQUE | External or internal reference used to identify a financial transaction.           |
| payment_method        | VARCHAR(30)   | NO       | —                 | —      | Method used to perform the financial transaction.                                  |
| payment_type          | VARCHAR(20)   | NO       | PAYMENT           | —      | Classifies the financial transaction as a payment, refund or other supported type. |
| amount                | DECIMAL(12,2) | NO       | —                 | —      | Monetary amount associated with the transaction.                                   |
| status                | VARCHAR(30)   | NO       | —                 | —      | Current processing status of the financial transaction.                            |
| payment_date          | DATETIME      | YES      | CURRENT_TIMESTAMP | —      | Date and time associated with the financial transaction.                           |

**Constraints:**

- PRIMARY KEY (payment_id)
- FOREIGN KEY (order_id) REFERENCES orders(order_id)
- UNIQUE (transaction_reference)
- CHECK (amount >= 0)
- NOT NULL (order_id, payment_method, payment_type, amount, status)

**Relationships:**

| Related Table | Relationship | Foreign Key |
| ------------- | ------------ | ----------- |
| orders        | Many-to-One  | order_id    |

**Business Rules:**

- Every financial transaction must belong to an existing order.
- Non-NULL transaction references must be unique.
- Multiple NULL transaction references are permitted by MySQL.
- Transaction amounts cannot be negative.
- PAYMENT is the default transaction type.
- Refunds can be represented using a separate transaction type with a non-negative amount.
- Multiple payment records can exist for the same order.
- Payment reconciliation and refund limits require additional business validation.
- Valid payment methods, transaction types and status transitions must be controlled by operational logic.

**Design Rationale:**

- Separating payments from orders supports multiple payment attempts and refund transactions.
- Unique transaction references help prevent duplicate financial transaction records.
- DECIMAL maintains exact financial precision.
- Payment type distinguishes incoming payments from refunds without requiring negative transaction amounts.
- Transaction-level records support financial reconciliation and payment analytics.

---

#### 6.2.4 shipments

**Business Purpose:** Tracks warehouse-level order shipments, courier details, tracking references, shipment dates, delivery dates and shipment status.

**Storage Engine:** InnoDB

**Total Columns:** 8

| Column Name     | Data Type    | Nullable | Default | Key          | Business Description                                               |
| --------------- | ------------ | -------- | ------- | ------------ | ------------------------------------------------------------------ |
| shipment_id     | BIGINT       | NO       | —       | PK, AI       | Unique system-generated identifier for each shipment.              |
| order_id        | BIGINT       | NO       | —       | FK, UNIQUE\* | Identifies the customer order associated with the shipment.        |
| warehouse_id    | INT          | NO       | —       | FK, UNIQUE\* | Identifies the warehouse responsible for dispatching the shipment. |
| tracking_number | VARCHAR(100) | YES      | NULL    | UNIQUE       | Unique courier tracking reference when available.                  |
| courier_name    | VARCHAR(100) | YES      | NULL    | —            | Name of the logistics or courier service provider.                 |
| shipment_date   | DATETIME     | YES      | NULL    | —            | Date and time when the shipment was dispatched.                    |
| delivery_date   | DATETIME     | YES      | NULL    | —            | Date and time when the shipment was delivered.                     |
| status          | VARCHAR(30)  | NO       | —       | —            | Current operational status of the shipment.                        |

**Constraints:**

- PRIMARY KEY (shipment_id)
- FOREIGN KEY (order_id) REFERENCES orders(order_id)
- FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
- UNIQUE (tracking_number)
- UNIQUE (order_id, warehouse_id)
- CHECK (delivery_date >= shipment_date)
- NOT NULL (order_id, warehouse_id, status)

**Relationships:**

| Related Table | Relationship | Foreign Key  |
| ------------- | ------------ | ------------ |
| orders        | Many-to-One  | order_id     |
| warehouses    | Many-to-One  | warehouse_id |

**Business Rules:**

- Every shipment must belong to an existing order and warehouse.
- Non-NULL tracking numbers must be unique.
- An order can have shipments from multiple warehouses.
- Only one shipment record is permitted for each order-warehouse combination.
- Delivery date cannot precede shipment date when both values are provided.
- Shipment and delivery dates may initially remain NULL.
- Shipment status transitions require additional business validation.
- Warehouse shipment allocation must remain consistent with order item allocation.

**Design Rationale:**

- Separating shipments from orders supports multi-warehouse fulfilment.
- Unique tracking numbers improve shipment identification.
- The composite unique constraint prevents duplicate shipment records for the same order and warehouse.
- Shipment and delivery timestamps support delivery performance analytics.
- The current schema does not support multiple separate shipment records from the same warehouse for a single order.

---

#### 6.2.5 returns

**Business Purpose:** Stores item-level customer return requests, returned quantities, return reasons, item condition, refund amounts and return processing status.

**Storage Engine:** InnoDB

**Total Columns:** 8

| Column Name    | Data Type     | Nullable | Default           | Key    | Business Description                                         |
| -------------- | ------------- | -------- | ----------------- | ------ | ------------------------------------------------------------ |
| return_id      | BIGINT        | NO       | —                 | PK, AI | Unique system-generated identifier for each return record.   |
| order_item_id  | BIGINT        | NO       | —                 | FK     | Identifies the original purchased order item being returned. |
| quantity       | INT           | NO       | —                 | —      | Number of units associated with the return.                  |
| reason         | VARCHAR(255)  | YES      | NULL              | —      | Reason provided for returning the purchased item.            |
| item_condition | VARCHAR(30)   | YES      | NULL              | —      | Recorded physical condition of the returned item.            |
| refund_amount  | DECIMAL(12,2) | YES      | 0.00              | —      | Monetary refund amount associated with the return.           |
| return_date    | DATETIME      | YES      | CURRENT_TIMESTAMP | —      | Date and time associated with the return record.             |
| status         | VARCHAR(30)   | NO       | —                 | —      | Current processing status of the return.                     |

**Constraints:**

- PRIMARY KEY (return_id)
- FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id)
- CHECK (quantity > 0)
- CHECK (refund_amount >= 0)
- NOT NULL (order_item_id, quantity, status)

**Relationships:**

| Related Table | Relationship | Foreign Key   |
| ------------- | ------------ | ------------- |
| order_items   | Many-to-One  | order_item_id |

**Business Rules:**

- Every return must reference an existing order item.
- Returned quantity must be greater than zero.
- Refund amount cannot be negative when provided.
- Multiple return records may exist for the same order item.
- Cumulative accepted return quantity must not exceed the original purchased quantity.
- Refund amounts must be validated against eligible transaction amounts.
- Returned stock must be evaluated before being added back to sellable inventory.
- Return approval, refund processing and stock restoration require additional transactional logic.

**Design Rationale:**

- Item-level return records support partial order returns.
- Referencing the original order item preserves transaction traceability.
- Item condition supports inventory restoration decisions.
- Separate return records support return-rate analysis and product quality monitoring.
- Cross-table quantity and refund validation cannot be guaranteed by the existing row-level CHECK constraints alone.

---

#### 6.2.6 purchase_orders

**Business Purpose:** Stores supplier purchase order headers used to manage procurement, warehouse replenishment, expected deliveries and purchase order values.

**Storage Engine:** InnoDB

**Total Columns:** 7

| Column Name            | Data Type     | Nullable | Default           | Key    | Business Description                                                  |
| ---------------------- | ------------- | -------- | ----------------- | ------ | --------------------------------------------------------------------- |
| purchase_order_id      | BIGINT        | NO       | —                 | PK, AI | Unique system-generated identifier for each purchase order.           |
| supplier_id            | INT           | NO       | —                 | FK     | Identifies the supplier receiving the purchase order.                 |
| warehouse_id           | INT           | NO       | —                 | FK     | Identifies the warehouse expected to receive the purchased inventory. |
| order_date             | DATETIME      | YES      | CURRENT_TIMESTAMP | —      | Date and time when the purchase order was created.                    |
| expected_delivery_date | DATE          | YES      | NULL              | —      | Expected date for receiving the purchased inventory.                  |
| status                 | VARCHAR(30)   | NO       | PENDING           | —      | Current operational status of the purchase order.                     |
| total_amount           | DECIMAL(12,2) | YES      | 0.00              | —      | Recorded total procurement value of the purchase order.               |

**Constraints:**

- PRIMARY KEY (purchase_order_id)
- FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
- FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
- CHECK (total_amount >= 0)
- NOT NULL (supplier_id, warehouse_id, status)

**Relationships:**

| Related Table        | Relationship | Foreign Key       |
| -------------------- | ------------ | ----------------- |
| suppliers            | Many-to-One  | supplier_id       |
| warehouses           | Many-to-One  | warehouse_id      |
| purchase_order_items | One-to-Many  | purchase_order_id |

**Business Rules:**

- Every purchase order must reference an existing supplier.
- Every purchase order must reference an existing destination warehouse.
- A purchase order can contain multiple product variants.
- New purchase orders have PENDING status by default.
- Total procurement value cannot be negative when provided.
- Expected delivery dates support procurement planning.
- Expected delivery date validation requires additional business logic.
- Purchase order totals must be reconciled with their associated line items.
- Inventory should be increased only through validated stock receipt operations.

**Design Rationale:**

- Separating purchase order headers from purchase order items supports multiple products per procurement transaction.
- Supplier references maintain procurement traceability.
- Warehouse references support location-specific replenishment.
- Expected delivery dates support lead time monitoring and inventory planning.
- Purchase order status supports procurement lifecycle management.

---

#### 6.2.7 purchase_order_items

**Business Purpose:** Stores individual product variants included in supplier purchase orders, ordered quantities, received quantities and historical procurement costs.

**Storage Engine:** InnoDB

**Total Columns:** 6

| Column Name            | Data Type     | Nullable | Default | Key    | Business Description                                                  |
| ---------------------- | ------------- | -------- | ------- | ------ | --------------------------------------------------------------------- |
| purchase_order_item_id | BIGINT        | NO       | —       | PK, AI | Unique system-generated identifier for each purchase order line item. |
| purchase_order_id      | BIGINT        | NO       | —       | FK     | Identifies the purchase order containing the line item.               |
| variant_id             | BIGINT        | NO       | —       | FK     | Identifies the product variant being purchased.                       |
| ordered_quantity       | INT           | NO       | —       | —      | Number of units requested from the supplier.                          |
| received_quantity      | INT           | NO       | 0       | —      | Cumulative number of units received against the purchase order item.  |
| unit_cost              | DECIMAL(12,2) | NO       | —       | —      | Unit procurement cost recorded for the purchase transaction.          |

**Constraints:**

- PRIMARY KEY (purchase_order_item_id)
- FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(purchase_order_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- CHECK (ordered_quantity > 0)
- CHECK (received_quantity >= 0)
- CHECK (received_quantity <= ordered_quantity)
- CHECK (unit_cost >= 0)
- NOT NULL on all columns

**Relationships:**

| Related Table    | Relationship | Foreign Key       |
| ---------------- | ------------ | ----------------- |
| purchase_orders  | Many-to-One  | purchase_order_id |
| product_variants | Many-to-One  | variant_id        |

**Business Rules:**

- Every purchase order item must belong to an existing purchase order.
- Every purchase order item must reference an existing product variant.
- Ordered quantity must be greater than zero.
- Received quantity cannot be negative.
- Received quantity cannot exceed ordered quantity.
- Received quantity is zero by default.
- Unit procurement cost cannot be negative.
- Partial inventory receipts are supported through cumulative received quantities.
- Supplier-product eligibility and minimum order quantities require additional business validation.
- Stock receipt operations must update inventory and inventory movement records consistently.

**Design Rationale:**

- Separate purchase order items support multiple product variants per purchase order.
- Historical unit costs preserve procurement transaction accuracy.
- Ordered and received quantities support partial delivery tracking.
- CHECK constraints prevent invalid quantities and over-receipt at the individual line-item level.
- Outstanding purchase quantities can be calculated as ordered_quantity minus received_quantity.
- Purchase order items support procurement cost analysis and supplier performance reporting.

---

### 6.2.8 Transaction Data Module Summary

| Table Name           | Total Columns | Primary Key            | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| -------------------- | ------------: | ---------------------- | ----------------------: | -----------------: | ----------------: |
| orders               |             7 | order_id               |                       2 |                  1 |                 1 |
| order_items          |             7 | order_item_id          |                       3 |                  0 |                 3 |
| payments             |             8 | payment_id             |                       1 |                  1 |                 1 |
| shipments            |             8 | shipment_id            |                       2 |                  2 |                 1 |
| returns              |             8 | return_id              |                       1 |                  0 |                 2 |
| purchase_orders      |             7 | purchase_order_id      |                       2 |                  0 |                 1 |
| purchase_order_items |             6 | purchase_order_item_id |                       2 |                  0 |                 4 |
| **Total**            |        **51** | **7 Primary Keys**     |                  **13** |              **4** |            **13** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     7 |
| Total Columns                   |    51 |
| Primary Key Constraints         |     7 |
| Single Column Primary Keys      |     7 |
| Composite Primary Keys          |     0 |
| Foreign Key Constraints         |    13 |
| UNIQUE Constraints              |     4 |
| CHECK Constraints               |    13 |
| Total Key and CHECK Constraints |    37 |

**Key Documentation Notes:**

- FK\* indicates participation in a composite foreign key.
- UNIQUE\* indicates participation in a composite unique constraint.
- All seven tables use system-generated primary key identifiers.
- Monetary values use DECIMAL to maintain exact numerical precision.
- Nullable unique columns permit multiple NULL values in MySQL.
- CHECK constraints enforce row-level validation.
- Foreign key constraints maintain referential integrity.
- The existing foreign keys use NO ACTION for update and delete operations.
- Status columns use VARCHAR and do not independently enforce valid status transitions.

**Transaction Integrity Requirements:**

The following operational requirements must be implemented and validated through appropriate procedures, transactions, locking mechanisms or application logic:

- Atomic customer order creation.
- Inventory availability validation.
- Prevention of overselling.
- Consistent inventory reservation and release.
- Duplicate order request handling.
- Payment reconciliation.
- Order total calculation and validation.
- Shipment allocation consistency.
- Return quantity validation.
- Refund amount validation.
- Atomic purchase order receipt processing.
- Consistent inventory movement recording.

These requirements represent business-level validation needs and must not be interpreted as functionality already implemented by the physical schema.

**Normalization and Data Integrity:**

The Transaction Data Module separates order headers, order items, payments, shipments, returns, purchase order headers and purchase order items into dedicated relational entities.

Header-detail modeling reduces data redundancy and supports multiple line items within customer and supplier orders.

Foreign keys maintain relationships with master data entities, while unique constraints prevent selected duplicate records.

CHECK constraints enforce fundamental monetary, quantity and date validation rules.

Historical selling prices and procurement costs are stored within transaction records to preserve financial accuracy when current master data prices change.

**Module Dependencies:**

- Customer and address information supports order creation.
- Product variants support sales and procurement transactions.
- Warehouse information supports order fulfilment and inventory replenishment.
- Supplier information supports purchase order management.
- Order items support item-level returns.
- Transaction records provide source data for inventory movements, business analytics and demand forecasting.

---

### 6.3 Inventory Management Module

The Inventory Management Module maintains warehouse-level product availability, stock reservations, safety stock and historical inventory movements.

This module supports stock availability validation, order fulfilment, procurement, inventory reconciliation and demand-based replenishment.

#### 6.3.1 inventory

**Business Purpose:** Maintains the current inventory position of each product variant at each warehouse, including physical stock, reserved stock and safety stock.

**Storage Engine:** InnoDB

**Total Columns:** 6

| Column Name  | Data Type | Nullable | Default           | Key      | Business Description                                                               |
| ------------ | --------- | -------- | ----------------- | -------- | ---------------------------------------------------------------------------------- |
| warehouse_id | INT       | NO       | —                 | PK\*, FK | Identifies the warehouse where the product variant is stored.                      |
| variant_id   | BIGINT    | NO       | —                 | PK\*, FK | Identifies the product variant being tracked.                                      |
| on_hand      | INT       | NO       | 0                 | —        | Current physical stock quantity recorded for the product variant at the warehouse. |
| reserved     | INT       | NO       | 0                 | —        | Quantity of physical stock reserved for existing customer orders.                  |
| safety_stock | INT       | NO       | 0                 | —        | Target buffer stock maintained to reduce the risk of stockouts.                    |
| updated_at   | DATETIME  | YES      | CURRENT_TIMESTAMP | —        | Date and time associated with the most recent inventory record update.             |

**Additional Column Properties:**

- updated_at uses ON UPDATE CURRENT_TIMESTAMP.
- warehouse_id and variant_id form a composite primary key.

**Constraints:**

- PRIMARY KEY (warehouse_id, variant_id)
- FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- CHECK (on_hand >= 0)
- CHECK (reserved >= 0)
- CHECK (safety_stock >= 0)
- CHECK (reserved <= on_hand)
- NOT NULL (warehouse_id, variant_id, on_hand, reserved, safety_stock)

**Relationships:**

| Related Table           | Relationship | Foreign Key                |
| ----------------------- | ------------ | -------------------------- |
| warehouses              | Many-to-One  | warehouse_id               |
| product_variants        | Many-to-One  | variant_id                 |
| inventory_movements     | One-to-Many  | (warehouse_id, variant_id) |
| restock_recommendations | One-to-Many  | (warehouse_id, variant_id) |

**Business Rules:**

- Every inventory record must reference an existing warehouse and product variant.
- Only one inventory record is permitted for each warehouse-variant combination.
- Physical stock cannot be negative.
- Reserved stock cannot be negative.
- Safety stock cannot be negative.
- Reserved stock cannot exceed physical stock.
- Initial stock quantities are zero by default.
- Available stock is calculated by subtracting reserved stock from physical stock.
- Safety stock represents a replenishment planning buffer rather than an existing customer reservation.
- Inventory reservation must be performed atomically to prevent concurrent orders from overselling stock.
- Inventory changes should be recorded in the inventory_movements table.
- Inventory updates and corresponding movement records must remain transactionally consistent.

**Derived Business Metrics:**

| Metric                       | Formula                        | Business Purpose                                              |
| ---------------------------- | ------------------------------ | ------------------------------------------------------------- |
| Available Stock              | on_hand - reserved             | Determines unreserved physical stock.                         |
| Stock Utilization (%)        | (reserved / on_hand) × 100     | Measures the percentage of physical stock currently reserved. |
| Stockout Indicator           | Available Stock = 0            | Identifies inventory with no unreserved stock.                |
| Below Safety Stock Indicator | Available Stock < safety_stock | Identifies potential replenishment requirements.              |

Stock utilization must handle division by zero when on_hand is zero.

These metrics are calculated values and are not additional physical columns in the inventory table.

**Inventory Calculation Example:**

| Parameter         | Quantity |
| ----------------- | -------: |
| Physical Stock    |      100 |
| Reserved Stock    |       20 |
| Safety Stock      |       10 |
| Available Stock   |       80 |
| Stock Utilization |      20% |

**Design Rationale:**

- A composite primary key prevents duplicate warehouse-variant inventory records.
- Warehouse-level inventory tracking supports multi-location stock management.
- Separating physical and reserved stock supports order reservation workflows.
- Safety stock supports replenishment planning.
- CHECK constraints prevent invalid negative stock quantities.
- The reserved stock constraint prevents recorded reservations from exceeding recorded physical stock.
- Automatic timestamp updates support inventory monitoring.
- Maintaining current stock separately from historical movements enables efficient stock availability queries.

**Concurrency and Transaction Requirements:**

The existing constraints enforce valid inventory quantities at the row level. However, they do not independently guarantee correct inventory allocation under concurrent customer requests.

Inventory reservation, release, dispatch and receipt operations must use appropriate transactions, atomic updates or row-level locking mechanisms.

The inventory record and its corresponding movement record must be committed together or rolled back together when an operation fails.

---

#### 6.3.2 inventory_movements

**Business Purpose:** Maintains historical records of physical stock changes and reservation changes for each warehouse-product variant combination.

**Storage Engine:** InnoDB

**Total Columns:** 9

| Column Name     | Data Type   | Nullable | Default           | Key    | Business Description                                                      |
| --------------- | ----------- | -------- | ----------------- | ------ | ------------------------------------------------------------------------- |
| movement_id     | BIGINT      | NO       | —                 | PK, AI | Unique system-generated identifier for each inventory movement.           |
| warehouse_id    | INT         | NO       | —                 | FK\*   | Identifies the warehouse associated with the inventory movement.          |
| variant_id      | BIGINT      | NO       | —                 | FK\*   | Identifies the product variant associated with the inventory movement.    |
| movement_type   | VARCHAR(30) | NO       | —                 | —      | Classifies the business operation responsible for the inventory change.   |
| quantity_change | INT         | NO       | 0                 | —      | Signed change in physical stock quantity resulting from the movement.     |
| reserved_change | INT         | NO       | 0                 | —      | Signed change in reserved stock quantity resulting from the movement.     |
| reference_type  | VARCHAR(30) | YES      | NULL              | —      | Identifies the type of business transaction associated with the movement. |
| reference_id    | BIGINT      | YES      | NULL              | —      | Identifier of the associated business transaction or record.              |
| movement_date   | DATETIME    | NO       | CURRENT_TIMESTAMP | —      | Date and time associated with the inventory movement.                     |

**Constraints:**

- PRIMARY KEY (movement_id)
- FOREIGN KEY (warehouse_id, variant_id) REFERENCES inventory(warehouse_id, variant_id)
- NOT NULL (warehouse_id, variant_id, movement_type, quantity_change, reserved_change, movement_date)
- No additional UNIQUE constraints.
- No CHECK constraints defined in the current physical schema.

**Relationships:**

| Related Table | Relationship | Foreign Key                |
| ------------- | ------------ | -------------------------- |
| inventory     | Many-to-One  | (warehouse_id, variant_id) |

**Logical Business References:**

The reference_type and reference_id columns support logical references to business transactions responsible for inventory movements.

Potential references include customer orders, order items, purchase orders, returns and stock adjustments.

These columns are not physical foreign keys. The current database schema does not independently validate whether the referenced business record exists.

**Business Rules:**

- Every inventory movement must reference an existing warehouse-variant inventory record.
- Each movement must have a unique movement ID.
- Movement type is mandatory.
- Physical stock changes can be positive, negative or zero.
- Reserved stock changes can be positive, negative or zero.
- Positive quantity changes represent increases in physical stock.
- Negative quantity changes represent decreases in physical stock.
- Positive reserved changes represent increases in reserved stock.
- Negative reserved changes represent releases or consumption of reserved stock.
- Reservation-only movements may have zero physical quantity change.
- Historical movement records should be preserved for reconciliation and traceability.
- Movement types and transaction references must be validated by operational business logic.
- Movement records must remain consistent with corresponding inventory updates.
- Preventing invalid movement combinations and unauthorized historical modifications requires additional validation and security controls.

**Illustrative Inventory Movement Types:**

| Movement Type  | Physical Quantity Change | Reserved Quantity Change | Business Operation                                |
| -------------- | -----------------------: | -----------------------: | ------------------------------------------------- |
| STOCK_IN       |                      +50 |                        0 | Receives new physical stock.                      |
| RESERVE        |                        0 |                      +10 | Reserves stock for a customer order.              |
| RELEASE        |                        0 |                      -10 | Releases a previous stock reservation.            |
| DISPATCH       |                      -10 |                      -10 | Dispatches previously reserved stock.             |
| RETURN         |                       +5 |                        0 | Restores eligible returned stock.                 |
| ADJUSTMENT_IN  |                       +3 |                        0 | Corrects an inventory shortage in recorded stock. |
| ADJUSTMENT_OUT |                       -3 |                        0 | Corrects an inventory excess in recorded stock.   |

The movement type names and quantities above are illustrative business conventions. They are not currently enforced by an ENUM or CHECK constraint.

**Inventory Lifecycle Example:**

| Business Operation                | Physical Stock | Reserved Stock | Available Stock |
| --------------------------------- | -------------: | -------------: | --------------: |
| Initial Inventory                 |            100 |              0 |             100 |
| Purchase Receipt: 50 Units        |            150 |              0 |             150 |
| Customer Reservation: 20 Units    |            150 |             20 |             130 |
| Reservation Release: 5 Units      |            150 |             15 |             135 |
| Dispatch: 15 Reserved Units       |            135 |              0 |             135 |
| Eligible Customer Return: 3 Units |            138 |              0 |             138 |

This example illustrates expected inventory behavior. It does not represent actual executed database transactions.

**Design Rationale:**

- A separate inventory movement table preserves historical stock changes.
- BIGINT supports a large volume of inventory movement records.
- Signed quantity changes support both incoming and outgoing stock operations.
- Separate physical and reserved quantity changes support reservation-based inventory workflows.
- The composite foreign key ensures that movements belong to valid warehouse-variant inventory records.
- Transaction references support operational traceability.
- Historical movement records support inventory reconciliation, auditing and analytics.
- Separating current stock from historical movements improves operational query efficiency.

---

### 6.3.3 Inventory Management Module Summary

| Table Name          | Total Columns | Primary Key                | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| ------------------- | ------------: | -------------------------- | ----------------------: | -----------------: | ----------------: |
| inventory           |             6 | (warehouse_id, variant_id) |                       2 |                  0 |                 4 |
| inventory_movements |             9 | movement_id                |                       1 |                  0 |                 0 |
| **Total**           |        **15** | **2 Primary Keys**         |                   **3** |              **0** |             **4** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     2 |
| Total Columns                   |    15 |
| Primary Key Constraints         |     2 |
| Single Column Primary Keys      |     1 |
| Composite Primary Keys          |     1 |
| Foreign Key Constraints         |     3 |
| Composite Foreign Keys          |     1 |
| UNIQUE Constraints              |     0 |
| CHECK Constraints               |     4 |
| Total Key and CHECK Constraints |     9 |

**Inventory Integrity Requirements:**

The Inventory Management Module must support the following operational requirements:

- Prevention of negative physical stock.
- Prevention of negative reserved stock.
- Prevention of reservations exceeding physical stock.
- Prevention of concurrent order overselling.
- Atomic inventory reservation.
- Atomic reservation release.
- Atomic stock dispatch.
- Atomic purchase order receipt.
- Controlled return stock restoration.
- Consistent inventory movement recording.
- Historical inventory reconciliation.
- Prevention of unauthorized inventory modifications.

The first three quantity rules are enforced by the current inventory CHECK constraints. The remaining operational requirements require appropriate transaction logic, procedures, locking mechanisms, validation or security controls.

**Inventory Reconciliation:**

Inventory reconciliation compares the current inventory position against historical inventory movements.

The expected inventory position can be calculated using the following formulas:

- Expected Physical Stock = Opening Physical Stock + SUM(quantity_change)
- Expected Reserved Stock = Opening Reserved Stock + SUM(reserved_change)
- Expected Available Stock = Expected Physical Stock - Expected Reserved Stock

Reconciliation requires a known opening balance and a complete movement history covering the same reporting period.

Differences between expected and recorded inventory quantities should be investigated as potential data integrity issues.

**Key Documentation Notes:**

- PK\* indicates participation in a composite primary key.
- FK\* indicates participation in a composite foreign key.
- Inventory quantities are maintained at warehouse-variant granularity.
- Available stock is a derived metric rather than a physical database column.
- Safety stock is a planning buffer.
- Inventory movements represent historical changes rather than current balances.
- Signed movement quantities intentionally support negative values.
- Logical transaction references are not enforced through physical foreign keys.
- The existing foreign keys use NO ACTION for update and delete operations.
- Movement history preservation requires operational and security controls.

**Normalization and Data Integrity:**

The Inventory Management Module separates current inventory balances from historical inventory movement records.

The inventory table maintains one record for each warehouse-product variant combination.

The inventory_movements table maintains historical changes associated with those inventory records.

Composite keys preserve warehouse-level product identity, while foreign keys maintain referential integrity.

CHECK constraints protect fundamental inventory quantity rules.

Transactional consistency between inventory balances and movement history must be maintained through controlled inventory operations.

**Module Dependencies:**

- Product variants provide SKU-level inventory identification.
- Warehouses provide location-level inventory identification.
- Customer orders and order items initiate stock reservations and dispatch operations.
- Purchase orders and purchase order items initiate inventory receipt operations.
- Customer returns may initiate eligible stock restoration operations.
- Inventory movements support stock reconciliation and operational auditing.
- Inventory records support daily inventory summaries.
- Inventory availability and safety stock support replenishment recommendations.
- Historical inventory information supports inventory analytics and demand planning.

---

### 6.4 Analytics Module

The Analytics Module maintains aggregated business information derived from operational transaction and inventory data.

This module supports sales reporting, inventory performance monitoring, customer segmentation, business intelligence dashboards and analytical query optimization.

#### 6.4.1 daily_sales_summary

**Business Purpose:** Maintains daily product variant-level sales performance, including order counts, sold quantities, revenue, costs and returned quantities.

**Storage Engine:** InnoDB

**Total Columns:** 7

**Data Granularity:** One record per sales date and product variant.

| Column Name    | Data Type     | Nullable | Default | Key      | Business Description                                                                    |
| -------------- | ------------- | -------- | ------- | -------- | --------------------------------------------------------------------------------------- |
| sales_date     | DATE          | NO       | —       | PK\*     | Business date associated with the aggregated sales record.                              |
| variant_id     | BIGINT        | NO       | —       | PK\*, FK | Identifies the product variant associated with the sales summary.                       |
| total_orders   | INT           | YES      | 0       | —        | Number of qualifying customer orders containing the product variant.                    |
| units_sold     | INT           | YES      | 0       | —        | Total quantity of product variant units sold during the reporting date.                 |
| revenue        | DECIMAL(18,2) | YES      | 0.00    | —        | Aggregated sales revenue attributed to the product variant.                             |
| total_cost     | DECIMAL(18,2) | YES      | 0.00    | —        | Aggregated cost attributed to the product variant sales.                                |
| units_returned | INT           | YES      | 0       | —        | Aggregated quantity of returned product variant units attributed to the reporting date. |

**Constraints:**

- PRIMARY KEY (sales_date, variant_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- NOT NULL (sales_date, variant_id)
- No additional UNIQUE constraints.
- No CHECK constraints defined in the current physical schema.

**Relationships:**

| Related Table    | Relationship | Foreign Key |
| ---------------- | ------------ | ----------- |
| product_variants | Many-to-One  | variant_id  |

**Logical Data Sources:**

| Source Table     | Analytical Purpose                                 |
| ---------------- | -------------------------------------------------- |
| orders           | Order dates and order status.                      |
| order_items      | Sold quantities, transaction prices and discounts. |
| product_variants | Product identification and recorded unit costs.    |
| returns          | Returned quantities and refund information.        |
| products         | Product-level classification.                      |
| categories       | Category-level reporting.                          |
| brands           | Brand-level reporting.                             |

These tables represent logical analytical data sources. Only the product_variants relationship is directly enforced through a foreign key in daily_sales_summary.

**Business Rules:**

- Each sales date and product variant combination must be unique.
- Every summary record must reference an existing product variant.
- Sales metrics should be generated from validated operational transaction records.
- Order counts should avoid duplicate counting of the same order within a variant-level summary.
- Cancelled or otherwise ineligible orders should be excluded according to the defined reporting policy.
- Revenue calculations must follow a consistent discount and refund treatment policy.
- Historical cost calculations should use reliable transaction-time cost information where available.
- Returned quantities must follow a consistent return-date or original-sale-date attribution policy.
- Summary records should be refreshed through controlled ETL operations.
- Reprocessing the same reporting date should not create duplicate summary records.

**Illustrative Analytical Metrics:**

| Metric                            | Formula                                  |
| --------------------------------- | ---------------------------------------- |
| Gross Profit                      | Revenue - Total Cost                     |
| Gross Profit Margin (%)           | ((Revenue - Total Cost) / Revenue) × 100 |
| Average Revenue per Variant Order | Revenue / Total Orders                   |
| Average Revenue per Unit          | Revenue / Units Sold                     |
| Return-to-Sales Ratio (%)         | (Units Returned / Units Sold) × 100      |

These formulas are illustrative and require consistent revenue, cost and return attribution definitions.

Division operations must handle zero denominators.

Summing variant-level total_orders across multiple variants may count the same customer order more than once. Overall distinct order counts should be calculated from appropriate order-level data.

**Analytical Example:**

| Parameter           |     Value |
| ------------------- | --------: |
| Total Orders        |       100 |
| Units Sold          |       150 |
| Revenue             | 75,000.00 |
| Total Cost          | 45,000.00 |
| Units Returned      |         5 |
| Gross Profit        | 30,000.00 |
| Gross Profit Margin |    40.00% |

The above values are illustrative examples and do not represent actual CommerceIQ transaction results.

**Design Rationale:**

- Daily aggregation reduces repeated processing of large transaction tables.
- A composite primary key maintains date-level and variant-level uniqueness.
- DECIMAL(18,2) provides greater capacity for aggregated monetary values.
- Summary records support efficient dashboard queries.
- Variant-level granularity enables product, category and brand performance analysis.
- Controlled summary generation supports analytical consistency.
- Separating analytical summaries from operational records reduces repeated aggregation workloads.

**Data Integrity and Limitations:**

- The current schema does not enforce non-negative analytical quantities.
- Summary metric columns are nullable despite having default values.
- Summary accuracy depends on the ETL aggregation logic.
- The current order_items schema does not store a dedicated historical unit cost column.
- Using the current product variant cost for historical sales may produce inaccurate historical profitability metrics if costs change.
- Revenue, cost and return attribution definitions must be finalized before analytical implementation.

---

#### 6.4.2 daily_inventory_summary

**Business Purpose:** Maintains daily warehouse-level and product variant-level inventory snapshots, including opening stock, stock receipts, stock dispatches, closing stock and reserved stock.

**Storage Engine:** InnoDB

**Total Columns:** 8

**Data Granularity:** One record per snapshot date, warehouse and product variant.

| Column Name      | Data Type | Nullable | Default | Key      | Business Description                                                       |
| ---------------- | --------- | -------- | ------- | -------- | -------------------------------------------------------------------------- |
| snapshot_date    | DATE      | NO       | —       | PK\*     | Business date associated with the inventory snapshot.                      |
| warehouse_id     | INT       | NO       | —       | PK\*, FK | Identifies the warehouse associated with the inventory summary.            |
| variant_id       | BIGINT    | NO       | —       | PK\*, FK | Identifies the product variant associated with the inventory summary.      |
| opening_stock    | INT       | YES      | 0       | —        | Physical stock quantity recorded at the beginning of the reporting period. |
| stock_received   | INT       | YES      | 0       | —        | Physical stock quantity received during the reporting period.              |
| stock_dispatched | INT       | YES      | 0       | —        | Physical stock quantity dispatched during the reporting period.            |
| closing_stock    | INT       | YES      | 0       | —        | Physical stock quantity recorded at the end of the reporting period.       |
| reserved_stock   | INT       | YES      | 0       | —        | Reserved stock quantity recorded for the inventory snapshot.               |

**Constraints:**

- PRIMARY KEY (snapshot_date, warehouse_id, variant_id)
- FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- NOT NULL (snapshot_date, warehouse_id, variant_id)
- No additional UNIQUE constraints.
- No CHECK constraints defined in the current physical schema.

**Relationships:**

| Related Table    | Relationship | Foreign Key  |
| ---------------- | ------------ | ------------ |
| warehouses       | Many-to-One  | warehouse_id |
| product_variants | Many-to-One  | variant_id   |

**Logical Data Sources:**

| Source Table         | Analytical Purpose                              |
| -------------------- | ----------------------------------------------- |
| inventory            | Current inventory balances and reservations.    |
| inventory_movements  | Historical physical and reserved stock changes. |
| purchase_orders      | Procurement and warehouse receipt context.      |
| purchase_order_items | Purchased and received quantities.              |
| order_items          | Product quantities and warehouse allocation.    |
| returns              | Eligible returned inventory information.        |

The logical data sources are used during analytical processing and are not additional physical foreign key relationships.

**Business Rules:**

- Each snapshot date, warehouse and product variant combination must be unique.
- Every snapshot must reference an existing warehouse and product variant.
- Opening stock represents the beginning-of-period inventory balance.
- Closing stock represents the end-of-period inventory balance.
- Reserved stock should represent the reservation balance at the defined snapshot cutoff.
- Inventory summaries should be generated from consistent stock movement records.
- Historical snapshots should not be overwritten using unrelated current inventory balances.
- Stock receipts, dispatches, returns and adjustments must follow consistent movement classification rules.
- Inventory summaries should support historical stock reconciliation.
- ETL operations should prevent duplicate daily snapshot records.

**Derived Analytical Metrics:**

| Metric                        | Formula                                |
| ----------------------------- | -------------------------------------- |
| Net Receipt-Dispatch Movement | Stock Received - Stock Dispatched      |
| Closing Available Stock       | Closing Stock - Reserved Stock         |
| Average Daily Stock           | (Opening Stock + Closing Stock) / 2    |
| Closing Reservation Rate (%)  | (Reserved Stock / Closing Stock) × 100 |

When receipts and dispatches account for all physical stock changes:

Closing Stock = Opening Stock + Stock Received - Stock Dispatched

If returns, transfers or stock adjustments are classified separately, their signed quantities must also be included in inventory reconciliation.

Division operations must handle zero denominators.

**Inventory Snapshot Example:**

| Parameter               | Quantity |
| ----------------------- | -------: |
| Opening Stock           |      100 |
| Stock Received          |       50 |
| Stock Dispatched        |       30 |
| Closing Stock           |      120 |
| Reserved Stock          |       20 |
| Closing Available Stock |      100 |

This example assumes that no additional physical stock adjustments occurred during the reporting period.

**Design Rationale:**

- Daily inventory snapshots support historical stock analysis.
- A three-column composite primary key preserves date, warehouse and variant granularity.
- Warehouse-level aggregation supports location-specific inventory reporting.
- Opening and closing balances support inventory reconciliation.
- Historical inventory summaries reduce repeated processing of large movement history tables.
- Snapshot records support inventory trend analysis and replenishment planning.

**Data Integrity and Limitations:**

- The current summary table does not enforce non-negative stock quantities.
- The current summary table does not enforce reserved_stock <= closing_stock.
- The warehouse and variant foreign keys are independent constraints.
- The table does not contain a composite foreign key referencing inventory.
- Inventory summary accuracy depends on controlled ETL processing.
- The table does not contain separate columns for stock adjustments, returns or transfers.
- The ETL classification policy must define how these movements contribute to stock receipts, dispatches and closing balances.

---

#### 6.4.3 customer_rfm_summary

**Business Purpose:** Maintains customer-level Recency, Frequency and Monetary metrics, RFM scores and customer segmentation results for customer behavior analysis.

**Storage Engine:** InnoDB

**Total Columns:** 9

**Data Granularity:** One summary record per customer.

| Column Name   | Data Type     | Nullable | Default           | Key    | Business Description                                                                               |
| ------------- | ------------- | -------- | ----------------- | ------ | -------------------------------------------------------------------------------------------------- |
| customer_id   | BIGINT        | NO       | —                 | PK, FK | Identifies the customer associated with the RFM summary.                                           |
| recency       | INT           | NO       | —                 | —      | Number of days since the customer's most recent qualifying purchase relative to the analysis date. |
| frequency     | INT           | NO       | —                 | —      | Number of qualifying customer purchases within the defined analysis period.                        |
| monetary      | DECIMAL(18,2) | NO       | —                 | —      | Aggregated monetary value attributed to the customer's qualifying purchases.                       |
| r_score       | INT           | YES      | NULL              | —      | Numerical score representing the customer's purchase recency.                                      |
| f_score       | INT           | YES      | NULL              | —      | Numerical score representing the customer's purchase frequency.                                    |
| m_score       | INT           | YES      | NULL              | —      | Numerical score representing the customer's monetary contribution.                                 |
| segment       | VARCHAR(50)   | YES      | NULL              | —      | Business segment assigned to the customer based on RFM analysis.                                   |
| calculated_at | DATETIME      | YES      | CURRENT_TIMESTAMP | —      | Date and time associated with the calculation of the customer summary.                             |

**Constraints:**

- PRIMARY KEY (customer_id)
- FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
- NOT NULL (customer_id, recency, frequency, monetary)
- No additional UNIQUE constraints.
- No CHECK constraints defined in the current physical schema.

**Relationships:**

| Related Table | Relationship                            | Foreign Key |
| ------------- | --------------------------------------- | ----------- |
| customers     | One-to-One for existing summary records | customer_id |

A customer may have zero or one RFM summary record. Every existing RFM summary must reference exactly one customer.

**Logical Data Sources:**

| Source Table | Analytical Purpose                                  |
| ------------ | --------------------------------------------------- |
| customers    | Customer identification.                            |
| orders       | Purchase dates, order frequency and order values.   |
| order_items  | Detailed purchase information.                      |
| payments     | Payment and refund reconciliation where required.   |
| returns      | Return-related monetary adjustments where required. |

**RFM Methodology:**

| Metric        | Definition                                              | Illustrative Calculation                 |
| ------------- | ------------------------------------------------------- | ---------------------------------------- |
| Recency (R)   | Time since the most recent qualifying purchase.         | DATEDIFF(analysis_date, MAX(order_date)) |
| Frequency (F) | Number of qualifying purchases.                         | COUNT(DISTINCT order_id)                 |
| Monetary (M)  | Total monetary contribution within the analysis period. | SUM(qualifying_order_amount)             |

The exact analysis period, qualifying order statuses and monetary calculation policy must be defined consistently during analytical implementation.

**Illustrative RFM Scoring:**

A possible scoring approach assigns scores between 1 and 5 for each RFM metric.

| Metric    | Higher Score Represents        |
| --------- | ------------------------------ |
| Recency   | More recent purchases.         |
| Frequency | More frequent purchases.       |
| Monetary  | Greater monetary contribution. |

Recency generally uses reverse scoring because fewer days since the last purchase indicate more recent customer activity.

The 1-to-5 scoring range is an illustrative analytical convention and is not enforced by the current database schema.

**Illustrative Customer Segments:**

| Segment             | Business Interpretation                                                           |
| ------------------- | --------------------------------------------------------------------------------- |
| Champions           | Recently active customers with high purchase frequency and monetary contribution. |
| Loyal Customers     | Customers demonstrating consistent repeat purchasing behavior.                    |
| Potential Loyalists | Recently active customers with potential for repeat purchases.                    |
| New Customers       | Customers with recent but limited purchase history.                               |
| At Risk             | Previously valuable customers with declining recent activity.                     |
| Hibernating         | Customers with limited recent purchasing activity.                                |
| Lost Customers      | Customers with prolonged inactivity under the defined segmentation policy.        |

Actual segment names and classification thresholds must be finalized during RFM implementation.

**RFM Analysis Example:**

| Parameter   | Value     |
| ----------- | --------- |
| Customer ID | 1001      |
| Recency     | 7 days    |
| Frequency   | 12 orders |
| Monetary    | 25,000.00 |
| R Score     | 5         |
| F Score     | 5         |
| M Score     | 5         |
| Segment     | Champions |

The example assumes that the customer's metrics qualify for the highest scores under the selected scoring methodology. These values are illustrative and are not actual calculated CommerceIQ results.

**Business Rules:**

- Every RFM summary must reference an existing customer.
- Only one RFM summary record is permitted for each customer.
- Recency, frequency and monetary values are mandatory.
- RFM calculations must use a consistent analysis reference date.
- Purchase frequency should avoid duplicate order counting.
- Ineligible transactions should be excluded according to the analytical policy.
- Monetary values must follow a consistent payment, discount and refund treatment policy.
- Customers without qualifying purchase history require a defined inclusion or exclusion policy.
- RFM scores and customer segments should be generated using consistent analytical rules.
- Existing customer summaries should be refreshed through controlled ETL operations.

**Design Rationale:**

- Using customer_id as both primary key and foreign key enforces one summary record per customer.
- Separating customer analytics from customer master data avoids storing derived metrics in the operational customer table.
- DECIMAL(18,2) supports aggregated customer monetary values.
- RFM metrics support customer behavior analysis.
- RFM scores support comparative customer classification.
- Customer segments support targeted marketing and retention analysis.
- Precomputed summaries reduce repeated customer-level aggregation workloads.

**Data Integrity and Limitations:**

- The current schema does not enforce non-negative recency, frequency or monetary values.
- The current schema does not enforce a valid RFM scoring range.
- The segment column does not enforce a predefined list of segment names.
- calculated_at has a default timestamp but does not automatically update when an existing summary record is modified.
- The ETL process must explicitly maintain calculation timestamps during refresh operations.
- The primary key supports the latest customer summary rather than multiple historical RFM snapshots.

---

### 6.4.4 Analytics Module Summary

| Table Name              | Total Columns | Primary Key                               | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| ----------------------- | ------------: | ----------------------------------------- | ----------------------: | -----------------: | ----------------: |
| daily_sales_summary     |             7 | (sales_date, variant_id)                  |                       1 |                  0 |                 0 |
| daily_inventory_summary |             8 | (snapshot_date, warehouse_id, variant_id) |                       2 |                  0 |                 0 |
| customer_rfm_summary    |             9 | customer_id                               |                       1 |                  0 |                 0 |
| **Total**               |        **24** | **3 Primary Keys**                        |                   **4** |              **0** |             **0** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     3 |
| Total Columns                   |    24 |
| Primary Key Constraints         |     3 |
| Single Column Primary Keys      |     1 |
| Composite Primary Keys          |     2 |
| Foreign Key Constraints         |     4 |
| UNIQUE Constraints              |     0 |
| CHECK Constraints               |     0 |
| Total Key and CHECK Constraints |     7 |

**Analytical Data Granularity:**

| Table                   | Granularity                          |
| ----------------------- | ------------------------------------ |
| daily_sales_summary     | Date and product variant.            |
| daily_inventory_summary | Date, warehouse and product variant. |
| customer_rfm_summary    | Customer.                            |

**ETL and Data Quality Requirements:**

The Analytics Module requires controlled Extract, Transform and Load operations to maintain accurate analytical information.

ETL processing should support:

- Extraction of qualifying operational records.
- Consistent business metric definitions.
- Correct aggregation granularity.
- Duplicate record prevention.
- Incremental data processing.
- Idempotent summary refresh operations.
- NULL value handling.
- Zero denominator handling.
- Historical inventory reconciliation.
- Revenue and cost reconciliation.
- Customer segmentation validation.
- ETL execution logging.
- Controlled handling of late-arriving transactions and corrections.

**Performance Optimization Rationale:**

Operational tables may contain large volumes of detailed transaction records.

Precomputed analytical summaries reduce the need to repeatedly scan and aggregate detailed operational records for frequently requested reports.

Summary tables can support:

- Daily sales dashboards.
- Revenue and profitability reporting.
- Product performance analysis.
- Category and brand performance reporting.
- Warehouse inventory dashboards.
- Historical stock analysis.
- Customer segmentation.
- Customer retention analysis.
- Demand forecasting feature preparation.

Actual query performance improvements must be measured through planned benchmarking experiments.

**Key Documentation Notes:**

- PK\* indicates participation in a composite primary key.
- Analytical summaries contain derived business information.
- Summary table defaults do not prevent explicit NULL values in nullable columns.
- Business metric accuracy depends on ETL logic and data quality validation.
- The current analytics tables contain no CHECK constraints.
- The existing foreign keys use NO ACTION for update and delete operations.
- Analytical examples and scoring conventions are illustrative.
- Summary generation and refresh operations are not automatically implemented by the physical table definitions.

**Normalization and Analytical Modeling:**

The Analytics Module intentionally maintains derived and aggregated information separately from normalized operational transaction tables.

This approach reduces repeated analytical computation while preserving normalized operational records as the primary transaction data source.

The analytical tables are controlled summary structures rather than replacements for detailed operational records.

**Module Dependencies:**

- Orders and order items provide sales transaction information.
- Payments and returns support financial and return-related analysis.
- Product variants provide SKU-level analytical identification.
- Products, categories and brands support higher-level product analysis.
- Warehouses provide location-level inventory identification.
- Inventory and inventory movements provide inventory balance and movement information.
- Customers provide customer-level analytical identification.
- ETL job logs support analytical processing monitoring.
- Daily sales summaries support demand forecasting feature preparation.
- Daily inventory summaries support replenishment and inventory performance analysis.

---

### 6.5 Machine Learning Module

The Machine Learning Module maintains trained model metadata, product demand forecasts and inventory replenishment recommendations.

This module integrates historical business data with machine learning predictions to support demand planning, inventory optimization and procurement decisions.

#### 6.5.1 model_registry

**Business Purpose:** Maintains metadata associated with trained machine learning models, including model identity, version, training date, evaluation metrics, artifact location and activation status.

**Storage Engine:** InnoDB

**Total Columns:** 9

**Data Granularity:** One record per model name and model version combination.

| Column Name   | Data Type     | Nullable | Default | Key      | Business Description                                                                   |
| ------------- | ------------- | -------- | ------- | -------- | -------------------------------------------------------------------------------------- |
| model_id      | BIGINT        | NO       | —       | PK, AI   | Unique system-generated identifier for each registered machine learning model version. |
| model_name    | VARCHAR(100)  | NO       | —       | UNIQUE\* | Name identifying the machine learning model or model family.                           |
| model_version | VARCHAR(30)   | NO       | —       | UNIQUE\* | Version identifier associated with the trained model.                                  |
| training_date | DATETIME      | YES      | NULL    | —        | Date and time associated with model training.                                          |
| mae           | DECIMAL(15,6) | YES      | NULL    | —        | Mean Absolute Error recorded during model evaluation.                                  |
| rmse          | DECIMAL(15,6) | YES      | NULL    | —        | Root Mean Squared Error recorded during model evaluation.                              |
| wape          | DECIMAL(15,6) | YES      | NULL    | —        | Weighted Absolute Percentage Error recorded during model evaluation.                   |
| model_path    | VARCHAR(255)  | YES      | NULL    | —        | Storage location or reference to the serialized trained model artifact.                |
| is_active     | TINYINT(1)    | YES      | 0       | —        | Indicates whether the model version is marked as active.                               |

**Constraints:**

- PRIMARY KEY (model_id)
- UNIQUE (model_name, model_version)
- NOT NULL (model_name, model_version)
- No foreign key constraints.
- No CHECK constraints defined in the current physical schema.

**Relationships:**

| Related Table           | Relationship | Foreign Key |
| ----------------------- | ------------ | ----------- |
| demand_forecasts        | One-to-Many  | model_id    |
| restock_recommendations | One-to-Many  | model_id    |

**Model Evaluation Metrics:**

| Metric | Full Form                          | Business Interpretation                                                   |
| ------ | ---------------------------------- | ------------------------------------------------------------------------- |
| MAE    | Mean Absolute Error                | Average absolute difference between actual and predicted demand.          |
| RMSE   | Root Mean Squared Error            | Prediction error metric that penalizes larger errors more heavily.        |
| WAPE   | Weighted Absolute Percentage Error | Total absolute prediction error relative to total absolute actual demand. |

**Evaluation Formulas:**

- MAE = SUM(ABS(actual - predicted)) / n
- RMSE = SQRT(SUM((actual - predicted)^2) / n)
- WAPE (%) = (SUM(ABS(actual - predicted)) / SUM(ABS(actual))) × 100

Here, n represents the number of evaluated observations.

WAPE is undefined when the sum of absolute actual demand is zero. The evaluation pipeline must handle this condition explicitly.

**Illustrative Model Evaluation Example:**

| Observation | Actual Demand | Predicted Demand | Absolute Error |
| ----------- | ------------: | ---------------: | -------------: |
| 1           |           100 |               90 |             10 |
| 2           |           120 |              130 |             10 |
| 3           |            80 |              100 |             20 |
| **Total**   |       **300** |          **320** |         **40** |

| Evaluation Metric | Calculated Value |
| ----------------- | ---------------: |
| MAE               |        13.333333 |
| RMSE              |        14.142136 |
| WAPE (%)          |        13.333333 |

These values are illustrative calculations and do not represent actual trained CommerceIQ model performance.

**Business Rules:**

- Every registered model version must have a unique model ID.
- Each model name and model version combination must be unique.
- Model name and version are mandatory.
- Evaluation metrics may remain NULL until model evaluation is completed.
- Newly registered models are inactive by default when activation status is omitted.
- Model activation should occur only after appropriate evaluation and validation.
- Model artifact references should point to valid and accessible model files.
- Evaluation metrics must be calculated using consistent datasets and evaluation methodologies.
- Model evaluation must prevent data leakage.
- Historical model versions should be retained for traceability.
- Model activation and deactivation must be managed through controlled operational logic.

**Design Rationale:**

- A dedicated model registry separates machine learning metadata from prediction records.
- Composite uniqueness prevents duplicate model version registrations.
- DECIMAL(15,6) preserves precision for model evaluation metrics.
- Model versioning supports reproducibility and performance comparison.
- Model artifact references avoid storing serialized model binaries directly in operational database records.
- The is_active flag supports controlled model selection.
- Model identifiers connect predictions and replenishment recommendations to their originating model versions.

**Data Integrity and Limitations:**

- The current schema does not enforce non-negative evaluation metrics.
- The current schema does not enforce a single active model per model name.
- The is_active column permits NULL values.
- Model artifact existence is not validated by the database.
- Training dataset identifiers, feature definitions and hyperparameters are not stored in dedicated columns.
- Reproducibility information should be maintained in the planned machine learning documentation and training artifacts.
- Evaluation dataset definitions and WAPE representation must remain consistent across model versions.

---

#### 6.5.2 demand_forecasts

**Business Purpose:** Stores future product variant-level demand predictions generated by registered machine learning models.

**Storage Engine:** InnoDB

**Total Columns:** 6

**Data Granularity:** One prediction per model, product variant, forecast date and generation timestamp combination.

| Column Name      | Data Type     | Nullable | Default           | Key          | Business Description                                                                    |
| ---------------- | ------------- | -------- | ----------------- | ------------ | --------------------------------------------------------------------------------------- |
| forecast_id      | BIGINT        | NO       | —                 | PK, AI       | Unique system-generated identifier for each demand forecast record.                     |
| model_id         | BIGINT        | NO       | —                 | FK, UNIQUE\* | Identifies the registered model version responsible for generating the prediction.      |
| variant_id       | BIGINT        | NO       | —                 | FK, UNIQUE\* | Identifies the product variant for which demand is predicted.                           |
| forecast_date    | DATE          | NO       | —                 | UNIQUE\*     | Future business date targeted by the demand prediction.                                 |
| predicted_demand | DECIMAL(12,2) | NO       | —                 | —            | Estimated number of product variant units expected to be demanded on the forecast date. |
| generated_at     | DATETIME      | NO       | CURRENT_TIMESTAMP | UNIQUE\*     | Date and time when the forecast record was generated.                                   |

**Constraints:**

- PRIMARY KEY (forecast_id)
- FOREIGN KEY (model_id) REFERENCES model_registry(model_id)
- FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
- UNIQUE (model_id, variant_id, forecast_date, generated_at)
- CHECK (predicted_demand >= 0)
- NOT NULL on all columns.

**Relationships:**

| Related Table    | Relationship | Foreign Key |
| ---------------- | ------------ | ----------- |
| model_registry   | Many-to-One  | model_id    |
| product_variants | Many-to-One  | variant_id  |

**Logical Data Sources:**

| Source Table            | Machine Learning Purpose                                              |
| ----------------------- | --------------------------------------------------------------------- |
| daily_sales_summary     | Historical daily sales quantities and demand-related features.        |
| orders                  | Historical order dates and qualifying transaction status.             |
| order_items             | Historical SKU-level purchase quantities.                             |
| product_variants        | Product variant identification and product attributes.                |
| daily_inventory_summary | Historical inventory availability and potential stockout information. |

These tables represent potential logical feature sources. Only model_registry and product_variants are directly referenced through physical foreign keys.

**Business Rules:**

- Every forecast must reference an existing registered model.
- Every forecast must reference an existing product variant.
- Forecast date and predicted demand are mandatory.
- Predicted demand cannot be negative.
- Forecast records must be unique for the defined model, variant, forecast date and generation timestamp combination.
- Multiple forecast versions can exist for the same product variant and forecast date when their generation timestamps differ.
- Forecasts should be generated using information available at the prediction cutoff.
- Future information must not be included in historical training features.
- Forecast generation should preserve the originating model version.
- Historical predictions should be retained for forecast accuracy evaluation.
- Forecast selection must follow a consistent model version and generation timestamp policy.

**Illustrative Demand Forecast Example:**

|  Model ID | Variant ID | Forecast Date | Predicted Demand |
| --------: | ---------: | ------------- | ---------------: |
|         1 |       1001 | 2027-01-01    |            25.50 |
|         1 |       1001 | 2027-01-02    |            28.00 |
|         1 |       1001 | 2027-01-03    |            30.50 |
|         1 |       1001 | 2027-01-04    |            27.00 |
|         1 |       1001 | 2027-01-05    |            29.00 |
| **Total** |            |               |       **140.00** |

The example represents illustrative daily demand predictions for one product variant over five days.

Fractional predicted demand values represent statistical estimates. Actual inventory and procurement quantities must be converted to valid whole-unit quantities using an explicitly defined rounding policy.

**Design Rationale:**

- Forecast records are separated from model metadata.
- Model identifiers support prediction traceability.
- Product variant-level forecasting supports SKU-level demand planning.
- DECIMAL supports fractional statistical demand estimates.
- Forecast generation timestamps preserve historical prediction versions.
- Composite uniqueness prevents duplicate prediction records at the defined granularity.
- CHECK constraints prevent negative stored demand predictions.
- Historical forecast records support model comparison and forecast error analysis.

**Machine Learning Data Quality Requirements:**

- Historical sales data must be validated before feature generation.
- Training and evaluation datasets must follow chronological ordering.
- Lag features must use only information available before the prediction cutoff.
- Rolling statistical features must exclude future observations.
- Missing dates and missing demand observations must be handled consistently.
- Stockout periods should be considered when interpreting observed sales as demand.
- Model evaluation must use appropriate unseen historical periods.
- Predictions must be validated before insertion into the database.

**Data Integrity and Limitations:**

- The current schema does not enforce forecast_date being later than generated_at.
- The schema does not prevent forecasts from being generated using inactive models.
- Forecast generation timestamps have second-level precision under the current DATETIME definition.
- Multiple predictions with identical composite key values cannot be inserted.
- The current forecast table operates at product variant granularity and does not include warehouse_id.
- Warehouse-level replenishment requires an appropriate method for allocating or estimating warehouse-specific demand.
- Prediction intervals and forecast confidence bounds are not stored in dedicated columns.
- Forecast accuracy depends on the quality of historical data, feature engineering and model evaluation.

---

#### 6.5.3 restock_recommendations

**Business Purpose:** Stores warehouse-level product replenishment recommendations derived from predicted demand, safety stock, reorder points and inventory positions.

**Storage Engine:** InnoDB

**Total Columns:** 11

**Data Granularity:** One record per generated replenishment recommendation, identified by recommendation_id.

| Column Name                | Data Type     | Nullable | Default           | Key    | Business Description                                                            |
| -------------------------- | ------------- | -------- | ----------------- | ------ | ------------------------------------------------------------------------------- |
| recommendation_id          | BIGINT        | NO       | —                 | PK, AI | Unique system-generated identifier for each replenishment recommendation.       |
| warehouse_id               | INT           | NO       | —                 | FK\*   | Identifies the warehouse for which replenishment is recommended.                |
| variant_id                 | BIGINT        | NO       | —                 | FK\*   | Identifies the product variant requiring replenishment analysis.                |
| model_id                   | BIGINT        | NO       | —                 | FK     | Identifies the registered model associated with the recommendation.             |
| predicted_lead_time_demand | DECIMAL(12,2) | YES      | NULL              | —      | Estimated demand expected during the relevant supplier replenishment lead time. |
| safety_stock               | INT           | NO       | —                 | —      | Safety stock quantity used when generating the replenishment recommendation.    |
| reorder_point              | INT           | NO       | —                 | —      | Inventory threshold used to determine when replenishment should be considered.  |
| inventory_position         | INT           | NO       | —                 | —      | Inventory position calculated according to the selected replenishment policy.   |
| recommended_quantity       | INT           | NO       | —                 | —      | Suggested whole-unit replenishment quantity.                                    |
| status                     | VARCHAR(30)   | YES      | PENDING           | —      | Current processing or review status of the recommendation.                      |
| generated_at               | DATETIME      | YES      | CURRENT_TIMESTAMP | —      | Date and time associated with recommendation generation.                        |

**Constraints:**

- PRIMARY KEY (recommendation_id)
- FOREIGN KEY (warehouse_id, variant_id) REFERENCES inventory(warehouse_id, variant_id)
- FOREIGN KEY (model_id) REFERENCES model_registry(model_id)
- CHECK (recommended_quantity >= 0)
- CHECK (safety_stock >= 0)
- NOT NULL (warehouse_id, variant_id, model_id, safety_stock, reorder_point, inventory_position, recommended_quantity)
- No additional UNIQUE constraints.

**Relationships:**

| Related Table  | Relationship | Foreign Key                |
| -------------- | ------------ | -------------------------- |
| inventory      | Many-to-One  | (warehouse_id, variant_id) |
| model_registry | Many-to-One  | model_id                   |

**Logical Data Sources:**

| Source Table            | Replenishment Purpose                                                     |
| ----------------------- | ------------------------------------------------------------------------- |
| demand_forecasts        | Predicted future product demand.                                          |
| inventory               | Current physical stock, reservations and safety stock.                    |
| supplier_products       | Supplier-specific lead times, supply prices and minimum order quantities. |
| purchase_orders         | Outstanding procurement transactions.                                     |
| purchase_order_items    | Ordered quantities, received quantities and outstanding receipts.         |
| daily_inventory_summary | Historical inventory patterns.                                            |
| daily_sales_summary     | Historical product sales patterns.                                        |

These tables represent logical recommendation inputs. Only inventory and model_registry are directly referenced through physical foreign keys.

**Replenishment Planning Concepts:**

| Concept              | Business Definition                                                                     |
| -------------------- | --------------------------------------------------------------------------------------- |
| Lead Time            | Expected time required to receive replenishment stock from a supplier.                  |
| Lead Time Demand     | Expected demand during the replenishment lead time.                                     |
| Safety Stock         | Additional inventory buffer maintained against demand or supply uncertainty.            |
| Reorder Point        | Inventory threshold used to initiate replenishment consideration.                       |
| Inventory Position   | Inventory availability adjusted for relevant outstanding supply and demand commitments. |
| Recommended Quantity | Suggested quantity to purchase or replenish according to the selected inventory policy. |

**Illustrative Replenishment Formulas:**

1. Available Stock = On-Hand Stock - Reserved Stock

2. Outstanding Purchase Quantity = Ordered Quantity - Received Quantity

3. Predicted Lead Time Demand = SUM(Daily Predicted Demand during Lead Time)

4. Reorder Point = CEILING(Predicted Lead Time Demand + Safety Stock)

5. Inventory Position = On-Hand Stock - Reserved Stock + Eligible Outstanding Purchase Quantity

6. Replenishment Gap = MAX(0, Reorder Point - Inventory Position)

The inventory position formula assumes reserved stock represents the relevant outstanding customer commitments and that no additional backorders need to be deducted.

The final recommended quantity must follow the selected replenishment policy, supplier minimum order quantities, rounding requirements and other applicable business constraints.

These formulas represent an illustrative replenishment policy rather than calculations automatically enforced by the current database schema.

**Illustrative Replenishment Example:**

| Parameter                              |     Value |
| -------------------------------------- | --------: |
| Average Predicted Daily Demand         |  20 units |
| Supplier Lead Time                     |    5 days |
| Predicted Lead Time Demand             | 100 units |
| Safety Stock                           |  30 units |
| Reorder Point                          | 130 units |
| On-Hand Stock                          |  90 units |
| Reserved Stock                         |  20 units |
| Eligible Outstanding Purchase Quantity |  10 units |
| Inventory Position                     |  80 units |
| Replenishment Gap                      |  50 units |
| Supplier Minimum Order Quantity        |  25 units |
| Illustrative Recommended Quantity      |  50 units |

**Calculation:**

- Predicted Lead Time Demand = 20 × 5 = 100 units
- Reorder Point = 100 + 30 = 130 units
- Inventory Position = 90 - 20 + 10 = 80 units
- Replenishment Gap = MAX(0, 130 - 80) = 50 units

Under the illustrative policy, replenishing 50 units closes the gap to the reorder point and satisfies the supplier minimum order quantity.

This is a simplified replenishment example, not an Economic Order Quantity calculation or an actual generated CommerceIQ recommendation.

**Business Rules:**

- Every recommendation must reference an existing warehouse-variant inventory record.
- Every recommendation must reference an existing registered machine learning model.
- Recommended quantity cannot be negative.
- Safety stock cannot be negative.
- Recommendations should use consistent inventory and forecast information.
- Supplier-specific lead times should be considered during replenishment planning.
- Outstanding purchase quantities should be considered to avoid unnecessary procurement.
- Supplier minimum order quantities should be considered when determining final procurement quantities.
- Recommended quantities must represent valid whole-unit quantities.
- Recommendations should preserve the inventory position and safety stock used during calculation.
- Recommendation status defaults to PENDING when omitted.
- Recommendation generation does not independently create a purchase order.
- Approved recommendations should undergo controlled procurement processing.

**Illustrative Recommendation Statuses:**

| Status    | Business Meaning                                            |
| --------- | ----------------------------------------------------------- |
| PENDING   | Recommendation generated and awaiting review.               |
| APPROVED  | Recommendation accepted for further procurement processing. |
| REJECTED  | Recommendation reviewed and declined.                       |
| PROCESSED | Recommendation handled through the procurement workflow.    |

These status values are illustrative business conventions. The current VARCHAR column does not enforce this list or its status transitions.

**Design Rationale:**

- Replenishment recommendations are stored separately from operational inventory records.
- Warehouse and product variant references support location-specific replenishment decisions.
- The composite foreign key ensures that recommendations belong to valid inventory records.
- Model identifiers preserve recommendation traceability.
- Stored calculation inputs support recommendation review and auditing.
- Integer quantities support physical stock and procurement operations.
- Recommendation status supports controlled review workflows.
- Historical recommendations support replenishment performance analysis.

**Data Integrity and Limitations:**

- The current schema does not enforce non-negative predicted_lead_time_demand.
- The current schema does not enforce non-negative reorder_point.
- The current schema does not automatically calculate recommended_quantity.
- Inventory position may be negative under certain inventory policies.
- The schema does not enforce mathematical consistency between predicted demand, safety stock, reorder point and recommended quantity.
- The current table does not contain a direct supplier_id foreign key.
- The current table does not contain a direct forecast_id foreign key.
- Multiple recommendations may exist for the same warehouse, variant and model combination.
- Duplicate recommendation processing must be prevented through controlled business logic.
- Warehouse-level demand allocation must be defined because demand_forecasts does not include warehouse-level predictions.
- Recommendation generation and purchase order creation require separate operational validation.

---

### 6.5.4 Machine Learning Module Summary

| Table Name              | Total Columns | Primary Key        | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| ----------------------- | ------------: | ------------------ | ----------------------: | -----------------: | ----------------: |
| model_registry          |             9 | model_id           |                       0 |                  1 |                 0 |
| demand_forecasts        |             6 | forecast_id        |                       2 |                  1 |                 1 |
| restock_recommendations |            11 | recommendation_id  |                       2 |                  0 |                 2 |
| **Total**               |        **26** | **3 Primary Keys** |                   **4** |              **2** |             **3** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     3 |
| Total Columns                   |    26 |
| Primary Key Constraints         |     3 |
| Single Column Primary Keys      |     3 |
| Composite Primary Keys          |     0 |
| Foreign Key Constraints         |     4 |
| Composite Foreign Keys          |     1 |
| UNIQUE Constraints              |     2 |
| Composite UNIQUE Constraints    |     2 |
| CHECK Constraints               |     3 |
| Total Key and CHECK Constraints |    12 |

**Machine Learning Workflow:**

1. Extract validated historical business data.
2. Prepare demand forecasting datasets.
3. Generate historical features.
4. Perform chronological training and evaluation splits.
5. Train demand forecasting models.
6. Evaluate model performance using MAE, RMSE and WAPE.
7. Save the trained model artifact.
8. Register model metadata and evaluation metrics.
9. Generate future product demand predictions.
10. Store predictions in demand_forecasts.
11. Combine forecasts with inventory and supplier information.
12. Generate warehouse-level replenishment recommendations.
13. Store recommendations in restock_recommendations.
14. Review recommendations through controlled procurement workflows.

**Machine Learning Data Integrity Requirements:**

- Prevent training and evaluation data leakage.
- Preserve chronological ordering during model evaluation.
- Maintain consistent feature definitions.
- Validate historical demand observations.
- Maintain consistent evaluation metric calculations.
- Preserve model version traceability.
- Validate model artifacts before activation.
- Prevent negative stored demand predictions.
- Maintain consistent forecast generation timestamps.
- Validate warehouse-level demand allocation.
- Validate replenishment calculations.
- Prevent duplicate recommendation processing.
- Preserve historical predictions and recommendations for evaluation.

**Model Reproducibility Requirements:**

The machine learning workflow should maintain appropriate training documentation and artifacts containing:

- Training dataset definition.
- Feature engineering methodology.
- Training and evaluation date ranges.
- Model algorithm and hyperparameters.
- Evaluation methodology.
- Model version.
- Serialized model artifact location.
- Required software dependencies.
- Actual model evaluation results.

These requirements describe supporting documentation and artifacts rather than additional physical columns in the current model_registry table.

**Key Documentation Notes:**

- UNIQUE\* indicates participation in a composite unique constraint.
- FK\* indicates participation in a composite foreign key.
- AI represents AUTO_INCREMENT.
- MySQL represents BOOLEAN using TINYINT(1).
- Model evaluation metrics are nullable.
- Demand forecasts support fractional statistical estimates.
- Replenishment recommendations use whole-unit quantities.
- Forecast and recommendation calculations require external processing logic.
- Model evaluation examples are illustrative and are not actual benchmark results.
- The existing foreign keys use NO ACTION for update and delete operations.
- The current database schema stores machine learning outputs but does not independently train or execute machine learning models.

**Normalization and Machine Learning Integration:**

The Machine Learning Module separates model metadata, demand predictions and replenishment recommendations into dedicated relational entities.

Model identifiers maintain traceability between trained model versions and their generated outputs.

Product variant and inventory references connect machine learning predictions to operational business entities.

This architecture enables machine learning integration without storing derived predictions directly in normalized master data or transaction records.

**Module Dependencies:**

- Daily sales summaries provide historical sales information.
- Orders and order items provide detailed historical transaction data.
- Product variants provide SKU-level identification.
- Daily inventory summaries provide historical inventory information.
- Inventory provides current stock and reservation balances.
- Supplier products provide lead time and procurement information.
- Purchase orders and purchase order items provide outstanding procurement quantities.
- Model registry records provide model version traceability.
- Demand forecasts provide predicted demand information.
- Restock recommendations support inventory replenishment and procurement planning.

---

### 6.6 System Management Module

The System Management Module maintains database change history, audit information, ETL execution records and operational error details.

This module supports database administration, data governance, operational monitoring, troubleshooting and incremental data processing.

#### 6.6.1 audit_logs

**Business Purpose:** Maintains historical records of database changes, including affected tables, record identifiers, operation types, previous values, updated values and change attribution.

**Storage Engine:** InnoDB

**Total Columns:** 8

**Data Granularity:** One record per captured audit event.

| Column Name | Data Type    | Nullable | Default           | Key    | Business Description                                                      |
| ----------- | ------------ | -------- | ----------------- | ------ | ------------------------------------------------------------------------- |
| audit_id    | BIGINT       | NO       | —                 | PK, AI | Unique system-generated identifier for each audit event.                  |
| table_name  | VARCHAR(100) | NO       | —                 | —      | Name of the database table associated with the recorded change.           |
| record_id   | VARCHAR(100) | YES      | NULL              | —      | Identifier or serialized key of the affected database record.             |
| operation   | VARCHAR(20)  | NO       | —                 | —      | Type of database operation associated with the audit event.               |
| old_data    | JSON         | YES      | NULL              | —      | Previous record values captured before the database change.               |
| new_data    | JSON         | YES      | NULL              | —      | Updated record values captured after the database change.                 |
| changed_by  | VARCHAR(100) | YES      | NULL              | —      | Identifier of the user, application or system responsible for the change. |
| changed_at  | DATETIME     | YES      | CURRENT_TIMESTAMP | —      | Date and time associated with the recorded audit event.                   |

**Constraints:**

- PRIMARY KEY (audit_id)
- NOT NULL (table_name, operation)
- No foreign key constraints.
- No additional UNIQUE constraints.
- No CHECK constraints defined in the current physical schema.

**Logical Relationships:**

| Related Entity   | Audit Purpose                                       |
| ---------------- | --------------------------------------------------- |
| customers        | Customer information change tracking.               |
| products         | Product information change tracking.                |
| product_variants | Product pricing and status change tracking.         |
| inventory        | Inventory quantity and reservation change tracking. |
| orders           | Order information and status change tracking.       |
| payments         | Financial transaction change tracking.              |
| purchase_orders  | Procurement information change tracking.            |

These are potential logical audit targets. The audit_logs table does not contain physical foreign keys referencing these tables.

**Illustrative Audit Operation Types:**

| Operation | Old Data        | New Data        | Business Meaning                 |
| --------- | --------------- | --------------- | -------------------------------- |
| INSERT    | NULL            | Inserted values | A new record was created.        |
| UPDATE    | Previous values | Updated values  | An existing record was modified. |
| DELETE    | Deleted values  | NULL            | An existing record was removed.  |

These operation names are illustrative conventions and are not enforced by the current VARCHAR column.

**Illustrative Audit Record:**

| Parameter  | Example Value             |
| ---------- | ------------------------- |
| audit_id   | 1001                      |
| table_name | product_variants          |
| record_id  | 501                       |
| operation  | UPDATE                    |
| old_data   | {"selling_price": 500.00} |
| new_data   | {"selling_price": 550.00} |
| changed_by | inventory_admin           |
| changed_at | 2026-12-14 10:30:00       |

This example illustrates how a product price modification could be recorded. It does not represent an actual executed CommerceIQ audit event.

**Business Rules:**

- Every audit event must have a unique audit identifier.
- The affected table name and operation type are mandatory.
- Previous and updated record values may be stored in JSON format.
- Audit records should capture sufficient information to investigate database changes.
- Change attribution should identify the responsible user or system whenever available.
- Audit records should be protected against unauthorized modification and deletion.
- Sensitive information should be excluded or appropriately masked before audit storage.
- Credentials, authentication tokens and sensitive payment information must not be stored in audit payloads.
- Audit records should follow an appropriate retention policy.
- Audit generation must follow the transaction requirements of the associated business operation.

**Design Rationale:**

- A centralized audit table supports change tracking across multiple database entities.
- BIGINT supports a large volume of audit events.
- JSON allows flexible storage of record values from tables with different structures.
- VARCHAR record identifiers support different primary key representations, including serialized composite keys.
- The absence of direct foreign keys allows audit history to be retained even when an original business record is deleted.
- Timestamp information supports chronological investigation of database changes.
- Change attribution supports operational accountability.

**Data Integrity and Limitations:**

- The current table does not automatically capture database changes.
- Audit generation requires triggers, application logic or another controlled auditing mechanism.
- The operation column does not enforce a predefined list of valid operation types.
- The table_name column does not validate whether the referenced table exists.
- The record_id column does not validate whether the referenced business record exists.
- The changed_by column does not contain a foreign key referencing a user identity table.
- JSON data types validate JSON syntax but do not enforce a specific audit payload structure.
- The current schema does not independently prevent modification or deletion of audit records.
- Audit security, access restrictions and retention policies require additional implementation.
- Transactional audit records may be rolled back when their associated transaction fails.

---

#### 6.6.2 etl_job_logs

**Business Purpose:** Maintains execution history and operational status of Extract, Transform and Load jobs, including processing timestamps, processed record counts, incremental processing watermarks and error details.

**Storage Engine:** InnoDB

**Total Columns:** 8

**Data Granularity:** One record per logged ETL job execution.

| Column Name    | Data Type    | Nullable | Default | Key    | Business Description                                                          |
| -------------- | ------------ | -------- | ------- | ------ | ----------------------------------------------------------------------------- |
| job_id         | BIGINT       | NO       | —       | PK, AI | Unique system-generated identifier for each ETL job execution.                |
| job_name       | VARCHAR(150) | NO       | —       | —      | Name identifying the executed ETL process.                                    |
| started_at     | DATETIME     | NO       | —       | —      | Date and time when the ETL job execution started.                             |
| completed_at   | DATETIME     | YES      | NULL    | —      | Date and time when the ETL job execution completed.                           |
| rows_processed | BIGINT       | YES      | 0       | —      | Number of records processed according to the defined ETL job counting policy. |
| status         | VARCHAR(30)  | NO       | —       | —      | Current execution status or final outcome of the ETL job.                     |
| watermark      | DATETIME     | YES      | NULL    | —      | Processing checkpoint used to support incremental data extraction.            |
| error_message  | TEXT         | YES      | NULL    | —      | Diagnostic information associated with an ETL execution error or failure.     |

**Constraints:**

- PRIMARY KEY (job_id)
- NOT NULL (job_name, started_at, status)
- CHECK (rows_processed >= 0)
- No foreign key constraints.
- No additional UNIQUE constraints.

**Logical Relationships:**

| Related Table           | ETL Processing Purpose                                    |
| ----------------------- | --------------------------------------------------------- |
| daily_sales_summary     | Daily sales aggregation and refresh monitoring.           |
| daily_inventory_summary | Inventory snapshot generation and refresh monitoring.     |
| customer_rfm_summary    | Customer segmentation calculation and refresh monitoring. |
| demand_forecasts        | Forecast output loading and processing monitoring.        |
| restock_recommendations | Replenishment recommendation loading and monitoring.      |

These tables represent potential ETL processing targets. No physical foreign key relationships exist between etl_job_logs and these tables.

**Illustrative ETL Job Names:**

| Job Name                    | Business Purpose                                  |
| --------------------------- | ------------------------------------------------- |
| DAILY_SALES_ETL             | Generates or refreshes daily sales summaries.     |
| DAILY_INVENTORY_ETL         | Generates or refreshes daily inventory snapshots. |
| CUSTOMER_RFM_ETL            | Calculates and refreshes customer RFM summaries.  |
| DEMAND_FORECAST_LOAD        | Loads generated demand forecasts.                 |
| RESTOCK_RECOMMENDATION_LOAD | Loads generated replenishment recommendations.    |

The job names above are illustrative naming conventions and do not represent already implemented ETL jobs.

**Illustrative ETL Execution Statuses:**

| Status  | Business Meaning                                                      |
| ------- | --------------------------------------------------------------------- |
| RUNNING | ETL execution has started and is currently processing records.        |
| SUCCESS | ETL execution completed successfully.                                 |
| FAILED  | ETL execution encountered an error and did not complete successfully. |

The current status column does not enforce this list or its permitted transitions.

**Illustrative ETL Execution Record:**

| Parameter      | Example Value       |
| -------------- | ------------------- |
| job_id         | 1001                |
| job_name       | DAILY_SALES_ETL     |
| started_at     | 2026-12-14 02:00:00 |
| completed_at   | 2026-12-14 02:03:30 |
| rows_processed | 15000               |
| status         | SUCCESS             |
| watermark      | 2026-12-14 00:00:00 |
| error_message  | NULL                |

The example represents a hypothetical successful ETL execution and is not an actual measured CommerceIQ processing result.

**Derived Operational Metrics:**

| Metric                       | Formula                                         |
| ---------------------------- | ----------------------------------------------- |
| Execution Duration (Seconds) | TIMESTAMPDIFF(SECOND, started_at, completed_at) |
| Processing Throughput        | Rows Processed / Execution Duration             |
| Job Success Rate (%)         | Successful Executions / Total Executions × 100  |
| Job Failure Rate (%)         | Failed Executions / Total Executions × 100      |

Execution duration should be calculated only for records with valid completion timestamps.

Processing throughput requires a positive execution duration.

Success and failure rates should use a consistent reporting period and a defined policy for incomplete executions.

For the illustrative execution record:

- Execution Duration = 210 seconds.
- Processing Throughput = 15000 / 210.
- Processing Throughput = approximately 71.43 rows per second.

These calculations are illustrative and are not actual performance benchmark results.

**Incremental ETL and Watermark Management:**

A watermark represents a processing checkpoint that helps identify records requiring extraction during subsequent ETL executions.

An incremental ETL workflow may perform the following operations:

1. Retrieve the latest successfully committed processing watermark.
2. Identify new or modified source records within the next processing window.
3. Extract and validate the required source data.
4. Transform and aggregate the extracted records.
5. Load the processed records into the target tables.
6. Validate the target records and processing results.
7. Commit the successful data changes.
8. Persist the corresponding successful processing checkpoint.
9. Record the final ETL execution status.

The watermark must not advance past data that has not been successfully processed.

Target data changes and checkpoint advancement should be coordinated atomically where possible. Otherwise, recovery and idempotent reprocessing mechanisms must be implemented.

Timestamp-based incremental extraction must account for records sharing the same timestamp, late-arriving records and updates to previously processed data.

**Business Rules:**

- Every ETL execution must have a unique job identifier.
- Job name, start timestamp and execution status are mandatory.
- Processed row counts cannot be negative when provided.
- Processed row counts default to zero when omitted.
- Completion timestamps may remain NULL while a job is running.
- Completed execution timestamps should not precede start timestamps.
- Successful jobs should record appropriate completion information.
- Failed jobs should record useful diagnostic information.
- Watermarks must represent successfully processed data checkpoints.
- ETL retries should not create duplicate analytical records.
- ETL execution failures must not silently advance processing checkpoints.
- Error messages must not expose credentials or sensitive business information.
- Processing metrics must be recorded using actual execution results.

**Design Rationale:**

- A dedicated ETL logging table separates operational monitoring from business transaction data.
- BIGINT supports large processing counts and execution history.
- Execution timestamps support processing duration analysis.
- Status information supports operational monitoring and failure investigation.
- Watermarks support incremental data processing.
- TEXT allows storage of detailed diagnostic messages.
- Historical execution records support ETL reliability analysis.
- CHECK constraints prevent negative processed row counts.

**Data Integrity and Limitations:**

- The current schema does not enforce completed_at >= started_at.
- The status column does not enforce a predefined list of execution statuses.
- rows_processed permits NULL values despite having a default of zero.
- The current schema does not require error_message for failed executions.
- The current schema does not automatically advance or validate processing watermarks.
- A timestamp watermark alone may be insufficient for reliable incremental extraction.
- The current schema does not prevent concurrent executions of the same ETL job.
- ETL execution logging must be implemented through controlled processing logic.
- Failure logging must remain available even when the associated data processing transaction is rolled back.
- The physical schema does not independently schedule or execute ETL jobs.

---

### 6.6.3 System Management Module Summary

| Table Name   | Total Columns | Primary Key        | Foreign Key Constraints | UNIQUE Constraints | CHECK Constraints |
| ------------ | ------------: | ------------------ | ----------------------: | -----------------: | ----------------: |
| audit_logs   |             8 | audit_id           |                       0 |                  0 |                 0 |
| etl_job_logs |             8 | job_id             |                       0 |                  0 |                 1 |
| **Total**    |        **16** | **2 Primary Keys** |                   **0** |              **0** |             **1** |

**Module Statistics:**

| Parameter                       | Value |
| ------------------------------- | ----: |
| Total Tables                    |     2 |
| Total Columns                   |    16 |
| Primary Key Constraints         |     2 |
| Single Column Primary Keys      |     2 |
| Composite Primary Keys          |     0 |
| Foreign Key Constraints         |     0 |
| UNIQUE Constraints              |     0 |
| CHECK Constraints               |     1 |
| Total Key and CHECK Constraints |     3 |

**System Monitoring Requirements:**

- Database change tracking.
- Business record modification auditing.
- ETL execution monitoring.
- Incremental processing checkpoint management.
- Error identification and troubleshooting.
- Processing duration measurement.
- Actual processed record count tracking.
- ETL failure recovery.
- Audit history preservation.
- Controlled access to operational logs.
- Sensitive information protection.

**Security and Data Governance Requirements:**

- Restrict access to audit and ETL logs according to database roles.
- Prevent unauthorized modification and deletion of historical logs.
- Avoid storing credentials and unnecessary personal information in log records.
- Apply appropriate audit and operational log retention policies.
- Maintain reliable timestamps and change attribution.
- Preserve sufficient diagnostic information for operational investigations.
- Validate logging mechanisms during planned database testing.

These requirements describe planned security and operational controls rather than functionality already enforced by the current table definitions.

**Key Documentation Notes:**

- AI represents AUTO_INCREMENT.
- JSON supports flexible structured audit payloads.
- Logical audit references are not physical foreign keys.
- Audit operation names are not enforced by the current schema.
- ETL execution status names are not enforced by the current schema.
- ETL watermarks support incremental processing but require controlled implementation.
- Audit logging and ETL execution are not automatically performed by the physical schema.
- All execution examples and processing metrics are illustrative.
- Actual processing performance must be measured and documented during implementation.

**Design and Data Integrity:**

The System Management Module separates operational monitoring and historical change tracking from business transaction records.

The audit_logs table supports database change traceability, while the etl_job_logs table supports data processing observability.

Independent primary keys maintain unique log record identification.

Flexible audit payloads and diagnostic messages support investigation of different business and system operations.

The current physical schema provides foundational storage structures for auditing and ETL monitoring. Reliable logging behavior requires controlled implementation through database triggers, application logic and data processing workflows.

**Module Dependencies:**

- Master data operations may generate audit events.
- Transaction data operations may generate audit events.
- Inventory operations may generate audit events.
- Analytics summary generation may produce ETL execution records.
- Machine learning output loading may produce ETL execution records.
- Incremental data pipelines may use stored watermarks.
- Database security controls protect historical log records.
- Operational monitoring uses audit and ETL history to identify failures and investigate data integrity issues.

---

## 7. Database Constraint Dictionary

The following constraint definitions are extracted from the verified CommerceIQ schema metadata.

### 7.1 Primary Key Dictionary

| table_name              | constraint_name | primary_key_columns                     | key_column_count | primary_key_type          |
| --- | --- | --- | --- | --- |
| audit_logs              | PRIMARY         | audit_id                                |                1 | Single Column Primary Key |
| brands                  | PRIMARY         | brand_id                                |                1 | Single Column Primary Key |
| categories              | PRIMARY         | category_id                             |                1 | Single Column Primary Key |
| customer_addresses      | PRIMARY         | address_id                              |                1 | Single Column Primary Key |
| customer_rfm_summary    | PRIMARY         | customer_id                             |                1 | Single Column Primary Key |
| customers               | PRIMARY         | customer_id                             |                1 | Single Column Primary Key |
| daily_inventory_summary | PRIMARY         | snapshot_date, warehouse_id, variant_id |                3 | Composite Primary Key     |
| daily_sales_summary     | PRIMARY         | sales_date, variant_id                  |                2 | Composite Primary Key     |
| demand_forecasts        | PRIMARY         | forecast_id                             |                1 | Single Column Primary Key |
| etl_job_logs            | PRIMARY         | job_id                                  |                1 | Single Column Primary Key |
| inventory               | PRIMARY         | warehouse_id, variant_id                |                2 | Composite Primary Key     |
| inventory_movements     | PRIMARY         | movement_id                             |                1 | Single Column Primary Key |
| model_registry          | PRIMARY         | model_id                                |                1 | Single Column Primary Key |
| order_items             | PRIMARY         | order_item_id                           |                1 | Single Column Primary Key |
| orders                  | PRIMARY         | order_id                                |                1 | Single Column Primary Key |
| payments                | PRIMARY         | payment_id                              |                1 | Single Column Primary Key |
| product_variants        | PRIMARY         | variant_id                              |                1 | Single Column Primary Key |
| products                | PRIMARY         | product_id                              |                1 | Single Column Primary Key |
| purchase_order_items    | PRIMARY         | purchase_order_item_id                  |                1 | Single Column Primary Key |
| purchase_orders         | PRIMARY         | purchase_order_id                       |                1 | Single Column Primary Key |
| restock_recommendations | PRIMARY         | recommendation_id                       |                1 | Single Column Primary Key |
| returns                 | PRIMARY         | return_id                               |                1 | Single Column Primary Key |
| shipments               | PRIMARY         | shipment_id                             |                1 | Single Column Primary Key |
| supplier_products       | PRIMARY         | supplier_id, variant_id                 |                2 | Composite Primary Key     |
| suppliers               | PRIMARY         | supplier_id                             |                1 | Single Column Primary Key |
| warehouses              | PRIMARY         | warehouse_id                            |                1 | Single Column Primary Key |

### 7.2 Foreign Key Dictionary

| child_table             | foreign_key_name               | child_columns            | parent_schema | parent_table       | parent_columns           | on_update_rule | on_delete_rule |
| --- | --- | --- | --- | --- | --- | --- | --- |
| customer_addresses      | fk_addresses_customer          | customer_id              | commerceiq    | customers          | customer_id              | NO ACTION      | NO ACTION      |
| customer_rfm_summary    | fk_rfm_customer                | customer_id              | commerceiq    | customers          | customer_id              | NO ACTION      | NO ACTION      |
| daily_inventory_summary | fk_inventory_summary_variant   | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| daily_inventory_summary | fk_inventory_summary_warehouse | warehouse_id             | commerceiq    | warehouses         | warehouse_id             | NO ACTION      | NO ACTION      |
| daily_sales_summary     | fk_sales_summary_variant       | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| demand_forecasts        | fk_forecasts_model             | model_id                 | commerceiq    | model_registry     | model_id                 | NO ACTION      | NO ACTION      |
| demand_forecasts        | fk_forecasts_variant           | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| inventory               | fk_inventory_variant           | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| inventory               | fk_inventory_warehouse         | warehouse_id             | commerceiq    | warehouses         | warehouse_id             | NO ACTION      | NO ACTION      |
| inventory_movements     | fk_movements_inventory         | warehouse_id, variant_id | commerceiq    | inventory          | warehouse_id, variant_id | NO ACTION      | NO ACTION      |
| order_items             | fk_order_items_order           | order_id                 | commerceiq    | orders             | order_id                 | NO ACTION      | NO ACTION      |
| order_items             | fk_order_items_variant         | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| order_items             | fk_order_items_warehouse       | warehouse_id             | commerceiq    | warehouses         | warehouse_id             | NO ACTION      | NO ACTION      |
| orders                  | fk_orders_customer             | customer_id              | commerceiq    | customers          | customer_id              | NO ACTION      | NO ACTION      |
| orders                  | fk_orders_customer_address     | customer_id, address_id  | commerceiq    | customer_addresses | customer_id, address_id  | NO ACTION      | NO ACTION      |
| payments                | fk_payments_order              | order_id                 | commerceiq    | orders             | order_id                 | NO ACTION      | NO ACTION      |
| product_variants        | fk_variants_product            | product_id               | commerceiq    | products           | product_id               | NO ACTION      | NO ACTION      |
| products                | fk_products_brand              | brand_id                 | commerceiq    | brands             | brand_id                 | NO ACTION      | NO ACTION      |
| products                | fk_products_category           | category_id              | commerceiq    | categories         | category_id              | NO ACTION      | NO ACTION      |
| purchase_order_items    | fk_po_items_purchase_order     | purchase_order_id        | commerceiq    | purchase_orders    | purchase_order_id        | NO ACTION      | NO ACTION      |
| purchase_order_items    | fk_po_items_variant            | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |
| purchase_orders         | fk_purchase_orders_supplier    | supplier_id              | commerceiq    | suppliers          | supplier_id              | NO ACTION      | NO ACTION      |
| purchase_orders         | fk_purchase_orders_warehouse   | warehouse_id             | commerceiq    | warehouses         | warehouse_id             | NO ACTION      | NO ACTION      |
| restock_recommendations | fk_restock_inventory           | warehouse_id, variant_id | commerceiq    | inventory          | warehouse_id, variant_id | NO ACTION      | NO ACTION      |
| restock_recommendations | fk_restock_model               | model_id                 | commerceiq    | model_registry     | model_id                 | NO ACTION      | NO ACTION      |
| returns                 | fk_returns_order_item          | order_item_id            | commerceiq    | order_items        | order_item_id            | NO ACTION      | NO ACTION      |
| shipments               | fk_shipments_order             | order_id                 | commerceiq    | orders             | order_id                 | NO ACTION      | NO ACTION      |
| shipments               | fk_shipments_warehouse         | warehouse_id             | commerceiq    | warehouses         | warehouse_id             | NO ACTION      | NO ACTION      |
| supplier_products       | fk_supplier_products_supplier  | supplier_id              | commerceiq    | suppliers          | supplier_id              | NO ACTION      | NO ACTION      |
| supplier_products       | fk_supplier_products_variant   | variant_id               | commerceiq    | product_variants   | variant_id               | NO ACTION      | NO ACTION      |

### 7.3 UNIQUE Constraint Dictionary

| table_name         | constraint_name             | unique_columns                                    | key_column_count |
| --- | --- | --- | --- |
| brands             | brand_name                  | brand_name                                        |                1 |
| categories         | category_name               | category_name                                     |                1 |
| customer_addresses | uq_address_customer         | customer_id, address_id                           |                2 |
| customers          | email                       | email                                             |                1 |
| demand_forecasts   | uq_forecast_prediction      | model_id, variant_id, forecast_date, generated_at |                4 |
| model_registry     | uq_model_version            | model_name, model_version                         |                2 |
| orders             | request_id                  | request_id                                        |                1 |
| payments           | transaction_reference       | transaction_reference                             |                1 |
| product_variants   | sku                         | sku                                               |                1 |
| shipments          | tracking_number             | tracking_number                                   |                1 |
| shipments          | uq_shipment_order_warehouse | order_id, warehouse_id                            |                2 |

### 7.4 CHECK Constraint Dictionary

| table_name              | constraint_name               | validation_rule                             | is_enforced |
| --- | --- | --- | --- |
| demand_forecasts        | chk_demand_forecasts_1        | (`predicted_demand` >= 0)                   | YES         |
| etl_job_logs            | chk_etl_job_logs_1            | (`rows_processed` >= 0)                     | YES         |
| inventory               | chk_inventory_1               | (`on_hand` >= 0)                            | YES         |
| inventory               | chk_inventory_2               | (`reserved` >= 0)                           | YES         |
| inventory               | chk_inventory_3               | (`safety_stock` >= 0)                       | YES         |
| inventory               | chk_inventory_4               | (`reserved` <= `on_hand`)                   | YES         |
| order_items             | chk_order_items_1             | (`quantity` > 0)                            | YES         |
| order_items             | chk_order_items_2             | (`unit_price` >= 0)                         | YES         |
| order_items             | chk_order_items_3             | (`discount_amount` >= 0)                    | YES         |
| orders                  | chk_orders_1                  | (`total_amount` >= 0)                       | YES         |
| payments                | chk_payments_1                | (`amount` >= 0)                             | YES         |
| product_variants        | chk_product_variants_1        | (`cost_price` >= 0)                         | YES         |
| product_variants        | chk_product_variants_2        | (`selling_price` >= 0)                      | YES         |
| purchase_order_items    | chk_purchase_order_items_1    | (`ordered_quantity` > 0)                    | YES         |
| purchase_order_items    | chk_purchase_order_items_2    | (`received_quantity` >= 0)                  | YES         |
| purchase_order_items    | chk_purchase_order_items_3    | (`received_quantity` <= `ordered_quantity`) | YES         |
| purchase_order_items    | chk_purchase_order_items_4    | (`unit_cost` >= 0)                          | YES         |
| purchase_orders         | chk_purchase_orders_1         | (`total_amount` >= 0)                       | YES         |
| restock_recommendations | chk_restock_recommendations_1 | (`recommended_quantity` >= 0)               | YES         |
| restock_recommendations | chk_restock_recommendations_2 | (`safety_stock` >= 0)                       | YES         |
| returns                 | chk_returns_1                 | (`quantity` > 0)                            | YES         |
| returns                 | chk_returns_2                 | (`refund_amount` >= 0)                      | YES         |
| shipments               | chk_shipments_1               | (`delivery_date` >= `shipment_date`)        | YES         |
| supplier_products       | chk_supplier_products_1       | (`supply_price` >= 0)                       | YES         |
| supplier_products       | chk_supplier_products_2       | (`lead_time_days` >= 0)                     | YES         |
| supplier_products       | chk_supplier_products_3       | (`minimum_order_quantity` > 0)              | YES         |

## 8. Database Index Dictionary

| table_name              | index_name                     | indexed_columns                                   | uniqueness | index_type | is_visible |
| --- | --- | --- | --- | --- | --- |
| audit_logs              | PRIMARY                        | audit_id                                          | UNIQUE     | BTREE      | YES        |
| brands                  | brand_name                     | brand_name                                        | UNIQUE     | BTREE      | YES        |
| brands                  | PRIMARY                        | brand_id                                          | UNIQUE     | BTREE      | YES        |
| categories              | category_name                  | category_name                                     | UNIQUE     | BTREE      | YES        |
| categories              | PRIMARY                        | category_id                                       | UNIQUE     | BTREE      | YES        |
| customer_addresses      | PRIMARY                        | address_id                                        | UNIQUE     | BTREE      | YES        |
| customer_addresses      | uq_address_customer            | customer_id, address_id                           | UNIQUE     | BTREE      | YES        |
| customer_rfm_summary    | PRIMARY                        | customer_id                                       | UNIQUE     | BTREE      | YES        |
| customers               | email                          | email                                             | UNIQUE     | BTREE      | YES        |
| customers               | PRIMARY                        | customer_id                                       | UNIQUE     | BTREE      | YES        |
| daily_inventory_summary | fk_inventory_summary_variant   | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| daily_inventory_summary | fk_inventory_summary_warehouse | warehouse_id                                      | NON-UNIQUE | BTREE      | YES        |
| daily_inventory_summary | PRIMARY                        | snapshot_date, warehouse_id, variant_id           | UNIQUE     | BTREE      | YES        |
| daily_sales_summary     | fk_sales_summary_variant       | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| daily_sales_summary     | PRIMARY                        | sales_date, variant_id                            | UNIQUE     | BTREE      | YES        |
| demand_forecasts        | fk_forecasts_variant           | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| demand_forecasts        | PRIMARY                        | forecast_id                                       | UNIQUE     | BTREE      | YES        |
| demand_forecasts        | uq_forecast_prediction         | model_id, variant_id, forecast_date, generated_at | UNIQUE     | BTREE      | YES        |
| etl_job_logs            | PRIMARY                        | job_id                                            | UNIQUE     | BTREE      | YES        |
| inventory               | fk_inventory_variant           | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| inventory               | PRIMARY                        | warehouse_id, variant_id                          | UNIQUE     | BTREE      | YES        |
| inventory_movements     | fk_movements_inventory         | warehouse_id, variant_id                          | NON-UNIQUE | BTREE      | YES        |
| inventory_movements     | PRIMARY                        | movement_id                                       | UNIQUE     | BTREE      | YES        |
| model_registry          | PRIMARY                        | model_id                                          | UNIQUE     | BTREE      | YES        |
| model_registry          | uq_model_version               | model_name, model_version                         | UNIQUE     | BTREE      | YES        |
| order_items             | fk_order_items_order           | order_id                                          | NON-UNIQUE | BTREE      | YES        |
| order_items             | fk_order_items_variant         | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| order_items             | fk_order_items_warehouse       | warehouse_id                                      | NON-UNIQUE | BTREE      | YES        |
| order_items             | PRIMARY                        | order_item_id                                     | UNIQUE     | BTREE      | YES        |
| orders                  | fk_orders_customer_address     | customer_id, address_id                           | NON-UNIQUE | BTREE      | YES        |
| orders                  | PRIMARY                        | order_id                                          | UNIQUE     | BTREE      | YES        |
| orders                  | request_id                     | request_id                                        | UNIQUE     | BTREE      | YES        |
| payments                | fk_payments_order              | order_id                                          | NON-UNIQUE | BTREE      | YES        |
| payments                | PRIMARY                        | payment_id                                        | UNIQUE     | BTREE      | YES        |
| payments                | transaction_reference          | transaction_reference                             | UNIQUE     | BTREE      | YES        |
| product_variants        | fk_variants_product            | product_id                                        | NON-UNIQUE | BTREE      | YES        |
| product_variants        | PRIMARY                        | variant_id                                        | UNIQUE     | BTREE      | YES        |
| product_variants        | sku                            | sku                                               | UNIQUE     | BTREE      | YES        |
| products                | fk_products_brand              | brand_id                                          | NON-UNIQUE | BTREE      | YES        |
| products                | fk_products_category           | category_id                                       | NON-UNIQUE | BTREE      | YES        |
| products                | PRIMARY                        | product_id                                        | UNIQUE     | BTREE      | YES        |
| purchase_order_items    | fk_po_items_purchase_order     | purchase_order_id                                 | NON-UNIQUE | BTREE      | YES        |
| purchase_order_items    | fk_po_items_variant            | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| purchase_order_items    | PRIMARY                        | purchase_order_item_id                            | UNIQUE     | BTREE      | YES        |
| purchase_orders         | fk_purchase_orders_supplier    | supplier_id                                       | NON-UNIQUE | BTREE      | YES        |
| purchase_orders         | fk_purchase_orders_warehouse   | warehouse_id                                      | NON-UNIQUE | BTREE      | YES        |
| purchase_orders         | PRIMARY                        | purchase_order_id                                 | UNIQUE     | BTREE      | YES        |
| restock_recommendations | fk_restock_inventory           | warehouse_id, variant_id                          | NON-UNIQUE | BTREE      | YES        |
| restock_recommendations | fk_restock_model               | model_id                                          | NON-UNIQUE | BTREE      | YES        |
| restock_recommendations | PRIMARY                        | recommendation_id                                 | UNIQUE     | BTREE      | YES        |
| returns                 | fk_returns_order_item          | order_item_id                                     | NON-UNIQUE | BTREE      | YES        |
| returns                 | PRIMARY                        | return_id                                         | UNIQUE     | BTREE      | YES        |
| shipments               | fk_shipments_warehouse         | warehouse_id                                      | NON-UNIQUE | BTREE      | YES        |
| shipments               | PRIMARY                        | shipment_id                                       | UNIQUE     | BTREE      | YES        |
| shipments               | tracking_number                | tracking_number                                   | UNIQUE     | BTREE      | YES        |
| shipments               | uq_shipment_order_warehouse    | order_id, warehouse_id                            | UNIQUE     | BTREE      | YES        |
| supplier_products       | fk_supplier_products_variant   | variant_id                                        | NON-UNIQUE | BTREE      | YES        |
| supplier_products       | PRIMARY                        | supplier_id, variant_id                           | UNIQUE     | BTREE      | YES        |
| suppliers               | PRIMARY                        | supplier_id                                       | UNIQUE     | BTREE      | YES        |
| warehouses              | PRIMARY                        | warehouse_id                                      | UNIQUE     | BTREE      | YES        |
