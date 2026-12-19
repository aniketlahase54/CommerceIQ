# CommerceIQ | Day 4 — Scale and data quality

19 December 2026 · MySQL 8.0.45 · InnoDB · Synthetic data for 2024–2025

The local database reached **5,500,660 core rows** across 18 tables. The full refresh committed as ETL job 5. All 47 quality checks and 15 reconciliation checks passed.

## Progression and run times

| Milestone | Core rows | Staging load (s) | Core refresh (s) |
|---|---:|---:|---:|
| Validation | 100,000 | — | — |
| Intermediate | 1,000,000 | 15.8745 | 30.2342 |
| Full | 5,500,660 | 291.5079 | 624.9462 |

The full generator produced 280,660 master rows and 5,220,000 historical rows in 18 CSVs (325.26 MiB). Master and historical generation took 4.55 and 25.97 seconds respectively. Both larger staging loads reported zero import conditions. The 100K and 1M backups were restored to separate schemas and checked before refreshing the main tables.

Staging throughput fell from about 62,994 to 18,870 rows per second. These are individual runs including validation overhead. Establish the cause through repeated trials and I/O measurements before tuning.

## ETL history

| ID | Job | Rows | Status | Start | Completion | Logged s |
|---|---:|---:|---:|---:|---:|---:|
| 4 | day04_core_refresh_1m | 1000000 | SUCCESS | 2026-12-19 15:11:08 | 2026-12-19 15:11:38 | 30 |
| 5 | day04_core_refresh_full | 5500660 | SUCCESS | 2026-12-19 15:51:44 | 2026-12-19 16:02:07 | 623 |

The ETL log stores whole-second timestamps before commit. Refresh timings above include commit and reporting overhead. The two jobs describe successive snapshots. Adding their processed counts would overstate the current row count.

## Quality and reconciliation

| Check | Result | MySQL seconds |
|---|---|---:|
| [Data quality](day_4_data_quality_report.md) | 47 passed, 0 flagged | 30.5070 |
| [Business reconciliation](day_4_reconciliation_report.md) | 15 passed, 0 flagged | 429.3137 |

Successful payments of INR 7,812,420,634.34 less refunds of INR 163,971,184.95 yielded INR 7,648,449,449.39 in simulated net cash. Day 5 revenue analysis should define recognition and refund dates separately.

## Storage and next work

The [storage report](day_4_storage_report.md) covers all 26 main tables and the separate copies. The main schema allocated 834.422 MiB, including 386.406 MiB in secondary indexes.

The 100K and 1M scripts are snapshot-specific. Do not replay refresh scripts on the full database. Day 5 starts with sales analytics and monthly revenue trends.
