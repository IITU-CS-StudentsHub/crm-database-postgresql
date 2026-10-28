-- =====================================================================
-- Advanced Database Theory — Project: CRM Database System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Part 7: ACID Transactions, Savepoints, and Rollback
-- =====================================================================

-- Preparation: Inspect initial records
SELECT
    o.id AS order_id,
    o.order_number,
    c.name AS client_name,
    o.status AS order_status,
    i.id AS invoice_id,
    i.status AS invoice_status,
    l.tracking_number,
    l.delivery_status
FROM Orders o
JOIN Clients c ON o.client_id = c.id
LEFT JOIN Invoices i ON o.id = i.order_id
LEFT JOIN Logistics l ON o.id = l.order_id
WHERE o.id = 29;

SELECT id, client_id, assigned_to, amount, status, created_at, updated_at
FROM Deals
WHERE id IN (37, 38)
ORDER BY id;

-- ---------------------------------------------------------------------
-- Transaction 1: Atomic Payment Confirmation & Shipment Dispatch (COMMIT)
-- ---------------------------------------------------------------------
BEGIN;

UPDATE Invoices
SET status = 'paid',
    updated_at = '2026-10-22'
WHERE order_id = 29
  AND status = 'unpaid';

UPDATE Orders
SET status = 'shipped',
    updated_at = '2026-10-22'
WHERE id = 29;

UPDATE Logistics
SET delivery_status = 'shipped',
    updated_at = '2026-10-22'
WHERE order_id = 29;

COMMIT;

-- Verify Transaction 1
SELECT
    o.id AS order_id,
    o.order_number,
    o.status AS order_status,
    o.updated_at AS order_updated,
    i.status AS invoice_status,
    l.tracking_number,
    l.delivery_status
FROM Orders o
JOIN Invoices i ON o.id = i.order_id
JOIN Logistics l ON o.id = l.order_id
WHERE o.id = 29;

-- ---------------------------------------------------------------------
-- Transaction 2: Deal-to-Order Conversion with Savepoint Recovery
-- (Run step-by-step interactively to observe FK violation & recovery)
-- ---------------------------------------------------------------------
BEGIN;

UPDATE Deals
SET status = 'closed',
    updated_at = '2026-10-22'
WHERE id = 38;

INSERT INTO Orders (client_id, order_number, total_amount, status, created_at, updated_at)
VALUES (9, 'ORD-2026-0032', 649990, 'new', '2026-10-22', '2026-10-22');

SAVEPOINT before_order_items;

-- Step 2 (Simulated FK error — product_id = 999 does not exist):
-- INSERT INTO Order_Items (order_id, product_id, quantity)
-- VALUES ((SELECT id FROM Orders WHERE order_number = 'ORD-2026-0032'), 999, 1);

-- Step 3: Recover to savepoint and insert valid item + invoice
ROLLBACK TO SAVEPOINT before_order_items;

INSERT INTO Order_Items (order_id, product_id, quantity)
VALUES ((SELECT id FROM Orders WHERE order_number = 'ORD-2026-0032'), 9, 1);

INSERT INTO Invoices (order_id, total_amount, status, created_at, updated_at)
VALUES (
    (SELECT id FROM Orders WHERE order_number = 'ORD-2026-0032'),
    649990,
    'unpaid',
    '2026-10-22',
    '2026-10-22'
);

COMMIT;

-- Verify Transaction 2
SELECT
    d.id AS deal_id,
    d.status AS deal_status,
    o.order_number,
    p.name AS product_name,
    oi.quantity,
    i.total_amount AS invoice_amount,
    i.status AS invoice_status
FROM Deals d
JOIN Orders o ON o.client_id = d.client_id AND o.order_number = 'ORD-2026-0032'
JOIN Order_Items oi ON oi.order_id = o.id
JOIN Products p ON p.id = oi.product_id
JOIN Invoices i ON i.order_id = o.id
WHERE d.id = 38;

-- ---------------------------------------------------------------------
-- Transaction 3: Aborting an Unconfirmed Deal Conversion (ROLLBACK)
-- ---------------------------------------------------------------------
BEGIN;

UPDATE Deals
SET status = 'closed',
    updated_at = '2026-10-22'
WHERE id = 37;

INSERT INTO Orders (client_id, order_number, total_amount, status, created_at, updated_at)
VALUES (2, 'ORD-2026-TEMP', 3200000, 'new', '2026-10-22', '2026-10-22');

ROLLBACK;

-- Verify Transaction 3 (no persisted changes)
SELECT id, status, updated_at FROM Deals WHERE id = 37;
SELECT id, order_number, total_amount FROM Orders WHERE order_number = 'ORD-2026-TEMP';
