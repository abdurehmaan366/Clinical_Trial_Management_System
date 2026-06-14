-- ============================================================
--  CLINICAL TRIAL MANAGEMENT SYSTEM (CTMS)
--  FILE 3: SQL QUERIES — Basic to Advanced
--  Covers: SELECT, WHERE, ORDER BY, GROUP BY, HAVING,
--          Aggregate Functions, Subqueries, JOINs, UNION,
--          INTERSECT, MINUS, EXISTS, IN, ANY/ALL, CASE,
--          Window Functions, WITH (CTE), Views, Triggers,
--          Sequences, Procedures, Cursors, Indexes
-- ============================================================

-- ============================================================
--  SECTION A: BASIC QUERIES
-- ============================================================

-- A1. All trial sites in Pakistan
SELECT site_id, site_name, city, contact_phone, approval_date
FROM   TrialSite
WHERE  country = 'Pakistan'
ORDER BY city;

-- A2. All active clinical trials
SELECT trial_code, title, phase, status, start_date
FROM   ClinicalTrial
WHERE  status = 'Active'
ORDER BY start_date DESC;

-- A3. All Principal Investigators and their site
SELECT i.investigator_id, i.full_name, i.email, i.sponsor_approval,
       ts.site_name, ts.city
FROM   Investigator i
JOIN   TrialSite    ts ON i.site_id = ts.site_id
WHERE  i.role_type = 'Principal'
ORDER BY i.full_name;

-- A4. Participants who passed screening (potential enrollees)
SELECT participant_id, dob, gender, consent_date
FROM   Participant
WHERE  screening_status = 'Passed'
  AND  withdrawal_date IS NULL
ORDER BY consent_date;

-- A5. All treatment arms with dosage, sorted by trial then arm
SELECT ct.trial_code, ct.title, ta.arm_name, ta.arm_type,
       NVL(TO_CHAR(ta.dosage_mg), 'Placebo') AS dosage,
       ta.max_participants
FROM   TreatmentArm ta
JOIN   ClinicalTrial ct ON ta.trial_id = ct.trial_id
ORDER BY ct.trial_code, ta.arm_name;

-- A6. System users — Abdullah, Abdul Rehman, Shahzaib — with their roles
SELECT user_id, username, role_type, last_login
FROM   SystemUser
WHERE  username IN ('Abdullah', 'AbdulRehman', 'Shahzaib')
ORDER BY username;

-- A7. All abnormal lab results recorded so far
SELECT lr.result_id, lr.test_name, lr.value, lr.unit,
       lr.normal_range_low, lr.normal_range_high, lr.recorded_at
FROM   LabResult lr
WHERE  lr.is_abnormal = 'Y'
ORDER BY lr.recorded_at DESC;

-- A8. Serious adverse events only
SELECT ae.event_id, ae.severity, ae.onset_date, ae.resolved_date,
       ae.reg_report_id, ae.causality, ae.notified_date
FROM   AdverseEvent ae
WHERE  ae.is_serious = 'Y'
ORDER BY ae.onset_date;

-- A9. Protocol amendments for a specific trial (Diabetes trial)
SELECT pa.version_number, pa.approved_by, pa.approval_date,
       DBMS_LOB.SUBSTR(pa.change_summary, 200, 1) AS change_summary
FROM   ProtocolAmendment pa
JOIN   ClinicalTrial      ct ON pa.trial_id = ct.trial_id
WHERE  ct.trial_code = 'CT-PAK-2023-001'
ORDER BY pa.version_number;

-- A10. Concomitant medications still ongoing (no end_date)
SELECT cm.med_id, cm.drug_name, cm.dose, cm.start_date, e.randomization_code
FROM   ConcomitantMed cm
JOIN   Enrollment     e ON cm.enrollment_id = e.enrollment_id
WHERE  cm.end_date IS NULL
ORDER BY cm.drug_name;

-- ============================================================
--  SECTION B: AGGREGATE FUNCTIONS & GROUP BY / HAVING
-- ============================================================

-- B1. Count of participants by screening status
SELECT screening_status, COUNT(*) AS participant_count
FROM   Participant
GROUP BY screening_status
ORDER BY participant_count DESC;

-- B2. Number of enrollments per trial
SELECT ct.trial_code, ct.title, COUNT(e.enrollment_id) AS enrollments
FROM   ClinicalTrial ct
LEFT JOIN Enrollment e ON ct.trial_id = e.trial_id
GROUP BY ct.trial_id, ct.trial_code, ct.title
ORDER BY enrollments DESC;

-- B3. Average HbA1c value across all lab results (test-specific aggregation)
SELECT test_name,
       COUNT(*)                    AS num_results,
       ROUND(AVG(value), 2)        AS avg_value,
       ROUND(MIN(value), 2)        AS min_value,
       ROUND(MAX(value), 2)        AS max_value,
       ROUND(STDDEV(value), 2)     AS std_dev,
       unit
FROM   LabResult
GROUP BY test_name, unit
ORDER BY num_results DESC;

