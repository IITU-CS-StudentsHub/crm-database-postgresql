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
