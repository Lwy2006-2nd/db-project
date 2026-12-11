-- ============================================================================
-- KABEL DXP: AI Talent Matching & Project Management System
-- Script  : 02_schema_ddl.sql
-- Author  : Joe Vei Xiang Zu (Role 2 - Data Architect)
-- Target  : Oracle Database 21c XE | PDB: XEPDB1 | Schema User: kabel_dxp
-- Purpose : Creates all 12 normalized (3NF) tables, PK/FK/UNIQUE/CHECK
--           constraints, foreign-key indexes, and PL/SQL business-rule
--           triggers in parent-to-child dependency order.
-- ============================================================================
-- NOTES FOR ROLE 4 (03_seed_dml.sql):
--   1. Run as user kabel_dxp (password: oracle, service: XEPDB1).
--   2. Primary keys (except view_id) are VARCHAR2(36) with DEFAULT RAWTOHEX(SYS_GUID()).
--      You may either supply readable IDs (e.g., 'USR-001' or UUID strings) OR omit
--      the PK column to let Oracle auto-generate a 32-char GUID.
--   3. Oracle 21c has no SQL BOOLEAN column type; boolean flags use NUMBER(1)
--      where 0 = FALSE and 1 = TRUE.
--   4. Insert data in the exact table order below (1 -> 12) to satisfy FKs.
--   5. Active triggers enforce:
--        - Max 7 TECHNICAL skills per student (STUDENT_SKILLS)
--        - Max 5 ACTIVE members per team (PROJECT_TEAM_MEMBERS)
--        - Week 5 & no-RED-flag concurrency rule for 2nd IN_PROGRESS project
--          (insert DXP_WEEKLY_LOGS for a student's 1st project before assigning
--           them to a 2nd concurrent IN_PROGRESS project).
-- ============================================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- ============================================================================
-- SECTION 0: CLEANUP (Safe to re-run on a fresh or existing kabel_dxp schema)
-- ============================================================================
BEGIN
    FOR t IN (
        SELECT table_name
        FROM   user_tables
        WHERE  table_name IN (
            'PROJECT_VIEWS',
            'DXP_WEEKLY_LOGS',
            'PROJECT_TEAM_MEMBERS',
            'PROJECT_TEAMS',
            'PROJECT_PROPOSALS',
            'PROJECT_REQUIRED_SKILLS',
            'DXP_PROJECTS',
            'COMPANIES',
            'STUDENT_EXPERIENCES',
            'STUDENT_SKILLS',
            'STUDENTS',
            'USERS'
        )
    ) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
    END LOOP;
END;
/

-- ============================================================================
-- SECTION 1: TABLE DEFINITIONS (Parent-to-Child Order, 12 Tables in 3NF)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. USERS
-- Central authentication and identity table for all platform actors.
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    user_id        VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    email          VARCHAR2(255)             NOT NULL,
    password_hash  VARCHAR2(255)             NOT NULL,
    user_role      VARCHAR2(20)              DEFAULT 'STUDENT'            NOT NULL,
    phone_number   VARCHAR2(25)              NULL,
    account_status VARCHAR2(20)              DEFAULT 'ACTIVE'             NOT NULL,
    created_at     TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    updated_at     TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_users        PRIMARY KEY (user_id),
    CONSTRAINT uq_users_email  UNIQUE (email),
    CONSTRAINT chk_users_role  CHECK (user_role IN ('STUDENT', 'EMPLOYER', 'ADMIN', 'MENTOR')),
    CONSTRAINT chk_users_stat  CHECK (account_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'ARCHIVED'))
);