-- B4. Sites with MORE than 1 active investigator (HAVING clause)
SELECT ts.site_name, ts.city, COUNT(i.investigator_id) AS active_investigators
FROM   TrialSite   ts
JOIN   Investigator i ON ts.site_id = i.site_id
WHERE  i.is_active = 'Y'
GROUP BY ts.site_id, ts.site_name, ts.city
HAVING COUNT(i.investigator_id) > 1
ORDER BY active_investigators DESC;

-- B5. Total serious vs non-serious adverse events per trial
SELECT ct.trial_code,
       SUM(CASE WHEN ae.is_serious = 'Y' THEN 1 ELSE 0 END) AS serious_events,
       SUM(CASE WHEN ae.is_serious = 'N' THEN 1 ELSE 0 END) AS non_serious_events,
       COUNT(ae.event_id)                                     AS total_events
FROM   ClinicalTrial ct
JOIN   Enrollment    e  ON ct.trial_id     = e.trial_id
JOIN   AdverseEvent  ae ON e.enrollment_id = ae.enrollment_id
GROUP BY ct.trial_id, ct.trial_code
ORDER BY total_events DESC;

-- B6. Trials where average treatment arm capacity exceeds 50 participants
SELECT ct.trial_code, ct.title,
       ROUND(AVG(ta.max_participants), 0) AS avg_arm_capacity
FROM   ClinicalTrial ct
JOIN   TreatmentArm  ta ON ct.trial_id = ta.trial_id
GROUP BY ct.trial_id, ct.trial_code, ct.title
HAVING AVG(ta.max_participants) > 50
ORDER BY avg_arm_capacity DESC;

-- ============================================================
--  SECTION C: JOIN QUERIES
-- ============================================================

-- C1. INNER JOIN — Full participant → enrollment → arm → trial chain
SELECT p.participant_id, p.gender,
       TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) AS age,
       e.randomization_code, e.status          AS enrollment_status,
       ta.arm_name, ta.arm_type,
       ct.trial_code, ct.title
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id  = e.participant_id
JOIN   TreatmentArm  ta ON e.arm_id          = ta.arm_id
JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
ORDER BY ct.trial_code, p.participant_id;

-- C2. LEFT OUTER JOIN — All participants including unenrolled
SELECT p.participant_id, p.screening_status, p.dob,
       e.enrollment_id, e.randomization_code,
       ct.trial_code
FROM   Participant   p
LEFT JOIN Enrollment    e  ON p.participant_id = e.participant_id
LEFT JOIN ClinicalTrial ct ON e.trial_id       = ct.trial_id
ORDER BY p.participant_id;

-- C3. RIGHT OUTER JOIN — All treatment arms including arms with zero enrollments
SELECT ta.arm_id, ta.arm_name, ta.arm_type, ta.max_participants,
       COUNT(e.enrollment_id) AS current_enrollments,
       ta.max_participants - COUNT(e.enrollment_id) AS remaining_slots
FROM   Enrollment   e
RIGHT JOIN TreatmentArm ta ON e.arm_id = ta.arm_id
GROUP BY ta.arm_id, ta.arm_name, ta.arm_type, ta.max_participants
ORDER BY remaining_slots DESC;

-- C4. FULL OUTER JOIN — All sites and all trials (even unlinked)
SELECT ts.site_name, ts.city,
       ct.trial_code, ct.status
FROM   TrialSite     ts
FULL OUTER JOIN (
    SELECT DISTINCT inv.site_id, ct2.trial_id, ct2.trial_code, ct2.status
    FROM   ClinicalTrial ct2
    JOIN   Investigator   inv ON ct2.lead_investigator_id = inv.investigator_id
) ct ON ts.site_id = ct.site_id
ORDER BY ts.site_name, ct.trial_code;

-- C5. SELF JOIN — Sub-Investigators with their supervising Principal Investigator
SELECT sub.investigator_id           AS sub_id,
       sub.full_name                 AS sub_investigator,
       sub.specialization,
       pi.investigator_id            AS principal_id,
       pi.full_name                  AS principal_investigator,
       ts.site_name
FROM   Investigator sub
JOIN   Investigator pi ON sub.supervised_by = pi.investigator_id
JOIN   TrialSite    ts ON sub.site_id       = ts.site_id
WHERE  sub.role_type = 'Sub'
ORDER BY ts.site_name;

-- C6. MULTI-TABLE JOIN (5 tables) — Full participant clinical history
SELECT p.participant_id,
       ct.trial_code,
       v.visit_number, v.visit_type, v.actual_date,
       lr.test_name, lr.value, lr.unit, lr.is_abnormal
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id  = e.participant_id
JOIN   Visit         v  ON e.enrollment_id   = v.enrollment_id
JOIN   LabResult     lr ON v.visit_id        = lr.visit_id
JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
WHERE  v.actual_date IS NOT NULL
ORDER BY p.participant_id, v.visit_number;

-- C7. JOIN with SystemUser and Investigator (1:1 optional relationship)
SELECT su.username, su.role_type, su.last_login,
       i.full_name AS linked_investigator,
       i.role_type AS investigator_role,
       ts.site_name
FROM   SystemUser  su
LEFT JOIN Investigator i  ON su.investigator_id = i.investigator_id
LEFT JOIN TrialSite    ts ON i.site_id           = ts.site_id
ORDER BY su.role_type, su.username;

