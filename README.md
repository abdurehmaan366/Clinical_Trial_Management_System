# Clinical Trial Management System (CTMS)

Clinical Trial Management System built on Oracle 21c XE with Java Swing GUI. Features 13 normalized tables, 17 foreign keys, 4 audit triggers, stored procedures, views, and a live SQL Query Runner. Covers full DB syllabus: ERD, EERD, normalization (3NF/BCNF), joins, roles, and transactions.

---

## Technology Stack

| Component | Technology |
|---|---|
| RDBMS | Oracle Database 21c XE (XEPDB1) |
| JDBC Driver | ojdbc11.jar — Oracle Thin driver |
| Application | Java 17 + Swing (single-file CTMSApp.java) |
| Layout Pattern | JTabbedPane + CardLayout |
| Authentication | DB-level credentials (ctms_user / ctms_pass123) |
| Audit Mechanism | 4 Oracle Triggers (one per audited table) |

---

## Database Schema — 13 Tables

### Core — People & Organizations
| Table | Description |
|---|---|
| `TrialSite` | Physical locations where trials are conducted; each must receive regulatory approval |
| `Investigator` | Supertype for Principal and Sub-Investigators; includes self-referencing recursive FK |
| `Participant` | Trial subjects — screened, consented, enrolled; failed participants retained for audit |
| `SystemUser` | Application-level users mapped optionally to Investigators |

### Trial Design
| Table | Description |
|---|---|
| `ClinicalTrial` | Master record per trial protocol — one trial has many arms and runs across many sites |
| `TreatmentArm` | Drug/Placebo/Combination arms belonging to a trial |

### Enrollment & Clinical Data
| Table | Description |
|---|---|
| `Enrollment` | Associative entity resolving M:N between Participant and TreatmentArm |
| `Visit` | Weak entity — scheduled/actual visits owned by an Enrollment |
| `LabResult` | Weak entity — test results produced by a Visit |
| `ConcomitantMed` | Weak entity — medications taken alongside trial treatment, owned by Enrollment |

### Safety & Regulatory
| Table | Description |
|---|---|
| `AdverseEvent` | Supertype — every event must be classified as Serious or Non-Serious (total, disjoint ISA) |
| `ProtocolAmendment` | Weak entity — version-controlled amendments owned by a ClinicalTrial |
| `AuditLog` | Category/union type — logs changes to Enrollment, Visit, LabResult, and AdverseEvent |

---

## Database Concepts Implemented

| Concept | Where Applied |
|---|---|
| **Primary Keys** | All 13 tables — NUMBER type with Oracle sequences |
| **Foreign Keys** | 17 FKs total with appropriate ON DELETE CASCADE where applicable |
| **CHECK Constraints** | 10+ — `arm_type IN ('Drug','Placebo','Combination')`, `is_serious IN ('Y','N')`, etc. |
| **UNIQUE Constraints** | 5 — `email` on Investigator, composite `(participant_id, trial_id)` on Enrollment |
| **INNER JOIN** | Enrollment ⋈ Visit ⋈ LabResult — active participants only |
| **LEFT OUTER JOIN** | All Participants LEFT JOIN Enrollment — includes unenrolled |
| **RIGHT / FULL OUTER JOIN** | Sites RIGHT JOIN Trials; FULL OUTER for compliance gap analysis |
| **SELF JOIN** | Investigator table — sub-to-principal supervisor mapping via `supervised_by` FK |
| **Correlated Subquery** | Adverse event rate per arm vs. average across all arms of same trial |
| **Views** | `vw_ActiveEnrollments`, `vw_SiteAdverseRates`, `vw_AuditSummary`, `vw_AbnormalLabs` |
| **Indexes** | 5 — `IDX_Visit_EnrollId`, `IDX_AuditLog_RecordId`, `IDX_LabResult_IsAbnormal` |
| **Triggers** | 4 audit triggers — `trg_Enrollment_Audit`, `trg_Visit_Audit`, `trg_LabResult_Audit`, `trg_AE_Audit` |
| **Stored Procedures** | `sp_EnrollParticipant` (atomic), `sp_ScheduleVisits`, `sp_GenerateSiteReport` |
| **Functions** | `fn_AdverseRate(trial_id, arm_id)`, `fn_ParticipantAge(participant_id)` |
| **Transactions** | `sp_EnrollParticipant` — INSERT Enrollment + Visit batch in single COMMIT block |
| **Roles & Access Control** | `investigator_role` (SELECT/INSERT visits), `auditor_role` (SELECT AuditLog only) |
| **Normalization** | All 13 tables in 3NF/BCNF — full UNF → 1NF → 2NF → 3NF walkthrough on 3 tables |

---

