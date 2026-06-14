-- ============================================================
--  CLINICAL TRIAL MANAGEMENT SYSTEM (CTMS)
--  FILE 2: SAMPLE DATA (DML — INSERT Statements)
--  Context: Famous Pakistani hospitals, Pakistani names,
--           common clinical trials & treatments in Pakistan
--
--  UPDATED FOR NORMALIZED SCHEMA (01_tables_normalized.sql)
--  Changes from original:
--    • Investigator inserts split: base table + PrincipalInvestigator
--      + SubInvestigator (ISA specialization)
--    • AdverseEvent inserts split: base table + SeriousAdverseEvent
--      + NonSeriousAdverseEvent (ISA specialization)
--    • RegulatoryBody inserted before ProtocolAmendment
--    • ProtocolAmendment uses regulatory_body_id FK instead of
--      free-text approved_by
-- ============================================================

-- ============================================================
--  1. TrialSite — Famous hospitals in Pakistan
-- ============================================================
INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Aga Khan University Hospital', 'Pakistan', 'Karachi', '+92-21-34930051', DATE '2022-01-15');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Shaukat Khanum Memorial Cancer Hospital & Research Centre', 'Pakistan', 'Lahore', '+92-42-35945100', DATE '2022-02-01');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Pakistan Institute of Medical Sciences (PIMS)', 'Pakistan', 'Islamabad', '+92-51-9261170', DATE '2022-03-10');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Services Hospital Lahore', 'Pakistan', 'Lahore', '+92-42-99203424', DATE '2022-04-05');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Holy Family Hospital Rawalpindi', 'Pakistan', 'Rawalpindi', '+92-51-9290301', DATE '2022-04-20');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Jinnah Postgraduate Medical Centre (JPMC)', 'Pakistan', 'Karachi', '+92-21-99201300', DATE '2022-05-12');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Mayo Hospital Lahore', 'Pakistan', 'Lahore', '+92-42-99203456', DATE '2022-06-01');

INSERT INTO TrialSite (site_name, country, city, contact_phone, approval_date) VALUES
    ('Liaquat National Hospital', 'Pakistan', 'Karachi', '+92-21-34412000', DATE '2022-07-08');

-- ============================================================
--  2. Investigator — Base table (common columns only)
--     NORMALIZED: supervised_by, sponsor_approval, specialization
--     removed from this table — see sections 2a and 2b below
-- ============================================================
-- Principal Investigators
INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Tariq Mahmood Chaudhry', 'tariq.chaudhry@akuh.edu.pk', 'Principal', 1, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Faisal Karim Siddiqui', 'faisal.siddiqui@skmch.org.pk', 'Principal', 2, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Nadia Akhtar Qureshi', 'nadia.qureshi@pims.gov.pk', 'Principal', 3, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Usman Bashir Rana', 'usman.rana@services.edu.pk', 'Principal', 4, 'Y');

-- Sub-Investigators
INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Hira Zulfiqar Butt', 'hira.butt@akuh.edu.pk', 'Sub', 1, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Kamran Yousuf Sheikh', 'kamran.sheikh@skmch.org.pk', 'Sub', 2, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Zainab Farooqi Mirza', 'zainab.mirza@pims.gov.pk', 'Sub', 3, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Bilal Anwar Hashmi', 'bilal.hashmi@holyfamily.edu.pk', 'Sub', 5, 'Y');

-- Coordinators
INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Sana Riaz Gillani', 'sana.gillani@jpmc.edu.pk', 'Coordinator', 6, 'Y');

INSERT INTO Investigator (full_name, email, role_type, site_id, is_active) VALUES
    ('Dr. Aamir Saleem Abbasi', 'aamir.abbasi@mayo.edu.pk', 'Coordinator', 7, 'Y');

-- ============================================================
--  2a. PrincipalInvestigator — sponsor_approval (Principals only)
--      investigator_id 1,2,3,4 are the 4 Principals inserted above
-- ============================================================
INSERT INTO PrincipalInvestigator (investigator_id, sponsor_approval) VALUES (1, 'DRAP-APVL-001');
INSERT INTO PrincipalInvestigator (investigator_id, sponsor_approval) VALUES (2, 'DRAP-APVL-002');
INSERT INTO PrincipalInvestigator (investigator_id, sponsor_approval) VALUES (3, 'DRAP-APVL-003');
INSERT INTO PrincipalInvestigator (investigator_id, sponsor_approval) VALUES (4, 'DRAP-APVL-004');

