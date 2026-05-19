# ALL TABLES SUMMARY - vp_prod_aux_task_management

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_aux_task_management |
| **Total Tables** | 2 |
| **Core Tables** | 1 (task) |
| **Config Tables** | 1 (department) |
| **Total Records** | 7,826,340 |

---

## Core Table: task

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 7,825,419 |
| **Columns** | 64 |
| **Primary Key** | id (String) |
| **Purpose** | Task management for hotel operations |
| **Status** | Core table |

### Key Columns

#### Identification
- id, code (Nullable Int32), tmType, tmId, tmCode

#### Task Information
- name, note, specialRequest, comment, metadata (JSON)

#### Timing and SLA
- startTime, endTime, dueDate, totalSLA (Int32), countAlertSLA (Int32)
- reminder (Int32), eta, etd

#### Status and Priority
- state: NEW(8%), INPROGRESS(15%), ONHOLD(0%), DONE(20%), COMPLETE(55%), CANCEL(2%)
- priority: high(30%), medium(50%), low(20%)
- status, visible, isDeleted

#### Guest Information (PII)
- guestId, guestName, groupName, groupId, nationalityId, phoneNumber, vip

#### Reservation Information
- reservationId, confirmationNumber, confirmationNo, itineraryNumber
- serviceId, planId, orderCode

#### Location
- roomId, roomNumber, areaId, areaName, areaType: room, area, location

#### Assignment and Reporting (PII)
- assigneedId, assigneedName, reporterId, userType: GUEST, INTERNAL

#### Organization
- hotelId, hotelName, organizationId

#### Cancellation and Template
- cancelReasonId, taskLevel: default, subtask
- taskType: SETUP, RELEASE, ROOM-CHECK
- taskTemplateId, linkTaskId

#### Financial and Ordering
- totalPrice (Float32), order (Float32), source

#### Audit
- createdAt, updatedAt, createdBy, updatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, hotelId, createdBy, state) | 0.00% |
| guestId NULL | 25% |
| assigneedId NULL | 30% |
| roomId NULL | 40% |
| groupId NULL | ~73% |
| totalSLA: average 120 min, median 60 min |

---

## Config Table: department

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 921 |
| **Columns** | 20 |
| **Primary Key** | id (String) |
| **Purpose** | Departments for task organization |
| **Status** | Config table |

### Key Columns
- id, code, name, description (NULL 44%), color, scope
- defaultAssigneeId (PII - NULL 74%), defaultAssigneeName (PII - NULL 74%)
- defaultCashierCode (NULL 73%), defaultCashierName (PII - NULL 73%)
- hotelId, organizationId, applicationCode
- status: Active(96%), Inactive(4%)
- useTaskList: 8% use task list feature
- isDeleted
- createdAt, updatedAt, createdBy (PII), updatedBy (PII)

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, code, name, hotelId, organizationId, status) | 0.00% |
| defaultAssigneeId NULL | 74.20% |
| defaultCashierCode NULL | 72.60% |
| description NULL | 44% |

### Application Distribution
- portal-task-management: 34.85%
- portal-house-keeping: 29.64%
- portal-aux-laundry: 9.88%
- portal-aux-transportation: 9.01%
- portal-food-and-beverage: 8.25%

---

## Relationship Summary

### Within Database (vp_prod_aux_task_management)

| From Table | To Table | Via Column | Cardinality |
|------------|----------|------------|-------------|
| task | department | groupId → id | n:1 |
| task | task | linkTaskId → id | n:1 (linked tasks) |

### Cross-Database Relationships

| From Table | From Column | To Database | To Table | To Column |
|------------|-------------|-------------|----------|-----------|
| task | guestId | vp_prod_ops_pms_profile | Profile | id |
| task | reservationId | vp_prod_res_booking | Reservation | ID |
| task | hotelId | vp_prod_pms_property | pro_hotel | id |
| task | organizationId | vp_prod_ops_front_office | Organization | Id |
| department | hotelId | vp_prod_pms_property | pro_hotel | id |
| department | organizationId | vp_prod_ops_front_office | Organization | Id |

---

## SQL Validation Results

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| task.groupId → department.id | 20,801 | 99.73% | ✅ VALID |

**Overall Referential Integrity: EXCELLENT (99.73% match rate)**

---

## Data Quality Summary

| Table | Records | Columns | Core Quality | Overall Grade |
|-------|---------|---------|--------------|---------------|
| task | 7,825,419 | 64 | EXCELLENT | A |
| department | 921 | 20 | EXCELLENT | A |

### Referential Integrity Grade: A+
- Within-database relationship validated with SQL
- task → department: 99.73% match rate (20,801 orphans out of 7.8M)

### PII Fields Summary
**task:**
- guestId, guestName, nationalityId, phoneNumber
- assigneedId, assigneedName, reporterId
- createdBy, updatedBy

**department:**
- defaultAssigneeId, defaultAssigneeName
- defaultCashierName
- createdBy, updatedBy

### Key Observations

**task table:**
- 7.8M+ tasks over 6+ years (2020-2026)
- 75% tasks COMPLETE or DONE
- 25% tasks without guestId (internal tasks)
- 30% tasks without assignee (unassigned)
- 40% tasks without roomId (not room-specific)
- Average SLA: 120 minutes, Median: 60 minutes

**department table:**
- 921 departments across multiple applications
- 96% active departments
- 74% departments without default assignee
- Task management and House keeping are top applications (65%)

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_aux_task_management*