## EERD Concepts (6 Total)

| Concept | Where Applied |
|---|---|
| **ISA — Partial, Disjoint** | `Investigator` → `PrincipalInvestigator` / `SubInvestigator` — an investigator may exist without a subtype |
| **ISA — Total, Disjoint** | `AdverseEvent` → `SeriousAdverseEvent` / `NonSeriousAdverseEvent` — every event MUST be classified |
| **Weak Entities** | `Visit`, `LabResult`, `ConcomitantMed`, `ProtocolAmendment` — existence-dependent with ON DELETE CASCADE |
| **Associative Entity** | `Enrollment` — resolves M:N between Participant and TreatmentArm with its own meaningful attributes |
| **Total Participation** | `Enrollment` — MUST have exactly one Participant, one TreatmentArm, and one ClinicalTrial |
| **Category / Union Type** | `AuditLog` — references Enrollment, Visit, LabResult, or AdverseEvent via `table_name` discriminator |

---

## Java Swing GUI

A fully functional desktop application (`CTMSApp.java`) connected to Oracle XE via JDBC.

### Features
- **Dashboard** — 6 live stat cards (Trial Sites, Active Trials, Investigators, Participants, Active Enrollments, Serious AEs) each running a COUNT query on load
- **Table Browser** — 14 sidebar sections (TrialSites, Investigators, Participants, Clinical Trials, Treatment Arms, Enrollments, Visits, Lab Results, Adverse Events, Concomitant Meds, Amendments, System Users, Audit Log) with sortable JTable, real-time filter, Add/Edit/Delete buttons
- **SQL Query Runner** — Live query editor supporting SELECT (returns ResultSet) and DML (returns row count); Ctrl+Enter shortcut
- **Add Forms** — Quick-add dialogs for each table with Oracle TO_DATE conversion
- **Offline Mode** — All panels degrade gracefully when DB connection is null

### Key Technical Details
- JDBC auto-commit disabled — INSERT operations use explicit `conn.commit()` for transactional safety
- `CardLayout` preserves all panel states — switching sections does not reload data unnecessarily
- DML detection — runner automatically distinguishes `SELECT` (executeQuery) from INSERT/UPDATE/DELETE (executeUpdate)
- Dark-mode theme with 10 defined Color constants (CLR_BG, CLR_PANEL, CLR_ACCENT, CLR_DANGER, etc.)

---

## How to Run

### Prerequisites
- Oracle Database 21c XE installed and running
- Java 17+
- `ojdbc11.jar` in the same directory as `CTMSApp.java`

### Database Setup
```sql
-- Run in SQL Developer connected as SYSTEM
CREATE USER ctms_user IDENTIFIED BY ctms_pass123;
GRANT CONNECT, RESOURCE TO ctms_user;

-- Then run in order:
-- 1. schema.sql       (CREATE TABLE statements + sequences)
-- 2. data.sql         (INSERT sample data)
-- 3. views.sql        (CREATE VIEW statements)
-- 4. procedures.sql   (stored procedures + functions)
-- 5. triggers.sql     (audit triggers)
```

### Compile & Run
```bash
# Windows
javac -cp .;ojdbc11.jar CTMSApp.java
java -cp .;ojdbc11.jar CTMSApp

# Unix / Mac
javac -cp .:ojdbc11.jar CTMSApp.java
java -cp .:ojdbc11.jar CTMSApp
```

### Connection Settings
| Parameter | Value |
|---|---|
| DB URL | `jdbc:oracle:thin:@localhost:1521/XEPDB1` |
| Username | `ctms_user` |
| Password | `ctms_pass123` |

---

## Repository Structure

```
clinical-trial-management-system/
├── sql/
│   ├── schema.sql          # CREATE TABLE + sequences
│   ├── data.sql            # Sample INSERT statements
│   ├── views.sql           # 4 views
│   ├── procedures.sql      # 3 stored procedures + 2 functions
│   └── triggers.sql        # 4 audit triggers
├── src/
│   └── CTMSApp.java        # Complete Java Swing application
└── README.md
```

> **Note:** Do not upload `ojdbc11.jar` — it is Oracle's proprietary driver. Anyone running this project must download it separately from [oracle.com/database/technologies/appdev/jdbc-downloads.html](https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html)

---

## Course Info

**Course:** Database Systems  
**Instructor:** Dr. Rubina Adnan  
**University:** COMSATS University Islamabad  
**Department:** Software Engineering — BSE-3A  
**Submitted:** May 19, 2026

## Team

| Member | Roll No |
|---|---|
| Abdur Rehman | FA24-BSE-004 |
| Muhammad Abdullah | FA24-BSE-023 |
| Mohammed Shahzaib | FA24-BSE-038 |
