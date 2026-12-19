-- CommerceIQ Day 4 Task 3 | MySQL 8 | full seed-42 snapshot only
-- Intended for the 2024-25 synthetic profile, before new application writes.
-- Required parents, statuses and pricing reflect generator rules, not universal business rules.
-- Duplicate checks count groups. Other checks count offending rows. Rules can overlap.
-- Use exit status for SQL errors and the report for data issues.
USE commerceiq;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
SET @started=NOW(6);
WITH quality_rules AS (
SELECT 'FK customer_addresses to customers' AS rule_name, COUNT(*) AS issues
FROM `customer_addresses` x LEFT JOIN `customers` y ON x.customer_id=y.customer_id
WHERE y.customer_id IS NULL
UNION ALL
SELECT 'FK inventory to product_variants' AS rule_name, COUNT(*) AS issues
FROM `inventory` x LEFT JOIN `product_variants` y ON x.variant_id=y.variant_id
WHERE y.variant_id IS NULL
UNION ALL
SELECT 'FK inventory to warehouses' AS rule_name, COUNT(*) AS issues
FROM `inventory` x LEFT JOIN `warehouses` y ON x.warehouse_id=y.warehouse_id
WHERE y.warehouse_id IS NULL
UNION ALL
SELECT 'FK inventory_movements to inventory' AS rule_name, COUNT(*) AS issues
FROM `inventory_movements` x LEFT JOIN `inventory` y ON x.warehouse_id=y.warehouse_id AND x.variant_id=y.variant_id
WHERE y.warehouse_id IS NULL
UNION ALL
SELECT 'FK order_items to orders' AS rule_name, COUNT(*) AS issues
FROM `order_items` x LEFT JOIN `orders` y ON x.order_id=y.order_id
WHERE y.order_id IS NULL
UNION ALL
SELECT 'FK order_items to product_variants' AS rule_name, COUNT(*) AS issues
FROM `order_items` x LEFT JOIN `product_variants` y ON x.variant_id=y.variant_id
WHERE y.variant_id IS NULL
UNION ALL
SELECT 'FK order_items to warehouses' AS rule_name, COUNT(*) AS issues
FROM `order_items` x LEFT JOIN `warehouses` y ON x.warehouse_id=y.warehouse_id
WHERE y.warehouse_id IS NULL
UNION ALL
SELECT 'FK orders to customers' AS rule_name, COUNT(*) AS issues
FROM `orders` x LEFT JOIN `customers` y ON x.customer_id=y.customer_id
WHERE y.customer_id IS NULL
UNION ALL
SELECT 'FK orders to customer_addresses' AS rule_name, COUNT(*) AS issues
FROM `orders` x LEFT JOIN `customer_addresses` y ON x.customer_id=y.customer_id AND x.address_id=y.address_id
WHERE y.customer_id IS NULL
UNION ALL
SELECT 'FK payments to orders' AS rule_name, COUNT(*) AS issues
FROM `payments` x LEFT JOIN `orders` y ON x.order_id=y.order_id
WHERE y.order_id IS NULL
UNION ALL
SELECT 'FK product_variants to products' AS rule_name, COUNT(*) AS issues
FROM `product_variants` x LEFT JOIN `products` y ON x.product_id=y.product_id
WHERE y.product_id IS NULL
UNION ALL
SELECT 'FK products to brands' AS rule_name, COUNT(*) AS issues
FROM `products` x LEFT JOIN `brands` y ON x.brand_id=y.brand_id
WHERE y.brand_id IS NULL
UNION ALL
SELECT 'FK products to categories' AS rule_name, COUNT(*) AS issues
FROM `products` x LEFT JOIN `categories` y ON x.category_id=y.category_id
WHERE y.category_id IS NULL
UNION ALL
SELECT 'FK purchase_order_items to purchase_orders' AS rule_name, COUNT(*) AS issues
FROM `purchase_order_items` x LEFT JOIN `purchase_orders` y ON x.purchase_order_id=y.purchase_order_id
WHERE y.purchase_order_id IS NULL
UNION ALL
SELECT 'FK purchase_order_items to product_variants' AS rule_name, COUNT(*) AS issues
FROM `purchase_order_items` x LEFT JOIN `product_variants` y ON x.variant_id=y.variant_id
WHERE y.variant_id IS NULL
UNION ALL
SELECT 'FK purchase_orders to suppliers' AS rule_name, COUNT(*) AS issues
FROM `purchase_orders` x LEFT JOIN `suppliers` y ON x.supplier_id=y.supplier_id
WHERE y.supplier_id IS NULL
UNION ALL
SELECT 'FK purchase_orders to warehouses' AS rule_name, COUNT(*) AS issues
FROM `purchase_orders` x LEFT JOIN `warehouses` y ON x.warehouse_id=y.warehouse_id
WHERE y.warehouse_id IS NULL
UNION ALL
SELECT 'FK returns to order_items' AS rule_name, COUNT(*) AS issues
FROM `returns` x LEFT JOIN `order_items` y ON x.order_item_id=y.order_item_id
WHERE y.order_item_id IS NULL
UNION ALL
SELECT 'FK shipments to orders' AS rule_name, COUNT(*) AS issues
FROM `shipments` x LEFT JOIN `orders` y ON x.order_id=y.order_id
WHERE y.order_id IS NULL
UNION ALL
SELECT 'FK shipments to warehouses' AS rule_name, COUNT(*) AS issues
FROM `shipments` x LEFT JOIN `warehouses` y ON x.warehouse_id=y.warehouse_id
WHERE y.warehouse_id IS NULL
UNION ALL
SELECT 'FK supplier_products to suppliers' AS rule_name, COUNT(*) AS issues
FROM `supplier_products` x LEFT JOIN `suppliers` y ON x.supplier_id=y.supplier_id
WHERE y.supplier_id IS NULL
UNION ALL
SELECT 'FK supplier_products to product_variants' AS rule_name, COUNT(*) AS issues
FROM `supplier_products` x LEFT JOIN `product_variants` y ON x.variant_id=y.variant_id
WHERE y.variant_id IS NULL
UNION ALL
SELECT 'Duplicate brands brand_name' AS rule_name, COUNT(*) AS issues
FROM (SELECT brand_name FROM brands GROUP BY brand_name HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate categories category_name' AS rule_name, COUNT(*) AS issues
FROM (SELECT category_name FROM categories GROUP BY category_name HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate customers email' AS rule_name, COUNT(*) AS issues
FROM (SELECT email FROM customers GROUP BY email HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate orders request_id' AS rule_name, COUNT(*) AS issues
FROM (SELECT request_id FROM orders GROUP BY request_id HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate payments transaction_reference' AS rule_name, COUNT(*) AS issues
FROM (SELECT transaction_reference FROM payments GROUP BY transaction_reference HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate product_variants sku' AS rule_name, COUNT(*) AS issues
FROM (SELECT sku FROM product_variants GROUP BY sku HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate shipments tracking_number' AS rule_name, COUNT(*) AS issues
FROM (SELECT tracking_number FROM shipments GROUP BY tracking_number HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate shipments order_id, warehouse_id' AS rule_name, COUNT(*) AS issues
FROM (SELECT order_id, warehouse_id FROM shipments GROUP BY order_id, warehouse_id HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate supplier_products supplier_id, variant_id' AS rule_name, COUNT(*) AS issues
FROM (SELECT supplier_id, variant_id FROM supplier_products GROUP BY supplier_id, variant_id HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Duplicate inventory warehouse_id, variant_id' AS rule_name, COUNT(*) AS issues
FROM (SELECT warehouse_id, variant_id FROM inventory GROUP BY warehouse_id, variant_id HAVING COUNT(*) > 1) dup
WHERE 1=1
UNION ALL
SELECT 'Customer identity' AS rule_name, COUNT(*) AS issues
FROM customers
WHERE COALESCE(TRIM(full_name),'')='' OR COALESCE(TRIM(email),'')=''
UNION ALL
SELECT 'Default address per customer' AS rule_name, COUNT(*) AS issues
FROM customers c LEFT JOIN (SELECT customer_id, SUM(is_default) AS n FROM customer_addresses GROUP BY customer_id) a ON a.customer_id=c.customer_id
WHERE COALESCE(a.n,0)<>1
UNION ALL
SELECT 'SKU prices' AS rule_name, COUNT(*) AS issues
FROM product_variants
WHERE cost_price IS NULL OR selling_price IS NULL OR cost_price<=0 OR selling_price<cost_price
UNION ALL
SELECT 'Supplier terms' AS rule_name, COUNT(*) AS issues
FROM supplier_products
WHERE COALESCE(supply_price,0)<=0 OR COALESCE(minimum_order_quantity,0)<=0 OR COALESCE(lead_time_days,-1)<0
UNION ALL
SELECT 'Purchase item' AS rule_name, COUNT(*) AS issues
FROM purchase_order_items
WHERE COALESCE(ordered_quantity,0)<=0 OR COALESCE(unit_cost,0)<=0 OR received_quantity IS NULL OR received_quantity NOT BETWEEN 0 AND ordered_quantity
UNION ALL
SELECT 'Purchase dates' AS rule_name, COUNT(*) AS issues
FROM purchase_orders
WHERE expected_delivery_date IS NULL OR order_date IS NULL OR expected_delivery_date < DATE(order_date)
UNION ALL
SELECT 'Line price and discount' AS rule_name, COUNT(*) AS issues
FROM order_items
WHERE COALESCE(quantity,0)<=0 OR COALESCE(unit_price,0)<=0 OR discount_amount IS NULL OR discount_amount NOT BETWEEN 0 AND quantity*unit_price
UNION ALL
SELECT 'Order net amount' AS rule_name, COUNT(*) AS issues
FROM orders o LEFT JOIN (SELECT order_id, SUM(quantity*unit_price-discount_amount) AS net_total FROM order_items GROUP BY order_id) i ON i.order_id=o.order_id
WHERE i.net_total IS NULL OR o.total_amount IS NULL OR o.total_amount<>i.net_total
UNION ALL
SELECT 'Order date and status' AS rule_name, COUNT(*) AS issues
FROM orders o JOIN customers c ON c.customer_id=o.customer_id
WHERE o.order_date IS NULL OR c.created_at IS NULL OR o.order_date<c.created_at
 OR o.order_date<'2024-01-01' OR o.order_date>='2026-01-01'
 OR o.status IS NULL OR o.status NOT IN ('PENDING','CONFIRMED','CANCELLED','SHIPPED','DELIVERED')
UNION ALL
SELECT 'Payment values and dates' AS rule_name, COUNT(*) AS issues
FROM payments p JOIN orders o ON o.order_id=p.order_id
WHERE COALESCE(p.amount,0)<=0 OR p.payment_date IS NULL OR p.payment_date<o.order_date
 OR p.payment_date>='2026-01-01' OR p.payment_type IS NULL OR p.payment_type NOT IN ('PAYMENT','REFUND')
 OR p.status IS NULL OR p.status NOT IN ('SUCCESS','FAILED')
UNION ALL
SELECT 'Shipment timeline' AS rule_name, COUNT(*) AS issues
FROM shipments s JOIN orders o ON o.order_id=s.order_id
WHERE s.shipment_date IS NULL OR s.shipment_date<o.order_date OR s.shipment_date>='2026-01-01'
 OR s.status IS NULL OR s.status<>o.status OR s.status NOT IN ('SHIPPED','DELIVERED')
 OR (s.status='DELIVERED' AND s.delivery_date IS NULL)
 OR (s.status='SHIPPED' AND s.delivery_date IS NOT NULL)
 OR s.delivery_date<s.shipment_date OR s.delivery_date>='2026-01-01'
UNION ALL
SELECT 'Missing outbound shipment' AS rule_name, COUNT(*) AS issues
FROM orders o LEFT JOIN shipments s ON s.order_id=o.order_id
WHERE o.status IN ('SHIPPED','DELIVERED') AND s.shipment_id IS NULL
UNION ALL
SELECT 'Return date and amount' AS rule_name, COUNT(*) AS issues
FROM `returns` r JOIN order_items i ON i.order_item_id=r.order_item_id
LEFT JOIN shipments s ON s.order_id=i.order_id AND s.warehouse_id=i.warehouse_id
WHERE s.delivery_date IS NULL OR r.return_date IS NULL OR r.return_date<s.delivery_date OR r.return_date>='2026-01-01'
 OR COALESCE(r.quantity,0)<=0 OR r.quantity>i.quantity OR COALESCE(r.refund_amount,0)<=0
 OR r.refund_amount>i.quantity*i.unit_price-i.discount_amount
UNION ALL
SELECT 'Stock availability' AS rule_name, COUNT(*) AS issues
FROM inventory
WHERE COALESCE(on_hand,-1)<0 OR COALESCE(reserved,-1)<0 OR reserved>on_hand OR COALESCE(safety_stock,-1)<0
UNION ALL
SELECT 'Movement date and signs' AS rule_name, COUNT(*) AS issues
FROM inventory_movements
WHERE movement_date IS NULL OR movement_date<'2024-01-01' OR movement_date>='2026-01-01'
 OR quantity_change IS NULL OR reserved_change IS NULL OR movement_type IS NULL OR NOT (
    (movement_type IN ('OPENING_STOCK','PURCHASE_RECEIPT','RETURN_RESTOCK') AND quantity_change>0 AND reserved_change=0)
 OR (movement_type='DISPATCH' AND quantity_change<0 AND (reserved_change=0 OR reserved_change=quantity_change))
 OR (movement_type='RESERVE' AND quantity_change=0 AND reserved_change>0)
 OR (movement_type='CANCEL_RELEASE' AND quantity_change=0 AND reserved_change<0))
)
SELECT rule_name, issues, CASE WHEN issues=0 THEN 'PASS' ELSE 'REVIEW' END AS result,
       COUNT(*) OVER () AS rules_checked,
       SUM(CASE WHEN issues>0 THEN 1 ELSE 0 END) OVER () AS rules_to_review
FROM quality_rules ORDER BY issues DESC, rule_name;
SELECT DATABASE() AS db_name, NOW() AS checked_at,
       TIMESTAMPDIFF(MICROSECOND,@started,NOW(6))/1000000 AS elapsed_seconds;
COMMIT;
