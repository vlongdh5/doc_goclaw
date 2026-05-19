# Column Pattern Analysis: vp_prod_pms_property (17 Tables)

## 📊 Database Overview

| Metric | Value |
|--------|-------|
| **Database** | vp_prod_pms_property |
| **Tables Analyzed** | 17 |
| **Total Records** | 190,899 |
| **Largest Table** | pro_room (72,762) |
| **Smallest Table** | pro_country (252) |

---

## 🔑 Column Pattern Categories

### 1. Primary Key Patterns

| Pattern | Tables | Column Name | Data Type |
|---------|--------|-------------|-----------|
| UUID String | All 17 tables | `id` | String |

**Observation:** All tables use String type for UUID (not binary FixedString(16)). This is different from vp_prod_pms_rate which uses binary format.

---

### 2. Foreign Key Patterns - Hotel FK (Most Common)

| Table | FK Column | Nullable | Match Rate |
|-------|-----------|----------|------------|
| pro_room | hotelId | ✅ | 100% (130/130) |
| pro_room_type | hotelId | ✅ | 99.3% (133/134) |
| pro_room_class | hotelId | ✅ | 100% (98/98) |
| pro_floor | hotelId | ❌ | 100% (92/92) |
| pro_block | hotelId | ✅ | 100% (55/55) |
| pro_section | hotelId | ✅ | 100% (53/53) |
| pro_area | hotelId | ✅ | 100% (71/71) |
| pro_minibar | hotelId | ✅ | 100% (148/148) |
| pro_miscellaneous | hotelId | ✅ | 100% (56/56) |

**Observation:** All hotel FKs have 100% match rate. Excellent FK quality.

---

### 3. Room Hierarchy FK Pattern

```
pro_hotel (245) ─┬─→ pro_floor (2,376) [1:N]
                 ├─→ pro_room_class (281) [1:N]
                 ├─→ pro_room_type (1,513) [1:N]
                 └─→ pro_room (72,762) [1:N - largest]
                      │
                      ├─→ pro_room_type (roomTypeId) ✅ 100%
                      ├─→ pro_floor (floorId) ✅ 100%
                      ├─→ pro_room_class (roomClassId) ✅ 100%
                      ├─→ pro_block (blockId) ✅ 100%
                      └─→ pro_section (sectionId) ✅ 99.4%
```

**FK Quality:**
- pro_room → pro_hotel: **100%** (130/130)
- pro_room → pro_room_type: **100%** (1,203/1,203)
- pro_room → pro_floor: **100%** (1,574/1,574)
- pro_room → pro_room_class: **100%** (207/207)
- pro_room → pro_block: **100%** (87/87)
- pro_room → pro_section: **99.4%** (355/357) - 2 orphans

---

### 4. Location Hierarchy FK Pattern

```
pro_hotel (245)
  └─→ pro_area (2,074) [1:N]
       └─→ pro_block (261) [1:N] - via blockId
            └─→ pro_section (1,544) [1:N]
```

**FK Quality:**
- pro_area → pro_hotel: **100%** (71/71)
- pro_block → pro_hotel: **100%** (55/55)
- pro_section → pro_hotel: **100%** (53/53)

---

### 5. Minibar Chain Pattern

```
pro_hotel (245)
  └─→ pro_minibar (1,291) [1:N]
       └─→ pro_minibar_item (1,465) [1:N]
```

**FK Quality:**
- pro_minibar → pro_hotel: **100%** (148/148)
- pro_minibar_item → pro_minibar: **100%** (7/7)

---

### 6. Miscellaneous Chain Pattern

```
pro_hotel (245)
  └─→ pro_miscellaneous (384) [1:N]
       ├─→ pro_miscellaneous_item (3,442) [1:N]
       └─→ pro_miscellaneous_article (4,176) [1:N]
```

**FK Quality:**
- pro_miscellaneous → pro_hotel: **100%** (56/56)
- pro_miscellaneous_article → pro_miscellaneous: **100%** (347/347)

---

### 7. Code Relation Pattern

```
pro_code (3,639)
  └─→ pro_code_relation (98,049) [1:N - second largest]
```

**FK Quality:**
- pro_code_relation → pro_code: **90.3%** (521/577) - 56 orphans

---

### 8. Organization FK Pattern

| Table | FK Column | Notes |
|-------|-----------|-------|
| All tables | organizationId | Nullable, not validated (external FK) |

---

### 9. Status/Flag Patterns

| Pattern | Tables | Values |
|---------|--------|--------|
| status (Int32) | All config tables | 0=Inactive, 1=Active |
| isDeleted (Int32) | All tables | 0=Active, 1=Deleted (soft delete) |

**Observation:** All tables use Int32 for status (different from vp_prod_pms_rate which uses Int8).

---

## 📈 Table Size Distribution

| Table | Records | % of Total | Category |
|-------|---------|------------|----------|
| pro_room | 72,762 | 38.1% | Core (largest) |
| pro_code_relation | 98,049 | 51.4% | Config (second largest) |
| pro_miscellaneous_article | 4,176 | 2.2% | Config |
| pro_area | 2,074 | 1.1% | Config |
| pro_floor | 2,376 | 1.2% | Config |
| pro_section | 1,544 | 0.8% | Config |
| pro_room_type | 1,513 | 0.8% | Config |
| pro_minibar_item | 1,465 | 0.8% | Config |
| pro_minibar | 1,291 | 0.7% | Config |
| pro_miscellaneous_item | 3,442 | 1.8% | Config |
| pro_code | 3,639 | 1.9% | Config |
| pro_miscellaneous | 384 | 0.2% | Config |
| pro_hotel | 245 | 0.1% | Master |
| pro_room_class | 281 | 0.1% | Config |
| pro_block | 261 | 0.1% | Config |
| pro_country | 252 | 0.1% | Master |

---

## 🔗 Implicit Relationships Detected

### 1. Room Hierarchy
```
pro_hotel → pro_floor → pro_room
pro_hotel → pro_room_type → pro_room
pro_hotel → pro_room_class → pro_room_type
pro_hotel → pro_block → pro_area → pro_section → pro_room
```

### 2. Minibar/Miscellaneous
```
pro_hotel → pro_minibar → pro_minibar_item
pro_hotel → pro_miscellaneous → pro_miscellaneous_item/article
```

### 3. Code System
```
pro_code → pro_code_relation (mapping table)
```

---

## ⚠️ Data Quality Issues

| Issue | Severity | Affected Tables | Recommendation |
|-------|----------|-----------------|----------------|
| pro_room_type orphan hotelId | 🟡 Low | 1 record | Investigate missing hotel |
| pro_room sectionId orphans | 🟡 Low | 2 records | Cleanup orphan sections |
| pro_code_relation orphan codeId | 🟡 Moderate | 56 records (9.7%) | Cleanup orphan code relations |

---

## 🎯 Recommendations

1. **Excellent FK Quality:** All hotel FKs have 100% match rate
2. **Cleanup Orphans:** 56 orphan code relations, 2 orphan sections
3. **Index Optimization:** Add composite indexes for room queries
4. **Data Type Consistency:** All use String UUID (not binary) - good for readability

---

*Analysis Date: 2026-05-03*
*Database: vp_prod_pms_property*
*Tables: 17*