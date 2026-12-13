# CommerceIQ — Business Workflows

## 1. Order Placement
- Validate customer, delivery address and product SKU.
- Start a database transaction.
- Lock the required inventory rows.
- Validate available stock and request uniqueness.
- Create order and order items.
- Reserve inventory and record inventory movements.
- Commit the transaction.
- Roll back all changes if any operation fails.

## 2. Order Cancellation
- Validate order status and cancellation eligibility.
- Prevent duplicate cancellation.
- Release reserved inventory.
- Record inventory movements.
- Update order status.
- Process applicable simulated refunds.

## 3. Payment and Shipment
- Process simulated payments.
- Record payment status.
- Confirm eligible orders.
- Create shipment records.
- Reduce on-hand and reserved stock when goods are shipped.
- Record inventory movements.
- Track shipment and delivery status.

## 4. Procurement and Stock Receiving
- Identify low-stock SKUs.
- Select eligible suppliers.
- Create purchase orders and purchase order items.
- Receive and validate delivered quantities.
- Increase warehouse inventory.
- Record incoming inventory movements.
- Update purchase order status.

## 5. Product Returns
- Validate return eligibility and purchased quantity.
- Create return records.
- Receive and inspect returned products.
- Restore sellable stock only for eligible products.
- Record inventory movements.
- Process applicable refunds.

## 6. Analytics and Replenishment
- Aggregate operational data into summary tables.
- Generate sales, customer and inventory reports.
- Generate historical demand features using SQL.
- Forecast daily SKU demand for the next seven days.
- Store model predictions in MySQL.
- Calculate replenishment recommendations using SQL.
- Review recommendations before creating purchase orders.

## 7. Inventory Formulas

Available Stock = On Hand - Reserved

Inventory Position = On Hand + On Order - Reserved

Reorder Point = Lead Time Demand + Safety Stock

Restock Quantity = MAX(0, Target Stock - Inventory Position)

## 8. Business Integrity Rules
- Prevent negative inventory and overselling.
- Maintain atomic stock and order transactions.
- Prevent duplicate order requests.
- Prevent duplicate cancellation and return processing.
- Maintain a single authoritative stock write path.
- Maintain inventory movement and audit records.
- Enforce referential integrity.
- Ensure nonnegative replenishment recommendations.
- Ensure repeated summary refreshes do not create duplicates.

## 9. Scope
All workflows are implemented within a local SQL-first portfolio prototype using MySQL, Django REST Framework, React and Python. Payment processing is simulated.