# Column Pattern Analysis: vp_prod_aux_task_laundry

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `{Table}Id` | 12 | 7 tables | 4 internal relationships |
| `hotelId` | 7 | 7 tables | 7 external relationships |
| `organizationId` | 7 | 7 tables | 7 external relationships |
| `parentGroupId` | 1 | 1 table | 1 self-reference |
| `parentTaskId` | 1 | 1 table | 1 self-reference |
| `assigneedId` | 1 | 1 table | 1 FK (user reference) |

---

## Detailed Pattern Analysis

### Pattern: serviceId (Service Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| serviceId | task | task_service | id | ✅ VALID (100%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT t.serviceId) as t_service_ids,
    count(DISTINCT ts.id) as ts_ids,
    count(DISTINCT CASE WHEN ts.id IS NOT NULL THEN t.serviceId END) as matched
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_aux_task_laundry.task_service ts ON t.serviceId = ts.id
WHERE t.serviceId != ''
```

**Result:** 96 / 96 = 100% match ✅

---

### Pattern: parentGroupId (Self-Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| parentGroupId | task_group | task_group | id | ✅ VALID (96%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT tg.parentGroupId) as tg_parent_ids,
    count(DISTINCT tg2.id) as tg_ids,
    count(DISTINCT CASE WHEN tg2.id IS NOT NULL THEN tg.parentGroupId END) as matched
FROM vp_prod_aux_task_laundry.task_group tg
LEFT JOIN vp_prod_aux_task_laundry.task_group tg2 ON tg.parentGroupId = tg2.id
WHERE tg.parentGroupId != ''
```

**Result:** 80 / 83 = 96% match ✅

---

### Pattern: assigneedId (User Assignment)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| assigneedId | task | task_group | id | ❌ INVALID (0%) |

**Issue:** assigneedId values look like user IDs (e.g., `37643830-3164-3966-...`) not group IDs.

**Evidence:**
- task.assigneedId: `37643830-3164-3966-2d61-6666622d6639` (binary encoded user ID)
- task_group.id: `00f91b99-6017-46c4-...` (UUID format)

**Conclusion:** assigneedId references User table (external), not task_group.

---

### Pattern: parentTaskId (Task Self-Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| parentTaskId | task | task | id | ⚠️ EMPTY FK |

**Result:** 0 records with parentTaskId values in sample.

---

### Pattern: cancelReasonId (Cancel Reason Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| cancelReasonId | task | task_cancel_reason | id | ⚠️ EMPTY FK |

**Result:** 0 records with cancelReasonId values in sample.

---

### Pattern: hotelId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| hotelId | task | Property | id | ⚠️ EXTERNAL (67 unique values) |
| hotelId | task_item | Property | id | ⚠️ EXTERNAL (76 unique values) |
| hotelId | task_job | Property | id | ⚠️ EXTERNAL (148 unique values) |
| hotelId | task_service | Property | id | ⚠️ EXTERNAL (71 unique values) |
| hotelId | task_group | Property | id | ⚠️ EXTERNAL |
| hotelId | task_discount | Property | id | ⚠️ EXTERNAL |
| hotelId | task_cancel_reason | Property | id | ⚠️ EXTERNAL |

**Note:** All hotelId FKs reference external database `vp_prod_pms_property.pro_hotel`.

---

### Pattern: organizationId (Organization Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| organizationId | All 7 tables | Organization | id | ⚠️ EXTERNAL |

**Note:** All tables have organizationId referencing external organization table.

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Sample Rows | NULL Rate | Unique FK Values | Match Rate |
|-------|-------------|-----------|------------------|------------|
| task | 68,443 | 5% | 96 (serviceId) | 100% |
| task_item | 3,960 | 1% | 76 (hotelId) | External |
| task_job | 1,408 | 1% | 148 (hotelId) | External |
| task_service | 169 | 0% | 71 (hotelId) | External |
| task_group | 485 | 2% | 83 (parentGroupId) | 96% |
| task_discount | 352 | 0% | External | External |
| task_cancel_reason | 281 | 0% | External | External |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Id-based)** | 4 | ✅ 2 VALIDATED |
| **Self-Reference FKs** | 2 | ✅ 1 VALID, 1 EMPTY |
| **Schema Mismatch** | 1 | ❌ INVALID (assigneedId) |
| **Empty FK Columns** | 2 | ⚠️ NO DATA |
| **External Property FKs** | 7 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 7 | ⚠️ NOT VALIDATED |

**Total relationships detected: 14**
**Validated: 2 (100% match rate)**
**Issues: 1 schema mismatch, 2 empty FKs**

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_aux_task_laundry*
*Last updated: 2026-05-02*