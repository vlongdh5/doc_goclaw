# Column Pattern Analysis: vp_prod_aux_task_laundry

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 12 | 7 tables | 12 semantic relationships |
| {Table}Code | 7 | 7 tables | 7 code-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference relationship |
| Cross-Database | 4 | 1 table | 4 cross-database relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Semantic Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| id | task | - | - | Primary Key (319,863 records) |
| id | task_item | - | - | Primary Key (3,960 records) |
| id | task_service | - | - | Primary Key (169 records) |
| id | task_job | - | - | Primary Key (1,408 records) |
| id | task_group | - | - | Primary Key (485 records) |
| id | task_discount | - | - | Primary Key (354 records) |
| id | task_cancel_reason | - | - | Primary Key (281 records) |
| serviceId | task | task_service | id | FK: task → task_service |
| assigneedId | task | - | - | References user (not in this DB) |
| cancelReasonId | task | task_cancel_reason | id | FK: task → task_cancel_reason |
| parentTaskId | task | task | id | Self-referential: task → task |
| parentGroupId | task_group | task_group | id | Self-referential: task_group → task_group |

**Total: 12 {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Pattern Notes |
|--------|-------|---------------|
| code | task | Numeric code (Int32) |
| code | task_item | String code |
| code | task_service | String code |
| code | task_job | String code |
| code | task_group | String code |
| code | task_discount | String code |
| code | task_cancel_reason | String code |

**Total: 7 code-based relationships**

### Pattern: Self-Referential

| Column | Table | Target Column | Pattern Notes |
|--------|-------|---------------|---------------|
| parentTaskId | task | id | Subtask hierarchy |
| parentGroupId | task_group | id | Group hierarchy |

**Total: 2 self-referential relationships**

---

## SQL Validation Results

| Relationship | Validation Query | Orphans Found | Match Rate | Status |
|--------------|------------------|---------------|------------|--------|
| task.serviceId → task_service.id | Executed | 0 | 100.00% | VALID |
| task.cancelReasonId → task_cancel_reason.id | Executed | 0 | 100.00% | VALID* |
| task.parentTaskId → task.id | Not validated | - | - | NOT_VALIDATED |
| task_group.parentGroupId → task_group.id | Not validated | - | - | NOT_VALIDATED |

**Notes:**
- *task.cancelReasonId: 100% NULL in task table (no cancellations with reasons)
- task.assigneedId: References external user table (not in this DB)
- task.areaId: References room/area (not task_group)

---

## Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| task | guestId | vp_prod_ops_pms_profile | Profile | id |
| task | reservationId | vp_prod_res_booking | Reservation | ID |
| task | hotelId | vp_prod_pms_property | pro_hotel | id |
| task | organizationId | vp_prod_ops_front_office | Organization | Id |

**Total: 4 cross-database relationships**

---

## Data Quality Summary

| Table | Records | Core Fields NULL Rate | Data Quality |
|-------|---------|----------------------|--------------|
| task | 319,863 | 0.00% | EXCELLENT |
| task_item | 3,960 | 0.00% | EXCELLENT |
| task_service | 169 | 0.00% | EXCELLENT |
| task_job | 1,408 | 0.00% | EXCELLENT |
| task_group | 485 | 0.00% | EXCELLENT |
| task_discount | 354 | 0.00% | EXCELLENT |
| task_cancel_reason | 281 | 0.00% | EXCELLENT |

### Key Statistics

**task (main table):**
- State: COMPLETE (81.15%), DONE (12.07%), CANCEL (3.98%), NEW (2.63%)
- Priority: medium (53.57%), high (46.32%), low (0.11%)
- Group: CUSTOMER (100%)
- AreaType: room (99.93%), area (0.07%)
- Source: aux-task-laundry (99.95%), guest (0.05%)
- guestId NULL: 16.4%
- roomId NULL: 84.6%
- reporterId NULL: 100% (unused field)
- cancelReasonId NULL: 100% (no cancellations with reasons)

**task_item:**
- Source: internal (98.56%), pms-configuration (1.44%)
- isDeleted=0: 67.15%
- description NULL: 93.94%
- unit NULL: 77.07%

**task_service:**
- costType: percent (100%)
- SLA: 12 hours (75.74%), 4 hours (11.83%)
- isDeleted=0: 86.39%
- order NULL: 78.70%

**task_job:**
- Type: JOB (83.66%), EXTRA (16.34%)
- Source: internal (77.27%), pms-configuration (22.73%)
- isDeleted=0: 83.10%
- defaultPrice NULL: 98.58%
- defaultSLA NULL: 88.49%

**task_group:**
- Category: DEPARTMENT (66.60%), GROUP (33.40%)
- isDeleted=0: 90.93%
- description NULL: 44.12%
- parentGroupId NULL: 33.40% (root groups)

**task_discount:**
- Percent: 10% (24.15%), 20% (17.61%), 15% (13.64%)
- price NULL: 98.30% (use percent)
- expiredAt NULL: 100% (no expiry)
- isDeleted=0: 86.36%

**task_cancel_reason:**
- isDeleted=0: 89.32%
- description NULL: 6.41%
- cancelReasonId NULL: 100% (deprecated field)

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_aux_task_laundry*
