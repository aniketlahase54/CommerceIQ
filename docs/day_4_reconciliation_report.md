# CommerceIQ | Financial and inventory reconciliation

All 15 rules passed on the full synthetic dataset. MySQL reported zero issues for every rule at 2026-12-19 16:26:13 (server time).

## Cash movements

| Successful transactions | Amount (INR) |
|---|---:|
| Payments | 7,812,420,634.34 |
| Refunds | 163,971,184.95 |
| Net cash | 7,648,449,449.39 |

Refunds accounted for 2.0989% of the amount collected. Net cash equals successful payments less successful refunds. This measure excludes failed transactions and does not measure profit or recognized revenue.

## Reconciliation results

| Rule | Issues | Result |
|---|---:|---|
| 01 Order lines vs total | 0 | PASS |
| 02 Captured amount and count | 0 | PASS |
| 03 Failed payment status | 0 | PASS |
| 04 Completed returns vs refunds | 0 | PASS |
| 05 Returned quantity and value | 0 | PASS |
| 06 Purchase totals and receipt | 0 | PASS |
| 07 Opening and last movement | 0 | PASS |
| 08 On hand vs ledger | 0 | PASS |
| 09 Reserved vs ledger | 0 | PASS |
| 10 Reserved vs confirmed orders | 0 | PASS |
| 11 Dispatch vs shipped units | 0 | PASS |
| 12 PO receipts vs ledger | 0 | PASS |
| 13 Resellable returns vs ledger | 0 | PASS |
| 14 Missing stock pair on sale | 0 | PASS |
| 15 Missing stock pair on purchase | 0 | PASS |

## Method and scope

The source is the project owner's MySQL 8.0.45 output from `tests/quality/12_business_reconciliation.sql` on `commerceiq` after ETL job 5 (5,500,660 core rows). The script reconciles sales at order level, procurement at purchase order level and stock by warehouse and SKU. It aggregates line items, payments and returns independently before joining them. That avoids multiplying a payment by the number of order lines.

The rules assume the full synthetic generator's status and payment model. Passing balances do not establish a one-to-one match for every individual ledger event. The earlier 47 quality checks are documented separately.

| Single-run measurement | Value |
|---|---:|
| MySQL elapsed | 429.3137 seconds |
| PowerShell elapsed including login and client overhead | 433.34 seconds |
| Client exit code | 0 |