-- C8. JOIN — Adverse events with reporting investigator and associated visit
SELECT ae.event_id, ae.severity, ae.is_serious,
       ae.onset_date, ae.resolved_date,
       i.full_name  AS reported_by,
       v.visit_type,
       ct.trial_code,
       p.participant_id
FROM   AdverseEvent  ae
JOIN   Investigator  i  ON ae.reported_by    = i.investigator_id
JOIN   Enrollment    e  ON ae.enrollment_id  = e.enrollment_id
JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
JOIN   Participant   p  ON e.participant_id  = p.participant_id
LEFT JOIN Visit      v  ON ae.visit_id       = v.visit_id
ORDER BY ae.onset_date DESC;

-- ============================================================
--  SECTION D: UNION, INTERSECT, MINUS
-- ============================================================

-- D1. UNION — Combine all sites: those with Investigators AND those with Participants
--     (shows all sites that have ANY people associated)
SELECT ts.site_id, ts.site_name, ts.city, 'Has Investigators' AS association
FROM   TrialSite   ts
WHERE  EXISTS (SELECT 1 FROM Investigator i WHERE i.site_id = ts.site_id)
UNION
SELECT ts.site_id, ts.site_name, ts.city, 'Has Participants' AS association
FROM   TrialSite   ts
WHERE  EXISTS (SELECT 1 FROM Participant p WHERE p.site_id = ts.site_id)
ORDER BY site_id, association;

-- D2. UNION ALL — All people names from Investigator and SystemUser combined
SELECT full_name AS name, 'Investigator' AS source_table, role_type
FROM   Investigator
UNION ALL
SELECT username   AS name, 'SystemUser'   AS source_table, role_type
FROM   SystemUser
ORDER BY name;

-- D3. INTERSECT — Trials that are both 'Active' AND have at least one amendment
--     (trials appearing in both ClinicalTrial-Active and ProtocolAmendment)
SELECT trial_id, trial_code, title
FROM   ClinicalTrial
WHERE  status = 'Active'
INTERSECT
SELECT ct.trial_id, ct.trial_code, ct.title
FROM   ClinicalTrial ct
JOIN   ProtocolAmendment pa ON ct.trial_id = pa.trial_id
ORDER BY trial_code;

-- D4. MINUS — Sites that have Investigators but NO Participants enrolled yet
SELECT ts.site_id, ts.site_name, ts.city
FROM   TrialSite ts
WHERE  ts.site_id IN (SELECT site_id FROM Investigator)
MINUS
SELECT ts.site_id, ts.site_name, ts.city
FROM   TrialSite ts
WHERE  ts.site_id IN (SELECT site_id FROM Participant)
ORDER BY site_name;

-- D5. UNION — Serious adverse events combined with Protocol Amendments as audit items
--     (union of heterogeneous safety/regulatory records for compliance report)
SELECT 'AdverseEvent' AS record_type,
       TO_CHAR(ae.event_id) AS record_id,
       ae.onset_date        AS event_date,
       ae.severity          AS detail,
       ct.trial_code
FROM   AdverseEvent  ae
JOIN   Enrollment    e  ON ae.enrollment_id = e.enrollment_id
JOIN   ClinicalTrial ct ON e.trial_id       = ct.trial_id
WHERE  ae.is_serious = 'Y'
UNION
SELECT 'ProtocolAmendment' AS record_type,
       pa.version_number   AS record_id,
       pa.approval_date    AS event_date,
       pa.approved_by      AS detail,
       ct.trial_code
FROM   ProtocolAmendment pa
JOIN   ClinicalTrial      ct ON pa.trial_id = ct.trial_id
ORDER BY trial_code, event_date;

-- ============================================================
--  SECTION E: SUBQUERIES
-- ============================================================

-- E1. Subquery — Participants enrolled in the Diabetes trial specifically
SELECT p.participant_id, p.dob, p.gender, p.screening_status
FROM   Participant p
WHERE  p.participant_id IN (
    SELECT e.participant_id
    FROM   Enrollment    e
    JOIN   ClinicalTrial ct ON e.trial_id = ct.trial_id
    WHERE  ct.trial_code = 'CT-PAK-2023-001'
);

-- E2. Correlated subquery — Participants who have MORE visits than the average
SELECT p.participant_id, p.dob,
       (SELECT COUNT(*) FROM Enrollment e2
        JOIN Visit v2 ON e2.enrollment_id = v2.enrollment_id
        WHERE  e2.participant_id = p.participant_id
          AND  v2.actual_date IS NOT NULL) AS completed_visits
FROM   Participant p
WHERE  (SELECT COUNT(*) FROM Enrollment e2
        JOIN Visit v2 ON e2.enrollment_id = v2.enrollment_id
        WHERE  e2.participant_id = p.participant_id
          AND  v2.actual_date IS NOT NULL)
       >
       (SELECT AVG(visit_count) FROM (
            SELECT e3.participant_id, COUNT(*) AS visit_count
            FROM   Enrollment e3
            JOIN   Visit      v3 ON e3.enrollment_id = v3.enrollment_id
            WHERE  v3.actual_date IS NOT NULL
            GROUP BY e3.participant_id
        ))
ORDER BY completed_visits DESC;

