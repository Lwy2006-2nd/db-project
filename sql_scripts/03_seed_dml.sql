-- ============================================================================
-- KABEL DXP: AI Talent Matching & Project Management System
-- Script  : 03_seed_dml.sql
-- Target  : Oracle Database 21c XE | PDB: XEPDB1 | Schema User: kabel_dxp
-- Purpose : Seeds realistic sample data across all 12 normalized (3NF) tables
--           in parent-to-child FK dependency order and provides sample DML
--           (INSERT / UPDATE / DELETE) operations.
-- ============================================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- ----------------------------------------------------------------------------
-- 1. USERS (Admins, Companies, Students)
-- ----------------------------------------------------------------------------
INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-ADM-01', 'admin1@kabeldxp.my', 'hash_adm_01', 'ADMIN', '+60123001001', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-CMP-01', 'talent@nucleusadvisory.my', 'hash_cmp_01', 'EMPLOYER', '+60123002001', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-CMP-02', 'hr@nexafintech.my', 'hash_cmp_02', 'EMPLOYER', '+60123002002', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-01', 'wueyyong@siswa.um.edu.my', 'hash_stu_01', 'STUDENT', '+60123003001', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-02', 'joe.zu@siswa.um.edu.my', 'hash_stu_02', 'STUDENT', '+60123003002', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-03', 'lienn.tan@siswa.um.edu.my', 'hash_stu_03', 'STUDENT', '+60123003003', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-04', 'xuanning.lim@siswa.um.edu.my', 'hash_stu_04', 'STUDENT', '+60123003004', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-05', 'liwa.ahmad@siswa.um.edu.my', 'hash_stu_05', 'STUDENT', '+60123003005', 'ACTIVE');

INSERT INTO users (user_id, email, password_hash, user_role, phone_number, account_status)
VALUES ('USR-STU-06', 'arif.hassan@siswa.um.edu.my', 'hash_stu_06', 'STUDENT', '+60123003006', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 2. STUDENTS (1:1 with STUDENT USERS)
-- ----------------------------------------------------------------------------
INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-001', 'USR-STU-01', 'Lee Wuey Yong', 'Universiti Malaya', 'Computer Science (AI)',
    'YEAR_2', 2028, 1, DATE '2027-01-15', 'AI and full-stack automation student focused on data pipelines and security.'
);

INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-002', 'USR-STU-02', 'Joe Vei Xiang Zu', 'Universiti Malaya', 'Computer Science (Data Science)',
    'YEAR_2', 2028, 1, DATE '2027-01-15', 'Data architecture and relational modeling enthusiast.'
);

INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-003', 'USR-STU-03', 'Lienn Tan', 'Universiti Malaya', 'Information Systems',
    'YEAR_2', 2028, 0, DATE '2027-02-01', 'UI/UX workflow designer and system analyst.'
);

INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-004', 'USR-STU-04', 'Xuan Ning Lim', 'Universiti Malaya', 'Software Engineering',
    'YEAR_2', 2028, 1, DATE '2027-01-20', 'Backend API and agile delivery contributor.'
);

INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-005', 'USR-STU-05', 'Liwa Ahmad', 'Universiti Malaya', 'Computer Science (AI)',
    'YEAR_2', 2028, 1, DATE '2027-01-15', 'Applied machine learning and analytics builder.'
);

INSERT INTO students (
    student_id, user_id, full_name, institution_name, field_of_study,
    year_of_study, expected_grad_year, is_seeking_internship, availability_date, bio_summary
) VALUES (
    'STU-006', 'USR-STU-06', 'Arif Hassan', 'Universiti Malaya', 'Computer Network',
    'YEAR_3', 2027, 1, DATE '2027-01-10', 'Cloud networking and automation specialist.'
);

-- ----------------------------------------------------------------------------
-- 3. STUDENT_SKILLS (Max 7 TECHNICAL skills per student enforced by trigger)
-- ----------------------------------------------------------------------------
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-001', 'STU-001', 'Python', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-002', 'STU-001', 'SQL', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-003', 'STU-001', 'Machine Learning', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-004', 'STU-001', 'GitHub', 'SOFTWARE', 0);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-005', 'STU-001', 'Team Leadership', 'SOFT', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-006', 'STU-002', 'SQL', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-007', 'STU-002', 'Python', 'TECHNICAL', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-008', 'STU-003', 'SQL', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-009', 'STU-003', 'Figma', 'SOFTWARE', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-010', 'STU-004', 'Python', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-011', 'STU-004', 'Java', 'TECHNICAL', 0);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-012', 'STU-005', 'Python', 'TECHNICAL', 1);
INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-013', 'STU-005', 'Machine Learning', 'TECHNICAL', 1);

INSERT INTO student_skills (skill_id, student_id, skill_name, skill_category, is_ai_recommended)
VALUES ('SKL-014', 'STU-006', 'SQL', 'TECHNICAL', 0);

