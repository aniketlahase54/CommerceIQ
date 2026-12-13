# CommerceIQ — Naming Conventions

## Database Naming Standards

| Object                 | Convention            | Example                   |
| ---------------------- | --------------------- | ------------------------- |
| Database               | lowercase             | commerceiq                |
| Table                  | plural snake_case     | order_items               |
| Column                 | snake_case            | order_date                |
| Primary Key            | entity_id             | order_id                  |
| Foreign Key            | referenced identifier | customer_id               |
| Foreign Key Constraint | fk_table_reference    | fk_orders_customer        |
| Unique Constraint      | uq_table_columns      | uq_customers_email        |
| Check Constraint       | chk_table_rule        | chk_inventory_quantity    |
| Index                  | idx_table_columns     | idx_orders_customer_date  |
| Stored Procedure       | sp_action             | sp_place_order            |
| Function               | fn_action             | fn_reorder_point          |
| Trigger                | trg_table_event       | trg_products_after_update |
| View                   | vw_description        | vw_monthly_sales          |
| Event                  | evt_action            | evt_refresh_daily_sales   |

## SQL Coding Standards

- Use uppercase SQL keywords.
- Use lowercase snake_case identifiers.
- Maintain consistent indentation.
- Use meaningful column and table names.
- Avoid hardcoded credentials.
- Use numeric prefixes for dependency-sensitive SQL scripts.
- Use explicit column names in production queries.
- Document complex business logic.
- Use DECIMAL for monetary values.
- Use InnoDB for transactional tables.

## Repository Standards

- Separate database, backend, frontend and machine learning code.
- Maintain reusable data generation scripts.
- Do not commit generated million-row datasets.
- Store actual benchmark results.
- Maintain meaningful Git commit messages.
- Keep database credentials in environment variables.
