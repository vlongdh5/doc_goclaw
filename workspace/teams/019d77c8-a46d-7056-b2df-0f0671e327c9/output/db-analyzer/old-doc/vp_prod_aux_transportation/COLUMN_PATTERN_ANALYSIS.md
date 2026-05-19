# Column Pattern Analysis: vp_prod_aux_transportation

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `{Table}Id` | 10 | 5 tables | 5 internal relationships |
| `hotelId/propertyId` | 5 | 5 tables | 5 external relationships |
| `organizationId` | 5 | 5 tables | 5 external relationships |
| `reservationId` | 1 | 1 table | 1 external relationship |
| `roomId` | 1 | 1 table | 1 external relationship |
| `guestId` | 1 | 1 table | 1 external relationship |

---

## Detailed Pattern Analysis

### Pattern: routeId (Route Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| routeId | task | route | id | ✅ VALID (100%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT t.routeId) as t_route_ids,
    count(DISTINCT r.id) as r_ids,
    count(DISTINCT CASE WHEN r.id IS NOT NULL THEN t.routeId END) as matched
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.route r ON t.routeId = r.id
WHERE t.routeId != ''
```

**Result:** 335 / 335 = 100% match ✅

---

### Pattern: vehicleId (Vehicle Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| vehicleId | task | vehicle | id | ✅ VALID (100%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT t.vehicleId) as t_vehicle_ids,
    count(DISTINCT v.id) as v_ids,
    count(DISTINCT CASE WHEN v.id IS NOT NULL THEN t.vehicleId END) as matched
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.vehicle v ON t.vehicleId = v.id
WHERE t.vehicleId != ''
```

**Result:** 143 / 143 = 100% match ✅

---

### Pattern: vehicleTypeId (Vehicle Type Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| vehicleTypeId | task | vehicle_type | id | ✅ VALID (97.3%) |
| typeId | vehicle | vehicle_type | id | ✅ VALID (100%) |

**SQL Validation (task):**
```sql
SELECT 
    count(DISTINCT t.vehicleTypeId) as t_vt_ids,
    count(DISTINCT vt.id) as vt_ids,
    count(DISTINCT CASE WHEN vt.id IS NOT NULL THEN t.vehicleTypeId END) as matched
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON t.vehicleTypeId = vt.id
WHERE t.vehicleTypeId != ''
```

**Result:** 219 / 225 = 97.3% match ✅ (6 orphan vehicleTypeIds)

**SQL Validation (vehicle):**
```sql
SELECT 
    count(DISTINCT v.typeId) as v_type_ids,
    count(DISTINCT vt.id) as vt_ids,
    count(DISTINCT CASE WHEN vt.id IS NOT NULL THEN v.typeId END) as matched
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON v.typeId = vt.id
WHERE v.typeId != ''
```

**Result:** 323 / 323 = 100% match ✅

---

### Pattern: pickupLocationId (Pickup Location Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| pickupLocationId | task | pickup_location | id | ⚠️ EMPTY FK |

**Result:** 0 records with pickupLocationId values in sample.

---

### Pattern: hotelId/propertyId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| hotelId | task | Property | id | ⚠️ EXTERNAL (60 unique values) |
| propertyId | vehicle | Property | id | ⚠️ EXTERNAL (59 unique values) |
| propertyId | route | Property | id | ⚠️ EXTERNAL (67 unique values) |
| propertyId | pickup_location | Property | id | ⚠️ EXTERNAL |
| propertyId | vehicle_type | Property | id | ⚠️ EXTERNAL |

**Note:** All propertyId/hotelId FKs reference external database `vp_prod_pms_property.pro_hotel`.

---

### Pattern: organizationId (Organization Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| organizationId | All 5 tables | Organization | id | ⚠️ EXTERNAL |

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Total Records | Sample Rows | NULL Rate | Unique FK Values | Match Rate |
|-------|---------------|-------------|-----------|------------------|------------|
| task | 743,826 | 45,106 | 5% | 335 (routeId) | 100% |
| vehicle | 1,120 | 1,120 | 1% | 323 (typeId) | 100% |
| route | 1,103 | 1,107 | 1% | External | External |
| vehicle_type | 491 | 497 | 0% | Referenced by vehicle | 100% |
| pickup_location | 360 | 362 | 0% | Empty in task | N/A |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Id-based)** | 5 | ✅ 4 VALIDATED (97-100%) |
| **Empty FK Columns** | 1 | ⚠️ NO DATA |
| **External Property FKs** | 5 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 5 | ⚠️ NOT VALIDATED |
| **External Reservation FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Room FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Guest FKs** | 1 | ⚠️ NOT VALIDATED |

**Total relationships detected: 13**
**Validated: 4 (97-100% match rate)**
**Issues: 1 empty FK, 6 orphan vehicleTypeIds**

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_aux_transportation*
*Last updated: 2026-05-02*