-- ----------------------------------------------------------------------------
-- 2. STUDENTS (1:1 with USERS)
-- Academic and career profiles for student talents applying to DXP projects.
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    student_id            VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    user_id               VARCHAR2(36)              NOT NULL,
    full_name             VARCHAR2(150)             NOT NULL,
    institution_name      VARCHAR2(150)             NOT NULL,
    field_of_study        VARCHAR2(100)             NOT NULL,
    year_of_study         VARCHAR2(20)              NOT NULL,
    expected_grad_year    NUMBER(4)                 NOT NULL,
    is_seeking_internship NUMBER(1)                 DEFAULT 0                    NOT NULL,
    availability_date     DATE                      NULL,
    bio_summary           CLOB                      NULL,
    is_archived           NUMBER(1)                 DEFAULT 0                    NOT NULL,
    created_at            TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    updated_at            TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_students          PRIMARY KEY (student_id),
    CONSTRAINT uq_students_user_id  UNIQUE (user_id),
    CONSTRAINT fk_students_user     FOREIGN KEY (user_id) REFERENCES users (user_id),
    CONSTRAINT chk_students_year    CHECK (year_of_study IN ('YEAR_1', 'YEAR_2', 'YEAR_3', 'YEAR_4', 'FRESH_GRADUATE')),
    CONSTRAINT chk_students_grad_yr CHECK (expected_grad_year BETWEEN 2020 AND 2035),
    CONSTRAINT chk_students_intern  CHECK (is_seeking_internship IN (0, 1)),
    CONSTRAINT chk_students_arch    CHECK (is_archived IN (0, 1))
);

-- ----------------------------------------------------------------------------
-- 3. STUDENT_SKILLS (1:N from STUDENTS)
-- Technical, software, and soft skills declared by students or AI-recommended.
-- Max 7 TECHNICAL skills per student is enforced by trg_limit_student_tech_skills.
-- ----------------------------------------------------------------------------
CREATE TABLE student_skills (
    skill_id          VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    student_id        VARCHAR2(36)              NOT NULL,
    skill_name        VARCHAR2(80)              NOT NULL,
    skill_category    VARCHAR2(20)              DEFAULT 'TECHNICAL'          NOT NULL,
    is_ai_recommended NUMBER(1)                 DEFAULT 0                    NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_student_skills      PRIMARY KEY (skill_id),
    CONSTRAINT uq_stud_skills_pair    UNIQUE (student_id, skill_name),
    CONSTRAINT fk_stud_skills_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT chk_stud_skills_cat    CHECK (skill_category IN ('TECHNICAL', 'SOFT', 'SOFTWARE')),
    CONSTRAINT chk_stud_skills_ai     CHECK (is_ai_recommended IN (0, 1))
);

-- ----------------------------------------------------------------------------
-- 4. STUDENT_EXPERIENCES (1:N from STUDENTS)
-- Extracurriculars, leadership roles, part-time jobs, volunteering, internships.
-- ----------------------------------------------------------------------------
CREATE TABLE student_experiences (
    experience_id     VARCHAR2(36)  DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    student_id        VARCHAR2(36)  NOT NULL,
    experience_type   VARCHAR2(30)  DEFAULT 'CLUB'               NOT NULL,
    organization_name VARCHAR2(120) NOT NULL,
    role_title        VARCHAR2(100) NOT NULL,
    description       CLOB          NULL,
    start_date        DATE          NOT NULL,
    end_date          DATE          NULL,
    CONSTRAINT pk_student_experiences PRIMARY KEY (experience_id),
    CONSTRAINT fk_stud_exp_student    FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT chk_stud_exp_type      CHECK (experience_type IN ('CLUB', 'PART_TIME', 'VOLUNTEER', 'INTERNSHIP', 'FREELANCE')),
    CONSTRAINT chk_stud_exp_dates     CHECK (end_date IS NULL OR end_date >= start_date)
);

-- ----------------------------------------------------------------------------
-- 5. COMPANIES (1:1 with USERS)
-- Partner startups, SMEs, and enterprises sponsoring DXP projects.
-- ----------------------------------------------------------------------------
CREATE TABLE companies (
    company_id      VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    user_id         VARCHAR2(36)              NOT NULL,
    company_name    VARCHAR2(150)             NOT NULL,
    registration_no VARCHAR2(50)              NULL,
    company_sector  VARCHAR2(30)              DEFAULT 'TECH'               NOT NULL,
    contact_person  VARCHAR2(100)             NOT NULL,
    contact_email   VARCHAR2(255)             NOT NULL,
    is_archived     NUMBER(1)                 DEFAULT 0                    NOT NULL,
    created_at      TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_companies         PRIMARY KEY (company_id),
    CONSTRAINT uq_companies_user_id UNIQUE (user_id),
    CONSTRAINT fk_companies_user    FOREIGN KEY (user_id) REFERENCES users (user_id),
    CONSTRAINT chk_companies_sector CHECK (company_sector IN ('TECH', 'NON_TECH', 'SME', 'ENTERPRISE')),
    CONSTRAINT chk_companies_arch   CHECK (is_archived IN (0, 1))
);

