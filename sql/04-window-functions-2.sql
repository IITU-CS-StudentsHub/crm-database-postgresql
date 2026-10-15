-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 4: Window Functions 2 (ROWS/RANGE & Value Functions)
-- =====================================================================

-- ---------------------------------------------------------------------
-- PREPARATION: Verify active tables
-- ---------------------------------------------------------------------
SELECT count(*) AS total_orders FROM Orders;
SELECT count(*) AS total_deals FROM Deals;


-- =====================================================================
-- QUERY 1: Aggregate Function with ROWS [3-Order Moving Average]
-- Purpose: Smooth out short-term fluctuations in order sizes by computing
--          a moving average across the current order and the 2 preceding orders.
-- Window feature: AVG(...) OVER (ORDER BY created_at, id 
--                               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW).
-- =====================================================================
SELECT 
    order_number,
    created_at AS order_date,
    total_amount,
    ROUND(AVG(total_amount) OVER (
        ORDER BY created_at, id 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 0) AS moving_avg_3_orders
FROM Orders
ORDER BY created_at, id;


-- =====================================================================
-- QUERY 2: ROWS vs RANGE Comparison on Peer Dates
-- Purpose: Conclusively demonstrate the distinction between physical row frames
--          (ROWS) and logical peer-value frames (RANGE) on identical dates.
-- Window feature: ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW vs 
--                 RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.
-- =====================================================================
SELECT 
    order_number,
    created_at AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY created_at 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS sum_rows,
    SUM(total_amount) OVER (
        ORDER BY created_at 
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS sum_range
FROM Orders
WHERE created_at BETWEEN '2026-02-01' AND '2026-03-01'
ORDER BY created_at, order_number;


-- =====================================================================
-- QUERY 3: RANGE with INTERVAL [Trailing 30-Day Revenue Window]
-- Purpose: Calculate rolling 30-day corporate revenue and order volume for
--          every transaction point, evaluating dynamic monthly momentum.
-- Window feature: SUM(...) OVER (ORDER BY created_at 
--                               RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW).
-- =====================================================================
SELECT 
    order_number,
    created_at AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY created_at 
        RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW
    ) AS revenue_last_30_days,
    COUNT(*) OVER (
        ORDER BY created_at 
        RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW
    ) AS orders_last_30_days
FROM Orders
ORDER BY created_at, id;


-- =====================================================================
-- QUERY 4: LAG() [Customer Purchase Cycle Interval]
-- Purpose: Measure customer purchasing cadence by retrieving the prior order
--          date and calculating the exact days elapsed since the last order.
-- Window feature: LAG(created_at, 1) OVER (PARTITION BY client_id ORDER BY created_at).
-- =====================================================================
SELECT 
    c.name AS client_name,
    o.order_number,
    o.created_at AS current_order_date,
    LAG(o.created_at, 1) OVER (
        PARTITION BY o.client_id 
        ORDER BY o.created_at
    ) AS prev_order_date,
    o.created_at - LAG(o.created_at, 1) OVER (
        PARTITION BY o.client_id 
        ORDER BY o.created_at
    ) AS days_since_last_order
FROM Orders o
JOIN Clients c ON o.client_id = c.id
WHERE o.client_id IN (2, 3, 4)
ORDER BY c.name, o.created_at;


-- =====================================================================
-- QUERY 5: LEAD() [Sales Deal Progression & Growth Analysis]
-- Purpose: Compare each sales deal against the manager's subsequent chronological
--          deal to analyze deal-size momentum and growth trend.
-- Window feature: LEAD(amount, 1) OVER (PARTITION BY assigned_to ORDER BY created_at, id).
-- =====================================================================
SELECT 
    e.name AS manager_name,
    d.id AS deal_id,
    d.created_at AS deal_date,
    d.amount AS current_deal_amount,
    LEAD(d.amount, 1) OVER (
        PARTITION BY d.assigned_to 
        ORDER BY d.created_at, d.id
    ) AS next_deal_amount,
    LEAD(d.amount, 1) OVER (
        PARTITION BY d.assigned_to 
        ORDER BY d.created_at, d.id
    ) - d.amount AS diff_to_next_deal
FROM Deals d
JOIN Employees e ON d.assigned_to = e.id
WHERE d.assigned_to = 4
ORDER BY d.created_at, d.id;


-- =====================================================================
-- QUERY 6: FIRST_VALUE() [First Product Purchased per Customer]
-- Purpose: Identify the initial iPhone product model that introduced each
--          customer to the business across their lifetime purchasing history.
-- Window feature: FIRST_VALUE(p.name) OVER (PARTITION BY o.client_id 
--                                          ORDER BY o.created_at ASC, oi.id ASC).
-- =====================================================================
SELECT DISTINCT
    c.name AS client_name,
    FIRST_VALUE(p.name) OVER (
        PARTITION BY o.client_id 
        ORDER BY o.created_at ASC, oi.id ASC
    ) AS first_purchased_product,
    FIRST_VALUE(o.created_at) OVER (
        PARTITION BY o.client_id 
        ORDER BY o.created_at ASC, oi.id ASC
    ) AS first_purchase_date
FROM Orders o
JOIN Clients c ON o.client_id = c.id
JOIN Order_Items oi ON o.id = oi.order_id
JOIN Products p ON oi.product_id = p.id
ORDER BY client_name;


-- =====================================================================
-- QUERY 7: LAST_VALUE() with UNBOUNDED FOLLOWING [Latest Deal Status]
-- Purpose: Extract the ultimate chronological status of each customer's deal,
--          illustrating why the default frame must be extended to UNBOUNDED FOLLOWING.
-- Window feature: LAST_VALUE(d.status) OVER (PARTITION BY d.client_id ORDER BY d.created_at, d.id
--                 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING).
-- =====================================================================
SELECT 
    c.name AS client_name,
    d.id AS deal_id,
    d.created_at AS deal_date,
    d.status AS deal_status,
    LAST_VALUE(d.status) OVER (
        PARTITION BY d.client_id 
        ORDER BY d.created_at, d.id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS latest_deal_status
FROM Deals d
JOIN Clients c ON d.client_id = c.id
WHERE d.client_id IN (1, 5, 7)
ORDER BY c.name, d.created_at, d.id;


-- =====================================================================
-- QUERY 8: NTH_VALUE() [Second Highest Deal per Sales Representative]
-- Purpose: Retrieve each sales manager's second highest deal amount to evaluate
--          consistency beyond their single peak contract.
-- Window feature: NTH_VALUE(amount, 2) OVER (PARTITION BY assigned_to ORDER BY amount DESC
--                 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING).
-- =====================================================================
SELECT DISTINCT
    e.name AS manager_name,
    MAX(d.amount) OVER (PARTITION BY d.assigned_to) AS highest_deal,
    NTH_VALUE(d.amount, 2) OVER (
        PARTITION BY d.assigned_to 
        ORDER BY d.amount DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS second_highest_deal
FROM Deals d
JOIN Employees e ON d.assigned_to = e.id
ORDER BY manager_name;
