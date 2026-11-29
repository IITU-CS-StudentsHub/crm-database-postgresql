# CRM Database System (PostgreSQL 16)

End-to-end **Customer Relationship Management (CRM)** relational database built on **PostgreSQL 16** for the **Advanced Database Theory** course at the **International Information Technology University (IITU)**, Almaty, 2026.

- **Authors:** Maxim Novikov, Alisher Akhanov
- **Group:** IT3-2304
- **Lecturer:** L. A. Kozina
- **Stack:** PostgreSQL 16 (`postgres:16-alpine`), pgAdmin 4 Web (`dpage/pgadmin4:8.11` with native PG 16.4 tools), Docker Compose

---

## Architecture & ER Diagram (3NF)

The database models an electronics retail enterprise (Apple iPhone product lines in KZT &#8376;) across **12 normalized tables (3NF)**, enforced by **30 constraints** (12 PK, 12 FK, 1 UNIQUE, 5 CHECK) and **22 `NOT NULL` attributes**:

![Relational ER Diagram](docs/er_diagram.png)

---

## Repository Structure

```text
crm-database-postgresql/
├── db/
│   ├── docker-compose.yml       # PostgreSQL 16 + pgAdmin 4 Web (port 5050)
│   ├── init/
│   │   ├── 01-schema.sql        # 12-table 3NF DDL
│   │   └── 02-seed.sql          # 245+ consistent KZT records
│   └── pgadmin/
│       └── servers.json         # Pre-configured Docker server entry
├── sql/
│   ├── 00-schema-and-seed.sql   # Part 0: DDL + seed data
│   ├── 01-csv-export.sql        # Part 1: COPY to CSV exports
│   ├── 02-json-export.sql       # Part 2: NDJSON & nested JSON array exports
│   ├── 03-window-functions-1.sql# Part 3: 8 aggregate & ranking window queries
│   ├── 04-window-functions-2.sql# Part 4: 8 ROWS/RANGE/INTERVAL & value queries
│   ├── 05-roles.sql             # Part 5: Group/user roles & ALTER ROLE
│   ├── 06-privileges.sql        # Part 6: GRANT, column-level, PUBLIC, REVOKE, SET ROLE
│   ├── 07-transactions.sql      # Part 7: COMMIT, SAVEPOINT recovery, ROLLBACK
│   ├── 08-indexes.sql           # Part 8: Composite, covering & partial indexes + EXPLAIN ANALYZE
│   ├── 09-system-catalogs.sql   # Part 9: System catalogs & information functions
│   ├── 10-activity-monitoring.sql # Part 10: pg_stat_statements configuration & profiling
│   └── 11-backup-and-recovery.sql # Part 11: pg_dump / pg_restore & parity verification
├── exports/
│   ├── active_deals_pipeline.csv
│   ├── client_revenue_summary.csv
│   ├── products_catalog.json
│   ├── orders_structured.json
│   └── crm_backup_pg16.backup   # PostgreSQL 16 Custom-format archive
└── docs/
    ├── er_diagram.png
    ├── hero_postgresql_crm.jpg
    ├── Novikov_Akhanov_Final_Project_Presentation.pptx
    └── Novikov_Akhanov_Final_Project_Report.docx
```

---

## Quick Start

1. **Start PostgreSQL 16 and pgAdmin 4 Web:**
   ```bash
   cd db
   docker compose up -d
   ```
   - **PostgreSQL 16:** `localhost:5432` (`user: postgres`, `password: postgres`, `db: crm`)
   - **pgAdmin 4 Web:** [http://localhost:5050](http://localhost:5050) *(auto-registered server, native PG 16.4 `pg_dump`/`pg_restore`)*

2. **Run any stage SQL script directly:**
   ```bash
   docker exec -i adb-project psql -U postgres -d crm < sql/03-window-functions-1.sql
   ```

3. **Verify backup restoration:**
   ```bash
   docker exec adb-project psql -U postgres -d postgres -c "CREATE DATABASE crm_restored;"
   docker exec adb-project pg_restore -U postgres -d crm_restored -v /exports/crm_backup_pg16.backup
   ```

---

## Project Stages Covered (Parts 0–11)

| Part | Topic | Key Highlights |
|---|---|---|
| **0** | Database Implementation | 12 tables in 3NF, ER diagram, 2 user groups, threat model (Audit Triggers + RLS) |
| **1** | PostgreSQL with CSV | 2 filtered/aggregated `COPY ... FORMAT csv` exports verified in Microsoft Excel |
| **2** | PostgreSQL with JSON | Line-delimited JSON (`row_to_json`) + nested array (`array_to_json(array_agg(...))`) |
| **3** | Window Functions (1) | 8 queries: `OVER()`, `PARTITION BY`, `ORDER BY`, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `NTILE(4)`, `CUME_DIST`, `PERCENT_RANK` |
| **4** | Window Functions (2) | 8 queries: `ROWS` vs `RANGE`, 30-day `INTERVAL`, `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, `NTH_VALUE` |
| **5** | Roles | 2 group roles (`sales_managers`, `analysts`), 4 login users, `WITH INHERIT FALSE`, `ALTER ROLE` |
| **6** | Privileges | Table DML, sequence `USAGE`, column-level `UPDATE(status)`, `PUBLIC`, `WITH GRANT OPTION`, `REVOKE`, `SET ROLE` |
| **7** | Transactions | Multi-table `COMMIT`, FK-error recovery via `SAVEPOINT`/`ROLLBACK TO SAVEPOINT`, full `ROLLBACK` |
| **8** | Indexes | 5 queries evaluated with `EXPLAIN ANALYZE` (composite, covering `INCLUDE`, partial `WHERE status='closed'`) |
| **9** | System Catalogs | `version()`, `pg_roles`, `pg_auth_members`, `pg_tables`, `pg_attribute.attnotnull` (22), `pg_constraint` (30) |
| **10** | Activity Monitoring | `shared_preload_libraries` + `pg_stat_statements` workload profiling (92.4% RAM buffer hit ratio) |
| **11** | Backup & Recovery | Custom-format `pg_dump` (`--no-owner`, `--no-tablespaces`, `--no-comments`) + `pg_restore` + 100% parity check |