-- ----------------------------------------------------------------------------
-- 6. DXP_PROJECTS (1:N from COMPANIES, scoped by an ADMIN in USERS)
-- Curated 10-week remote AI/digital automation project opportunities.
-- ----------------------------------------------------------------------------
CREATE TABLE dxp_projects (
    project_id          VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID())  NOT NULL,
    company_id          VARCHAR2(36)              NOT NULL,
    project_title       VARCHAR2(200)             NOT NULL,
    problem_statement   CLOB                      NOT NULL,
    expected_outcome    CLOB                      NOT NULL,
    duration_weeks      NUMBER(2)                 DEFAULT 10                    NOT NULL,
    project_status      VARCHAR2(30)              DEFAULT 'OPEN_FOR_SUBMISSION' NOT NULL,
    scoped_by_admin_id  VARCHAR2(36)              NOT NULL,
    submission_deadline TIMESTAMP WITH TIME ZONE  NOT NULL,
    kickoff_date        DATE                      NULL,
    completed_date      DATE                      NULL,
    is_archived         NUMBER(1)                 DEFAULT 0                     NOT NULL,
    created_at          TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP          NOT NULL,
    updated_at          TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP          NOT NULL,
    CONSTRAINT pk_dxp_projects       PRIMARY KEY (project_id),
    CONSTRAINT fk_projects_company   FOREIGN KEY (company_id) REFERENCES companies (company_id),
    CONSTRAINT fk_projects_admin     FOREIGN KEY (scoped_by_admin_id) REFERENCES users (user_id),
    CONSTRAINT chk_projects_duration CHECK (duration_weeks = 10),
    CONSTRAINT chk_projects_status   CHECK (project_status IN ('OPEN_FOR_SUBMISSION', 'SELECTION_CLOSED', 'IN_PROGRESS', 'COMPLETED', 'ARCHIVED')),
    CONSTRAINT chk_projects_arch     CHECK (is_archived IN (0, 1)),
    CONSTRAINT chk_projects_dates    CHECK (completed_date IS NULL OR kickoff_date IS NULL OR completed_date >= kickoff_date)
);

-- ----------------------------------------------------------------------------
-- 7. PROJECT_REQUIRED_SKILLS (1:N from DXP_PROJECTS)
-- Technical competencies required or recommended for a DXP project.
-- ----------------------------------------------------------------------------
CREATE TABLE project_required_skills (
    mapping_id   VARCHAR2(36)  DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    project_id   VARCHAR2(36)  NOT NULL,
    skill_name   VARCHAR2(80)  NOT NULL,
    is_mandatory NUMBER(1)     DEFAULT 0                    NOT NULL,
    CONSTRAINT pk_project_req_skills  PRIMARY KEY (mapping_id),
    CONSTRAINT uq_proj_req_skill_pair UNIQUE (project_id, skill_name),
    CONSTRAINT fk_req_skills_project  FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT chk_req_skills_mand    CHECK (is_mandatory IN (0, 1))
);

-- ----------------------------------------------------------------------------
-- 8. PROJECT_PROPOSALS (M:N resolution between DXP_PROJECTS and STUDENTS)
-- Student bids with execution plans, prototype URLs, AI scores, and interviews.
-- ----------------------------------------------------------------------------
CREATE TABLE project_proposals (
    proposal_id     VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    project_id      VARCHAR2(36)              NOT NULL,
    student_id      VARCHAR2(36)              NOT NULL,
    proposal_text   CLOB                      NOT NULL,
    prototype_url   VARCHAR2(500)             NULL,
    ai_score        NUMBER(5, 2)              NULL,
    review_status   VARCHAR2(25)              DEFAULT 'SUBMITTED'          NOT NULL,
    interview_notes CLOB                      NULL,
    interview_date  TIMESTAMP WITH TIME ZONE  NULL,
    submitted_at    TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_project_proposals   PRIMARY KEY (proposal_id),
    CONSTRAINT uq_proposals_proj_stud UNIQUE (project_id, student_id),
    CONSTRAINT fk_proposals_project   FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT fk_proposals_student   FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT chk_proposals_ai_score CHECK (ai_score IS NULL OR (ai_score BETWEEN 0.00 AND 100.00)),
    CONSTRAINT chk_proposals_status   CHECK (review_status IN ('SUBMITTED', 'SHORTLISTED', 'INTERVIEWED', 'ACCEPTED', 'REJECTED'))
);