-- E3. EXISTS — Trials that have at least one serious adverse event reported
SELECT ct.trial_code, ct.title, ct.status
FROM   ClinicalTrial ct
WHERE  EXISTS (
    SELECT 1
    FROM   Enrollment   e
    JOIN   AdverseEvent ae ON e.enrollment_id = ae.enrollment_id
    WHERE  e.trial_id      = ct.trial_id
      AND  ae.is_serious   = 'Y'
);

-- E4. NOT EXISTS — Participants who have never had an abnormal lab result
SELECT p.participant_id, p.dob, p.gender
FROM   Participant p
WHERE  p.screening_status = 'Passed'
  AND  NOT EXISTS (
    SELECT 1
    FROM   Enrollment e
    JOIN   Visit      v  ON e.enrollment_id = v.enrollment_id
    JOIN   LabResult  lr ON v.visit_id      = lr.visit_id
    WHERE  e.participant_id = p.participant_id
      AND  lr.is_abnormal   = 'Y'
  );

-- E5. IN with subquery — Lab results for completed/final visits only
SELECT lr.test_name, lr.value, lr.unit, lr.is_abnormal, lr.recorded_at
FROM   LabResult lr
WHERE  lr.visit_id IN (
    SELECT v.visit_id
    FROM   Visit v
    WHERE  v.visit_type = 'Final'
      AND  v.actual_date IS NOT NULL
)
ORDER BY lr.recorded_at;

-- E6. ANY — Investigators who have conducted MORE visits than ANY investigator at site 2
SELECT i.full_name, i.role_type, ts.site_name,
       COUNT(v.visit_id) AS visits_conducted
FROM   Investigator i
JOIN   TrialSite    ts ON i.site_id       = ts.site_id
JOIN   Visit        v  ON i.investigator_id = v.conducted_by
GROUP BY i.investigator_id, i.full_name, i.role_type, ts.site_name
HAVING COUNT(v.visit_id) > ANY (
    SELECT COUNT(v2.visit_id)
    FROM   Visit       v2
    JOIN   Investigator i2 ON v2.conducted_by = i2.investigator_id
    WHERE  i2.site_id = 2
    GROUP BY i2.investigator_id
)
ORDER BY visits_conducted DESC;

-- E7. ALL — Trials whose arm capacity is greater than ALL placebo arm capacities
SELECT ct.trial_code, ta.arm_name, ta.max_participants
FROM   ClinicalTrial ct
JOIN   TreatmentArm  ta ON ct.trial_id = ta.trial_id
WHERE  ta.max_participants > ALL (
    SELECT max_participants
    FROM   TreatmentArm
    WHERE  arm_type = 'Placebo'
)
ORDER BY ta.max_participants DESC;

-- E8. Scalar subquery in SELECT — Each enrollment with count of visits completed
SELECT e.enrollment_id, e.randomization_code, e.status,
       (SELECT COUNT(*) FROM Visit v
        WHERE  v.enrollment_id = e.enrollment_id
          AND  v.actual_date IS NOT NULL) AS completed_visits,
       (SELECT COUNT(*) FROM Visit v
        WHERE  v.enrollment_id = e.enrollment_id
          AND  v.actual_date IS NULL)     AS pending_visits
FROM   Enrollment e
ORDER BY e.enrollment_id;

-- ============================================================
--  SECTION F: CASE EXPRESSIONS
-- ============================================================

-- F1. CASE — Classify participants by age group
SELECT p.participant_id, p.gender,
       TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) AS age,
       CASE
           WHEN TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) < 40 THEN 'Young Adult (18-39)'
           WHEN TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) < 60 THEN 'Middle-Aged (40-59)'
           ELSE                                                      'Senior (60+)'
       END AS age_group,
       p.screening_status
FROM   Participant p
ORDER BY age;

-- F2. CASE — Label adverse event resolution status
SELECT ae.event_id, ae.severity,
       CASE
           WHEN ae.resolved_date IS NOT NULL THEN 'Resolved'
           WHEN ae.onset_date < SYSDATE - 30 THEN 'Long-standing (>30 days)'
           ELSE                                   'Ongoing (<30 days)'
       END AS resolution_status,
       ae.causality
FROM   AdverseEvent ae
ORDER BY ae.onset_date;

-- F3. CASE — Trial phase descriptive label
SELECT trial_code, title,
       CASE phase
           WHEN 'I'   THEN 'Phase I — Safety & Dosage'
           WHEN 'II'  THEN 'Phase II — Efficacy Testing'
           WHEN 'III' THEN 'Phase III — Comparative Effectiveness'
           WHEN 'IV'  THEN 'Phase IV — Post-Market Surveillance'
       END AS phase_description,
       status
FROM   ClinicalTrial
ORDER BY phase, trial_code;

-- ============================================================
--  SECTION G: WINDOW FUNCTIONS (ANALYTIC)
-- ============================================================

-- G1. RANK — Rank investigators by number of visits conducted
SELECT i.full_name, ts.site_name,
       COUNT(v.visit_id) AS visits_conducted,
       RANK() OVER (ORDER BY COUNT(v.visit_id) DESC) AS overall_rank,
       RANK() OVER (PARTITION BY ts.site_id ORDER BY COUNT(v.visit_id) DESC) AS site_rank
