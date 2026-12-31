-- ============================================================================
-- KABEL DXP: AI Talent Matching & Project Management System
-- Script  : 02_schema_ddl.sql
-- Target  : Oracle Database 21c XE | PDB: XEPDB1 | Schema User: kabel_dxp
-- Purpose : Creates all 12 normalized (3NF) tables, Primary Keys, Foreign Keys,
--           UNIQUE, NOT NULL, CHECK constraints, and business-rule triggers
--           in parent-to-child dependency order.
-- ============================================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- ----------------------------------------------------------------------------
-- 1. USERS (Parent table for Admins, Employers/Companies, and Students)
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    user_id        VARCHAR2(20)  CONSTRAINT pk_users PRIMARY KEY,
    email          VARCHAR2(120) CONSTRAINT nn_users_email NOT NULL
                                 CONSTRAINT uq_users_email UNIQUE,
    password_hash  VARCHAR2(255) CONSTRAINT nn_users_pwd NOT NULL,
    user_role      VARCHAR2(20)  CONSTRAINT nn_users_role NOT NULL
                                 CONSTRAINT ck_users_role CHECK (user_role IN ('ADMIN', 'EMPLOYER', 'STUDENT')),
    phone_number   VARCHAR2(25),
    account_status VARCHAR2(20)  DEFAULT 'ACTIVE'
                                 CONSTRAINT nn_users_status NOT NULL
                                 CONSTRAINT ck_users_status CHECK (account_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED')),
    created_at     TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- ----------------------------------------------------------------------------
-- 2. STUDENTS (1:1 profile linked to USERS)
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    student_id            VARCHAR2(20)  CONSTRAINT pk_students PRIMARY KEY,
    user_id               VARCHAR2(20)  CONSTRAINT nn_students_user NOT NULL
                                        CONSTRAINT uq_students_user UNIQUE,
    full_name             VARCHAR2(120) CONSTRAINT nn_students_name NOT NULL,
    institution_name      VARCHAR2(150) CONSTRAINT nn_students_inst NOT NULL,
    field_of_study        VARCHAR2(120) CONSTRAINT nn_students_field NOT NULL,
    year_of_study         VARCHAR2(20)  CONSTRAINT nn_students_year NOT NULL
                                        CONSTRAINT ck_students_year CHECK (year_of_study IN ('YEAR_1', 'YEAR_2', 'YEAR_3', 'YEAR_4', 'POSTGRAD')),
    expected_grad_year    NUMBER(4)     CONSTRAINT nn_students_grad NOT NULL,
    is_seeking_internship NUMBER(1)     DEFAULT 1
                                        CONSTRAINT nn_students_intern NOT NULL
                                        CONSTRAINT ck_students_intern CHECK (is_seeking_internship IN (0, 1)),
    availability_date     DATE,
    bio_summary           VARCHAR2(500),
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users (user_id)
);

-- ----------------------------------------------------------------------------
-- 3. STUDENT_SKILLS (1:M with STUDENTS)
-- ----------------------------------------------------------------------------
CREATE TABLE student_skills (
    skill_id          VARCHAR2(20)  CONSTRAINT pk_student_skills PRIMARY KEY,
    student_id        VARCHAR2(20)  CONSTRAINT nn_ss_student NOT NULL,
    skill_name        VARCHAR2(80)  CONSTRAINT nn_ss_name NOT NULL,
    skill_category    VARCHAR2(20)  CONSTRAINT nn_ss_cat NOT NULL
                                    CONSTRAINT ck_ss_cat CHECK (skill_category IN ('TECHNICAL', 'SOFTWARE', 'SOFT')),
    is_ai_recommended NUMBER(1)     DEFAULT 0
                                    CONSTRAINT nn_ss_ai NOT NULL
                                    CONSTRAINT ck_ss_ai CHECK (is_ai_recommended IN (0, 1)),
    CONSTRAINT fk_ss_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT uq_ss_student_skill UNIQUE (student_id, skill_name)
);

-- ----------------------------------------------------------------------------
-- 4. STUDENT_EXPERIENCES (1:M with STUDENTS)
-- ----------------------------------------------------------------------------
CREATE TABLE student_experiences (
    experience_id     VARCHAR2(20)  CONSTRAINT pk_student_experiences PRIMARY KEY,
    student_id        VARCHAR2(20)  CONSTRAINT nn_se_student NOT NULL,
    experience_type   VARCHAR2(20)  CONSTRAINT nn_se_type NOT NULL
                                    CONSTRAINT ck_se_type CHECK (experience_type IN ('INTERNSHIP', 'CLUB', 'VOLUNTEER', 'WORK', 'COMPETITION')),
    organization_name VARCHAR2(150) CONSTRAINT nn_se_org NOT NULL,
    role_title        VARCHAR2(100) CONSTRAINT nn_se_role NOT NULL,
    description       VARCHAR2(500),
    start_date        DATE          CONSTRAINT nn_se_start NOT NULL,
    end_date          DATE,
    CONSTRAINT fk_se_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT ck_se_dates CHECK (end_date IS NULL OR end_date >= start_date)
);