-- ----------------------------------------------------------------------------
-- 4. STUDENT_EXPERIENCES
-- ----------------------------------------------------------------------------
INSERT INTO student_experiences (
    experience_id, student_id, experience_type, organization_name, role_title, description, start_date, end_date
) VALUES (
    'EXP-001', 'STU-001', 'CLUB', 'FSKTM Tech & Cultural Society', 'Project Manager',
    'Led student software engineering and campus cultural initiatives.', DATE '2025-10-01', NULL
);

INSERT INTO student_experiences (
    experience_id, student_id, experience_type, organization_name, role_title, description, start_date, end_date
) VALUES (
    'EXP-002', 'STU-002', 'VOLUNTEER', 'UM Data Camp', 'Student Mentor',
    'Assisted freshmen with data modeling and SQL fundamentals.', DATE '2026-02-01', DATE '2026-06-30'
);

-- ----------------------------------------------------------------------------
-- 5. COMPANIES
-- ----------------------------------------------------------------------------
INSERT INTO companies (
    company_id, user_id, company_name, registration_no, company_sector, contact_person, contact_email
) VALUES (
    'CMP-001', 'USR-CMP-01', 'Nucleus Advisory Sdn. Bhd.', '202201011223', 'TECH', 'Daniel Tan', 'daniel@nucleusadvisory.my'
);

INSERT INTO companies (
    company_id, user_id, company_name, registration_no, company_sector, contact_person, contact_email
) VALUES (
    'CMP-002', 'USR-CMP-02', 'Nexa FinTech Labs', '202301044556', 'ENTERPRISE', 'Farah Nadia', 'farah@nexafintech.my'
);

-- ----------------------------------------------------------------------------
-- 6. DXP_PROJECTS (duration_weeks must be 10)
-- ----------------------------------------------------------------------------
INSERT INTO dxp_projects (
    project_id, company_id, project_title, problem_statement, expected_outcome,
    duration_weeks, project_status, scoped_by_admin_id, submission_deadline, kickoff_date
) VALUES (
    'PROJ-001', 'CMP-001', 'AI Lead Scoring & Campaign Automation',
    'Manual lead qualification slows down advisory onboarding.',
    'Automated scoring pipeline and webhook reporting dashboard.',
    10, 'IN_PROGRESS', 'USR-ADM-01',
    TIMESTAMP '2026-10-15 23:59:59 +08:00', DATE '2026-10-20'
);

INSERT INTO dxp_projects (
    project_id, company_id, project_title, problem_statement, expected_outcome,
    duration_weeks, project_status, scoped_by_admin_id, submission_deadline, kickoff_date
) VALUES (
    'PROJ-002', 'CMP-002', 'Smart Fraud & Anomaly Triage Engine',
    'High-volume transaction alerts require structured prioritization.',
    'Ranked risk triage queue with weekly sprint telemetry.',
    10, 'IN_PROGRESS', 'USR-ADM-01',
    TIMESTAMP '2026-11-01 23:59:59 +08:00', DATE '2026-11-05'
);

INSERT INTO dxp_projects (
    project_id, company_id, project_title, problem_statement, expected_outcome,
    duration_weeks, project_status, scoped_by_admin_id, submission_deadline, kickoff_date
) VALUES (
    'PROJ-003', 'CMP-001', 'Client Onboarding Knowledge Assistant',
    'New advisory clients ask repetitive regulatory and document questions.',
    'Verified FAQ retrieval workflow and intake checklist.',
    10, 'OPEN_FOR_SUBMISSION', 'USR-ADM-01',
    TIMESTAMP '2026-12-20 23:59:59 +08:00', NULL
);

-- ----------------------------------------------------------------------------
-- 7. PROJECT_REQUIRED_SKILLS
-- ----------------------------------------------------------------------------
INSERT INTO project_required_skills (mapping_id, project_id, skill_name, is_mandatory)
VALUES ('REQ-001', 'PROJ-001', 'Python', 1);
INSERT INTO project_required_skills (mapping_id, project_id, skill_name, is_mandatory)
VALUES ('REQ-002', 'PROJ-001', 'SQL', 1);
INSERT INTO project_required_skills (mapping_id, project_id, skill_name, is_mandatory)
VALUES ('REQ-003', 'PROJ-001', 'Machine Learning', 0);

INSERT INTO project_required_skills (mapping_id, project_id, skill_name, is_mandatory)
VALUES ('REQ-004', 'PROJ-002', 'Python', 1);
INSERT INTO project_required_skills (mapping_id, project_id, skill_name, is_mandatory)
VALUES ('REQ-005', 'PROJ-002', 'Machine Learning', 1);

-- ----------------------------------------------------------------------------
-- 8. PROJECT_PROPOSALS
-- ----------------------------------------------------------------------------
INSERT INTO project_proposals (
    proposal_id, project_id, student_id, proposal_text, prototype_url, ai_score, review_status
) VALUES (
    'PROP-001', 'PROJ-001', 'STU-005',
    'Proposed modular Python scoring service with SQL audit logging.',
    'https://github.com/example/lead-scorer', 88.50, 'SHORTLISTED'
);

