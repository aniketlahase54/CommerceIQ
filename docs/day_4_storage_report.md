# CommerceIQ | Day 4 storage report

MySQL 8.0.45 · 19 December 2026, 16:35:17 server time · 128 MiB InnoDB buffer pool

The main schema allocated an estimated **834.422 MiB** across 26 tables. Clustered data accounted for 448.016 MiB and secondary indexes for 386.406 MiB (46.31%). The 18 core tables used 834.172 MiB. The other eight tables accounted for the remaining 0.250 MiB.

## Where the space went

- Inventory movements and order lines together accounted for 514.953 MiB (61.71% of the schema, calculated from the displayed sizes).
- Order lines had the largest secondary index allocation at 133.063 MiB. In the Day 8 benchmarks, compare execution plans and write costs before changing indexes.
- The metadata listed 60 indexes across 26 tables, including 26 primary indexes. Each composite index counts once.

## Same 18 tables at each scale

| Schema | Core tables | Measured | Data MiB | Secondary MiB | Total MiB |
|---|---:|---:|---:|---:|---:|
| commerceiq_restore_100k | 18 | 18 | 10.578 | 6.938 | 17.516 |
| commerceiq_restore_1m | 18 | 18 | 85.047 | 65.063 | 150.109 |
| commerceiq | 18 | 18 | 447.891 | 386.281 | 834.172 |

The core allocation increased about 5.56 times between 1,000,000 and 5,500,660 rows. The smaller snapshots were restored from dumps. Their page layouts may differ from those of the refreshed database. These snapshots support a descriptive comparison.

## All measured schemas

| Schema | Tables | Measured | Data MiB | Secondary MiB | Total MiB | Secondary % |
|---|---:|---:|---:|---:|---:|---:|
| commerceiq | 26 | 26 | 448.016 | 386.406 | 834.422 | 46.31 |
| commerceiq_staging_full | 18 | 18 | 441.859 | 334.969 | 776.828 | 43.12 |
| commerceiq_restore_1m | 26 | 26 | 85.172 | 65.188 | 150.359 | 43.35 |
| commerceiq_staging_1m | 18 | 18 | 85.078 | 65.094 | 150.172 | 43.35 |
| commerceiq_restore_100k | 26 | 26 | 10.703 | 7.063 | 17.766 | 39.75 |
| commerceiq_staging | 18 | 18 | 10.578 | 6.938 | 17.516 | 39.61 |
| commerceiq_benchmark | 1 | 1 | 0.172 | 0.125 | 0.297 | 42.11 |

Combined allocation was approximately 1,947.360 MiB (1.902 GiB), including staging, benchmark and restore copies. The final drive check showed 38.05 GiB free on C and 156.05 GiB free on D.

## Main schema by table

| Table | Indexes incl. PK | Data MiB | Secondary MiB | Total MiB | Share % |
|---|---:|---:|---:|---:|---:|
| inventory_movements | 2 | 173.750 | 109.500 | 283.250 | 33.95 |
| order_items | 4 | 98.641 | 133.063 | 231.703 | 27.77 |
| shipments | 4 | 44.578 | 39.250 | 83.828 | 10.05 |
| orders | 3 | 40.578 | 43.047 | 83.625 | 10.02 |
| payments | 3 | 43.578 | 28.875 | 72.453 | 8.68 |
| customer_addresses | 2 | 14.516 | 6.484 | 21.000 | 2.52 |
| customers | 2 | 7.516 | 7.547 | 15.063 | 1.81 |
| purchase_order_items | 3 | 6.516 | 7.953 | 14.469 | 1.73 |
| inventory | 2 | 6.516 | 3.516 | 10.031 | 1.20 |
| returns | 2 | 5.516 | 1.516 | 7.031 | 0.84 |
| purchase_orders | 3 | 1.516 | 3.031 | 4.547 | 0.54 |
| supplier_products | 2 | 1.516 | 1.516 | 3.031 | 0.36 |
| product_variants | 3 | 1.516 | 0.672 | 2.188 | 0.26 |
| products | 3 | 1.516 | 0.281 | 1.797 | 0.22 |
| suppliers | 1 | 0.078 | 0.000 | 0.078 | 0.01 |
| daily_inventory_summary | 3 | 0.016 | 0.031 | 0.047 | 0.01 |
| demand_forecasts | 3 | 0.016 | 0.031 | 0.047 | 0.01 |
| restock_recommendations | 3 | 0.016 | 0.031 | 0.047 | 0.01 |
| brands | 2 | 0.016 | 0.016 | 0.031 | 0.00 |
| categories | 2 | 0.016 | 0.016 | 0.031 | 0.00 |
| daily_sales_summary | 2 | 0.016 | 0.016 | 0.031 | 0.00 |
| model_registry | 2 | 0.016 | 0.016 | 0.031 | 0.00 |
| audit_logs | 1 | 0.016 | 0.000 | 0.016 | 0.00 |
| customer_rfm_summary | 1 | 0.016 | 0.000 | 0.016 | 0.00 |
| etl_job_logs | 1 | 0.016 | 0.000 | 0.016 | 0.00 |
| warehouses | 1 | 0.016 | 0.000 | 0.016 | 0.00 |

## Measurement notes

Measured using `tests/quality/13_storage_metrics.sql`. The client completed in 3.46 seconds with exit code 0. InnoDB reports approximate allocation through DATA_LENGTH and INDEX_LENGTH. DATA_LENGTH includes the clustered index. Secondary indexes are counted separately. Values exclude free space, logs, CSVs and SQL dumps. Displayed figures are rounded independently. Disk free-space changes also reflect other processes.
