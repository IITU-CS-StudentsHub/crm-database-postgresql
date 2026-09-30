-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 2: PostgreSQL with JSON format
-- =====================================================================

-- ---------------------------------------------------------------------
-- PREPARATION: Verify source tables for JSON exports
-- ---------------------------------------------------------------------

SELECT count(*) AS total_products FROM Products;
SELECT count(*) AS total_orders FROM Orders;


-- =====================================================================
-- EXPORT 1 (Novikov Maxim): Product Catalog to Line-Delimited JSON (NDJSON)
-- Business Goal: E-commerce and catalog integration team requested a
-- lightweight streamable JSON export of all current iPhone inventory items
-- with unit prices in KZT, sorted from premium to entry-level models.
-- Technical Approach: row_to_json() function (Lecture 2, Slide 21-23)
-- =====================================================================

-- Step 1.1: Run and verify the row_to_json query
SELECT row_to_json(p) 
FROM (
    SELECT 
        id AS product_id, 
        name AS product_name, 
        price AS unit_price_kzt 
    FROM Products 
    ORDER BY price DESC
) p;

-- Step 1.2: Export individual JSON rows directly to file using COPY
COPY (
    SELECT row_to_json(p) 
    FROM (
        SELECT 
            id AS product_id, 
            name AS product_name, 
            price AS unit_price_kzt 
        FROM Products 
        ORDER BY price DESC
    ) p
) TO '/exports/products_catalog.json';


-- =====================================================================
-- EXPORT 2 (Akhanov Alisher): Full Orders & Logistics to Single JSON Array
-- Business Goal: External logistics and audit department requested a
-- consolidated hierarchical snapshot of all company orders, including
-- customer identity, contact information, order totals, and fulfillment
-- tracking status aggregated into a single root JSON document.
-- Technical Approach: array_to_json(array_agg(row_to_json(I))) with
--                     CREATE TABLE AS SELECT (Lecture 2, Slides 24-28)
-- =====================================================================

-- Step 2.1: Clean up any previous export table
DROP TABLE IF EXISTS Export_Orders_JSON;

-- Step 2.2: Aggregate full relational query into a single-row JSON table
CREATE TABLE Export_Orders_JSON AS
SELECT array_to_json(array_agg(row_to_json(I))) AS json_data
FROM (
    SELECT 
        o.order_number,
        c.name AS client_name,
        c.contact_email,
        o.total_amount AS total_kzt,
        o.status AS order_status,
        o.created_at AS order_date,
        COALESCE(l.delivery_status, 'not_dispatched') AS delivery_status,
        l.tracking_number
    FROM Orders o
    JOIN Clients c ON o.client_id = c.id
    LEFT JOIN Logistics l ON o.id = l.order_id
    ORDER BY o.id
) I;

-- Step 2.3: Verify the aggregated JSON record in the database
SELECT * FROM Export_Orders_JSON;

-- Step 2.4: Export the single JSON document using COPY
COPY (SELECT * FROM Export_Orders_JSON) TO '/exports/orders_structured.json';
