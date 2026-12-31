-- ============================================================================
-- KABEL DXP: AI Talent Matching & Project Management System
-- Script  : 04_complex_queries.sql
-- Target  : Oracle Database 21c XE | PDB: XEPDB1 | Schema User: kabel_dxp
-- Purpose : Task 13 — 4 complex SQL queries using multi-table JOINs,
--           aggregations (GROUP BY / HAVING), and nested subqueries.
-- ============================================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;
SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
SET WRAP OFF
SET TAB OFF

-- SQL*Plus only: uncomment and run with SQL*Plus to spool this script's output.
-- SPOOL query_logs_and_screenshots/04_complex_queries_output.txt

COLUMN project_id           FORMAT A10
COLUMN project_title        FORMAT A38
COLUMN company_name         FORMAT A28
COLUMN team_name            FORMAT A18
COLUMN latest_rag_status    FORMAT A17
COLUMN student_id           FORMAT A10
COLUMN full_name            FORMAT A20
COLUMN field_of_study       FORMAT A30
COLUMN email                FORMAT A28
COLUMN year_of_study        FORMAT A13
COLUMN availability_date    FORMAT A17
COLUMN proposal_id          FORMAT A11
COLUMN applicant_name       FORMAT A20
COLUMN review_status        FORMAT A13

-- SPOOL query_logs_and_screenshots/04_complex_queries_output.txt

-- ----------------------------------------------------------------------------
-- Query 1: Active Project Squad Workload & RAG Risk Audit
-- Technique: Multi-table JOINs + LEFT JOIN + GROUP BY / HAVING + scalar subquery
-- Purpose  : Summarizes each active project, its company, active squad size,
--            logged weekly progress count, latest RAG health status, and total
--            project views across squads that have at least 1 logged update.
-- ----------------------------------------------------------------------------
SELECT
    p.project_id,
    p.project_title,
    c.company_name,
    t.team_name,
    COUNT(DISTINCT CASE WHEN tm.membership_status = 'ACTIVE' THEN tm.student_id END) AS active_members,
    COUNT(DISTINCT wl.log_id) AS logged_weeks,
    (
        SELECT wl2.ai_rag_status
        FROM   dxp_weekly_logs wl2
        WHERE  wl2.team_id = t.team_id
          AND  wl2.week_number = (
                   SELECT MAX(wl3.week_number)
                   FROM   dxp_weekly_logs wl3
                   WHERE  wl3.team_id = t.team_id
               )
          AND  ROWNUM = 1
    ) AS latest_rag_status,
    COUNT(DISTINCT pv.view_id) AS total_views
FROM       dxp_projects p
JOIN       companies c
           ON p.company_id = c.company_id
JOIN       project_teams t
           ON p.project_id = t.project_id
LEFT JOIN  project_team_members tm
           ON t.team_id = tm.team_id
LEFT JOIN  dxp_weekly_logs wl
           ON t.team_id = wl.team_id
LEFT JOIN  project_views pv
           ON p.project_id = pv.project_id
WHERE      p.project_status = 'IN_PROGRESS'
GROUP BY   p.project_id, p.project_title, c.company_name, t.team_id, t.team_name
HAVING     COUNT(DISTINCT wl.log_id) >= 1
ORDER BY   active_members DESC, total_views DESC, p.project_id;


-- ----------------------------------------------------------------------------
-- Query 2: Student Skill-Match Coverage for Required Project Skills
-- Technique: Multi-table JOINs + correlated subquery + GROUP BY / HAVING
-- Purpose  : Evaluates students against each project's required skills, showing
--            matched skill count vs. total required skills and filtering to
--            candidates who match at least 2 required skills on a project.
-- ----------------------------------------------------------------------------
SELECT
    s.student_id,
    s.full_name,
    s.field_of_study,
    p.project_id,
    p.project_title,
    COUNT(DISTINCT prs.skill_name) AS matched_skills,
    (
        SELECT COUNT(*)
        FROM   project_required_skills prs2
        WHERE  prs2.project_id = p.project_id
    ) AS total_required_skills
FROM       students s
JOIN       student_skills ss
           ON s.student_id = ss.student_id
JOIN       project_required_skills prs
           ON UPPER(TRIM(ss.skill_name)) = UPPER(TRIM(prs.skill_name))
JOIN       dxp_projects p
           ON prs.project_id = p.project_id
GROUP BY   s.student_id, s.full_name, s.field_of_study, p.project_id, p.project_title
HAVING     COUNT(DISTINCT prs.skill_name) >= 2
ORDER BY   matched_skills DESC, s.student_id, p.project_id;


-- ----------------------------------------------------------------------------
-- Query 3: Active Internship-Seeking Students with No RED RAG Logs
-- Technique: Correlated EXISTS + NOT EXISTS subqueries + JOIN with USERS
-- Purpose : Lists students actively seeking internships who currently hold an
--           ACTIVE team membership and belong to no team with a RED RAG log.
-- ----------------------------------------------------------------------------
SELECT
    s.student_id,
    s.full_name,
    u.email,
    s.field_of_study,
    s.year_of_study,
    TO_CHAR(s.availability_date, 'YYYY-MM-DD') AS availability_date
FROM       students s
JOIN       users u
           ON s.user_id = u.user_id
WHERE      s.is_seeking_internship = 1
  AND      EXISTS (
               SELECT 1
               FROM   project_team_members tm
               WHERE  tm.student_id = s.student_id
                 AND  tm.membership_status = 'ACTIVE'
           )
  AND      NOT EXISTS (
               SELECT 1
               FROM   project_team_members tm2
               JOIN   dxp_weekly_logs wl
                      ON tm2.team_id = wl.team_id
               WHERE  tm2.student_id = s.student_id
                 AND  wl.ai_rag_status = 'RED'
           )
ORDER BY   s.student_id;


-- ----------------------------------------------------------------------------
-- Query 4: Above-Average Proposal AI Scores by Project
-- Technique: Multi-table JOIN + correlated average subquery
-- Purpose  : Lists project proposals whose AI evaluation score is greater than
--            or equal to the average AI score across all proposals for that
--            same project.
-- ----------------------------------------------------------------------------
SELECT
    pr.proposal_id,
    p.project_id,
    p.project_title,
    c.company_name,
    s.full_name AS applicant_name,
    pr.ai_score,
    ROUND(
        (
            SELECT AVG(pr2.ai_score)
            FROM   project_proposals pr2
            WHERE  pr2.project_id = pr.project_id
        ),
        2
    ) AS project_avg_ai_score,
    pr.review_status
FROM       project_proposals pr
JOIN       dxp_projects p
           ON pr.project_id = p.project_id
JOIN       companies c
           ON p.company_id = c.company_id
JOIN       students s
           ON pr.student_id = s.student_id
WHERE      pr.ai_score >= (
               SELECT AVG(pr3.ai_score)
               FROM   project_proposals pr3
               WHERE  pr3.project_id = pr.project_id
           )
ORDER BY   pr.ai_score DESC, pr.proposal_id;

-- SPOOL OFF