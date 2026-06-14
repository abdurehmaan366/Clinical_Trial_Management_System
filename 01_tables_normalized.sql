-- ============================================================
--  CLINICAL TRIAL MANAGEMENT SYSTEM (CTMS)
--  NORMALIZED SCHEMA — Up to Third Normal Form (3NF)
--  Database: Oracle SQL
--  
--  NORMALIZATION ANALYSIS SUMMARY
--  ================================
--  Changes made from original schema:
--
--  1. Investigator (ISA Specialization) — violated 1NF/2NF:
--     sponsor_approval, specialization were partial/role-dependent.
--     FIX: Extracted into PrincipalInvestigator and SubInvestigator tables.
--
--  2. AdverseEvent (ISA Specialization) — violated 1NF:
--     reg_report_id, notified_date (serious-only) and self_resolved
--     (non-serious only) stored in one table with NULL-by-role columns.
--     FIX: Extracted into SeriousAdverseEvent and NonSeriousAdverseEvent.
--
--  3. ProtocolAmendment — approved_by was a free-text VARCHAR:
--     Transitive dependency: approved_by text → implied organization.
--     FIX: Extracted RegulatoryBody lookup table; approved_by becomes FK.
--
--  4. AuditLog — table_name + record_id is a polymorphic FK:
--     Not strictly a normalization violation, but documented as a
--     category/UNION entity — acceptable in relational design.
--     No structural change needed; already in 3NF.
--
--  5. All other tables were already in 3NF:
--     TrialSite, Participant, ClinicalTrial, TreatmentArm,
--     Enrollment, Visit, LabResult, ConcomitantMed, SystemUser
--     — no changes required.
-- ============================================================

-- Drop in reverse dependency order
DROP TABLE AuditLog                CASCADE CONSTRAINTS PURGE;
DROP TABLE NonSeriousAdverseEvent  CASCADE CONSTRAINTS PURGE;
DROP TABLE SeriousAdverseEvent     CASCADE CONSTRAINTS PURGE;
DROP TABLE AdverseEvent            CASCADE CONSTRAINTS PURGE;
DROP TABLE ProtocolAmendment       CASCADE CONSTRAINTS PURGE;
DROP TABLE RegulatoryBody          CASCADE CONSTRAINTS PURGE;
DROP TABLE SystemUser              CASCADE CONSTRAINTS PURGE;
DROP TABLE ConcomitantMed          CASCADE CONSTRAINTS PURGE;
DROP TABLE LabResult               CASCADE CONSTRAINTS PURGE;
DROP TABLE Visit                   CASCADE CONSTRAINTS PURGE;
DROP TABLE Enrollment              CASCADE CONSTRAINTS PURGE;
DROP TABLE TreatmentArm            CASCADE CONSTRAINTS PURGE;
DROP TABLE ClinicalTrial           CASCADE CONSTRAINTS PURGE;
DROP TABLE Participant             CASCADE CONSTRAINTS PURGE;
DROP TABLE SubInvestigator         CASCADE CONSTRAINTS PURGE;
DROP TABLE PrincipalInvestigator   CASCADE CONSTRAINTS PURGE;
DROP TABLE Investigator            CASCADE CONSTRAINTS PURGE;
DROP TABLE TrialSite               CASCADE CONSTRAINTS PURGE;


-- ============================================================
--  SECTION 1: CORE — PEOPLE & ORGANIZATIONS
-- ============================================================

-- ------------------------------------------------------------
--  TABLE: TrialSite  [UNCHANGED — already in 3NF]
--  All non-key attributes depend solely on site_id.
-- ------------------------------------------------------------
CREATE TABLE TrialSite (
    site_id        NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    site_name      VARCHAR2(150) NOT NULL,
    country        VARCHAR2(60)  NOT NULL,
    city           VARCHAR2(80)  NOT NULL,
    contact_phone  VARCHAR2(20)  NULL,
    approval_date  DATE          NOT NULL
);

