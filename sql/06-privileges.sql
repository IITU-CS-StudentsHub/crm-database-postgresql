-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 6: Privileges in PostgreSQL
-- =====================================================================

-- ---------------------------------------------------------------------
-- PREPARATION: Verify that tables and roles from Part 5 exist
-- ---------------------------------------------------------------------

-- Check existing CRM tables:
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;

-- Check existing group and user roles:
SELECT 
    r.rolname AS member_user,
    g.rolname AS group_role,
    m.inherit_option AS inherits_privileges
FROM pg_auth_members m
JOIN pg_roles r ON m.member = r.oid
JOIN pg_roles g ON m.roleid = g.oid
WHERE g.rolname IN ('sales_managers', 'analysts')
ORDER BY group_role, member_user;


-- =====================================================================
-- TASK 1: Grant Table-Level DML Privileges to sales_managers
-- Based on Part 0 Q4: Sales Manager has Read-Write access to Clients,
--                     Deals, and Tasks.
-- =====================================================================

GRANT SELECT, INSERT, UPDATE, DELETE ON Clients, Deals, Tasks TO sales_managers;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sales_managers;

-- Verification:
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'sales_managers'
ORDER BY table_name, privilege_type;


-- =====================================================================
-- TASK 2: Grant Table-Level Read-Only Privileges to analysts
-- Based on Part 0 Q4: Analysts have Read-Only access to all business tables
--                     except administrative security tables (Roles,
--                     Permissions, Role_Permissions).
-- =====================================================================

GRANT SELECT ON Clients, Deals, Tasks, Orders, Products, Order_Items, Invoices, Logistics TO analysts;

-- Verification:
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'analysts'
ORDER BY table_name;


-- =====================================================================
-- TASK 3: Column-Level Privilege Configuration
-- Business Rule: Sales managers can view Orders and modify the fulfillment
--                status, but cannot alter total_amount or order_number.
-- Technical Approach: Column-level GRANT (Lecture 6, Slide 10)
-- =====================================================================

GRANT SELECT, UPDATE (status) ON Orders TO sales_managers;

-- Verification:
SELECT grantee, table_name, column_name, privilege_type
FROM information_schema.column_privileges
WHERE table_name = 'orders' AND grantee = 'sales_managers'
ORDER BY column_name, privilege_type;


-- =====================================================================
-- TASK 4: Public Catalog Access with the PUBLIC Keyword
-- Business Rule: Product catalog (iPhone offerings and prices) is public
--                and accessible to all existing and future database roles.
-- Technical Approach: GRANT ... TO PUBLIC (Lecture 6, Slide 12)
-- =====================================================================

GRANT SELECT ON Products TO PUBLIC;

-- Verification:
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE table_name = 'products' AND grantee = 'PUBLIC';


-- =====================================================================
-- TASK 5: Administrative Privilege Delegation with WITH GRANT OPTION
-- Business Rule: Lead business analyst (aily_a) is permitted to read
--                Invoices and delegate this read privilege to other roles.
-- Technical Approach: WITH GRANT OPTION (Lecture 6, Slide 13)
-- =====================================================================

GRANT SELECT ON Invoices TO aily_a WITH GRANT OPTION;

-- Verification:
SELECT grantee, table_name, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE grantee = 'aily_a';


-- =====================================================================
-- TASK 6: Principle of Least Privilege Revocation (REVOKE)
-- Business Rule: Commercial opportunities (Deals) must never be deleted;
--                lost deals should only be updated to 'canceled' status.
-- Technical Approach: REVOKE statement (Lecture 6, Slides 14-15)
-- =====================================================================

REVOKE DELETE ON Deals FROM sales_managers;

-- Verification:
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE table_name = 'deals' AND grantee = 'sales_managers'
ORDER BY privilege_type;


-- =====================================================================
-- TASK 7: Comprehensive Privilege Testing via SET ROLE
-- Systematically verify allowed operations, denied operations, column-level
-- enforcement, and explicit group role assumption.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 7.1. Testing dauren_m (Member of sales_managers, inheriting)
-- ---------------------------------------------------------------------

-- Allowed: Inserting a new CRM task
SET ROLE dauren_m;
SELECT current_user, session_user;
INSERT INTO Tasks (title, assigned_to, created_by, status, due_date, created_at, updated_at) 
VALUES ('Follow up VIP lead', 6, 3, 'pending', '2026-11-01', '2026-10-21', '2026-10-21');
RESET ROLE;

-- Verify inserted task:
SELECT id, title, assigned_to, status FROM Tasks WHERE title = 'Follow up VIP lead';

-- Allowed: Updating order status (Column-level privilege)
SET ROLE dauren_m;
UPDATE Orders SET status = 'shipped' WHERE id = 30;
RESET ROLE;

-- Verify updated order:
SELECT id, order_number, status, total_amount FROM Orders WHERE id = 30;

-- Denied: Updating unauthorized column (total_amount) on Orders
SET ROLE dauren_m;
UPDATE Orders SET total_amount = 0 WHERE id = 30;
RESET ROLE;

-- Denied: Deleting from Deals (REVOKE enforcement)
SET ROLE dauren_m;
DELETE FROM Deals WHERE id = 40;
RESET ROLE;


-- ---------------------------------------------------------------------
-- 7.2. Testing zhanel_a (Member of analysts, non-inheriting)
-- ---------------------------------------------------------------------

-- Denied without SET ROLE analysts (due to WITH INHERIT FALSE):
SET ROLE zhanel_a;
SELECT current_user, session_user;
SELECT count(*) FROM Orders;
RESET ROLE;

-- Allowed after explicitly assuming the analysts group role:
SET ROLE zhanel_a;
SET ROLE analysts;
SELECT current_user, session_user;
SELECT count(*) AS total_orders FROM Orders;
RESET ROLE;

-- Denied: Accessing protected administrative security tables (Roles)
SET ROLE zhanel_a;
SET ROLE analysts;
SELECT * FROM Roles;
RESET ROLE;


-- ---------------------------------------------------------------------
-- 7.3. Testing PUBLIC Access
-- ---------------------------------------------------------------------

-- Allowed: Any user can query Products via PUBLIC grant
SET ROLE zhanel_a;
SELECT count(*) AS public_products_visible FROM Products;
RESET ROLE;


-- ---------------------------------------------------------------------
-- 7.4. Testing WITH GRANT OPTION Delegation
-- ---------------------------------------------------------------------

-- Initially denied: dauren_m cannot read Invoices
SET ROLE dauren_m;
SELECT count(*) FROM Invoices;
RESET ROLE;

-- Delegation: aily_a grants SELECT on Invoices to dauren_m
SET ROLE aily_a;
SELECT current_user;
GRANT SELECT ON Invoices TO dauren_m;
RESET ROLE;

-- Allowed: dauren_m can now read Invoices after delegation
SET ROLE dauren_m;
SELECT count(*) AS invoices_after_delegation FROM Invoices;
RESET ROLE;
