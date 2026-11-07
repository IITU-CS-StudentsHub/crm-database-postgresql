-- =====================================================================
-- Advanced Database Theory — Project: CRM Database System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Part 9: System Catalogs and Information Functions
-- =====================================================================

-- Task 1: Current PostgreSQL version
SELECT version();

-- Task 2: Current user & session user
SELECT current_user, session_user;

-- Task 3: Current database name
SELECT current_database();

-- Task 4: Previously created roles and their properties
SELECT
    rolname, rolsuper, rolinherit, rolcreaterole,
    rolcreatedb, rolcanlogin, rolconnlimit, rolvaliduntil
FROM pg_roles
WHERE rolname IN (
    'sales_managers', 'analysts',
    'dauren_m', 'tomiris_m', 'zhanel_a', 'aily_a'
)
ORDER BY rolcanlogin, rolname;

-- Task 5.1: Role memberships (pg_auth_members)
SELECT
    m_role.rolname AS member_user,
    g_role.rolname AS group_role,
    grantor.rolname AS granted_by,
    am.inherit_option,
    am.admin_option
FROM pg_auth_members am
JOIN pg_roles m_role ON am.member = m_role.oid
JOIN pg_roles g_role ON am.roleid = g_role.oid
JOIN pg_roles grantor ON am.grantor = grantor.oid
WHERE g_role.rolname IN ('sales_managers', 'analysts')
ORDER BY group_role, member_user;

-- Task 5.2: Table-level privileges
SELECT grantee, table_name, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE grantee IN (
    'sales_managers', 'analysts',
    'dauren_m', 'tomiris_m', 'zhanel_a', 'aily_a', 'PUBLIC'
)
  AND table_schema = 'public'
ORDER BY grantee, table_name, privilege_type;

-- Task 5.3: Column-level privileges on Orders
SELECT grantee, table_name, column_name, privilege_type
FROM information_schema.column_privileges
WHERE grantee IN (
    'sales_managers', 'analysts',
    'dauren_m', 'tomiris_m', 'zhanel_a', 'aily_a'
)
  AND table_schema = 'public'
  AND table_name = 'orders'
ORDER BY grantee, column_name, privilege_type;

-- Task 6: All tables in the public schema
SELECT schemaname, tablename, tableowner, hasindexes, hastriggers
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- Task 7: Attributes with the NOT NULL constraint (22 attributes)
SELECT
    c.relname AS table_name,
    a.attname AS column_name,
    pg_catalog.format_type(a.atttypid, a.atttypmod) AS data_type,
    a.attnotnull AS is_not_null
FROM pg_catalog.pg_attribute a
JOIN pg_catalog.pg_class c ON a.attrelid = c.oid
JOIN pg_catalog.pg_namespace n ON c.relnamespace = n.oid
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND a.attnum > 0
  AND NOT a.attisdropped
  AND a.attnotnull = true
ORDER BY c.relname, a.attnum;

-- Task 8: Other table-level constraints (30 constraints: 12 PK, 12 FK, 1 UNIQUE, 5 CHECK)
SELECT
    c.relname AS table_name,
    con.conname AS constraint_name,
    CASE con.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'c' THEN 'CHECK'
        ELSE con.contype::text
    END AS constraint_type,
    pg_get_constraintdef(con.oid) AS definition
FROM pg_catalog.pg_constraint con
JOIN pg_catalog.pg_class c ON con.conrelid = c.oid
JOIN pg_catalog.pg_namespace n ON c.relnamespace = n.oid
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
ORDER BY c.relname, con.contype, con.conname;