-- ----------------------------------------------------------------------------
-- 9. PROJECT_TEAMS (1:1 with DXP_PROJECTS)
-- Multidisciplinary student squad assigned to execute a DXP project.
-- ----------------------------------------------------------------------------
CREATE TABLE project_teams (
    team_id            VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    project_id         VARCHAR2(36)              NOT NULL,
    team_name          VARCHAR2(100)             NULL,
    formed_date        DATE                      DEFAULT TRUNC(SYSDATE)       NOT NULL,
    kickoff_meeting_at TIMESTAMP WITH TIME ZONE  NULL,
    CONSTRAINT pk_project_teams    PRIMARY KEY (team_id),
    CONSTRAINT uq_teams_project_id UNIQUE (project_id),
    CONSTRAINT fk_teams_project    FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id)
);

-- ----------------------------------------------------------------------------
-- 10. PROJECT_TEAM_MEMBERS (M:N resolution between PROJECT_TEAMS and STUDENTS)
-- Squad roster binding students to teams. Max 5 active members per team and
-- Week 5 concurrency rule are enforced by PL/SQL compound triggers below.
-- ----------------------------------------------------------------------------
CREATE TABLE project_team_members (
    member_id         VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    team_id           VARCHAR2(36)              NOT NULL,
    student_id        VARCHAR2(36)              NOT NULL,
    role_designation  VARCHAR2(50)              DEFAULT 'CONTRIBUTOR'        NOT NULL,
    assigned_at       TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    membership_status VARCHAR2(20)              DEFAULT 'ACTIVE'             NOT NULL,
    CONSTRAINT pk_project_team_members PRIMARY KEY (member_id),
    CONSTRAINT uq_team_members_pair    UNIQUE (team_id, student_id),
    CONSTRAINT fk_team_members_team    FOREIGN KEY (team_id) REFERENCES project_teams (team_id),
    CONSTRAINT fk_team_members_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT chk_team_members_status CHECK (membership_status IN ('ACTIVE', 'COMPLETED', 'WITHDRAWN'))
);

-- ----------------------------------------------------------------------------
-- 11. DXP_WEEKLY_LOGS (1:N from PROJECT_TEAMS and STUDENTS)
-- Weekly Scrum progress logs (Weeks 1-10) with AI RAG health diagnostics.
-- ----------------------------------------------------------------------------
CREATE TABLE dxp_weekly_logs (
    log_id              VARCHAR2(36)              DEFAULT RAWTOHEX(SYS_GUID()) NOT NULL,
    team_id             VARCHAR2(36)              NOT NULL,
    student_id          VARCHAR2(36)              NOT NULL,
    week_number         NUMBER(2)                 NOT NULL,
    tasks_completed     CLOB                      NOT NULL,
    tasks_planned       CLOB                      NOT NULL,
    blockers_challenges CLOB                      NOT NULL,
    ai_rag_status       VARCHAR2(10)              DEFAULT 'GREEN'              NOT NULL,
    ai_sentiment_notes  CLOB                      NULL,
    admin_review_status VARCHAR2(20)              DEFAULT 'PENDING'            NOT NULL,
    submitted_at        TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP         NOT NULL,
    CONSTRAINT pk_dxp_weekly_logs     PRIMARY KEY (log_id),
    CONSTRAINT fk_weekly_logs_team    FOREIGN KEY (team_id) REFERENCES project_teams (team_id),
    CONSTRAINT fk_weekly_logs_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT chk_weekly_logs_week   CHECK (week_number BETWEEN 1 AND 10),
    CONSTRAINT chk_weekly_logs_rag    CHECK (ai_rag_status IN ('GREEN', 'YELLOW', 'RED')),
    CONSTRAINT chk_weekly_logs_review CHECK (admin_review_status IN ('PENDING', 'REVIEWED', 'INTERVENTION_REQUIRED'))
);