-- ============================================================
--  2b. SubInvestigator — supervised_by + specialization (Subs only)
--      investigator_id 5,6,7,8 are the 4 Sub investigators above
-- ============================================================
INSERT INTO SubInvestigator (investigator_id, supervised_by, specialization) VALUES (5, 1, 'Endocrinology');
INSERT INTO SubInvestigator (investigator_id, supervised_by, specialization) VALUES (6, 2, 'Oncology');
INSERT INTO SubInvestigator (investigator_id, supervised_by, specialization) VALUES (7, 3, 'Cardiology');
INSERT INTO SubInvestigator (investigator_id, supervised_by, specialization) VALUES (8, 4, 'Pulmonology');

-- ============================================================
--  3. Participant — 15 trial subjects (screened at various sites)
-- ============================================================
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1975-03-22', 'M', 'Passed',    1, DATE '2023-02-01', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1982-07-14', 'F', 'Passed',    1, DATE '2023-02-03', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1990-11-30', 'M', 'Passed',    2, DATE '2023-03-10', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1968-05-17', 'F', 'Passed',    2, DATE '2023-03-15', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1955-09-08', 'M', 'Passed',    3, DATE '2023-04-01', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1978-01-25', 'F', 'Passed',    3, DATE '2023-04-05', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1985-06-12', 'M', 'Passed',    4, DATE '2023-05-12', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1962-12-03', 'F', 'Passed',    5, DATE '2023-05-20', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1995-04-19', 'M', 'Passed',    6, DATE '2023-06-01', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1971-08-28', 'F', 'Passed',    7, DATE '2023-06-10', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1988-02-14', 'M', 'Failed',    1, NULL,              NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1973-10-05', 'F', 'Withdrawn', 2, DATE '2023-03-20', DATE '2023-07-01');
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1960-07-22', 'M', 'Passed',    3, DATE '2023-04-10', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1980-03-31', 'F', 'Passed',    4, DATE '2023-05-25', NULL);
INSERT INTO Participant (dob, gender, screening_status, site_id, consent_date, withdrawal_date) VALUES
    (DATE '1993-09-18', 'M', 'Pending',   5, NULL,              NULL);

-- ============================================================
--  4. ClinicalTrial — Common/famous trials in Pakistan
-- ============================================================
INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2023-001',
     'Efficacy of Metformin vs Empagliflozin in Type-2 Diabetes in Pakistani Adults',
     'III', 'Active', DATE '2023-02-01', NULL, 1);

INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2023-002',
     'Breast Cancer Treatment Outcomes with Trastuzumab in HER2-Positive Pakistani Patients',
     'II', 'Active', DATE '2023-03-15', NULL, 2);

INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2022-003',
     'Direct-Acting Antivirals (Sofosbuvir/Daclatasvir) for Hepatitis C Genotype 3 in Pakistan',
     'IV', 'Completed', DATE '2022-04-01', DATE '2023-04-01', 3);

INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2023-004',
     'Amlodipine vs Losartan in Newly Diagnosed Hypertension — Multi-Site Pakistan Study',
     'III', 'Active', DATE '2023-05-01', NULL, 4);

INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2023-005',
     'Typhoid Conjugate Vaccine (TCV) Effectiveness Booster Study in Karachi',
     'IV', 'Active', DATE '2023-06-01', NULL, 1);

INSERT INTO ClinicalTrial (trial_code, title, phase, status, start_date, end_date, lead_investigator_id) VALUES
    ('CT-PAK-2022-006',
     'Short-Course Rifampicin-Pyrazinamide Regimen for Latent Tuberculosis in Pakistan',
     'II', 'Completed', DATE '2022-01-15', DATE '2023-01-15', 2);

