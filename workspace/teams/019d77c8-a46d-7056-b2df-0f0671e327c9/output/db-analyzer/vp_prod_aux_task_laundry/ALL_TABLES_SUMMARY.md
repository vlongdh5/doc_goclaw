# ALL TABLES SUMMARY - vp_prod_aux_task_laundry

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_aux_task_laundry |
| **Total Tables** | 7 |
| **Core Tables** | 2 (task, task_item) |
| **Config Tables** | 5 (task_service, task_job, task_group, task_discount, task_cancel_reason) |
| **Total Records** | 325,510 |

---

## Core Table: task

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 319,863 |
| **Columns** | 48 |
| **Primary Key** | id (String) |
| **Purpose** | Laundry service tasks for guests |
| **Status** | Core table |

### Key Columns

#### Identification
- id, code (Int32), serialNumber
- guestId (PII), guestName (PII), reservationId, confirmationNumber, itineraryNumber

#### Task Information
- name, note, specialRequest, comment
- totalPrice (Float64), totalSLA (Int32), allowCharge (Int8)

#### Timing
- startTime, endTime, dueDate, order (priority)

#### Status
- state: NEW(2.63%), INPROGRESS(0.11%), ONHOLD(0.06%), DONE(12.07%), COMPLETE(81.15%), CANCEL(3.98%)
- group: CUSTOMER(100%)
- priority: high(46.32%), medium(53.57%), low(0.11%)
- status, taskLevel

#### Service Links
- serviceId (FK to task_service)
- assigneedId (user ID - external)
- assigneedName, reporterId (100% NULL)

#### Location
- roomId (FK), roomNumber
- areaId (FK to task_group), areaName, areaType: room(99.93%), area(0.07%)

#### Cancellation
- cancelReasonId (FK to task_cancel_reason) - 100% NULL

#### Organization
- hotelId (FK), classType, organizationId (FK)

#### Audit
- createdAt, updatedAt, createdBy, updatedBy
- isDeleted, source: aux-task-laundry(99.95%), guest(0.05%)
- tmType, tmCode, operationType, reminder

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, code) | 0.00% |
| guestId NULL | 16.40% |
| guestName NULL | 2.50% |
| roomId NULL | 84.60% |
| reporterId NULL | 100% |
| cancelReasonId NULL | 100% |

---

## Core Table: task_item

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 3,960 |
| **Columns** | 17 |
| **Primary Key** | id (String) |
| **Purpose** | Laundry items catalog (clothing, supplies) |
| **Status** | Core table |