-- ----------------------------------------------------------------------------
-- 12. PROJECT_VIEWS (1:N from DXP_PROJECTS, optional FK to STUDENTS)
-- Interaction telemetry capturing project detail page views for conversion KPIs.
-- ----------------------------------------------------------------------------
CREATE TABLE project_views (
    view_id    NUMBER(19)                GENERATED BY DEFAULT AS IDENTITY NOT NULL,
    project_id VARCHAR2(36)              NOT NULL,
    student_id VARCHAR2(36)              NULL,
    ip_address VARCHAR2(45)              NULL,
    viewed_at  TIMESTAMP WITH TIME ZONE  DEFAULT SYSTIMESTAMP             NOT NULL,
    CONSTRAINT pk_project_views      PRIMARY KEY (view_id),
    CONSTRAINT fk_proj_views_project FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT fk_proj_views_student FOREIGN KEY (student_id) REFERENCES students (student_id)
);

-- ============================================================================
-- SECTION 2: FOREIGN KEY & PERFORMANCE INDEXES
-- (Oracle does not auto-index non-unique FK columns.)
-- ============================================================================
CREATE INDEX idx_stud_skills_student  ON student_skills (student_id);
CREATE INDEX idx_stud_exp_student     ON student_experiences (student_id);
CREATE INDEX idx_projects_company     ON dxp_projects (company_id);
CREATE INDEX idx_projects_admin       ON dxp_projects (scoped_by_admin_id);
CREATE INDEX idx_projects_status      ON dxp_projects (project_status);
CREATE INDEX idx_req_skills_project   ON project_required_skills (project_id);
CREATE INDEX idx_proposals_project    ON project_proposals (project_id);
CREATE INDEX idx_proposals_student    ON project_proposals (student_id);
CREATE INDEX idx_team_members_team    ON project_team_members (team_id);
CREATE INDEX idx_team_members_student ON project_team_members (student_id);
CREATE INDEX idx_weekly_logs_team     ON dxp_weekly_logs (team_id, week_number);
CREATE INDEX idx_weekly_logs_student  ON dxp_weekly_logs (student_id);
CREATE INDEX idx_weekly_logs_rag      ON dxp_weekly_logs (ai_rag_status);
CREATE INDEX idx_proj_views_project   ON project_views (project_id);
CREATE INDEX idx_proj_views_student   ON project_views (student_id);

-- ============================================================================
-- SECTION 3: PL/SQL COMPOUND TRIGGERS FOR COMPLEX BUSINESS RULES
-- (Compound triggers avoid Oracle ORA-04091 mutating-table errors.)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Trigger 1 (BR-02): Enforce max 7 TECHNICAL skills per student profile
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_limit_student_tech_skills
FOR INSERT OR UPDATE OF student_id, skill_category ON student_skills
COMPOUND TRIGGER

    TYPE t_student_id_tab IS TABLE OF students.student_id%TYPE INDEX BY PLS_INTEGER;
    g_student_ids t_student_id_tab;

    AFTER EACH ROW IS
    BEGIN
        IF :NEW.skill_category = 'TECHNICAL' THEN
            g_student_ids(g_student_ids.COUNT + 1) := :NEW.student_id;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_tech_count NUMBER;
    BEGIN
        FOR i IN 1 .. g_student_ids.COUNT LOOP
            SELECT COUNT(*)
            INTO   v_tech_count
            FROM   student_skills
            WHERE  student_id     = g_student_ids(i)
              AND  skill_category = 'TECHNICAL';

            IF v_tech_count > 7 THEN
                RAISE_APPLICATION_ERROR(
                    -20001,
                    'BR-02 Violation: Students cannot register more than 7 TECHNICAL skills.'
                );
            END IF;
        END LOOP;
        g_student_ids.DELETE;
    END AFTER STATEMENT;

END trg_limit_student_tech_skills;
/

-- ----------------------------------------------------------------------------
-- Trigger 2 (BR-03): Enforce max 5 ACTIVE student members per project squad
-- (Minimum of 3 members is verified at squad activation / query audit time so
--  members 1 and 2 can be inserted sequentially without premature rejection.)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_validate_team_max_size
FOR INSERT OR UPDATE OF team_id, membership_status ON project_team_members
COMPOUND TRIGGER

    TYPE t_team_id_tab IS TABLE OF project_teams.team_id%TYPE INDEX BY PLS_INTEGER;
    g_team_ids t_team_id_tab;

    AFTER EACH ROW IS
    BEGIN
        IF :NEW.membership_status = 'ACTIVE' THEN
            g_team_ids(g_team_ids.COUNT + 1) := :NEW.team_id;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_active_members NUMBER;
    BEGIN
        FOR i IN 1 .. g_team_ids.COUNT LOOP
            SELECT COUNT(*)
            INTO   v_active_members
            FROM   project_team_members
            WHERE  team_id           = g_team_ids(i)
              AND  membership_status = 'ACTIVE';

            IF v_active_members > 5 THEN
                RAISE_APPLICATION_ERROR(
                    -20002,
                    'BR-03 Violation: A project squad cannot exceed 5 ACTIVE student members.'
                );
            END IF;
        END LOOP;
        g_team_ids.DELETE;
    END AFTER STATEMENT;