FROM   Investigator i
JOIN   TrialSite    ts ON i.site_id         = ts.site_id
JOIN   Visit        v  ON i.investigator_id = v.conducted_by
GROUP BY i.investigator_id, i.full_name, ts.site_id, ts.site_name
ORDER BY overall_rank;

-- G2. ROW_NUMBER — Assign sequential visit numbers within each enrollment
SELECT e.randomization_code,
       v.visit_type, v.scheduled_date, v.actual_date,
       ROW_NUMBER() OVER (PARTITION BY v.enrollment_id ORDER BY v.scheduled_date) AS visit_seq,
       LAG(v.actual_date)  OVER (PARTITION BY v.enrollment_id ORDER BY v.scheduled_date) AS prev_visit_date,
       LEAD(v.scheduled_date) OVER (PARTITION BY v.enrollment_id ORDER BY v.scheduled_date) AS next_scheduled
FROM   Visit      v
JOIN   Enrollment e ON v.enrollment_id = e.enrollment_id
ORDER BY e.enrollment_id, visit_seq;

-- G3. SUM OVER — Running total of enrollments per trial over time
SELECT ct.trial_code,
       e.enrollment_date,
       COUNT(e.enrollment_id) OVER (
           PARTITION BY ct.trial_id
           ORDER BY e.enrollment_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_enrollments
FROM   Enrollment    e
JOIN   ClinicalTrial ct ON e.trial_id = ct.trial_id
ORDER BY ct.trial_code, e.enrollment_date;

-- G4. PERCENT_RANK — Lab result percentile within test type
SELECT lr.test_name, lr.value, lr.unit,
       ROUND(PERCENT_RANK() OVER (
           PARTITION BY lr.test_name
           ORDER BY lr.value
       ) * 100, 1) AS percentile_rank
FROM   LabResult lr
ORDER BY lr.test_name, percentile_rank;

-- ============================================================
--  SECTION H: WITH CLAUSE (Common Table Expressions)
-- ============================================================

-- H1. CTE — Enrollment summary per trial with status breakdown
WITH EnrollmentSummary AS (
    SELECT e.trial_id,
           COUNT(*)                                                   AS total,
           SUM(CASE WHEN e.status = 'Active'    THEN 1 ELSE 0 END)   AS active_count,
           SUM(CASE WHEN e.status = 'Completed' THEN 1 ELSE 0 END)   AS completed_count,
           SUM(CASE WHEN e.status = 'Withdrawn' THEN 1 ELSE 0 END)   AS withdrawn_count
    FROM   Enrollment e
    GROUP BY e.trial_id
)
SELECT ct.trial_code, ct.title, ct.status AS trial_status,
       es.total, es.active_count, es.completed_count, es.withdrawn_count,
       ROUND(es.withdrawn_count / NULLIF(es.total, 0) * 100, 1) AS withdrawal_rate_pct
FROM   EnrollmentSummary es
JOIN   ClinicalTrial     ct ON es.trial_id = ct.trial_id
ORDER BY withdrawal_rate_pct DESC;

-- H2. Chained CTE — Identify participants with both abnormal labs AND adverse events
WITH AbnormalLabParticipants AS (
    SELECT DISTINCT e.participant_id
    FROM   Enrollment e
    JOIN   Visit      v  ON e.enrollment_id = v.enrollment_id
    JOIN   LabResult  lr ON v.visit_id      = lr.visit_id
    WHERE  lr.is_abnormal = 'Y'
),
AdverseParticipants AS (
    SELECT DISTINCT e.participant_id
    FROM   Enrollment   e
    JOIN   AdverseEvent ae ON e.enrollment_id = ae.enrollment_id
),
HighRiskParticipants AS (
    SELECT alp.participant_id
    FROM   AbnormalLabParticipants alp
    INTERSECT
    SELECT ap.participant_id
    FROM   AdverseParticipants ap
)
SELECT p.participant_id, p.dob, p.gender,
       TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) AS age,
       p.screening_status
FROM   Participant        p
JOIN   HighRiskParticipants hrp ON p.participant_id = hrp.participant_id
ORDER BY p.participant_id;

-- H3. Recursive CTE — Investigator hierarchy (Principal → Sub chain)
WITH InvestigatorHierarchy (investigator_id, full_name, role_type, supervised_by, lvl, path) AS (
    -- Anchor: Principal Investigators
    SELECT investigator_id, full_name, role_type, supervised_by,
           1 AS lvl,
           full_name AS path
    FROM   Investigator
    WHERE  supervised_by IS NULL
    UNION ALL
    -- Recursive: each subordinate
    SELECT i.investigator_id, i.full_name, i.role_type, i.supervised_by,
           ih.lvl + 1,
           ih.path || ' → ' || i.full_name
    FROM   Investigator       i
    JOIN   InvestigatorHierarchy ih ON i.supervised_by = ih.investigator_id
)
SELECT LPAD(' ', (lvl-1)*4) || full_name AS hierarchy,
       role_type, lvl AS depth, path
FROM   InvestigatorHierarchy
ORDER BY path;

-- ============================================================
--  SECTION I: VIEWS
-- ============================================================

