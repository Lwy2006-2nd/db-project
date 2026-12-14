-- ============================================================================
-- KABEL DXP: AI Talent Matching & Project Management System
-- Script  : 05_verification_tests.sql
-- Target  : Oracle Database 21c XE | PDB: XEPDB1 | Schema User: kabel_dxp
-- Purpose : Task 14 — Negative constraint & business-rule trigger verification
--           tests (NOT NULL, UNIQUE, FOREIGN KEY, CHECK, and custom triggers).
--           Every test block below is EXPECTED to fail with its specific error.
-- ============================================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;
SET SERVEROUTPUT ON;

-- ----------------------------------------------------------------------------
-- Test 1: NOT NULL Constraint Violation
-- Expected Error: ORA-01400: cannot insert NULL into ("KABEL_DXP"."USERS"."EMAIL")
-- ----------------------------------------------------------------------------
PROMPT === TEST 1: NOT NULL Constraint (Inserting NULL email into USERS) ===
INSERT INTO users (user_id, email, password_hash, user_role)
VALUES ('USR-TST-01', NULL, 'hash_test_01', 'STUDENT');

-- ----------------------------------------------------------------------------
-- Test 2: UNIQUE Constraint Violation
-- Expected Error: ORA-00001: unique constraint (KABEL_DXP.UQ_USERS_EMAIL) violated
-- ----------------------------------------------------------------------------
PROMPT === TEST 2: UNIQUE Constraint (Inserting duplicate email into USERS) ===
INSERT INTO users (user_id, email, password_hash, user_role)
SELECT 'USR-TST-02', email, 'hash_test_02', 'STUDENT'
FROM   users
WHERE  ROWNUM = 1;

-- ----------------------------------------------------------------------------
-- Test 3: FOREIGN KEY Constraint Violation (Orphan Child Insert)
-- Expected Error: ORA-02291: integrity constraint (KABEL_DXP.FK_PTM_STUD) violated - parent key not found
-- ----------------------------------------------------------------------------
PROMPT === TEST 3: FOREIGN KEY Constraint (Invalid student_id in PROJECT_TEAM_MEMBERS) ===
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES (
    'MEM-TST-01',
    (SELECT MIN(team_id) FROM project_teams),
    'STU-NONEXISTENT',
    'CONTRIBUTOR',
    'ACTIVE'
);

-- ----------------------------------------------------------------------------
-- Test 4: FOREIGN KEY Constraint Violation (Parent Delete with Active Children)
-- Expected Error: ORA-02292: integrity constraint (KABEL_DXP.FK_PROJ_COMP) violated - child record found
-- ----------------------------------------------------------------------------
PROMPT === TEST 4: FOREIGN KEY Constraint (Deleting parent COMPANY with child projects) ===
DELETE FROM companies
WHERE company_id = (
    SELECT MIN(company_id) FROM dxp_projects
);

-- ----------------------------------------------------------------------------
-- Test 5: CHECK Constraint Violation
-- Expected Error: ORA-02290: check constraint (KABEL_DXP.CK_WL_RAG) violated
-- ----------------------------------------------------------------------------
PROMPT === TEST 5: CHECK Constraint (Invalid ai_rag_status in DXP_WEEKLY_LOGS) ===
INSERT INTO dxp_weekly_logs (
    log_id, team_id, student_id, week_number,
    tasks_completed, tasks_planned, ai_rag_status
)
VALUES (
    'LOG-TST-01',
    (SELECT MIN(team_id) FROM project_teams),
    (SELECT MIN(student_id) FROM students),
    9,
    'Completed test task.',
    'Planned next task.',
    'PURPLE'
);

-- ----------------------------------------------------------------------------
-- Test 6: Custom Trigger Violation (Max 7 TECHNICAL Skills per Student)
-- Note: STU-001 already has 3 TECHNICAL skills in 03_seed_dml.sql.
--       We insert 4 more to reach the limit of 7, then attempt an 8th.
-- Expected Error on 8th skill: ORA-20001: A student cannot exceed 7 TECHNICAL skills.
-- ----------------------------------------------------------------------------
PROMPT === TEST 6: TRIGGER Constraint (Exceeding 7 TECHNICAL skills for STU-001) ===
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-TST-04', 'STU-001', 'Docker', 'TECHNICAL', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-TST-05', 'STU-001', 'Kubernetes', 'TECHNICAL', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-TST-06', 'STU-001', 'FastAPI', 'TECHNICAL', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-TST-07', 'STU-001', 'PostgreSQL', 'TECHNICAL', 0);

-- Attempt 8th TECHNICAL skill (MUST FAIL with ORA-20001)
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-TST-08', 'STU-001', 'PyTorch', 'TECHNICAL', 0);

-- ----------------------------------------------------------------------------
-- Test 7: Custom Trigger Violation (Max 5 ACTIVE Members per Project Team)
-- Note: TEAM-001 already has 3 ACTIVE members (STU-001..003) in 03_seed_dml.sql.
--       We add STU-004 and STU-005 to reach 5 ACTIVE members, then attempt a 6th (STU-006).
-- Expected Error on 6th member: ORA-20002: A project team cannot exceed 5 ACTIVE members.
-- ----------------------------------------------------------------------------
PROMPT === TEST 7: TRIGGER Constraint (Exceeding 5 ACTIVE members in TEAM-001) ===
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-TST-04', 'TEAM-001', 'STU-004', 'BACKEND_DEV', 'ACTIVE');

INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-TST-05', 'TEAM-001', 'STU-005', 'ML_ENGINEER', 'ACTIVE');

-- Attempt 6th ACTIVE member on TEAM-001 (MUST FAIL with ORA-20002)
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-TST-06', 'TEAM-001', 'STU-006', 'QA_TESTER', 'ACTIVE');

ROLLBACK; 