END trg_validate_team_max_size;
/

-- ----------------------------------------------------------------------------
-- Trigger 3 (BR-03): Multi-Project Concurrency (The Week 5 Rule)
-- A student can only join a 2nd ACTIVE IN_PROGRESS project if their existing
-- ongoing IN_PROGRESS project(s) have passed Week 5 and have zero RED flags.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_validate_student_concurrency
FOR INSERT OR UPDATE OF student_id, team_id, membership_status ON project_team_members
COMPOUND TRIGGER

    TYPE t_assignment_rec IS RECORD (
        student_id students.student_id%TYPE,
        team_id    project_teams.team_id%TYPE
    );
    TYPE t_assignment_tab IS TABLE OF t_assignment_rec INDEX BY PLS_INTEGER;
    g_assignments t_assignment_tab;

    AFTER EACH ROW IS
    BEGIN
        IF :NEW.membership_status = 'ACTIVE' THEN
            g_assignments(g_assignments.COUNT + 1).student_id := :NEW.student_id;
            g_assignments(g_assignments.COUNT).team_id        := :NEW.team_id;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_target_status    dxp_projects.project_status%TYPE;
        v_other_active_cnt NUMBER;
        v_min_latest_week  NUMBER;
        v_red_flag_cnt     NUMBER;
    BEGIN
        FOR i IN 1 .. g_assignments.COUNT LOOP
            -- Only enforce concurrency when the newly assigned project is IN_PROGRESS
            SELECT dp.project_status
            INTO   v_target_status
            FROM   project_teams pt
            JOIN   dxp_projects  dp ON pt.project_id = dp.project_id
            WHERE  pt.team_id = g_assignments(i).team_id;

            IF v_target_status = 'IN_PROGRESS' THEN
                -- Inspect the student's OTHER active IN_PROGRESS projects
                SELECT COUNT(*),
                       NVL(MIN(max_wk), 0),
                       NVL(SUM(red_cnt), 0)
                INTO   v_other_active_cnt,
                       v_min_latest_week,
                       v_red_flag_cnt
                FROM (
                    SELECT pt.project_id,
                           NVL(MAX(wl.week_number), 0) AS max_wk,
                           SUM(CASE WHEN wl.ai_rag_status = 'RED' THEN 1 ELSE 0 END) AS red_cnt
                    FROM   project_team_members ptm
                    JOIN   project_teams        pt ON ptm.team_id    = pt.team_id
                    JOIN   dxp_projects         dp ON pt.project_id  = dp.project_id
                    LEFT JOIN dxp_weekly_logs   wl ON pt.team_id     = wl.team_id
                    WHERE  ptm.student_id        = g_assignments(i).student_id
                      AND  ptm.team_id          <> g_assignments(i).team_id
                      AND  ptm.membership_status = 'ACTIVE'
                      AND  dp.project_status     = 'IN_PROGRESS'
                    GROUP BY pt.project_id
                );

                IF v_other_active_cnt >= 1 THEN
                    IF v_min_latest_week < 5 THEN
                        RAISE_APPLICATION_ERROR(
                            -20003,
                            'BR-03 Violation: Student is in an active DXP project that has not yet reached Week 5.'
                        );
                    END IF;

                    IF v_red_flag_cnt > 0 THEN
                        RAISE_APPLICATION_ERROR(
                            -20004,
                            'BR-03 Violation: Student active project has RED health flags; concurrent assignment blocked.'
                        );
                    END IF;
                END IF;
            END IF;
        END LOOP;
        g_assignments.DELETE;
    END AFTER STATEMENT;

END trg_validate_student_concurrency;
/

-- ============================================================================
-- SECTION 4: QUICK VERIFICATION SUMMARY
-- ============================================================================
SELECT table_name
FROM   user_tables
ORDER BY table_name;

SELECT trigger_name, table_name, status
FROM   user_triggers
ORDER BY trigger_name;