-- ============================================================
--  5. TreatmentArm — Drug/Placebo arms for each trial
-- ============================================================
-- Trial 1: Diabetes
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (1, 'Metformin 1000mg twice daily',    'Drug',    1000.00, 60);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (1, 'Empagliflozin 10mg once daily',   'Drug',      10.00, 60);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (1, 'Placebo Control',                 'Placebo',    NULL, 30);

-- Trial 2: Breast Cancer
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (2, 'Trastuzumab 8mg/kg loading + 6mg/kg maintenance', 'Drug', 8.00, 40);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (2, 'Trastuzumab + Pertuzumab Combination',            'Combination', 8.00, 40);

-- Trial 3: Hepatitis C (completed)
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (3, 'Sofosbuvir 400mg + Daclatasvir 60mg (12 weeks)', 'Combination', 400.00, 80);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (3, 'Standard of Care Ribavirin Arm',                  'Drug',        600.00, 40);

-- Trial 4: Hypertension
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (4, 'Amlodipine 5mg once daily',   'Drug',  5.00, 50);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (4, 'Losartan 50mg once daily',    'Drug', 50.00, 50);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (4, 'Placebo',                     'Placebo', NULL, 25);

-- Trial 5: Typhoid Vaccine
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (5, 'Typhoid Conjugate Vaccine (Typbar-TCV) Booster', 'Drug', NULL, 100);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (5, 'Meningococcal Control Vaccine',                   'Placebo', NULL, 50);

-- Trial 6: TB (completed)
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (6, 'Rifampicin 600mg + Pyrazinamide 25mg/kg (3 months)', 'Combination', 600.00, 60);
INSERT INTO TreatmentArm (trial_id, arm_name, arm_type, dosage_mg, max_participants) VALUES
    (6, 'Isoniazid Standard 6-Month Regimen',                  'Drug',        300.00, 60);

