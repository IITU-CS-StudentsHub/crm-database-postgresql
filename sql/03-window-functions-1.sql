-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 3: Window Functions (Part 1)
-- =====================================================================

-- ---------------------------------------------------------------------
-- PREPARATION: Verify active records for analysis
-- ---------------------------------------------------------------------
SELECT count(*) AS total_deals FROM Deals;
SELECT count(*) AS total_orders FROM Orders;


-- =====================================================================
-- QUERY 1: Aggregate Function with OVER () [Global Window]
-- Purpose: Calculate the percentage share of each individual closed deal
--          relative to the total revenue of all closed deals in the company.
-- Window feature: SUM(...) OVER () across the entire dataset.
-- =====================================================================
SELECT 
    d.id AS deal_id,
    c.name AS client_name,
    e.name AS manager_name,
    d.amount,
    SUM(d.amount) OVER () AS total_all_deals,
    ROUND(d.amount * 100.0 / SUM(d.amount) OVER (), 2) AS pct_of_total
FROM Deals d
JOIN Clients c ON d.client_id = c.id
JOIN Employees e ON d.assigned_to = e.id
WHERE d.status = 'closed'
ORDER BY d.amount DESC, d.id;


-- =====================================================================
-- QUERY 2: Aggregate Function with PARTITION BY [Partitioned Average]
-- Purpose: Compare each deal's amount against the average deal amount of the
--          specific sales manager responsible for it, highlighting variance.
-- Window feature: AVG(...) OVER (PARTITION BY assigned_to).
-- =====================================================================
SELECT 
    d.id AS deal_id,
    e.name AS manager_name,
    d.amount AS deal_amount,
    ROUND(AVG(d.amount) OVER (PARTITION BY d.assigned_to), 0) AS manager_avg_deal,
    d.amount - ROUND(AVG(d.amount) OVER (PARTITION BY d.assigned_to), 0) AS diff_from_avg
FROM Deals d
JOIN Employees e ON d.assigned_to = e.id
ORDER BY e.name, d.amount DESC;


-- =====================================================================
-- QUERY 3: Multiple Aggregates with PARTITION BY [Customer Order Profile]
-- Purpose: Display order records alongside the customer's total lifetime
--          order count and cumulative expenditure without collapsing rows.
-- Window feature: COUNT(...) OVER (PARTITION BY client_id) and 
--                 SUM(...) OVER (PARTITION BY client_id).
-- =====================================================================
SELECT 
    o.order_number,
    c.name AS client_name,
    o.total_amount,
    COUNT(o.id) OVER (PARTITION BY o.client_id) AS client_total_orders,
    SUM(o.total_amount) OVER (PARTITION BY o.client_id) AS client_total_spent
FROM Orders o
JOIN Clients c ON o.client_id = c.id
ORDER BY c.name, o.created_at;


-- =====================================================================
-- QUERY 4: Running Total with ORDER BY [Cumulative Revenue Over Time]
-- Purpose: Track progressive corporate revenue growth chronologically from
--          the start of the financial year to the latest order.
-- Window feature: SUM(...) OVER (ORDER BY created_at, id).
-- =====================================================================
SELECT 
    o.order_number,
    o.created_at AS order_date,
    o.total_amount,
    SUM(o.total_amount) OVER (ORDER BY o.created_at, o.id) AS running_revenue
FROM Orders o
ORDER BY o.created_at, o.id;


-- =====================================================================
-- QUERY 5: Ranking with RANK() vs DENSE_RANK() [Price Hierarchy]
-- Purpose: Rank product models by retail price, demonstrating how RANK()
--          leaves gaps after ties while DENSE_RANK() maintains contiguous ranks.
-- Window feature: RANK() OVER (ORDER BY price DESC) vs 
--                 DENSE_RANK() OVER (ORDER BY price DESC).
-- =====================================================================
SELECT 
    id AS product_id,
    name AS product_name,
    price,
    RANK() OVER (ORDER BY price DESC) AS price_rank,
    DENSE_RANK() OVER (ORDER BY price DESC) AS price_dense_rank
