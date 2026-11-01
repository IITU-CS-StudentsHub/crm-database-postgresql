-- =====================================================================
-- Advanced Database Theory — Project: CRM Database System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Part 8: Index Design and EXPLAIN ANALYZE Query Optimization
-- =====================================================================

-- Preparation: Inspect existing indexes
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- ---------------------------------------------------------------------
-- Query 1 (Part 1, Task 1): Composite B-Tree Index on Deals
-- ---------------------------------------------------------------------
EXPLAIN ANALYZE
SELECT
    d.id AS deal_id, c.name AS client_name, c.phone AS client_phone,
    e.name AS assigned_manager, e.position AS manager_position,
    d.amount AS deal_amount, d.status AS deal_status, d.created_at AS deal_date
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status IN ('new', 'negotiation')
  AND d.amount BETWEEN 1000000 AND 5000000
  AND d.created_at BETWEEN '2026-02-01' AND '2026-10-20'
ORDER BY d.amount DESC, d.created_at ASC;

CREATE INDEX IF NOT EXISTS idx_deals_status_amount_date
ON Deals (status, amount, created_at);
ANALYZE Deals;

SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT
    d.id AS deal_id, c.name AS client_name, c.phone AS client_phone,
    e.name AS assigned_manager, e.position AS manager_position,
    d.amount AS deal_amount, d.status AS deal_status, d.created_at AS deal_date
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status IN ('new', 'negotiation')
  AND d.amount BETWEEN 1000000 AND 5000000
  AND d.created_at BETWEEN '2026-02-01' AND '2026-10-20'
ORDER BY d.amount DESC, d.created_at ASC;
RESET enable_seqscan;

-- ---------------------------------------------------------------------
-- Query 2 (Part 1, Task 2): Covering Index (INCLUDE) on Orders
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_orders_client_covering
ON Orders (client_id) INCLUDE (total_amount, created_at);
ANALYZE Orders;

SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT
    c.id AS client_id, c.name AS client_name, c.contact_email,
    COUNT(o.id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    ROUND(AVG(o.total_amount), 0) AS avg_order_value,
    MAX(o.created_at) AS last_order_date
FROM Clients c
JOIN Orders o ON c.id = o.client_id