-- ----------------------------------------------------------------------------
-- 5. COMPANIES (1:1 company profile linked to EMPLOYER USERS)
-- ----------------------------------------------------------------------------
CREATE TABLE companies (
    company_id      VARCHAR2(20)  CONSTRAINT pk_companies PRIMARY KEY,
    user_id         VARCHAR2(20)  CONSTRAINT nn_comp_user NOT NULL
                                  CONSTRAINT uq_comp_user UNIQUE,
    company_name    VARCHAR2(150) CONSTRAINT nn_comp_name NOT NULL,
    registration_no VARCHAR2(50)  CONSTRAINT nn_comp_reg NOT NULL
                                  CONSTRAINT uq_comp_reg UNIQUE,
    company_sector  VARCHAR2(40)  CONSTRAINT nn_comp_sector NOT NULL
                                  CONSTRAINT ck_comp_sector CHECK (company_sector IN ('TECH', 'ENTERPRISE', 'FINANCE', 'CONSULTING', 'STARTUP', 'OTHER')),
    contact_person  VARCHAR2(100) CONSTRAINT nn_comp_person NOT NULL,
    contact_email   VARCHAR2(120) CONSTRAINT nn_comp_email NOT NULL
                                  CONSTRAINT uq_comp_email UNIQUE,
    CONSTRAINT fk_comp_user FOREIGN KEY (user_id) REFERENCES users (user_id)
);