-- I1. View — Active enrollment dashboard (used frequently in reporting)
CREATE OR REPLACE VIEW vw_ActiveEnrollments AS
SELECT e.enrollment_id, e.randomization_code, e.enrollment_date,
       p.participant_id, p.gender,
       TRUNC(MONTHS_BETWEEN(SYSDATE, p.dob)/12) AS age,
       ta.arm_name, ta.arm_type,
       ct.trial_code, ct.title, ct.phase,
       ts.site_name, ts.city,
       i.full_name AS lead_investigator
FROM   Enrollment    e
JOIN   Participant   p  ON e.participant_id        = p.participant_id
JOIN   TreatmentArm  ta ON e.arm_id               = ta.arm_id
JOIN   ClinicalTrial ct ON e.trial_id             = ct.trial_id
JOIN   Investigator  i  ON ct.lead_investigator_id = i.investigator_id
JOIN   TrialSite     ts ON p.site_id              = ts.site_id
WHERE  e.status = 'Active';

-- Query the view
SELECT * FROM vw_ActiveEnrollments ORDER BY trial_code, age;

-- I2. View — Safety monitoring: all serious adverse events with full context
CREATE OR REPLACE VIEW vw_SeriousAdverseEvents AS
SELECT ae.event_id, ae.severity, ae.causality,
       ae.onset_date, ae.resolved_date,
       ae.reg_report_id, ae.notified_date,
       p.participant_id,
       ct.trial_code, ct.title,
       i.full_name AS reported_by_investigator,
       ts.site_name
FROM   AdverseEvent  ae
JOIN   Enrollment    e  ON ae.enrollment_id        = e.enrollment_id
JOIN   Participant   p  ON e.participant_id         = p.participant_id
JOIN   ClinicalTrial ct ON e.trial_id              = ct.trial_id
JOIN   Investigator  i  ON ae.reported_by          = i.investigator_id
JOIN   TrialSite     ts ON i.site_id               = ts.site_id
WHERE  ae.is_serious = 'Y';

SELECT * FROM vw_SeriousAdverseEvents ORDER BY onset_date DESC;

-- I3. View — Lab result trends per participant per test
CREATE OR REPLACE VIEW vw_LabTrends AS
SELECT p.participant_id, ct.trial_code,
       v.visit_number, v.actual_date,
       lr.test_name, lr.value, lr.unit, lr.is_abnormal,
       LAG(lr.value) OVER (
           PARTITION BY e.participant_id, lr.test_name
           ORDER BY v.actual_date
       ) AS prev_value,
       lr.value - LAG(lr.value) OVER (
           PARTITION BY e.participant_id, lr.test_name
           ORDER BY v.actual_date
       ) AS change_from_prev
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id  = e.participant_id
JOIN   Visit         v  ON e.enrollment_id   = v.enrollment_id
JOIN   LabResult     lr ON v.visit_id        = lr.visit_id
JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
WHERE  v.actual_date IS NOT NULL;

SELECT * FROM vw_LabTrends ORDER BY participant_id, test_name, visit_number;

-- ============================================================
--  SECTION J: SEQUENCES (Oracle)
-- ============================================================

-- J1. Standalone sequences (for tables not using IDENTITY in older Oracle versions)
CREATE SEQUENCE seq_site_id      START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_inv_id       START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_trial_id     START WITH 100 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_audit_log_id START WITH 1000 INCREMENT BY 1 NOCACHE NOCYCLE;

-- J2. Use sequence in an INSERT (manual sequence usage pattern)
-- INSERT INTO TrialSite (site_id, site_name, ...) VALUES (seq_site_id.NEXTVAL, ...);
-- SELECT seq_audit_log_id.CURRVAL FROM dual;  -- get last used value

-- J3. Query sequence current value
SELECT seq_audit_log_id.NEXTVAL AS next_audit_id FROM dual;

-- ============================================================
--  SECTION K: TRIGGERS
-- ============================================================

-- K1. Trigger — Auto-populate AuditLog on Enrollment status change
CREATE OR REPLACE TRIGGER trg_enrollment_audit
AFTER UPDATE OF status ON Enrollment
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address)
    VALUES (
        'Enrollment',
        :NEW.enrollment_id,
        'UPDATE',
        '{"status":"' || :OLD.status || '"}',
        '{"status":"' || :NEW.status || '"}',
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYSTIMESTAMP,
        SYS_CONTEXT('USERENV', 'IP_ADDRESS')
    );
END;
/

-- K2. Trigger — Prevent deletion from AuditLog (regulatory requirement: append-only)
CREATE OR REPLACE TRIGGER trg_auditlog_nodelete
BEFORE DELETE ON AuditLog
FOR EACH ROW
BEGIN
    RAISE_APPLICATION_ERROR(-20001, 'AuditLog is append-only. Deletion is prohibited by regulatory policy.');
END;
/

-- K3. Trigger — Auto-set recorded_at timestamp on LabResult insert
CREATE OR REPLACE TRIGGER trg_labresult_timestamp
BEFORE INSERT ON LabResult
FOR EACH ROW
BEGIN
    :NEW.recorded_at := SYSTIMESTAMP;
END;
/

