-- =====================================================
-- CommerceIQ - Staging Data Validation
-- Expected result: Zero invalid records
-- =====================================================

USE commerceiq_staging;


-- =====================================================
-- MASTER DATA RELATIONSHIPS
-- =====================================================

SELECT
    '01. Customer addresses -> customers' AS validation_check,
    COUNT(*) AS invalid_records
FROM customer_addresses ca
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c
    WHERE c.customer_id = ca.customer_id
)

UNION ALL

SELECT '02. Products -> categories', COUNT(*)
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM categories c
    WHERE c.category_id = p.category_id
)

UNION ALL

SELECT '03. Products -> brands', COUNT(*)
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM brands b
    WHERE b.brand_id = p.brand_id
)

UNION ALL

SELECT '04. Product variants -> products', COUNT(*)
FROM product_variants pv
WHERE NOT EXISTS (
    SELECT 1
    FROM products p
    WHERE p.product_id = pv.product_id
)

UNION ALL

SELECT '05. Supplier products -> suppliers', COUNT(*)
FROM supplier_products sp
WHERE NOT EXISTS (
    SELECT 1
    FROM suppliers s
    WHERE s.supplier_id = sp.supplier_id
)

UNION ALL

SELECT '06. Supplier products -> variants', COUNT(*)
FROM supplier_products sp
WHERE NOT EXISTS (
    SELECT 1
    FROM product_variants pv
    WHERE pv.variant_id = sp.variant_id
)


-- =====================================================
-- ORDER AND TRANSACTION RELATIONSHIPS
-- =====================================================

UNION ALL

SELECT '07. Orders -> customers', COUNT(*)
FROM orders o
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c
    WHERE c.customer_id = o.customer_id
)

UNION ALL

SELECT '08. Orders -> customer addresses', COUNT(*)
FROM orders o
WHERE NOT EXISTS (
    SELECT 1
    FROM customer_addresses ca
    WHERE ca.customer_id = o.customer_id
      AND ca.address_id = o.address_id
)

UNION ALL

SELECT '09. Order items -> orders', COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.order_id = oi.order_id
)

UNION ALL

SELECT '10. Order items -> variants', COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1
    FROM product_variants pv
    WHERE pv.variant_id = oi.variant_id
)

UNION ALL

SELECT '11. Order items -> warehouses', COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1
    FROM warehouses w
    WHERE w.warehouse_id = oi.warehouse_id
)

UNION ALL

SELECT '12. Payments -> orders', COUNT(*)
FROM payments p
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.order_id = p.order_id
)

UNION ALL

SELECT '13. Shipments -> orders', COUNT(*)
FROM shipments s
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.order_id = s.order_id
)

UNION ALL

SELECT '14. Shipments -> warehouses', COUNT(*)
FROM shipments s
WHERE NOT EXISTS (
    SELECT 1
    FROM warehouses w
    WHERE w.warehouse_id = s.warehouse_id
)

UNION ALL

SELECT '15. Returns -> order items', COUNT(*)
FROM returns r
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.order_item_id = r.order_item_id
)


-- =====================================================
-- INVENTORY RELATIONSHIPS
-- =====================================================

UNION ALL

SELECT '16. Inventory -> warehouses', COUNT(*)
FROM inventory i
WHERE NOT EXISTS (
    SELECT 1
    FROM warehouses w
    WHERE w.warehouse_id = i.warehouse_id
)

UNION ALL

SELECT '17. Inventory -> variants', COUNT(*)
FROM inventory i
WHERE NOT EXISTS (
    SELECT 1
    FROM product_variants pv
    WHERE pv.variant_id = i.variant_id
)

UNION ALL

SELECT '18. Inventory movements -> inventory', COUNT(*)
FROM inventory_movements im
WHERE NOT EXISTS (
    SELECT 1
    FROM inventory i
    WHERE i.warehouse_id = im.warehouse_id
      AND i.variant_id = im.variant_id
)


-- =====================================================
-- PROCUREMENT RELATIONSHIPS
-- =====================================================

UNION ALL

SELECT '19. Purchase orders -> suppliers', COUNT(*)
FROM purchase_orders po
WHERE NOT EXISTS (
    SELECT 1
    FROM suppliers s
    WHERE s.supplier_id = po.supplier_id
)

UNION ALL

SELECT '20. Purchase orders -> warehouses', COUNT(*)
FROM purchase_orders po
WHERE NOT EXISTS (
    SELECT 1
    FROM warehouses w
    WHERE w.warehouse_id = po.warehouse_id
)

UNION ALL

SELECT '21. Purchase order items -> purchase orders', COUNT(*)
FROM purchase_order_items poi
WHERE NOT EXISTS (
    SELECT 1
    FROM purchase_orders po
    WHERE po.purchase_order_id = poi.purchase_order_id
)

UNION ALL

SELECT '22. Purchase order items -> variants', COUNT(*)
FROM purchase_order_items poi
WHERE NOT EXISTS (
    SELECT 1
    FROM product_variants pv
    WHERE pv.variant_id = poi.variant_id
)


-- =====================================================
-- NULL REPRESENTATION VALIDATION
-- =====================================================

UNION ALL

SELECT '23. Customer phone NULL validation', COUNT(*)
FROM customers
WHERE phone IS NOT NULL

UNION ALL

SELECT '24. Supplier phone NULL validation', COUNT(*)
FROM suppliers
WHERE phone IS NOT NULL;