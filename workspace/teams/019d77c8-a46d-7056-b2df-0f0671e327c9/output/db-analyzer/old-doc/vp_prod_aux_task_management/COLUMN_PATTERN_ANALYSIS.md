# Column Pattern Analysis: vp_prod_aux_task_management

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `{Table}Id` | 8 | 2 tables | 1 internal relationship |
| `hotelId` | 2 | 2 tables | 2 external relationships |
| `organizationId` | 2 | 2 tables | 2 external relationships |
| `linkTaskId` | 1 | 1 table | 1 self-reference |
| `reservationId` | 1 | 1 table | 1 external relationship |
| `roomId` | 1 | 1 table | 1 external relationship |
| `areaId` | 1 | 1 table | 1 external relationship |
| `serviceId` | 1 | 1 table | 1 external relationship (implicit) |
| `assigneedId` | 1 | 1 table | 1 external relationship |
| `reporterId` | 1 | 1 table | 1 external relationship |
| `guestId` | 1 | 1 table | 1 external relationship |
| `defaultAssigneeId` | 1 | 1 table | 1 external relationship |

---

## Detailed Pattern Analysis

### Pattern: linkTaskId (Task Self-Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| linkTaskId | task | task | id | ⚠️ LOW MATCH (4.8%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT t.linkTaskId) as t_link_ids,
    count(DISTINCT t2.id) as t_ids,
    count(DISTINCT CASE WHEN t2.id IS NOT NULL THEN t.linkTaskId END) as matched
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_aux_task_management.task t2 ON t.linkTaskId = t2.id
WHERE t.linkTaskId != ''
```

**Result:** 2,895 / 60,117 = 4.8% match ⚠️

**Issue:** 95% of linkTaskId values are orphan - reference tasks that don't exist in current snapshot.

---

### Pattern: serviceId (Service Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| serviceId | task | department | id | ❌ INVALID (0%) |
| serviceId | task | External Service | id | ⚠️ EXTERNAL |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT t.serviceId) as t_service_ids,
    count(DISTINCT d.id) as d_ids,
    count(DISTINCT CASE WHEN d.id IS NOT NULL THEN t.serviceId END) as matched
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_aux_task_management.department d ON t.serviceId = d.id
WHERE t.serviceId != ''
```

**Result:** 0 / 96 = 0% match ❌

**Conclusion:** serviceId references an external service table (likely in vp_prod_aux_task_laundry.task_service).

---

### Pattern: hotelId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| hotelId | task | Property | id | ⚠️ EXTERNAL (78 unique values) |
| hotelId | department | Property | id | ⚠️ EXTERNAL (89 unique values) |

**Note:** hotelId FKs reference external database `vp_prod_pms_property.pro_hotel`.

---

### Pattern: reservationId (Reservation Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| reservationId | task | Reservation | id | ⚠️ EXTERNAL (1,974,482 unique) |

**Note:** 3.2M tasks have reservationId, 1.97M unique reservation IDs.

---

### Pattern: roomId (Room Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| roomId | task | Room | id | ⚠️ EXTERNAL (19,928 unique) |

**Note:** 1.3M tasks have roomId, 19.9K unique room IDs.

---

### Pattern: areaId (Area Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| areaId | task | Area | id | ⚠️ EXTERNAL (23,234 unique) |

**Note:** 4.5M tasks have areaId, 23.2K unique area IDs.

---

### Pattern: organizationId (Organization Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| organizationId | task | Organization | id | ⚠️ EXTERNAL |
| organizationId | department | Organization | id | ⚠️ EXTERNAL (6 unique) |

---

### Pattern: User References (External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| assigneedId | task | User | id | ⚠️ EXTERNAL |
| reporterId | task | User | id | ⚠️ EXTERNAL |
| defaultAssigneeId | department | User | id | ⚠️ EXTERNAL (189 unique) |
| guestId | task | Guest/Profile | id | ⚠️ EXTERNAL |

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Total Records | Sample Rows | NULL Rate | Unique FK Values |
|-------|---------------|-------------|-----------|------------------|
| task | 7,821,645 | 0 (no CSV) | ~5% | 60,117 (linkTaskId) |
| department | 921 | 923 | ~1% | 189 (defaultAssigneeId) |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal Self-Reference** | 1 | ⚠️ LOW MATCH (4.8%) |
| **Internal FK (Invalid)** | 1 | ❌ INVALID (0%) |
| **External Property FKs** | 2 | ⚠️ NOT VALIDATED |
| **External Reservation FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Room FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Area FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 2 | ⚠️ NOT VALIDATED |
| **External User FKs** | 4 | ⚠️ NOT VALIDATED |
| **External Guest FKs** | 1 | ⚠️ NOT VALIDATED |

**Total relationships detected: 13**
**Validated: 2 (1 low match, 1 invalid)**
**External: 11**

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_aux_task_management*
*Last updated: 2026-05-02*