-- K4. Trigger — Enforce: a participant cannot be in two arms of the same trial
--     (belt-and-suspenders check alongside the UNIQUE constraint)
CREATE OR REPLACE TRIGGER trg_enrollment_no_dual_arm
BEFORE INSERT ON Enrollment
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   Enrollment
    WHERE  participant_id = :NEW.participant_id
      AND  trial_id       = :NEW.trial_id
      AND  status         NOT IN ('Withdrawn', 'Lost');

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Participant ' || :NEW.participant_id ||
            ' is already actively enrolled in trial ' || :NEW.trial_id || '.');
    END IF;
END;
/

-- ============================================================
--  SECTION L: STORED PROCEDURES & FUNCTIONS
-- ============================================================

-- L1. Procedure — Enroll a participant into a treatment arm
CREATE OR REPLACE PROCEDURE sp_EnrollParticipant (
    p_participant_id  IN NUMBER,
    p_arm_id          IN NUMBER,
    p_trial_id        IN NUMBER,
    p_rand_code       IN VARCHAR2,
    p_enroll_date     IN DATE
)
AS
    v_arm_count   NUMBER;
    v_max_cap     NUMBER;
    v_cur_count   NUMBER;
BEGIN
    -- Validate arm belongs to trial
    SELECT COUNT(*) INTO v_arm_count
    FROM   TreatmentArm
    WHERE  arm_id = p_arm_id AND trial_id = p_trial_id;

    IF v_arm_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Arm ' || p_arm_id || ' does not belong to trial ' || p_trial_id);
    END IF;

    -- Check arm capacity
    SELECT max_participants INTO v_max_cap FROM TreatmentArm WHERE arm_id = p_arm_id;
    SELECT COUNT(*)         INTO v_cur_count FROM Enrollment  WHERE arm_id = p_arm_id AND status = 'Active';

    IF v_cur_count >= v_max_cap THEN
        RAISE_APPLICATION_ERROR(-20011, 'Treatment arm ' || p_arm_id || ' has reached maximum capacity.');
    END IF;

    -- Insert enrollment
    INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status)
    VALUES (p_participant_id, p_arm_id, p_trial_id, p_enroll_date, p_rand_code, 'Active');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Participant ' || p_participant_id || ' enrolled successfully. Code: ' || p_rand_code);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20012, 'Randomization code already exists or participant already enrolled.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END sp_EnrollParticipant;
/

-- L2. Function — Calculate participant age in years
CREATE OR REPLACE FUNCTION fn_ParticipantAge (p_participant_id IN NUMBER)
RETURN NUMBER
AS
    v_dob  DATE;
BEGIN
    SELECT dob INTO v_dob
    FROM   Participant
    WHERE  participant_id = p_participant_id;

    RETURN TRUNC(MONTHS_BETWEEN(SYSDATE, v_dob) / 12);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_ParticipantAge;
/

-- Use the function
SELECT participant_id, fn_ParticipantAge(participant_id) AS age_years
FROM   Participant
ORDER BY age_years;

-- L3. Function — Check if a trial is currently active
CREATE OR REPLACE FUNCTION fn_IsTrialActive (p_trial_id IN NUMBER)
RETURN VARCHAR2
AS
    v_status  VARCHAR2(20);
BEGIN
    SELECT status INTO v_status FROM ClinicalTrial WHERE trial_id = p_trial_id;
    IF v_status = 'Active' THEN RETURN 'YES'; ELSE RETURN 'NO'; END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 'NOT FOUND';
END fn_IsTrialActive;
/

SELECT trial_code, fn_IsTrialActive(trial_id) AS is_active FROM ClinicalTrial;

-- ============================================================
--  SECTION M: CURSORS
-- ============================================================

-- M1. Explicit cursor — Print enrollment report for all active trials
DECLARE
    CURSOR cur_active_enrollments IS
        SELECT e.enrollment_id, e.randomization_code, e.status,
               ct.trial_code, ta.arm_name,
               p.participant_id, fn_ParticipantAge(p.participant_id) AS age
        FROM   Enrollment    e
        JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
        JOIN   TreatmentArm  ta ON e.arm_id          = ta.arm_id
        JOIN   Participant   p  ON e.participant_id  = p.participant_id
        WHERE  e.status = 'Active'
        ORDER BY ct.trial_code, e.enrollment_id;

    v_row  cur_active_enrollments%ROWTYPE;
BEGIN
    OPEN cur_active_enrollments;
    LOOP
        FETCH cur_active_enrollments INTO v_row;
        EXIT WHEN cur_active_enrollments%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Trial: ' || v_row.trial_code ||
            ' | Arm: '  || v_row.arm_name  ||
            ' | Code: ' || v_row.randomization_code ||
            ' | Age: '  || v_row.age
        );
    END LOOP;
    CLOSE cur_active_enrollments;
END;
/

-- M2. Cursor FOR loop — Simpler syntax for adverse event summary
DECLARE
BEGIN
    FOR rec IN (
        SELECT ae.event_id, ae.severity, ae.is_serious, ae.onset_date,
               ct.trial_code
        FROM   AdverseEvent  ae
        JOIN   Enrollment    e  ON ae.enrollment_id = e.enrollment_id
        JOIN   ClinicalTrial ct ON e.trial_id       = ct.trial_id
        ORDER BY ae.onset_date
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            '[' || rec.trial_code || '] Event #' || rec.event_id ||
            ' | Severity: ' || rec.severity ||
            ' | Serious: '  || rec.is_serious ||
            ' | Date: '     || TO_CHAR(rec.onset_date, 'DD-MON-YYYY')
        );
    END LOOP;