INSERT INTO project_proposals (
    proposal_id, project_id, student_id, proposal_text, prototype_url, ai_score, review_status
) VALUES (
    'PROP-002', 'PROJ-003', 'STU-006',
    'Proposed structured intake flow and query validation checks.',
    'https://github.com/example/intake-flow', 84.00, 'SUBMITTED'
);

-- ----------------------------------------------------------------------------
-- 9. PROJECT_TEAMS (1:1 with DXP_PROJECTS)
-- ----------------------------------------------------------------------------
INSERT INTO project_teams (team_id, project_id, team_name, formed_date, kickoff_meeting_at)
VALUES ('TEAM-001', 'PROJ-001', 'Team Kabel Alpha', DATE '2026-10-18', TIMESTAMP '2026-10-20 10:00:00 +08:00');

INSERT INTO project_teams (team_id, project_id, team_name, formed_date, kickoff_meeting_at)
VALUES ('TEAM-002', 'PROJ-002', 'Team Nexa Beta', DATE '2026-11-03', TIMESTAMP '2026-11-05 14:00:00 +08:00');

-- ----------------------------------------------------------------------------
-- 10. PROJECT_TEAM_MEMBERS (Max 5 ACTIVE per team; concurrency trigger active)
-- ----------------------------------------------------------------------------
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-001', 'TEAM-001', 'STU-001', 'TEAM_LEAD', 'ACTIVE');
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-002', 'TEAM-001', 'STU-002', 'DATA_ARCHITECT', 'ACTIVE');
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-003', 'TEAM-001', 'STU-003', 'ANALYST', 'ACTIVE');

INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-004', 'TEAM-002', 'STU-004', 'TEAM_LEAD', 'ACTIVE');
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-005', 'TEAM-002', 'STU-005', 'ML_ENGINEER', 'ACTIVE');
INSERT INTO project_team_members (member_id, team_id, student_id, role_designation, membership_status)
VALUES ('MEM-006', 'TEAM-002', 'STU-006', 'CONTRIBUTOR', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 11. DXP_WEEKLY_LOGS (Weeks 1-10)
-- ----------------------------------------------------------------------------
INSERT INTO dxp_weekly_logs (
    log_id, team_id, student_id, week_number, tasks_completed, tasks_planned,
    blockers_challenges, ai_rag_status, admin_review_status
) VALUES (
    'LOG-001', 'TEAM-001', 'STU-001', 1,
    'Set up schema and initial ingestion pipeline.',
    'Implement scoring rules and webhook tests.',
    'None', 'GREEN', 'REVIEWED'
);

INSERT INTO dxp_weekly_logs (
    log_id, team_id, student_id, week_number, tasks_completed, tasks_planned,
    blockers_challenges, ai_rag_status, admin_review_status
) VALUES (
    'LOG-002', 'TEAM-001', 'STU-001', 5,
    'Completed midpoint milestone and validation checks.',
    'Refine scoring thresholds and weekly reporting.',
    'Minor latency on peak batch runs.', 'YELLOW', 'REVIEWED'
);

INSERT INTO dxp_weekly_logs (
    log_id, team_id, student_id, week_number, tasks_completed, tasks_planned,
    blockers_challenges, ai_rag_status, admin_review_status
) VALUES (
    'LOG-003', 'TEAM-002', 'STU-004', 2,
    'Built baseline feature extraction queries.',
    'Evaluate triage ranking accuracy.',
    'Awaiting sample alert labels.', 'GREEN', 'PENDING'
);

-- ----------------------------------------------------------------------------
-- 12. PROJECT_VIEWS (view_id auto-generated via IDENTITY)
-- ----------------------------------------------------------------------------
INSERT INTO project_views (project_id, student_id, ip_address)
VALUES ('PROJ-001', 'STU-001', '10.10.1.15');

INSERT INTO project_views (project_id, student_id, ip_address)
VALUES ('PROJ-001', 'STU-005', '10.10.1.22');

INSERT INTO project_views (project_id, student_id, ip_address)
VALUES ('PROJ-003', NULL, '10.10.2.8');

COMMIT;

-- ============================================================================
-- SAMPLE UPDATE & DELETE STATEMENTS (Run individually or inside a test block)
-- ============================================================================

-- Sample UPDATE: Advance proposal review_status and ai_score
-- UPDATE project_proposals
-- SET    review_status = 'ACCEPTED',
--        ai_score      = 92.50
-- WHERE  proposal_id   = 'PROP-001'
--   AND  review_status = 'SHORTLISTED';

-- Sample DELETE: Remove a non-referenced view log row
-- DELETE FROM project_views
-- WHERE  ip_address = '10.10.2.8';