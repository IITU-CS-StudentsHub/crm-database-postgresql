-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Project Part 5: Roles in PostgreSQL
-- =====================================================================

-- ---------------------------------------------------------------------
-- CLEANUP (for idempotent execution)
-- ---------------------------------------------------------------------
DROP ROLE IF EXISTS dauren_m, tomiris_m, zhanel_a, aily_a;
DROP ROLE IF EXISTS sales_managers, analysts;


-- =====================================================================
-- TASK 1: Create at least 2 different group roles with differing properties
-- Note: Derived from Project Part 0 (Task 4) specifications:
--       - sales_managers: inherited privileges, connection limit 20
--       - analysts: explicit NOINHERIT, CREATEDB enabled, connection limit 5,
--                   and validity timestamp.
-- =====================================================================

-- 1. Group role 1: Sales Managers
CREATE ROLE sales_managers WITH 
    NOLOGIN 
    INHERIT 
    NOCREATEDB 
    NOCREATEROLE 
    CONNECTION LIMIT 20;

-- 2. Group role 2: Analysts
CREATE ROLE analysts WITH 
    NOLOGIN 
    NOINHERIT 
    CREATEDB 
    NOCREATEROLE 
    CONNECTION LIMIT 5 
    VALID UNTIL '2027-12-31 23:59:59';


-- =====================================================================
-- TASK 2: For each group role create at least 2 user roles as a member
-- Note: User roles utilize diverse options (LOGIN, PASSWORD, VALID UNTIL,
--       CONNECTION LIMIT, CREATEDB, IN ROLE vs GRANT ... TO).
-- =====================================================================

-- 2.1. Members of sales_managers:
-- User 1: Created with IN ROLE clause and validity date
CREATE ROLE dauren_m WITH 
    LOGIN 
    PASSWORD 'DaurenSales2026!' 
    VALID UNTIL '2027-06-30 23:59:59' 
    CONNECTION LIMIT 5 
    IN ROLE sales_managers;

-- User 2: Created independently, then granted group membership via GRANT statement
CREATE ROLE tomiris_m WITH 
    LOGIN 
    PASSWORD 'TomirisSales2026!' 
    CONNECTION LIMIT 3;

GRANT sales_managers TO tomiris_m;


-- 2.2. Members of analysts:
-- User 3: Created with explicit non-inheriting membership (requires SET ROLE analysts)
CREATE ROLE zhanel_a WITH 
    LOGIN 
    PASSWORD 'ZhanelData2026!' 
    VALID UNTIL '2027-12-31 23:59:59' 
    CONNECTION LIMIT 2;

GRANT analysts TO zhanel_a WITH INHERIT FALSE;

-- User 4: Created with elevated CREATEDB privilege
CREATE ROLE aily_a WITH 
    LOGIN 
    PASSWORD 'AilyBusiness2026!' 
    CREATEDB 
    IN ROLE analysts;


-- =====================================================================
-- TASK 3: Modify user role properties (ALTER ROLE)
-- =====================================================================

-- Increase connection limit for dauren_m
ALTER ROLE dauren_m CONNECTION LIMIT 10;


-- =====================================================================
-- TASK 4: Check information about created roles
-- =====================================================================

-- 4.1. Basic role existence check
SELECT rolname 
FROM pg_roles 
WHERE rolname IN ('sales_managers', 'analysts', 'dauren_m', 'tomiris_m', 'zhanel_a', 'aily_a')
ORDER BY rolname;

-- 4.2. Detailed role attributes verification
SELECT 
    rolname, 
    rolcanlogin, 
    rolconnlimit, 
    rolvaliduntil, 
    rolcreatedb, 
    rolinherit
FROM pg_roles
WHERE rolname IN ('sales_managers', 'analysts', 'dauren_m', 'tomiris_m', 'zhanel_a', 'aily_a')
ORDER BY rolcanlogin, rolname;

-- 4.3. Group membership and inheritance verification
SELECT 
    r.rolname AS member_user,
    g.rolname AS group_role,
    r.rolinherit
FROM pg_auth_members m
JOIN pg_roles r ON m.member = r.oid
JOIN pg_roles g ON m.roleid = g.oid
WHERE g.rolname IN ('sales_managers', 'analysts')
ORDER BY group_role, member_user;