END;
/

-- ============================================================
--  SECTION N: ADVANCED / COMPLEX QUERIES
-- ============================================================

-- N1. Pivot-style — Lab test results as columns per participant (using CASE)
SELECT p.participant_id,
       MAX(CASE WHEN lr.test_name = 'HbA1c'              THEN lr.value END) AS hba1c,
       MAX(CASE WHEN lr.test_name = 'Fasting Blood Sugar' THEN lr.value END) AS fbs_mg_dl,
       MAX(CASE WHEN lr.test_name = 'Systolic BP'         THEN lr.value END) AS systolic_bp,
       MAX(CASE WHEN lr.test_name = 'HCV RNA (PCR)'       THEN lr.value END) AS hcv_rna,
       MAX(CASE WHEN lr.test_name = 'WBC Count'           THEN lr.value END) AS wbc_count
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id  = e.participant_id
JOIN   Visit         v  ON e.enrollment_id   = v.enrollment_id
JOIN   LabResult     lr ON v.visit_id        = lr.visit_id
WHERE  v.actual_date IS NOT NULL
GROUP BY p.participant_id
ORDER BY p.participant_id;

-- N2. Multi-level aggregation — Trial completion percentage
WITH VisitStats AS (
    SELECT e.trial_id,
           COUNT(v.visit_id)                               AS total_visits,
           SUM(CASE WHEN v.actual_date IS NOT NULL THEN 1 ELSE 0 END) AS completed_visits
    FROM   Enrollment e
    JOIN   Visit      v ON e.enrollment_id = v.enrollment_id
    GROUP BY e.trial_id
)
SELECT ct.trial_code, ct.title, ct.status,
       vs.total_visits, vs.completed_visits,
       ROUND(vs.completed_visits / NULLIF(vs.total_visits, 0) * 100, 1) AS visit_completion_pct
FROM   ClinicalTrial ct
JOIN   VisitStats    vs ON ct.trial_id = vs.trial_id
ORDER BY visit_completion_pct DESC;

-- N3. Audit trail — Who changed what, when (full audit report)
SELECT al.log_id,
       al.table_name, al.record_id, al.action,
       al.changed_by,
       TO_CHAR(al.changed_at, 'DD-MON-YYYY HH24:MI:SS') AS changed_at,
       al.ip_address,
       DBMS_LOB.SUBSTR(al.old_value, 100, 1) AS old_val_preview,
       DBMS_LOB.SUBSTR(al.new_value, 100, 1) AS new_val_preview
FROM   AuditLog al
ORDER BY al.changed_at DESC;

-- N4. Gap analysis — Participants eligible but never scheduled a follow-up visit
SELECT p.participant_id, e.enrollment_id, e.randomization_code,
       ct.trial_code
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id = e.participant_id
JOIN   ClinicalTrial ct ON e.trial_id       = ct.trial_id
WHERE  e.status = 'Active'
  AND  NOT EXISTS (
      SELECT 1 FROM Visit v
      WHERE  v.enrollment_id = e.enrollment_id
        AND  v.visit_type    = 'Follow-up'
  )
ORDER BY ct.trial_code;

-- N5. Drug interaction concern — Participants on both a trial drug AND a concomitant statin
SELECT DISTINCT p.participant_id,
       ct.trial_code, ta.arm_name, ta.arm_type,
       cm.drug_name AS concomitant_med, cm.dose
FROM   Participant   p
JOIN   Enrollment    e  ON p.participant_id  = e.participant_id
JOIN   TreatmentArm  ta ON e.arm_id          = ta.arm_id
JOIN   ClinicalTrial ct ON e.trial_id        = ct.trial_id
JOIN   ConcomitantMed cm ON e.enrollment_id  = cm.enrollment_id
WHERE  ta.arm_type IN ('Drug', 'Combination')
  AND  UPPER(cm.drug_name) LIKE '%STATIN%'
ORDER BY p.participant_id;

-- N6. Safety signal — Trials with adverse event rate > 30% of enrollments
WITH AERate AS (
    SELECT e.trial_id,
           COUNT(DISTINCT e.enrollment_id)  AS total_enrollments,
           COUNT(DISTINCT ae.enrollment_id) AS enrollments_with_ae
    FROM   Enrollment   e
    LEFT JOIN AdverseEvent ae ON e.enrollment_id = ae.enrollment_id
    GROUP BY e.trial_id
)
SELECT ct.trial_code, ct.title,
       ar.total_enrollments,
       ar.enrollments_with_ae,
       ROUND(ar.enrollments_with_ae / NULLIF(ar.total_enrollments, 0) * 100, 1) AS ae_rate_pct
FROM   AERate ar
JOIN   ClinicalTrial ct ON ar.trial_id = ct.trial_id
WHERE  ar.enrollments_with_ae / NULLIF(ar.total_enrollments, 0) > 0.30
ORDER BY ae_rate_pct DESC;

-- End of 03_queries.sql