-- ------------------------------------------------------------
--  TABLE: Investigator  [NORMALIZED — base/supertype table]
--
--  ORIGINAL PROBLEM (1NF / 2NF violation):
--    The original table stored role-specific attributes in a
--    single flat table:
--      • sponsor_approval  → only meaningful for Principal role
--      • specialization    → only meaningful for Sub role
--      • supervised_by     → only meaningful for Sub role
--    These are partial dependencies on role_type (not the PK),
--    which violates 2NF spirit and clutters the entity with NULLs.
--
--  FIX: Investigator holds only attributes common to ALL roles.
--       Role-specific data moved to PrincipalInvestigator and
--       SubInvestigator (ISA / specialization tables below).
-- ------------------------------------------------------------
CREATE TABLE Investigator (
    investigator_id  NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name        VARCHAR2(100) NOT NULL,
    email            VARCHAR2(150) NOT NULL,
    role_type        VARCHAR2(30)  NOT NULL,
    site_id          NUMBER        NOT NULL,
    is_active        CHAR(1)       DEFAULT 'Y' NOT NULL,
    CONSTRAINT uq_inv_email   UNIQUE (email),
    CONSTRAINT chk_inv_role   CHECK (role_type IN ('Principal', 'Sub', 'Coordinator')),
    CONSTRAINT chk_inv_active CHECK (is_active IN ('Y', 'N')),
    CONSTRAINT fk_inv_site    FOREIGN KEY (site_id) REFERENCES TrialSite(site_id)
);

