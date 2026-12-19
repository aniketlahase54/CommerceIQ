# CommerceIQ | Day 4 data quality report

**47 of 47 rules passed.** No rule flagged a row or duplicate group in the full synthetic snapshot. The separate financial and inventory reconciliation is pending.

| Measure | Recorded result |
|---|---|
| Database | commerceiq, MySQL 8.0.45 |
| Core snapshot | 5,500,660 rows in 18 tables, ETL job 5 |
| Script | `tests/quality/11_core_data_quality.sql` |
| MySQL timestamp | 2026-12-19 16:08:28 |
| SQL elapsed | 30.5070 seconds |
| PowerShell elapsed | 33.69 seconds including login and client overhead |
| Exit code | 0 |
| Source | Local MySQL and PowerShell output supplied by the project owner |

## Coverage

The checks cover 22 parent relationships, 10 duplicate rules and 15 business rules. Business rules reflect the 2024–2025 synthetic profile. The order total uses quantity times unit price less the line discount. Stock availability requires nonnegative balances and reserved units no greater than on-hand units.

## Rule results

| Rule | Issues | Result |
|---|---:|---|
| Customer identity | 0 | PASS |
| Default address per customer | 0 | PASS |
| Duplicate brands brand_name | 0 | PASS |
| Duplicate categories category_name | 0 | PASS |
| Duplicate customers email | 0 | PASS |
| Duplicate inventory warehouse_id, variant_id | 0 | PASS |
| Duplicate orders request_id | 0 | PASS |
| Duplicate payments transaction_reference | 0 | PASS |
| Duplicate product_variants sku | 0 | PASS |
| Duplicate shipments order_id, warehouse_id | 0 | PASS |
| Duplicate shipments tracking_number | 0 | PASS |
| Duplicate supplier_products supplier_id, variant_id | 0 | PASS |
| FK customer_addresses to customers | 0 | PASS |
| FK inventory to product_variants | 0 | PASS |
| FK inventory to warehouses | 0 | PASS |
| FK inventory_movements to inventory | 0 | PASS |
| FK order_items to orders | 0 | PASS |
| FK order_items to product_variants | 0 | PASS |
| FK order_items to warehouses | 0 | PASS |
| FK orders to customer_addresses | 0 | PASS |
| FK orders to customers | 0 | PASS |
| FK payments to orders | 0 | PASS |
| FK product_variants to products | 0 | PASS |
| FK products to brands | 0 | PASS |
| FK products to categories | 0 | PASS |
| FK purchase_order_items to product_variants | 0 | PASS |
| FK purchase_order_items to purchase_orders | 0 | PASS |
| FK purchase_orders to suppliers | 0 | PASS |
| FK purchase_orders to warehouses | 0 | PASS |
| FK returns to order_items | 0 | PASS |
| FK shipments to orders | 0 | PASS |
| FK shipments to warehouses | 0 | PASS |
| FK supplier_products to product_variants | 0 | PASS |
| FK supplier_products to suppliers | 0 | PASS |
| Line price and discount | 0 | PASS |
| Missing outbound shipment | 0 | PASS |
| Movement date and signs | 0 | PASS |
| Order date and status | 0 | PASS |
| Order net amount | 0 | PASS |
| Payment values and dates | 0 | PASS |
| Purchase dates | 0 | PASS |
| Purchase item | 0 | PASS |
| Return date and amount | 0 | PASS |
| SKU prices | 0 | PASS |
| Shipment timeline | 0 | PASS |
| Stock availability | 0 | PASS |
| Supplier terms | 0 | PASS |

## Interpretation

Duplicate rules count groups. Other rules count affected rows. Rules can overlap. Zero issues applies to the checks listed above. Cash settlement and inventory movement balances require separate reconciliation. These timings describe one run.
