-- =====================================================================
-- Advanced Database Theory — Project: CRM Database System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Part 10: Database Activity Monitoring (pg_stat_statements)
-- =====================================================================

-- Step 1: Configure shared_preload_libraries (requires container restart afterwards)
ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';
-- Terminal: docker restart adb-project

-- Step 2: Verify configuration and install extension
SHOW shared_preload_libraries;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SELECT extname, extversion FROM pg_extension WHERE extname = 'pg_stat_statements';

-- Step 3: Reset statistics & execute CRM workload
SELECT pg_stat_statements_reset();

-- Query A (execute 3 times)
SELECT
    d.id AS deal_id, c.name AS client_name, e.name AS assigned_manager,
    d.amount, d.status, d.created_at
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status IN ('new', 'negotiation')
  AND d.amount BETWEEN 1000000 AND 5000000
ORDER BY d.amount DESC;

-- Query B (execute 2 times)
SELECT
    c.name AS client_name,
    COUNT(o.id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM Clients c
JOIN Orders o ON c.id = o.client_id
GROUP BY c.id, c.name
HAVING SUM(o.total_amount) >= 2000000
ORDER BY total_spent DESC;

-- Query C (execute 2 times)
SELECT
    o.order_number, o.status AS order_status,
    l.delivery_status, l.tracking_number
FROM Orders o
LEFT JOIN Logistics l ON o.id = l.order_id
ORDER BY o.created_at DESC;

-- Step 4: Overview of top statements in crm
SELECT
    queryid, calls,
    ROUND(total_exec_time::numeric, 3) AS total_exec_ms,
    ROUND(mean_exec_time::numeric, 3) AS mean_exec_ms,
    ROUND(min_exec_time::numeric, 3) AS min_exec_ms,
    ROUND(max_exec_time::numeric, 3) AS max_exec_ms,
    rows, shared_blks_hit, shared_blks_read, query
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = 'crm')
ORDER BY total_exec_time DESC
LIMIT 10;

-- Step 5: Detailed single-row analysis for Query A
SELECT
    r.rolname AS user_name,
    d.datname AS database_name,
    s.queryid, s.calls,
    ROUND(s.total_exec_time::numeric, 3) AS total_exec_ms,
    ROUND(s.mean_exec_time::numeric, 3) AS mean_exec_ms,
    ROUND(s.min_exec_time::numeric, 3) AS min_exec_ms,
    ROUND(s.max_exec_time::numeric, 3) AS max_exec_ms,
    ROUND(s.stddev_exec_time::numeric, 3) AS stddev_exec_ms,
    s.rows,
    s.shared_blks_hit, s.shared_blks_read,
    s.shared_blks_dirtied, s.shared_blks_written,
    s.temp_blks_read, s.temp_blks_written,
    s.query
FROM pg_stat_statements s
JOIN pg_roles r ON s.userid = r.oid
JOIN pg_database d ON s.dbid = d.oid
WHERE d.datname = 'crm'
  AND s.query LIKE '%FROM Deals d%'
  AND s.query NOT LIKE '%pg_stat_statements%'
ORDER BY s.calls DESC
LIMIT 1;
