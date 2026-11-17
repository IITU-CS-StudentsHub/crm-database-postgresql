-- =====================================================================
-- Advanced Database Theory — Project: CRM Database System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Part 11: Backup, Restoration, and Parity Verification
-- =====================================================================

-- ---------------------------------------------------------------------
-- Task 1: Backup via pg_dump (Custom format + 3 Data Options)
-- ---------------------------------------------------------------------
-- CLI equivalent (run from host terminal):
-- docker exec adb-project pg_dump -U postgres -d crm -F c \
--     --no-owner --no-tablespaces --no-comments -v \
--     -f /exports/crm_backup_pg16.backup

-- ---------------------------------------------------------------------
-- Task 2: Create empty target database & restore via pg_restore
-- ---------------------------------------------------------------------
-- Run individually connected to maintenance database 'postgres':
-- DROP DATABASE IF EXISTS crm_restored WITH (FORCE);
-- CREATE DATABASE crm_restored;

-- CLI equivalent:
-- docker exec adb-project pg_restore -U postgres -d crm_restored -v \
--     /exports/crm_backup_pg16.backup

-- ---------------------------------------------------------------------
-- Task 3: Parity Verification (run identically on 'crm' and 'crm_restored')
-- ---------------------------------------------------------------------

-- 3.1. Compare table list
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- 3.2. Compare row counts across all 12 core tables
SELECT 'clients' AS table_name, COUNT(*) AS row_count FROM Clients
UNION ALL SELECT 'deals', COUNT(*) FROM Deals
UNION ALL SELECT 'employees', COUNT(*) FROM Employees
UNION ALL SELECT 'invoices', COUNT(*) FROM Invoices
UNION ALL SELECT 'logistics', COUNT(*) FROM Logistics
UNION ALL SELECT 'order_items', COUNT(*) FROM Order_Items
UNION ALL SELECT 'orders', COUNT(*) FROM Orders
UNION ALL SELECT 'permissions', COUNT(*) FROM Permissions
UNION ALL SELECT 'products', COUNT(*) FROM Products
UNION ALL SELECT 'role_permissions', COUNT(*) FROM Role_Permissions
UNION ALL SELECT 'roles', COUNT(*) FROM Roles
UNION ALL SELECT 'tasks', COUNT(*) FROM Tasks
ORDER BY table_name;

-- 3.3. Compare sample contents of Deals
SELECT id, client_id, assigned_to, amount, status, created_at, updated_at
FROM Deals
ORDER BY id
LIMIT 15;
