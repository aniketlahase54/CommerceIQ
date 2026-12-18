# CommerceIQ | B01 ingestion benchmark

**Decision.** Use server-side `LOAD DATA INFILE` for compatible customer CSV imports. In this 2,000-row test, its median time was 41.124 ms, 41.96% less than the 500-row batch method. Use batch inserts when the application supplies rows directly.

## Results

Each trial loaded 2,000 rows into an empty benchmark table. All nine final row counts passed.

| Method | Trial 1 (ms) | Trial 2 (ms) | Trial 3 (ms) | Median (ms) | Median rows/s | Speedup vs individual |
|---|---:|---:|---:|---:|---:|---:|
| Individual INSERT | 1207.005 | 1189.797 | 1164.245 | 1189.797 | 1,680.96 | 1.00× |
| Batch INSERT | 70.855 | 64.964 | 70.996 | 70.855 | 28,226.66 | 16.79× |
| LOAD DATA INFILE | 56.993 | 38.108 | 41.124 | 41.124 | 48,633.40 | 28.93× |

All three bulk trials finished faster than the fastest batch trial (56.993 ms at worst versus 64.964 ms at best). Bulk timings varied across runs. Three observations per method give a preliminary comparison.

## Method and reproducibility

- Source: operator-reported MySQL Workbench results for the same 2,000 synthetic customers per trial. Scripts are under `benchmarks/queries/` (B01_02 through B01_04).
- Target: `commerceiq_benchmark.ingestion_customers`, created with LIKE from `commerceiq.customers`. The generated scripts reset only this dedicated table before each timed trial.
- Environment: MySQL 8.0.45, InnoDB, 128 MiB buffer pool, innodb_flush_log_at_trx_commit=1, sync_binlog=1, FK and unique checks enabled.
- Per trial: 2,000 single-row statements, four 500-row statements, or one server-side file load. Each used one explicit transaction. Timing ran from before START TRANSACTION through COMMIT. Reset and verification counts were outside the timer.
- Throughput = 2,000,000 / elapsed milliseconds. Speedup = baseline median time / comparison median time. Bulk reduced elapsed time by 96.54% versus individual inserts.

## Limits

The timer includes Workbench statement dispatch and server processing. The INSERT scripts also decode hex strings, while the bulk method reads CSV on the server. Results describe these specific workflows. Cache state, hardware specifications, physical writes, and per-statement rows examined were not recorded. PASS checks final row count only. This test does not measure the full 100,000-row staging pipeline or predict performance at 5.5 million rows.
