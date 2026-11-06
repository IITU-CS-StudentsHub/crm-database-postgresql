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
WHERE c.contact_email LIKE '%@gmail.com'
GROUP BY c.id, c.name, c.contact_email
HAVING COUNT(o.id) >= 2 AND SUM(o.total_amount) >= 2000000
ORDER BY total_spent DESC;
RESET enable_seqscan;

-- ---------------------------------------------------------------------
-- Query 3 (Part 3, Query 1): Partial Index on Closed Deals
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_deals_closed_amount
ON Deals (amount DESC, id)
WHERE status = 'closed';
ANALYZE Deals;

SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT
    d.id AS deal_id, c.name AS client_name, e.name AS manager_name, d.amount,
    SUM(d.amount) OVER () AS total_all_deals,
    ROUND(d.amount * 100.0 / SUM(d.amount) OVER (), 2) AS pct_of_total
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status = 'closed'
ORDER BY d.amount DESC, d.id;
RESET enable_seqscan;

-- ---------------------------------------------------------------------
-- Query 4 (Part 4, Query 2): Composite Date-Range & Order Index
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_orders_created_at_num
ON Orders (created_at, order_number);
ANALYZE Orders;

SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT
    order_number, created_at AS order_date, total_amount,
    SUM(total_amount) OVER (ORDER BY created_at ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS sum_rows,
    SUM(total_amount) OVER (ORDER BY created_at RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS sum_range
FROM Orders
WHERE created_at BETWEEN '2026-02-01' AND '2026-03-01'
ORDER BY created_at, order_number;
RESET enable_seqscan;

-- ---------------------------------------------------------------------
-- Query 5 (Part 4, Query 5): Window-Aligned Composite Index
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_deals_assigned_date_id
ON Deals (assigned_to, created_at, id);
ANALYZE Deals;

SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT
    e.name AS manager_name, d.id AS deal_id, d.created_at AS deal_date,
    d.amount AS current_deal_amount,
    LEAD(d.amount, 1) OVER (PARTITION BY d.assigned_to ORDER BY d.created_at, d.id) AS next_deal_amount,
    LEAD(d.amount, 1) OVER (PARTITION BY d.assigned_to ORDER BY d.created_at, d.id) - d.amount AS diff_to_next_deal
FROM Deals d
JOIN Employees e ON d.assigned_to = e.id
WHERE d.assigned_to = 4
ORDER BY d.created_at, d.id;
RESET enable_seqscan;