-- ============================================================
--  6. Enrollment — Active participants in arms
-- ============================================================
-- Trial 1 — Diabetes
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (1, 1, 1, DATE '2023-02-15', 'RND-T1-P01-A', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (2, 2, 1, DATE '2023-02-18', 'RND-T1-P02-B', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (5, 1, 1, DATE '2023-04-05', 'RND-T1-P05-A', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (6, 3, 1, DATE '2023-04-10', 'RND-T1-P06-C', 'Active');

-- Trial 2 — Breast Cancer
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (3, 4, 2, DATE '2023-03-20', 'RND-T2-P03-A', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (4, 5, 2, DATE '2023-03-22', 'RND-T2-P04-B', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (10, 4, 2, DATE '2023-06-15', 'RND-T2-P10-A', 'Active');

-- Trial 3 — Hepatitis C (completed)
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (13, 6, 3, DATE '2022-04-20', 'RND-T3-P13-A', 'Completed');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (14, 7, 3, DATE '2022-04-25', 'RND-T3-P14-B', 'Completed');

-- Trial 4 — Hypertension
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (7, 8,  4, DATE '2023-05-15', 'RND-T4-P07-A', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (8, 9,  4, DATE '2023-05-22', 'RND-T4-P08-B', 'Active');
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (9, 10, 4, DATE '2023-06-05', 'RND-T4-P09-C', 'Active');

-- Withdrawn participant
INSERT INTO Enrollment (participant_id, arm_id, trial_id, enrollment_date, randomization_code, status) VALUES
    (12, 2, 1, DATE '2023-03-22', 'RND-T1-P12-W', 'Withdrawn');

-- ============================================================
--  7. Visit — Scheduled/actual visits per enrollment
-- ============================================================
-- Enrollment 1 (Participant 1, Trial 1)
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (1, 1, DATE '2023-02-15', DATE '2023-02-15', 'Screening',  1);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (1, 2, DATE '2023-03-01', DATE '2023-03-02', 'Baseline',   5);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (1, 3, DATE '2023-06-01', DATE '2023-06-03', 'Follow-up',  5);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (1, 4, DATE '2023-09-01', NULL,              'Final',      5);

-- Enrollment 2 (Participant 2, Trial 1)
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (2, 1, DATE '2023-02-18', DATE '2023-02-18', 'Screening',  1);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (2, 2, DATE '2023-03-05', DATE '2023-03-05', 'Baseline',   5);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (2, 3, DATE '2023-06-05', DATE '2023-06-06', 'Follow-up',  5);

-- Enrollment 5 (Participant 3, Trial 2 — Cancer)
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (5, 1, DATE '2023-03-20', DATE '2023-03-20', 'Screening',  2);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (5, 2, DATE '2023-04-05', DATE '2023-04-06', 'Baseline',   6);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (5, 3, DATE '2023-07-05', DATE '2023-07-07', 'Follow-up',  6);

-- Enrollment 10 (Participant 7, Trial 4 — Hypertension)
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (10, 1, DATE '2023-05-15', DATE '2023-05-15', 'Screening', 4);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (10, 2, DATE '2023-06-01', DATE '2023-06-02', 'Baseline',  7);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (10, 3, DATE '2023-09-01', DATE '2023-09-03', 'Follow-up', 7);

-- Enrollment 8 (Hepatitis C — Completed)
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (8, 1, DATE '2022-04-20', DATE '2022-04-20', 'Screening',  3);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (8, 2, DATE '2022-05-01', DATE '2022-05-01', 'Baseline',   7);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (8, 3, DATE '2022-08-01', DATE '2022-08-02', 'Follow-up',  7);
INSERT INTO Visit (enrollment_id, visit_number, scheduled_date, actual_date, visit_type, conducted_by) VALUES
    (8, 4, DATE '2022-10-15', DATE '2022-10-15', 'Final',      3);

-- ============================================================
--  8. LabResult — Test results per visit
-- ============================================================
-- Visit 2 (Baseline, Participant 1, Diabetes)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (2, 'HbA1c',              8.90,  '%',       4.00,  5.70,  'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (2, 'Fasting Blood Sugar', 186.00, 'mg/dL', 70.00, 99.00, 'Y');

-- Visit 3 (Follow-up, Participant 1 — improved)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (3, 'HbA1c',              7.20,  '%',       4.00,  5.70,  'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (3, 'Fasting Blood Sugar', 132.00, 'mg/dL', 70.00, 99.00, 'Y');

-- Visit 6 (Baseline, Participant 2, Diabetes)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (6, 'HbA1c',    9.10,  '%',     4.00,  5.70,  'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (6, 'Creatinine', 0.85, 'mg/dL', 0.50,  1.20,  'N');

-- Visit 9 (Baseline, Participant 3, Cancer)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (9, 'WBC Count',     3.20,   'x10^9/L', 4.00,   11.00,  'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (9, 'Haemoglobin',   9.80,   'g/dL',    12.00,  16.00,  'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (9, 'Platelet Count', 210.00, 'x10^9/L', 150.00, 400.00, 'N');

-- Visit 12 (Baseline, Participant 7, Hypertension)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (12, 'Systolic BP',     155.00, 'mmHg',  90.00, 120.00, 'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (12, 'Diastolic BP',    98.00,  'mmHg',  60.00,  80.00, 'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (12, 'Serum Potassium', 4.10,   'mEq/L', 3.50,   5.00,  'N');

-- Visit 16 (Hepatitis C — Baseline)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (16, 'HCV RNA (PCR)', 2450000.00, 'IU/mL', 0.00, 15.00, 'Y');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (16, 'ALT',           87.00,      'U/L',   7.00, 56.00, 'Y');

-- Visit 19 (Hepatitis C — Final, SVR12)
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (19, 'HCV RNA (PCR)', 0.00,  'IU/mL', 0.00, 15.00, 'N');
INSERT INTO LabResult (visit_id, test_name, value, unit, normal_range_low, normal_range_high, is_abnormal) VALUES
    (19, 'ALT',           28.00, 'U/L',   7.00, 56.00, 'N');

-- ============================================================
--  9. AdverseEvent — Base table (common columns only)
--     NORMALIZED: reg_report_id, notified_date, self_resolved
--     removed — see sections 9a and 9b below
-- ============================================================
-- Event 1: Mild nausea — Diabetes trial, Participant 2 (NON-SERIOUS)
INSERT INTO AdverseEvent (enrollment_id, visit_id, description, severity, onset_date,
    resolved_date, is_serious, causality, reported_by) VALUES
    (2, 6, 'Mild nausea and gastrointestinal discomfort following Empagliflozin initiation.',
     'Mild', DATE '2023-03-06', DATE '2023-03-12', 'N', 'Probable', 1);

-- Event 2: Severe neutropenia — Cancer trial (SERIOUS)
INSERT INTO AdverseEvent (enrollment_id, visit_id, description, severity, onset_date,
    resolved_date, is_serious, causality, reported_by) VALUES
    (5, 10, 'Grade 3 neutropenia detected post Trastuzumab cycle 2. Admitted for G-CSF support.',
     'Severe', DATE '2023-07-10', DATE '2023-07-20', 'Y', 'Probable', 2);

-- Event 3: Moderate dizziness — Hypertension trial (NON-SERIOUS)
INSERT INTO AdverseEvent (enrollment_id, visit_id, description, severity, onset_date,
    resolved_date, is_serious, causality, reported_by) VALUES
    (10, 13, 'Moderate postural dizziness and hypotension reported after Amlodipine 5mg dose.',
     'Moderate', DATE '2023-06-03', DATE '2023-06-10', 'N', 'Possible', 4);

-- Event 4: Elevated ALT outside visit — Hepatitis C (NON-SERIOUS)
INSERT INTO AdverseEvent (enrollment_id, visit_id, description, severity, onset_date,
    resolved_date, is_serious, causality, reported_by) VALUES
    (8, NULL, 'Transient ALT elevation (3x ULN) reported outside scheduled visit. Resolved spontaneously.',
     'Moderate', DATE '2022-06-15', DATE '2022-07-01', 'N', 'Possible', 3);

-- ============================================================
--  9a. SeriousAdverseEvent — Serious-only columns
--      event_id 2 is the only serious event above
-- ============================================================
INSERT INTO SeriousAdverseEvent (event_id, reg_report_id, notified_date) VALUES
    (2, 'SAE-DRAP-2023-045', DATE '2023-07-11');

-- ============================================================
--  9b. NonSeriousAdverseEvent — Non-serious-only columns
--      event_id 1, 3, 4 are the non-serious events above
-- ============================================================
INSERT INTO NonSeriousAdverseEvent (event_id, self_resolved) VALUES (1, 'Y');
INSERT INTO NonSeriousAdverseEvent (event_id, self_resolved) VALUES (3, 'N');
INSERT INTO NonSeriousAdverseEvent (event_id, self_resolved) VALUES (4, 'Y');

-- ============================================================
--  10. ConcomitantMed — Co-medications per enrollment
-- ============================================================
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (1, 'Atorvastatin', '20mg once daily', DATE '2022-06-01', NULL);
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (1, 'Aspirin',      '75mg once daily', DATE '2021-01-15', NULL);
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (2, 'Pantoprazole', '40mg once daily', DATE '2023-02-18', DATE '2023-04-18');
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (5, 'Ondansetron',  '4mg as needed',   DATE '2023-04-06', NULL);
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (5, 'Folic Acid',   '5mg once daily',  DATE '2023-04-06', NULL);
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (10, 'Hydrochlorothiazide', '12.5mg once daily', DATE '2023-05-15', NULL);
INSERT INTO ConcomitantMed (enrollment_id, drug_name, dose, start_date, end_date) VALUES
    (8,  'Vitamin D3',  '50000 IU weekly', DATE '2022-04-20', DATE '2022-10-15');

-- ============================================================
--  11. SystemUser — Abdullah, Abdul Rehman, Shahzaib + extras
-- ============================================================
INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('Abdullah',
     'Admin',
     '$2b$12$AbdullahHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-20 09:15:00',
     NULL);

INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('AbdulRehman',
     'Investigator',
     '$2b$12$AbdulRehmanHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-19 14:30:00',
     1);

INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('Shahzaib',
     'Auditor',
     '$2b$12$ShahzaibHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-18 11:00:00',
     NULL);

INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('dr_faisal_ctms',
     'Investigator',
     '$2b$12$FaisalHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-17 08:45:00',
     2);

INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('dr_nadia_ctms',
     'Investigator',
     '$2b$12$NadiaHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-15 10:20:00',
     3);

INSERT INTO SystemUser (username, role_type, password_hash, last_login, investigator_id) VALUES
    ('audit_viewer_01',
     'Viewer',
     '$2b$12$ViewerHashXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
     TIMESTAMP '2024-01-10 16:00:00',
     NULL);

-- ============================================================
--  12. AuditLog — Regulatory change records
-- ============================================================
INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address) VALUES
    ('Enrollment', 13, 'UPDATE',
     '{"status":"Active"}',
     '{"status":"Withdrawn"}',
     'AbdulRehman',
     TIMESTAMP '2023-07-01 10:30:00',
     '10.0.1.45');

INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address) VALUES
    ('AdverseEvent', 2, 'INSERT',
     NULL,
     '{"event_id":2,"severity":"Severe","is_serious":"Y"}',
     'dr_faisal_ctms',
     TIMESTAMP '2023-07-10 09:15:00',
     '10.0.2.12');

INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address) VALUES
    ('LabResult', 1, 'UPDATE',
     '{"value":8.90,"is_abnormal":"Y"}',
     '{"value":8.90,"is_abnormal":"Y"}',
     'Shahzaib',
     TIMESTAMP '2023-03-02 14:00:00',
     '10.0.3.77');

INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address) VALUES
    ('Visit', 4, 'UPDATE',
     '{"actual_date":null}',
     '{"actual_date":"2023-09-01"}',
     'AbdulRehman',
     TIMESTAMP '2023-09-01 17:00:00',
     '10.0.1.45');

INSERT INTO AuditLog (table_name, record_id, action, old_value, new_value, changed_by, changed_at, ip_address) VALUES
    ('ClinicalTrial', 3, 'UPDATE',
     '{"status":"Active"}',
     '{"status":"Completed"}',
     'Abdullah',
     TIMESTAMP '2023-04-02 08:00:00',
     '10.0.0.1');

-- ============================================================
--  13. RegulatoryBody — Must be inserted BEFORE ProtocolAmendment
--      NORMALIZED: extracted from ProtocolAmendment.approved_by
--      body_id will be 1 (first row, auto-generated identity)
-- ============================================================
INSERT INTO RegulatoryBody (body_name, abbreviation, country) VALUES
    ('Drug Regulatory Authority of Pakistan', 'DRAP', 'Pakistan');

-- ============================================================
--  14. ProtocolAmendment — Uses regulatory_body_id FK (= 1)
--      instead of old free-text approved_by column
-- ============================================================
INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (1, 'v1.0',
     'Initial protocol approved. Eligibility: HbA1c 7.5-11%, age 30-70, no severe renal impairment.',
     1, DATE '2023-01-20');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (1, 'v1.1',
     'Age upper limit revised to 75 years following Safety Monitoring Board recommendation.',
     1, DATE '2023-06-15');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (2, 'v1.0',
     'Phase II Trastuzumab trial protocol approved. HER2 positivity confirmed by IHC 3+ or FISH.',
     1, DATE '2023-03-01');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (3, 'v1.0',
     'HCV Genotype 3 DAA trial — initial 12-week SOF/DCV protocol approved.',
     1, DATE '2022-03-20');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (4, 'v1.0',
     'Hypertension multi-site protocol approved. Primary endpoint: SBP reduction at 24 weeks.',
     1, DATE '2023-04-15');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (4, 'v1.1',
     'Secondary endpoint added: eGFR assessment at week 24 following renal safety concern.',
     1, DATE '2023-08-01');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (5, 'v1.0',
     'TCV booster effectiveness study protocol approved. Endpoint: seroconversion at day 28.',
     1, DATE '2023-05-20');

INSERT INTO ProtocolAmendment (trial_id, version_number, change_summary, regulatory_body_id, approval_date) VALUES
    (6, 'v1.0',
     'Latent TB short-course RZ regimen trial protocol approved. Duration reduced from 6 to 3 months.',
     1, DATE '2022-01-05');

COMMIT;

-- End of 02_data.sql
