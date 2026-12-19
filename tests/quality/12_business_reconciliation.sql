-- CommerceIQ Day 4, Task 4 | MySQL 8.0 | full synthetic snapshot only
-- Run after the 47 quality checks pass. Independent aggregates prevent join fan-out.
-- Each issue counts an affected entity, and one entity can fail several rules.
USE commerceiq;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
SET @started = NOW(6);

WITH
order_line_totals AS (
  SELECT order_id, SUM(quantity*unit_price-discount_amount) AS line_net
  FROM order_items GROUP BY order_id
),
cash AS (
  SELECT order_id,
    SUM(CASE WHEN payment_type='PAYMENT' AND status='SUCCESS' THEN amount ELSE 0 END) AS paid,
    SUM(CASE WHEN payment_type='PAYMENT' AND status='SUCCESS' THEN 1 ELSE 0 END) AS captures,
    SUM(CASE WHEN payment_type='REFUND' AND status='SUCCESS' THEN amount ELSE 0 END) AS refunded,
    SUM(CASE WHEN payment_type='REFUND' AND status='SUCCESS' THEN 1 ELSE 0 END) AS refund_count,
    SUM(CASE WHEN status='FAILED' THEN 1 ELSE 0 END) AS failures,
    MIN(CASE WHEN payment_type='REFUND' AND status='SUCCESS' THEN payment_date END) AS first_refund
  FROM payments GROUP BY order_id
),
credits AS (
  SELECT i.order_id, SUM(r.refund_amount) AS due, COUNT(*) AS return_count, MIN(r.return_date) AS first_return
  FROM `returns` r JOIN order_items i ON i.order_item_id=r.order_item_id
  WHERE r.status='COMPLETED' GROUP BY i.order_id
),
sales AS (
  SELECT o.order_id, o.total_amount, l.line_net,
    CASE WHEN o.status IN ('DELIVERED','CONFIRMED') THEN 1 ELSE 0 END AS needs_capture,
    o.status AS order_status, COALESCE(c.paid,0) AS paid, COALESCE(c.captures,0) AS captures,
    COALESCE(c.refunded,0) AS refunded, COALESCE(c.refund_count,0) AS refund_count,
    COALESCE(c.failures,0) AS failures, COALESCE(r.due,0) AS due,
    COALESCE(r.return_count,0) AS return_count, c.first_refund, r.first_return
  FROM orders o LEFT JOIN order_line_totals l ON l.order_id=o.order_id
  LEFT JOIN cash c ON c.order_id=o.order_id LEFT JOIN credits r ON r.order_id=o.order_id
),
procurement AS (
  SELECT purchase_order_id, SUM(ordered_quantity*unit_cost) AS item_total,
         SUM(CASE WHEN ordered_quantity<>received_quantity THEN 1 ELSE 0 END) AS incomplete
  FROM purchase_order_items GROUP BY purchase_order_id
),
-- The physical ledger and reservation ledger are distinct.
ledger AS (
  SELECT warehouse_id, variant_id, SUM(quantity_change) AS hand_delta,
         SUM(reserved_change) AS hold_delta, MAX(movement_date) AS last_event,
         SUM(CASE WHEN movement_type='OPENING_STOCK' THEN 1 ELSE 0 END) AS openings
  FROM inventory_movements GROUP BY warehouse_id,variant_id
),
flows AS (
  SELECT i.warehouse_id,i.variant_id,
    SUM(CASE WHEN o.status IN ('SHIPPED','DELIVERED') THEN i.quantity ELSE 0 END) AS shipped,
    SUM(CASE WHEN o.status='CONFIRMED' THEN i.quantity ELSE 0 END) AS held
  FROM order_items i JOIN orders o ON o.order_id=i.order_id GROUP BY i.warehouse_id,i.variant_id
),
receipts AS (
  SELECT p.warehouse_id,i.variant_id,SUM(i.received_quantity) AS received
  FROM purchase_order_items i JOIN purchase_orders p ON p.purchase_order_id=i.purchase_order_id
  GROUP BY p.warehouse_id,i.variant_id
),
restocks AS (
  SELECT i.warehouse_id,i.variant_id,SUM(r.quantity) AS restocked
  FROM `returns` r JOIN order_items i ON i.order_item_id=r.order_item_id
  WHERE r.status='COMPLETED' AND r.item_condition='RESELLABLE' GROUP BY i.warehouse_id,i.variant_id
),
movements AS (
  SELECT warehouse_id,variant_id,
    SUM(CASE WHEN movement_type='DISPATCH' THEN -quantity_change ELSE 0 END) AS dispatched,
    SUM(CASE WHEN movement_type='PURCHASE_RECEIPT' THEN quantity_change ELSE 0 END) AS received,
    SUM(CASE WHEN movement_type='RETURN_RESTOCK' THEN quantity_change ELSE 0 END) AS restocked
  FROM inventory_movements GROUP BY warehouse_id,variant_id
),
stock AS (
  SELECT i.warehouse_id,i.variant_id,i.on_hand,i.reserved,i.updated_at,
    l.hand_delta,l.hold_delta,l.openings,l.last_event,
    COALESCE(f.held,0) AS held, COALESCE(f.shipped,0) AS shipped,
    COALESCE(r.received,0) AS po_units, COALESCE(b.restocked,0) AS returned_units,
    m.dispatched,m.received,m.restocked
  FROM inventory i
  LEFT JOIN ledger l USING(warehouse_id,variant_id)
  LEFT JOIN flows f USING(warehouse_id,variant_id)
  LEFT JOIN receipts r USING(warehouse_id,variant_id)
  LEFT JOIN restocks b USING(warehouse_id,variant_id)
  LEFT JOIN movements m USING(warehouse_id,variant_id)
),
rules AS (
  SELECT '01 Order lines vs total' AS rule_name, COUNT(*) AS issues FROM sales
  WHERE line_net IS NULL OR line_net<>total_amount
  UNION ALL
  SELECT '02 Captured amount and count', COUNT(*) FROM sales
  WHERE captures<>needs_capture OR paid<>needs_capture*total_amount
  UNION ALL
  SELECT '03 Failed payment status', COUNT(*) FROM sales
  WHERE failures>0 AND order_status<>'CANCELLED'
  UNION ALL
  SELECT '04 Completed returns vs refunds', COUNT(*) FROM sales
  WHERE refunded<>due OR refund_count<>return_count OR refunded>paid OR first_refund<first_return
  UNION ALL
  SELECT '05 Returned quantity and value', COUNT(*) FROM (
    SELECT order_item_id,SUM(quantity) AS units,SUM(refund_amount) AS credit
    FROM `returns` GROUP BY order_item_id
  ) r JOIN order_items i ON i.order_item_id=r.order_item_id
  WHERE r.units>i.quantity OR r.credit>i.quantity*i.unit_price-i.discount_amount
  UNION ALL
  SELECT '06 Purchase totals and receipt', COUNT(*) FROM purchase_orders p
  LEFT JOIN procurement a ON a.purchase_order_id=p.purchase_order_id
  WHERE a.item_total IS NULL OR p.total_amount IS NULL OR a.item_total<>p.total_amount
     OR p.status IS NULL OR p.status<>'RECEIVED' OR a.incomplete>0
  UNION ALL
  SELECT '07 Opening and last movement', COUNT(*) FROM stock
  WHERE openings IS NULL OR openings<>1 OR updated_at IS NULL OR updated_at<>last_event
  UNION ALL
  SELECT '08 On hand vs ledger', COUNT(*) FROM stock WHERE hand_delta IS NULL OR on_hand<>hand_delta
  UNION ALL
  SELECT '09 Reserved vs ledger', COUNT(*) FROM stock WHERE hold_delta IS NULL OR reserved<>hold_delta
  UNION ALL
  SELECT '10 Reserved vs confirmed orders', COUNT(*) FROM stock WHERE reserved<>held
  UNION ALL
  SELECT '11 Dispatch vs shipped units', COUNT(*) FROM stock WHERE dispatched IS NULL OR dispatched<>shipped
  UNION ALL
  SELECT '12 PO receipts vs ledger', COUNT(*) FROM stock WHERE received IS NULL OR received<>po_units
  UNION ALL
  SELECT '13 Resellable returns vs ledger', COUNT(*) FROM stock WHERE restocked IS NULL OR restocked<>returned_units
  UNION ALL
  SELECT '14 Missing stock pair on sale', COUNT(*) FROM flows f
  LEFT JOIN inventory i USING(warehouse_id,variant_id) WHERE i.warehouse_id IS NULL
  UNION ALL
  SELECT '15 Missing stock pair on purchase', COUNT(*) FROM receipts r
  LEFT JOIN inventory i USING(warehouse_id,variant_id) WHERE i.warehouse_id IS NULL
)
SELECT rule_name,issues,CASE WHEN issues=0 THEN 'PASS' ELSE 'REVIEW' END AS result,
       COUNT(*) OVER () AS rules_checked,
       SUM(CASE WHEN issues>0 THEN 1 ELSE 0 END) OVER () AS rules_to_review
FROM rules ORDER BY issues DESC,rule_name;

-- Successful cash movements only. Net cash is not an accounting revenue measure.
SELECT SUM(CASE WHEN payment_type='PAYMENT' THEN amount ELSE 0 END) AS paid_amount,
       SUM(CASE WHEN payment_type='REFUND' THEN amount ELSE 0 END) AS refund_amount,
       SUM(CASE WHEN payment_type='PAYMENT' THEN amount ELSE -amount END) AS net_cash
FROM payments WHERE status='SUCCESS';
SELECT DATABASE() AS db_name, NOW() AS checked_at,
       TIMESTAMPDIFF(MICROSECOND,@started,NOW(6))/1000000 AS elapsed_seconds;
COMMIT;
