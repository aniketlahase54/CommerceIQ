-- CommerceIQ | Day 3 | MySQL 8.0 | Validation profile
-- Run in the transfer session before COMMIT or against the loaded database.
-- Read-only. Requires the separate 18-table row count check to pass first.
-- A zero count means no violations of that rule in the records checked.
USE commerceiq;

WITH replay AS (
    SELECT warehouse_id, variant_id,
           SUM(quantity_change) OVER ledger AS stock_balance,
           SUM(reserved_change) OVER ledger AS reserved_balance
    FROM inventory_movements
    WINDOW ledger AS (
        PARTITION BY warehouse_id, variant_id
        ORDER BY movement_date, movement_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )
),
closing_balances AS (
    SELECT warehouse_id, variant_id,
           SUM(quantity_change) AS stock_total,
           SUM(reserved_change) AS reserved_total
    FROM inventory_movements
    GROUP BY warehouse_id, variant_id
),
stock_check AS (
    SELECT i.on_hand, i.reserved, b.stock_total, b.reserved_total
    FROM inventory i
    LEFT JOIN closing_balances b
      ON b.warehouse_id = i.warehouse_id AND b.variant_id = i.variant_id
),
-- Aggregate each source separately to avoid multiplying one-to-many rows.
line_totals AS (
    SELECT order_id, SUM(quantity * unit_price - discount_amount) AS net_amount
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT order_id,
           SUM(CASE WHEN payment_type = 'PAYMENT' THEN amount ELSE 0 END) AS captured,
           SUM(CASE WHEN payment_type = 'REFUND' THEN amount ELSE 0 END) AS refunded
    FROM payments
    WHERE status = 'SUCCESS'
    GROUP BY order_id
),
return_totals AS (
    SELECT i.order_id, SUM(r.refund_amount) AS due_refund
    FROM `returns` r
    JOIN order_items i ON i.order_item_id = r.order_item_id
    WHERE r.status = 'COMPLETED'
    GROUP BY i.order_id
),
order_check AS (
    SELECT o.total_amount, l.net_amount,
           -- In this synthetic profile SHIPPED orders are unpaid COD.
           CASE WHEN o.status IN ('DELIVERED', 'CONFIRMED')
                THEN o.total_amount ELSE 0 END AS due_payment,
           COALESCE(p.captured, 0) AS captured,
           COALESCE(p.refunded, 0) AS refunded,
           COALESCE(r.due_refund, 0) AS due_refund
    FROM orders o
    LEFT JOIN line_totals l ON l.order_id = o.order_id
    LEFT JOIN payment_totals p ON p.order_id = o.order_id
    LEFT JOIN return_totals r ON r.order_id = o.order_id
),
purchase_totals AS (
    SELECT purchase_order_id, SUM(ordered_quantity * unit_cost) AS line_total
    FROM purchase_order_items
    GROUP BY purchase_order_id
),
results AS (
    SELECT '01. Closing stock matches ledger' AS validation_check, COUNT(*) AS invalid_records
    FROM stock_check WHERE stock_total IS NULL OR stock_total <> on_hand
    UNION ALL
    SELECT '02. Reserved stock matches ledger', COUNT(*)
    FROM stock_check WHERE reserved_total IS NULL OR reserved_total <> reserved
    UNION ALL
    SELECT '03. Historical negative stock', COUNT(*)
    FROM replay WHERE stock_balance < 0
    UNION ALL
    SELECT '04. Historical negative reservations', COUNT(*)
    FROM replay WHERE reserved_balance < 0
    UNION ALL
    SELECT '05. Historical overselling', COUNT(*)
    FROM replay WHERE reserved_balance > stock_balance
    UNION ALL
    SELECT '06. Invalid closing inventory', COUNT(*)
    FROM inventory WHERE on_hand < 0 OR reserved < 0 OR reserved > on_hand OR safety_stock < 0
    UNION ALL
    SELECT '07. Order amount mismatch', COUNT(*)
    FROM order_check WHERE net_amount IS NULL OR net_amount <> total_amount
    UNION ALL
    SELECT '08. Captured payment mismatch', COUNT(*)
    FROM order_check WHERE captured <> due_payment
    UNION ALL
    SELECT '09. Refund payment mismatch', COUNT(*)
    FROM order_check WHERE refunded <> due_refund
    UNION ALL
    SELECT '10. Refund exceeds captured payment', COUNT(*)
    FROM order_check WHERE refunded > captured
    UNION ALL
    SELECT '11. Purchase order amount mismatch', COUNT(*)
    FROM purchase_orders p
    LEFT JOIN purchase_totals t ON t.purchase_order_id = p.purchase_order_id
    WHERE t.line_total IS NULL OR t.line_total <> p.total_amount
    UNION ALL
    SELECT '12. Invalid purchase quantities', COUNT(*)
    FROM purchase_order_items
    WHERE ordered_quantity <= 0 OR received_quantity < 0 OR received_quantity > ordered_quantity
)
SELECT validation_check, invalid_records,
       CASE WHEN invalid_records = 0 THEN 'PASS' ELSE 'FAIL' END AS validation_status
FROM results
ORDER BY validation_check;
