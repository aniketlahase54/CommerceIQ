-- CommerceIQ Day 4 | Task 5 | MySQL 8.0.45 | dedicated client session
-- Read only. Storage is approximate InnoDB allocation, in MiB (1,048,576 bytes).
-- DATA_LENGTH includes clustered data. INDEX_LENGTH covers secondary indexes.
-- Excludes logs, backup files, CSVs and free space. No estimated row counts used.
USE commerceiq;
SET SESSION information_schema_stats_expiry = 0;
SELECT NOW() AS measured_at, VERSION() AS mysql_version,
       ROUND(@@GLOBAL.innodb_buffer_pool_size / 1048576,2) AS buffer_pool_mib;

-- 1. Keep working copies separate from the main database.
SELECT table_schema AS schema_name, COUNT(*) AS base_tables,
       COUNT(data_length + index_length) AS measured_tables,
       ROUND(SUM(data_length)/1048576,3) AS data_mib,
       ROUND(SUM(index_length)/1048576,3) AS secondary_mib,
       ROUND(SUM(data_length + index_length)/1048576,3) AS total_mib,
       ROUND(100*SUM(index_length)/NULLIF(SUM(data_length+index_length),0),2) AS secondary_pct
FROM information_schema.tables
WHERE table_type='BASE TABLE' AND table_schema IN
 ('commerceiq','commerceiq_staging','commerceiq_staging_1m','commerceiq_staging_full',
  'commerceiq_restore_100k','commerceiq_restore_1m','commerceiq_benchmark')
GROUP BY table_schema ORDER BY total_mib DESC;

-- 2. Compare the same 18 core tables in the two verified restore copies and live schema.
-- Counts in the snapshot labels come from prior validations, not a new COUNT(*).
SELECT table_schema AS snapshot_schema, COUNT(*) AS core_tables,
       COUNT(data_length+index_length) AS measured_tables,
       ROUND(SUM(data_length)/1048576,3) AS data_mib,
       ROUND(SUM(index_length)/1048576,3) AS secondary_mib,
       ROUND(SUM(data_length+index_length)/1048576,3) AS core_mib
FROM information_schema.tables
WHERE table_schema IN ('commerceiq_restore_100k','commerceiq_restore_1m','commerceiq')
AND table_type='BASE TABLE' AND table_name IN
 ('customers','customer_addresses','categories','brands','products','product_variants',
 'suppliers','warehouses','supplier_products','orders','order_items','payments','shipments',
 'returns','inventory','inventory_movements','purchase_orders','purchase_order_items')
GROUP BY table_schema ORDER BY core_mib;

-- 3. One row per table. Composite indexes count once, including the primary index.
WITH sizes AS (
 SELECT table_name, data_length, index_length, data_length + index_length AS bytes_allocated
 FROM information_schema.tables WHERE table_schema='commerceiq' AND table_type='BASE TABLE'
), ix AS (
 SELECT table_name, COUNT(DISTINCT index_name) AS index_count
 FROM information_schema.statistics WHERE table_schema='commerceiq' GROUP BY table_name
)
SELECT s.table_name, COALESCE(i.index_count,0) AS indexes_incl_pk,
       ROUND(s.data_length/1048576,3) AS data_mib,
       ROUND(s.index_length/1048576,3) AS secondary_mib,
       ROUND(s.bytes_allocated/1048576,3) AS total_mib,
       ROUND(100*s.bytes_allocated/NULLIF(SUM(s.bytes_allocated) OVER (),0),2) AS share_pct
FROM sizes s LEFT JOIN ix i ON s.table_name=i.table_name
ORDER BY s.bytes_allocated DESC,s.table_name;

-- 4. Job timestamps use whole seconds. Their interval can exclude commit time.
SELECT job_id,job_name,rows_processed,status,started_at,completed_at,
       TIMESTAMPDIFF(SECOND,started_at,completed_at) AS logged_seconds
FROM commerceiq.etl_job_logs
WHERE job_name IN ('day04_core_refresh_1m','day04_core_refresh_full')
ORDER BY job_id;