-- ----------------------------------------------------------------------------
-- 6. DXP_PROJECTS (1:M with COMPANIES and scoped by ADMIN USER)
-- ----------------------------------------------------------------------------
CREATE TABLE dxp_projects (
    project_id          VARCHAR2(20)  CONSTRAINT pk_dxp_projects PRIMARY KEY,
    company_id          VARCHAR2(20)  CONSTRAINT nn_proj_comp NOT NULL,
    project_title       VARCHAR2(200) CONSTRAINT nn_proj_title NOT NULL,
    problem_statement   VARCHAR2(1000) CONSTRAINT nn_proj_prob NOT NULL,
    expected_outcome    VARCHAR2(1000) CONSTRAINT nn_proj_out NOT NULL,
    duration_weeks      NUMBER(2)     DEFAULT 10
                                      CONSTRAINT nn_proj_dur NOT NULL
                                      CONSTRAINT ck_proj_dur CHECK (duration_weeks = 10),
    project_status      VARCHAR2(30)  DEFAULT 'OPEN_FOR_SUBMISSION'
                                      CONSTRAINT nn_proj_status NOT NULL
                                      CONSTRAINT ck_proj_status CHECK (project_status IN ('DRAFT', 'OPEN_FOR_SUBMISSION', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    scoped_by_admin_id  VARCHAR2(20)  CONSTRAINT nn_proj_admin NOT NULL,
    submission_deadline TIMESTAMP WITH TIME ZONE CONSTRAINT nn_proj_dead NOT NULL,
    kickoff_date        DATE,
    CONSTRAINT fk_proj_comp  FOREIGN KEY (company_id)         REFERENCES companies (company_id),
    CONSTRAINT fk_proj_admin FOREIGN KEY (scoped_by_admin_id) REFERENCES users (user_id)
);

-- ----------------------------------------------------------------------------
-- 7. PROJECT_REQUIRED_SKILLS (1:M with DXP_PROJECTS)
-- ----------------------------------------------------------------------------
CREATE TABLE project_required_skills (
    mapping_id   VARCHAR2(20) CONSTRAINT pk_proj_req_skills PRIMARY KEY,
    project_id   VARCHAR2(20) CONSTRAINT nn_prs_proj NOT NULL,
    skill_name   VARCHAR2(80) CONSTRAINT nn_prs_name NOT NULL,
    is_mandatory NUMBER(1)    DEFAULT 1
                              CONSTRAINT nn_prs_mand NOT NULL
                              CONSTRAINT ck_prs_mand CHECK (is_mandatory IN (0, 1)),
    CONSTRAINT fk_prs_proj FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT uq_prs_proj_skill UNIQUE (project_id, skill_name)
);

-- ----------------------------------------------------------------------------
-- 8. PROJECT_PROPOSALS (M:N bridge between DXP_PROJECTS and STUDENTS)
-- ----------------------------------------------------------------------------
CREATE TABLE project_proposals (
    proposal_id   VARCHAR2(20)   CONSTRAINT pk_project_proposals PRIMARY KEY,
    project_id    VARCHAR2(20)   CONSTRAINT nn_prop_proj NOT NULL,
    student_id    VARCHAR2(20)   CONSTRAINT nn_prop_stud NOT NULL,
    proposal_text VARCHAR2(1000) CONSTRAINT nn_prop_text NOT NULL,
    prototype_url VARCHAR2(255),
    ai_score      NUMBER(5,2)    CONSTRAINT ck_prop_score CHECK (ai_score BETWEEN 0 AND 100),
    review_status VARCHAR2(20)   DEFAULT 'SUBMITTED'
                                 CONSTRAINT nn_prop_status NOT NULL
                                 CONSTRAINT ck_prop_status CHECK (review_status IN ('SUBMITTED', 'SHORTLISTED', 'ACCEPTED', 'REJECTED')),
    submitted_at  TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_prop_proj FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT fk_prop_stud FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT uq_prop_proj_stud UNIQUE (project_id, student_id)
);

-- ----------------------------------------------------------------------------
-- 9. PROJECT_TEAMS (1:1 assigned squad per DXP_PROJECTS)
-- ----------------------------------------------------------------------------
CREATE TABLE project_teams (
    team_id            VARCHAR2(20)  CONSTRAINT pk_project_teams PRIMARY KEY,
    project_id         VARCHAR2(20)  CONSTRAINT nn_team_proj NOT NULL
                                     CONSTRAINT uq_team_proj UNIQUE,
    team_name          VARCHAR2(100) CONSTRAINT nn_team_name NOT NULL,
    formed_date        DATE          CONSTRAINT nn_team_formed NOT NULL,
    kickoff_meeting_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_team_proj FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id)
);

-- ----------------------------------------------------------------------------
-- 10. PROJECT_TEAM_MEMBERS (M:N bridge between PROJECT_TEAMS and STUDENTS)
-- ----------------------------------------------------------------------------
CREATE TABLE project_team_members (
    member_id         VARCHAR2(20) CONSTRAINT pk_project_team_members PRIMARY KEY,
    team_id           VARCHAR2(20) CONSTRAINT nn_ptm_team NOT NULL,
    student_id        VARCHAR2(20) CONSTRAINT nn_ptm_stud NOT NULL,
    role_designation  VARCHAR2(40) CONSTRAINT nn_ptm_role NOT NULL,
    membership_status VARCHAR2(20) DEFAULT 'ACTIVE'
                                   CONSTRAINT nn_ptm_status NOT NULL
                                   CONSTRAINT ck_ptm_status CHECK (membership_status IN ('ACTIVE', 'INACTIVE', 'REMOVED')),
    joined_at         TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_ptm_team FOREIGN KEY (team_id)    REFERENCES project_teams (team_id),
    CONSTRAINT fk_ptm_stud FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT uq_ptm_team_stud UNIQUE (team_id, student_id)
);

-- ----------------------------------------------------------------------------
-- 11. DXP_WEEKLY_LOGS (Weekly sprint & RAG risk logs per team)
-- ----------------------------------------------------------------------------
CREATE TABLE dxp_weekly_logs (
    log_id              VARCHAR2(20)   CONSTRAINT pk_dxp_weekly_logs PRIMARY KEY,
    team_id             VARCHAR2(20)   CONSTRAINT nn_wl_team NOT NULL,
    student_id          VARCHAR2(20)   CONSTRAINT nn_wl_stud NOT NULL,
    week_number         NUMBER(2)      CONSTRAINT nn_wl_week NOT NULL
                                       CONSTRAINT ck_wl_week CHECK (week_number BETWEEN 1 AND 10),
    tasks_completed     VARCHAR2(1000) CONSTRAINT nn_wl_done NOT NULL,
    tasks_planned       VARCHAR2(1000) CONSTRAINT nn_wl_plan NOT NULL,
    blockers_challenges VARCHAR2(500),
    ai_rag_status       VARCHAR2(10)   CONSTRAINT nn_wl_rag NOT NULL
                                       CONSTRAINT ck_wl_rag CHECK (ai_rag_status IN ('GREEN', 'YELLOW', 'RED')),
    admin_review_status VARCHAR2(20)   DEFAULT 'PENDING'
                                       CONSTRAINT nn_wl_rev NOT NULL
                                       CONSTRAINT ck_wl_rev CHECK (admin_review_status IN ('PENDING', 'REVIEWED', 'FLAGGED')),
    logged_at           TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_wl_team FOREIGN KEY (team_id)    REFERENCES project_teams (team_id),
    CONSTRAINT fk_wl_stud FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT uq_wl_team_week UNIQUE (team_id, week_number)
);

-- ----------------------------------------------------------------------------
-- 12. PROJECT_VIEWS (Analytics tracking with IDENTITY primary key)
-- ----------------------------------------------------------------------------
CREATE TABLE project_views (
    view_id    NUMBER GENERATED BY DEFAULT AS IDENTITY CONSTRAINT pk_project_views PRIMARY KEY,
    project_id VARCHAR2(20) CONSTRAINT nn_pv_proj NOT NULL,
    student_id VARCHAR2(20),
    ip_address VARCHAR2(45) CONSTRAINT nn_pv_ip NOT NULL,
    viewed_at  TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_pv_proj FOREIGN KEY (project_id) REFERENCES dxp_projects (project_id),
    CONSTRAINT fk_pv_stud FOREIGN KEY (student_id) REFERENCES students (student_id)
);

-- ============================================================================
-- BUSINESS RULE TRIGGERS (Referenced in 03_seed_dml.sql comments)
-- ============================================================================

-- Trigger 1 (BR-02): Max 7 TECHNICAL skills per student (ORA-04091 safe)
CREATE OR REPLACE TRIGGER trg_max_tech_skills
FOR INSERT OR UPDATE OF student_id, skill_category ON student_skills
COMPOUND TRIGGER

    TYPE t_student_id_set IS TABLE OF PLS_INTEGER INDEX BY VARCHAR2(36);
    g_student_ids t_student_id_set;

    AFTER EACH ROW IS
    BEGIN
        IF :NEW.skill_category = 'TECHNICAL' AND (
            INSERTING
            OR :OLD.skill_category IS NULL
            OR :OLD.skill_category <> 'TECHNICAL'
            OR :OLD.student_id     <> :NEW.student_id
        ) THEN
            g_student_ids(:NEW.student_id) := 1;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_student_id VARCHAR2(36);
        v_tech_count NUMBER;
    BEGIN
        v_student_id := g_student_ids.FIRST;
        WHILE v_student_id IS NOT NULL LOOP
            SELECT COUNT(*)
            INTO   v_tech_count
            FROM   student_skills
            WHERE  student_id     = v_student_id
              AND  skill_category = 'TECHNICAL';

            IF v_tech_count > 7 THEN
                RAISE_APPLICATION_ERROR(
                    -20001,
                    'A student cannot exceed 7 TECHNICAL skills.'
                );
            END IF;

            v_student_id := g_student_ids.NEXT(v_student_id);
        END LOOP;
        g_student_ids.DELETE;
    END AFTER STATEMENT;

END trg_max_tech_skills;
/

-- Trigger 2 (BR-03): Max 5 ACTIVE members per team (ORA-04091 safe)
CREATE OR REPLACE TRIGGER trg_max_active_team_members
FOR INSERT OR UPDATE OF team_id, membership_status ON project_team_members
COMPOUND TRIGGER

    TYPE t_team_id_set IS TABLE OF PLS_INTEGER INDEX BY VARCHAR2(36);
    g_team_ids t_team_id_set;

    AFTER EACH ROW IS
    BEGIN
        IF :NEW.membership_status = 'ACTIVE' AND (
            INSERTING
            OR :OLD.membership_status IS NULL
            OR :OLD.membership_status <> 'ACTIVE'
            OR :OLD.team_id           <> :NEW.team_id
        ) THEN
            g_team_ids(:NEW.team_id) := 1;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_team_id        VARCHAR2(36);
        v_active_members NUMBER;
    BEGIN
        v_team_id := g_team_ids.FIRST;
        WHILE v_team_id IS NOT NULL LOOP
            SELECT COUNT(*)
            INTO   v_active_members
            FROM   project_team_members
            WHERE  team_id           = v_team_id
              AND  membership_status = 'ACTIVE';

            IF v_active_members > 5 THEN
                RAISE_APPLICATION_ERROR(
                    -20002,
                    'A project team cannot exceed 5 ACTIVE members.'
                );
            END IF;

            v_team_id := g_team_ids.NEXT(v_team_id);
        END LOOP;
        g_team_ids.DELETE;
    END AFTER STATEMENT;

END trg_max_active_team_members;
/