-- ------------------------------------------------------------
--  TABLE: PrincipalInvestigator  [NEW — ISA specialization]
--
--  Stores attributes that ONLY apply to Principal investigators.
--  1:1 mandatory relationship with Investigator (investigator_id is PK+FK).
-- ------------------------------------------------------------
CREATE TABLE PrincipalInvestigator (
    investigator_id  NUMBER        PRIMARY KEY,
    sponsor_approval VARCHAR2(30)  NOT NULL,
    CONSTRAINT fk_pi_inv FOREIGN KEY (investigator_id)
        REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: SubInvestigator  [NEW — ISA specialization]
--
--  Stores attributes that ONLY apply to Sub investigators.
--  supervised_by moved here (self-FK within the supertype).
-- ------------------------------------------------------------
CREATE TABLE SubInvestigator (
    investigator_id  NUMBER       PRIMARY KEY,
    supervised_by    NUMBER       NOT NULL,
    specialization   VARCHAR2(80) NOT NULL,
    CONSTRAINT fk_si_inv   FOREIGN KEY (investigator_id)
        REFERENCES Investigator(investigator_id),
    CONSTRAINT fk_si_super FOREIGN KEY (supervised_by)
        REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: Participant  [UNCHANGED — already in 3NF]
--  All non-key attributes depend solely on participant_id.
-- ------------------------------------------------------------
CREATE TABLE Participant (
    participant_id    NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dob               DATE         NOT NULL,
    gender            CHAR(1)      NOT NULL,
    screening_status  VARCHAR2(20) NOT NULL,
    site_id           NUMBER       NOT NULL,
    consent_date      DATE         NULL,
    withdrawal_date   DATE         NULL,
    CONSTRAINT chk_par_gender  CHECK (gender IN ('M', 'F', 'O')),
    CONSTRAINT chk_par_status  CHECK (screening_status IN ('Pending','Passed','Failed','Withdrawn')),
    CONSTRAINT fk_par_site     FOREIGN KEY (site_id) REFERENCES TrialSite(site_id)
);


-- ============================================================
--  SECTION 2: TRIAL DESIGN
-- ============================================================

-- ------------------------------------------------------------
--  TABLE: ClinicalTrial  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE ClinicalTrial (
    trial_id             NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trial_code           VARCHAR2(30)  NOT NULL,
    title                VARCHAR2(200) NOT NULL,
    phase                VARCHAR2(10)  NOT NULL,
    status               VARCHAR2(20)  NOT NULL,
    start_date           DATE          NOT NULL,
    end_date             DATE          NULL,
    lead_investigator_id NUMBER        NOT NULL,
    CONSTRAINT uq_ct_code    UNIQUE (trial_code),
    CONSTRAINT chk_ct_phase  CHECK (phase  IN ('I','II','III','IV')),
    CONSTRAINT chk_ct_status CHECK (status IN ('Planning','Active','Completed','Suspended')),
    CONSTRAINT fk_ct_lead    FOREIGN KEY (lead_investigator_id)
        REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: TreatmentArm  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE TreatmentArm (
    arm_id           NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trial_id         NUMBER       NOT NULL,
    arm_name         VARCHAR2(80) NOT NULL,
    arm_type         VARCHAR2(20) NOT NULL,
    dosage_mg        NUMBER(8,2)  NULL,
    max_participants NUMBER       NOT NULL,
    CONSTRAINT chk_ta_type CHECK (arm_type IN ('Drug','Placebo','Combination')),
    CONSTRAINT chk_ta_maxp CHECK (max_participants > 0),
    CONSTRAINT fk_ta_trial FOREIGN KEY (trial_id) REFERENCES ClinicalTrial(trial_id)
);


-- ============================================================
--  SECTION 3: ENROLLMENT & VISITS
-- ============================================================

-- ------------------------------------------------------------
--  TABLE: Enrollment  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE Enrollment (
    enrollment_id      NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    participant_id     NUMBER       NOT NULL,
    arm_id             NUMBER       NOT NULL,
    trial_id           NUMBER       NOT NULL,
    enrollment_date    DATE         NOT NULL,
    randomization_code VARCHAR2(20) NOT NULL,
    status             VARCHAR2(20) NOT NULL,
    CONSTRAINT uq_enr_rcode      UNIQUE (randomization_code),
    CONSTRAINT uq_enr_par_trial  UNIQUE (participant_id, trial_id),
    CONSTRAINT chk_enr_status    CHECK (status IN ('Active','Completed','Withdrawn','Lost')),
    CONSTRAINT fk_enr_par        FOREIGN KEY (participant_id)
        REFERENCES Participant(participant_id),
    CONSTRAINT fk_enr_arm        FOREIGN KEY (arm_id)
        REFERENCES TreatmentArm(arm_id),
    CONSTRAINT fk_enr_trial      FOREIGN KEY (trial_id)
        REFERENCES ClinicalTrial(trial_id)
);

-- ------------------------------------------------------------
--  TABLE: Visit  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE Visit (
    visit_id       NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id  NUMBER       NOT NULL,
    visit_number   NUMBER       NOT NULL,
    visit_type     VARCHAR2(20) NOT NULL,
    scheduled_date DATE         NOT NULL,
    actual_date    DATE         NULL,
    conducted_by   NUMBER       NOT NULL,
    notes          CLOB         NULL,
    CONSTRAINT chk_vis_type   CHECK (visit_type IN ('Screening','Baseline','Follow-up','Final')),
    CONSTRAINT uq_vis_enr_num UNIQUE (enrollment_id, visit_number),
    CONSTRAINT fk_vis_enr     FOREIGN KEY (enrollment_id)
        REFERENCES Enrollment(enrollment_id),
    CONSTRAINT fk_vis_inv     FOREIGN KEY (conducted_by)
        REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: LabResult  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE LabResult (
    result_id         NUMBER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    visit_id          NUMBER      NOT NULL,
    test_name         VARCHAR2(80) NOT NULL,
    value             NUMBER(10,4) NOT NULL,
    unit              VARCHAR2(20) NOT NULL,
    normal_range_low  NUMBER(10,4) NULL,
    normal_range_high NUMBER(10,4) NULL,
    is_abnormal       CHAR(1)      NOT NULL,
    recorded_at       TIMESTAMP    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT chk_lr_abnormal CHECK (is_abnormal IN ('Y','N')),
    CONSTRAINT fk_lr_visit     FOREIGN KEY (visit_id) REFERENCES Visit(visit_id)
);


-- ============================================================
--  SECTION 4: SAFETY REPORTING
-- ============================================================

-- ------------------------------------------------------------
--  TABLE: AdverseEvent  [NORMALIZED — supertype only]
--
--  ORIGINAL PROBLEM (1NF violation — partial/role-dependent attributes):
--    • reg_report_id, notified_date → only for is_serious = 'Y'
--    • self_resolved               → only for is_serious = 'N'
--    Storing role-specific NULLable columns in one flat table
--    violates the principle of having each column fully
--    functionally dependent on the key for ALL rows.
--
--  FIX: AdverseEvent keeps only common attributes.
--       Serious-only and Non-serious-only columns moved to
--       SeriousAdverseEvent and NonSeriousAdverseEvent tables.
-- ------------------------------------------------------------
CREATE TABLE AdverseEvent (
    event_id      NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id NUMBER       NOT NULL,
    visit_id      NUMBER       NULL,
    description   CLOB         NOT NULL,
    severity      VARCHAR2(15) NOT NULL,
    onset_date    DATE         NOT NULL,
    resolved_date DATE         NULL,
    is_serious    CHAR(1)      NOT NULL,
    causality     VARCHAR2(20) NOT NULL,
    reported_by   NUMBER       NOT NULL,
    CONSTRAINT chk_ae_severity  CHECK (severity  IN ('Mild','Moderate','Severe','Life-threatening','Fatal')),
    CONSTRAINT chk_ae_serious   CHECK (is_serious IN ('Y','N')),
    CONSTRAINT chk_ae_causality CHECK (causality IN ('Unrelated','Possible','Probable','Definite')),
    CONSTRAINT fk_ae_enr        FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id),
    CONSTRAINT fk_ae_visit      FOREIGN KEY (visit_id)      REFERENCES Visit(visit_id),
    CONSTRAINT fk_ae_inv        FOREIGN KEY (reported_by)   REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: SeriousAdverseEvent  [NEW — ISA specialization]
--
--  Contains attributes applicable ONLY when is_serious = 'Y'.
-- ------------------------------------------------------------
CREATE TABLE SeriousAdverseEvent (
    event_id       NUMBER       PRIMARY KEY,
    reg_report_id  VARCHAR2(40) NOT NULL,
    notified_date  DATE         NOT NULL,
    CONSTRAINT fk_sae_ae FOREIGN KEY (event_id) REFERENCES AdverseEvent(event_id)
);

-- ------------------------------------------------------------
--  TABLE: NonSeriousAdverseEvent  [NEW — ISA specialization]
--
--  Contains attributes applicable ONLY when is_serious = 'N'.
-- ------------------------------------------------------------
CREATE TABLE NonSeriousAdverseEvent (
    event_id     NUMBER  PRIMARY KEY,
    self_resolved CHAR(1) NOT NULL,
    CONSTRAINT chk_nsae_selfres CHECK (self_resolved IN ('Y','N')),
    CONSTRAINT fk_nsae_ae       FOREIGN KEY (event_id) REFERENCES AdverseEvent(event_id)
);

-- ------------------------------------------------------------
--  TABLE: ConcomitantMed  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE ConcomitantMed (
    med_id        NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id NUMBER        NOT NULL,
    drug_name     VARCHAR2(100) NOT NULL,
    dose          VARCHAR2(40)  NULL,
    start_date    DATE          NOT NULL,
    end_date      DATE          NULL,
    CONSTRAINT fk_cm_enr FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id)
);


-- ============================================================
--  SECTION 5: REGULATORY & SECURITY
-- ============================================================

-- ------------------------------------------------------------
--  TABLE: RegulatoryBody  [NEW — extracted from ProtocolAmendment]
--
--  ORIGINAL PROBLEM (3NF transitive dependency):
--    In ProtocolAmendment, approved_by was a free-text VARCHAR2
--    (e.g. 'Drug Regulatory Authority of Pakistan (DRAP)').
--    This creates a transitive dependency:
--      amendment_id → approved_by_text → implied organization details
--    Any attribute of the approving body (e.g. country, abbreviation)
--    would depend on approved_by, not on the PK — violating 3NF.
--
--  FIX: Introduce RegulatoryBody lookup table; ProtocolAmendment
--       now stores a FK (regulatory_body_id) instead of free text.
-- ------------------------------------------------------------
CREATE TABLE RegulatoryBody (
    body_id      NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    body_name    VARCHAR2(200) NOT NULL,
    abbreviation VARCHAR2(30)  NULL,
    country      VARCHAR2(60)  NOT NULL,
    CONSTRAINT uq_rb_name UNIQUE (body_name)
);

-- ------------------------------------------------------------
--  TABLE: ProtocolAmendment  [NORMALIZED — approved_by is now FK]
-- ------------------------------------------------------------
CREATE TABLE ProtocolAmendment (
    amendment_id       NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trial_id           NUMBER       NOT NULL,
    version_number     VARCHAR2(10) NOT NULL,
    change_summary     CLOB         NOT NULL,
    regulatory_body_id NUMBER       NOT NULL,   -- replaces free-text approved_by
    approval_date      DATE         NOT NULL,
    CONSTRAINT uq_pa_trial_ver UNIQUE (trial_id, version_number),
    CONSTRAINT fk_pa_trial     FOREIGN KEY (trial_id)
        REFERENCES ClinicalTrial(trial_id),
    CONSTRAINT fk_pa_regbody   FOREIGN KEY (regulatory_body_id)
        REFERENCES RegulatoryBody(body_id)
);

-- ------------------------------------------------------------
--  TABLE: SystemUser  [UNCHANGED — already in 3NF]
-- ------------------------------------------------------------
CREATE TABLE SystemUser (
    user_id         NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username        VARCHAR2(40)  NOT NULL,
    role_type       VARCHAR2(20)  NOT NULL,
    password_hash   VARCHAR2(256) NOT NULL,
    last_login      TIMESTAMP     NULL,
    investigator_id NUMBER        NULL,
    CONSTRAINT uq_su_username UNIQUE (username),
    CONSTRAINT chk_su_role    CHECK (role_type IN ('Admin','Investigator','Auditor','Viewer')),
    CONSTRAINT fk_su_inv      FOREIGN KEY (investigator_id)
        REFERENCES Investigator(investigator_id)
);

-- ------------------------------------------------------------
--  TABLE: AuditLog  [UNCHANGED — already in 3NF]
--  Polymorphic/UNION entity — documented, not changed.
-- ------------------------------------------------------------
CREATE TABLE AuditLog (
    log_id     NUMBER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR2(60) NOT NULL,
    record_id  NUMBER       NOT NULL,
    action     VARCHAR2(10) NOT NULL,
    old_value  CLOB         NULL,
    new_value  CLOB         NULL,
    changed_by VARCHAR2(60) NOT NULL,
    changed_at TIMESTAMP    DEFAULT SYSTIMESTAMP NOT NULL,
    ip_address VARCHAR2(45) NULL,
    CONSTRAINT chk_al_action CHECK (action IN ('INSERT','UPDATE','DELETE'))
);


-- ============================================================
--  INDEXES (preserved + new ones for added tables)
-- ============================================================
CREATE INDEX idx_inv_site       ON Investigator(site_id);
CREATE INDEX idx_par_site       ON Participant(site_id);
CREATE INDEX idx_par_status     ON Participant(screening_status);
CREATE INDEX idx_ct_status      ON ClinicalTrial(status);
CREATE INDEX idx_ta_trial       ON TreatmentArm(trial_id);
CREATE INDEX idx_enr_part       ON Enrollment(participant_id);
CREATE INDEX idx_enr_arm        ON Enrollment(arm_id);
CREATE INDEX idx_enr_trial      ON Enrollment(trial_id);
CREATE INDEX idx_vis_enr        ON Visit(enrollment_id);
CREATE INDEX idx_vis_inv        ON Visit(conducted_by);
CREATE INDEX idx_lr_visit       ON LabResult(visit_id);
CREATE INDEX idx_ae_enr         ON AdverseEvent(enrollment_id);
CREATE INDEX idx_ae_serious     ON AdverseEvent(is_serious);
CREATE INDEX idx_cm_enr         ON ConcomitantMed(enrollment_id);
CREATE INDEX idx_al_table       ON AuditLog(table_name);
CREATE INDEX idx_al_changed_at  ON AuditLog(changed_at);
CREATE INDEX idx_pa_trial       ON ProtocolAmendment(trial_id);
CREATE INDEX idx_pa_regbody     ON ProtocolAmendment(regulatory_body_id);
CREATE INDEX idx_si_supervised  ON SubInvestigator(supervised_by);

-- End of 01_tables_normalized.sql