### Key Columns
- id, code, name, description (93.94% NULL)
- weight (Float32), unit (77.07% NULL - default kg)
- order (20.63% NULL)
- hotelId, classType, organizationId
- source: internal(98.56%), pms-configuration(1.44%)
- status, isDeleted: 0(67.15%), 1(32.85%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| description NULL | 93.94% |
| unit NULL | 77.07% |
| order NULL | 20.63% |

---

## Config Table: task_service

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 169 |
| **Columns** | 17 |
| **Primary Key** | id (String) |
| **Purpose** | Laundry service types with pricing and SLA |
| **Status** | Config table |

### Key Columns
- id, code, name, description (7.69% NULL)
- order (78.70% NULL)
- cost (2.96% NULL), costType: percent(100%)
- sla: 12 hours(75.74%), 4 hours(11.83%), 24 hours(2.96%)
- hotelId, classType, organizationId
- status, isDeleted: 0(86.39%), 1(13.61%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| sla NULL | 0.00% |
| cost NULL | 2.96% |
| order NULL | 78.70% |

---

## Config Table: task_job

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 1,408 |
| **Columns** | 19 |
| **Primary Key** | id (String) |
| **Purpose** | Job types for task assignment |
| **Status** | Config table |

### Key Columns
- id, code, name, description (51.28% NULL)
- order (94.89% NULL)
- defaultPrice (98.58% NULL), defaultSLA (88.49% NULL)
- transactionCode, type: JOB(83.66%), EXTRA(16.34%)
- hotelId, classType, organizationId
- source: internal(77.27%), pms-configuration(22.73%)
- status, isDeleted: 0(83.10%), 1(16.90%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| defaultPrice NULL | 98.58% |
| defaultSLA NULL | 88.49% |
| order NULL | 94.89% |

---

## Config Table: task_group

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 485 |
| **Columns** | 15 |
| **Primary Key** | id (String) |
| **Purpose** | Departments/groups for task organization |
| **Status** | Config table |

### Key Columns
- id, code, name, description (44.12% NULL)
- category: DEPARTMENT(66.60%), GROUP(33.40%)
- parentGroupId (33.40% NULL - root groups)
- hotelId, classType, organizationId
- status, isDeleted: 0(90.93%), 1(9.07%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| description NULL | 44.12% |
| parentGroupId NULL | 33.40% (root level) |

---

## Config Table: task_discount

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 354 |
| **Columns** | 16 |
| **Primary Key** | id (String) |
| **Purpose** | Discount policies for laundry services |
| **Status** | Config table |

### Key Columns
- id, code, name, description (9.38% NULL)
- percent: 10%(24.15%), 20%(17.61%), 15%(13.64%), 5%(12.78%)
- price (98.30% NULL - use percent)
- expiredAt (100% NULL - no expiry)
- hotelId, classType, organizationId
- status, isDeleted: 0(86.36%), 1(13.64%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| price NULL | 98.30% |
| expiredAt NULL | 100% |

---

## Config Table: task_cancel_reason

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 281 |
| **Columns** | 14 |
| **Primary Key** | id (String) |
| **Purpose** | Cancellation reasons for tasks |
| **Status** | Config table |

### Key Columns
- id, code, name, description (6.41% NULL)
- cancelReasonId (100% NULL - deprecated)
- hotelId, classType, organizationId
- status, isDeleted: 0(89.32%), 1(10.68%)
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| description NULL | 6.41% |
| cancelReasonId NULL | 100% (deprecated) |
| classType NULL | 92.53% |

---

## Relationship Summary

### Within Database (vp_prod_aux_task_laundry)

| From Table | To Table | Via Column | Cardinality |
|------------|----------|------------|-------------|
| task | task_service | serviceId → id | n:1 |
| task | task_cancel_reason | cancelReasonId → id | n:1 |
| task | task | parentTaskId → id | n:1 (subtasks) |
| task_group | task_group | parentGroupId → id | n:1 (hierarchy) |

### Cross-Database Relationships

| From Table | From Column | To Database | To Table | To Column |
|------------|-------------|-------------|----------|-----------|
| task | guestId | vp_prod_ops_pms_profile | Profile | id |
| task | reservationId | vp_prod_res_booking | Reservation | ID |
| task | hotelId | vp_prod_pms_property | pro_hotel | id |
| task | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_item | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_item | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_service | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_service | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_job | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_job | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_group | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_group | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_discount | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_discount | organizationId | vp_prod_ops_front_office | Organization | Id |
| task_cancel_reason | hotelId | vp_prod_pms_property | pro_hotel | id |
| task_cancel_reason | organizationId | vp_prod_ops_front_office | Organization | Id |

---

## SQL Validation Results

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| task.serviceId → task_service.id | 0 | 100.00% | ✅ VALID |
| task.cancelReasonId → task_cancel_reason.id | 0 | 100.00% | ✅ VALID* |

**Note:** *task.cancelReasonId is 100% NULL in task table (no cancellations with reasons)

---

## Data Quality Summary

| Table | Records | Columns | Core Quality | Overall Grade |
|-------|---------|---------|--------------|---------------|
| task | 319,863 | 48 | EXCELLENT | A |
| task_item | 3,960 | 17 | EXCELLENT | A |
| task_service | 169 | 17 | EXCELLENT | A |
| task_job | 1,408 | 19 | GOOD | B+ |
| task_group | 485 | 15 | EXCELLENT | A |
| task_discount | 354 | 16 | EXCELLENT | A |
| task_cancel_reason | 281 | 14 | EXCELLENT | A |

### Referential Integrity Grade: A+
- Within-database relationships validated
- task → task_service: 100% match rate
- task.cancelReasonId: 100% NULL (no data to validate)

### Data Quality Observations

**task table:**
- 81.15% tasks COMPLETE, 12.07% DONE
- 16.4% tasks without guestId
- 84.6% tasks without roomId
- 100% reporterId NULL (unused field)
- 100% cancelReasonId NULL (no cancellations with reasons)

**task_job table:**
- 98.58% defaultPrice NULL (set at service level)
- 88.49% defaultSLA NULL (set at service level)

**task_discount table:**
- 98.30% price NULL (use percent instead)
- 100% expiredAt NULL (no expiry dates)

**task_cancel_reason table:**
- cancelReasonId field deprecated (100% NULL)

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_aux_task_laundry*
