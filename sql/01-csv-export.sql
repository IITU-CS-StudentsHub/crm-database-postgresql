-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 1: PostgreSQL with CSV format
-- =====================================================================

-- ---------------------------------------------------------------------
-- PREPARATION: Verify active tables in the CRM database
-- ---------------------------------------------------------------------

SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;


-- =====================================================================
-- EXPORT 1 (Novikov Maxim): Active Deals Pipeline Report
-- Business Goal: Sales department request to review ongoing high-value
-- opportunities currently in active negotiation or newly created status,
-- filtered by deal size and date range, to plan closing strategies.
-- Capabilities used: JOIN, WHERE, IN, BETWEEN, ORDER BY
-- =====================================================================

-- Step 1.1: Run and verify the analytical query
SELECT 
    d.id AS deal_id,
    c.name AS client_name,
    c.phone AS client_phone,
    e.name AS assigned_manager,
    e.position AS manager_position,
    d.amount AS deal_amount,
    d.status AS deal_status,
    d.created_at AS deal_date
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status IN ('new', 'negotiation')
  AND d.amount BETWEEN 1000000 AND 5000000
  AND d.created_at BETWEEN '2026-02-01' AND '2026-10-20'
ORDER BY d.amount DESC, d.created_at ASC;

-- Step 1.2: Export query results directly to CSV using COPY
COPY (
    SELECT 
        d.id AS deal_id,
        c.name AS client_name,
        c.phone AS client_phone,
        e.name AS assigned_manager,
        e.position AS manager_position,
        d.amount AS deal_amount,
        d.status AS deal_status,
        d.created_at AS deal_date
    FROM Deals d
    JOIN Clients c ON d.client_id = c.id
    JOIN Employees e ON d.assigned_to = e.id
    WHERE d.status IN ('new', 'negotiation')
      AND d.amount BETWEEN 1000000 AND 5000000
      AND d.created_at BETWEEN '2026-02-01' AND '2026-10-20'
    ORDER BY d.amount DESC, d.created_at ASC
) TO '/exports/active_deals_pipeline.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',');


-- =====================================================================
-- EXPORT 2 (Akhanov Alisher): Customer Order & Revenue Summary Analysis
-- Business Goal: Financial and customer analytics request to evaluate
-- key purchasing metrics per client (order count, total revenue, average
-- order value, and recency) for personal retail clients using Gmail,
-- filtering for top spenders with multiple purchases.
-- Capabilities used: JOIN, WHERE, LIKE, GROUP BY, HAVING,
--                    Aggregates (COUNT, SUM, AVG, MAX), ORDER BY
-- =====================================================================

-- Step 2.1: Run and verify the aggregation query
SELECT 
    c.id AS client_id,
    c.name AS client_name,
    c.contact_email,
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

-- Step 2.2: Export query results directly to CSV using COPY
COPY (
    SELECT 
        c.id AS client_id,
        c.name AS client_name,
        c.contact_email,
        COUNT(o.id) AS total_orders,
        SUM(o.total_amount) AS total_spent,
        ROUND(AVG(o.total_amount), 0) AS avg_order_value,
        MAX(o.created_at) AS last_order_date
    FROM Clients c
    JOIN Orders o ON c.id = o.client_id
    WHERE c.contact_email LIKE '%@gmail.com'
    GROUP BY c.id, c.name, c.contact_email
    HAVING COUNT(o.id) >= 2 AND SUM(o.total_amount) >= 2000000
    ORDER BY total_spent DESC
) TO '/exports/client_revenue_summary.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',');
