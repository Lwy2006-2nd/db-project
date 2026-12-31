# KABEL DXP — WIA2001 Database Project

Talent marketplace and project-based learning relational database for **KABEL DXP**, designed in Third Normal Form (3NF) with 12 connected tables and implemented on **Oracle Database 21c Express Edition (XE)**. It replaces scattered manual spreadsheets with structured management of user accounts, student skill profiles, verified companies, project scoping, AI-scored proposals, project teams, weekly Red-Amber-Green (RAG) progress logs, and project view analytics.

---

## Team Members (OCC 4, Group 7)

| Full Name | Matric Number |
| :--- | :--- |
| Lee Wuey Yong | `25005996/1` |
| Joe Vei Xiang Zu | `25005754/1` |
| Yew Lienn | `25005862/1` |
| Lim Xuan Ning | `25005597/1` |
| Djasser Liqua Eddine Serdouk | `25066905/1` |

* **Course:** WIA2001 Database (OCC 4)
* **Lecturer:** Dr. Mumtaz Begum Binti Peer Mustafa

---

## Target Environment

* **Database Engine:** Oracle Database 21c Express Edition (XE)
* **Pluggable Database (PDB):** `XEPDB1`
* **Schema Owner / User:** `kabel_dxp` (local setup password: `oracle`)
* **Assigned Privileges:** `CONNECT`, `RESOURCE`, `UNLIMITED TABLESPACE`, `CREATE VIEW`, `CREATE SEQUENCE`, `CREATE SYNONYM`

---

## Database Highlights

* **12 Normalized (3NF) Tables:** `USERS`, `STUDENTS`, `STUDENT_SKILLS`, `STUDENT_EXPERIENCES`, `COMPANIES`, `DXP_PROJECTS`, `PROJECT_REQUIRED_SKILLS`, `PROJECT_PROPOSALS`, `PROJECT_TEAMS`, `PROJECT_TEAM_MEMBERS`, `DXP_WEEKLY_LOGS`, and `PROJECT_VIEWS`.
* **2 Custom PL/SQL Triggers:**
  * `TRG_MAX_TECH_SKILLS` — Caps each student at 7 `TECHNICAL` skills (`ORA-20001`).
  * `TRG_MAX_ACTIVE_TEAM_MEMBERS` — Caps each project team at 5 `ACTIVE` members (`ORA-20002`).
* **57 Seeded Baseline Rows** inserted strictly in parent-to-child foreign-key order.
* **4 Complex Analytical Queries** covering squad workload & RAG audit, skill-match coverage, internship-seeking students with no `RED` RAG logs, and above-average proposal AI scores.
* **7 Negative Integrity Tests** validating `NOT NULL`, `UNIQUE`, `FOREIGN KEY`, `CHECK`, and custom trigger rules, ending with `ROLLBACK;`.

---

## Repository Structure

```text
db-project/
├── docs_and_erd/
├── query_logs_and_screenshots/
│   ├── 04_complex_queries_output.txt
│   └── 05_verification_tests_output.txt
├── sql_scripts/
│   ├── 01_create_user.sql          # Opens XEPDB1 and provisions kabel_dxp user & grants
│   ├── 02_schema_ddl.sql           # Creates 12 tables, constraints, and 2 PL/SQL triggers
│   ├── 03_seed_dml.sql             # Inserts 57 baseline seed rows (parent-to-child)
│   ├── 04_complex_queries.sql      # 4 multi-table analytical SQL queries
│   └── 05_verification_tests.sql   # 7 negative constraint/trigger tests + ROLLBACK
└── README.md
```

---

## Exact Execution Order (01 → 05)

Run the scripts in sequence using **SQL\*Plus**, **SQLcl**, or **Oracle SQL Developer (Desktop / VS Code extension)**:

### 1. Provision the Schema User (as DBA / `SYS` or `SYSTEM`)
```sql
@sql_scripts/01_create_user.sql
```

### 2. Connect as `kabel_dxp` on `XEPDB1` and Build the Schema
```sql
CONNECT kabel_dxp/oracle@localhost:1521/XEPDB1
SET DEFINE OFF
SET SQLBLANKLINES ON
@sql_scripts/02_schema_ddl.sql
```

### 3. Seed Baseline Data (57 Rows Across 12 Tables)
```sql
@sql_scripts/03_seed_dml.sql
```

### 4. Run Complex Analytical Queries
```sql
@sql_scripts/04_complex_queries.sql
```

### 5. Run Constraint & Trigger Verification Tests
```sql
@sql_scripts/05_verification_tests.sql
```

---

## Verification Notes

* **`05_verification_tests.sql`** intentionally triggers the following Oracle errors and executes `ROLLBACK;` at the end so the 57-row baseline remains unchanged:
  * Test 1: `ORA-01400` (`NN_USERS_EMAIL` — `NULL` email)
  * Test 2: `ORA-00001` (`UQ_USERS_EMAIL` — duplicate email)
  * Test 3: `ORA-02291` (`FK_PTM_STUD` — non-existent `student_id`)
  * Test 4: `ORA-02292` (`FK_PROJ_COMP` — deleting parent company with child projects)
  * Test 5: `ORA-02290` (`CK_WL_RAG` — invalid `ai_rag_status = 'PURPLE'`)
  * Test 6: `ORA-20001` (`TRG_MAX_TECH_SKILLS` — 8th `TECHNICAL` skill for `STU-001`)
  * Test 7: `ORA-20002` (`TRG_MAX_ACTIVE_TEAM_MEMBERS` — 6th `ACTIVE` member for `TEAM-001`)
* **AI Use Disclosure:** Full details of AI assistance used during this project are documented in **Appendix 2(b)** of the submitted project report (`OCC4-Group7.pdf`).