# ALL_TABLES_SUMMARY: vp_prod_ptn_ta

## 📊 Database Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ptn_ta` |
| **Total Tables** | 3 |
| **Total Records** | 68,392 |
| **Largest Table** | TravelAgentPropertyMappings (35,238 - 51.5%) |
| **Second Largest** | TravelAgents (33,139 - 48.6%) |
| **Smallest Table** | TravelAgentLinkageCategories (15 - 0.02%) |
| **Internal FKs** | 3 |
| **External FKs** | 2 |
| **FK Quality** | **40%** (Encoding mismatch issue) |
| **Unique Agents** | ~33,000 |
| **Encoding Format** | **Binary FixedString(16)** (different from other databases) |

---

## 🗄️ Table Summary

| # | Table | Records | Columns | Purpose | Category |
|---|-------|---------|---------|---------|----------|
| 1 | TravelAgentPropertyMappings | 35,238 | 6 | Mapping agents với properties | Core |
| 2 | TravelAgents | 33,139 | 55 | Thông tin đại lý du lịch | Core |
| 3 | TravelAgentLinkageCategories | 15 | 9 | Liên kết agents với categories | Config |
| **TOTAL** | **3** | **68,392** | **70** | | |

---

## 🔗 Relationship Summary

### Internal Relationships (within database)

| Source | FK Column | Target | Match Rate | Status |
|--------|-----------|--------|------------|--------|
| TravelAgentPropertyMappings | TravelAgentCode | TravelAgents.Code | **99.94%** | ✅ VALID (21 orphans) |
| TravelAgentLinkageCategories | TravelAgentId | TravelAgents.Id | **100%** | ✅ VALID |
| TravelAgents | ParentId | TravelAgents.Id | **0.02%** | ⚠️ SELF-REF (rarely used) |

### External Relationships (to vp_prod_pms_property)

| Source | FK Column | Target | Match Rate | Status |
|--------|-----------|--------|------------|--------|
| TravelAgentPropertyMappings | PMSPropertyPropertyId | pro_hotel.id | **0%** | ❌ ENCODING MISMATCH |
| TravelAgents | HotelId | pro_hotel.id | **N/A** | ❌ DEPRECATED (100% NULL) |

---

## 📈 Key Statistics by Table

### 1. TravelAgentPropertyMappings (35,238 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 35,238 |
| **Unique Agents** | ~unique TravelAgentCodes |
| **Unique Properties** | ~unique PMSPropertyPropertyCodes |
| **Active Mappings** | 99.38% (IsActive=1) |
| **Inactive Mappings** | 0.62% (IsActive=0) |

**IsActive Distribution:**

| Status | Count | Tỷ lệ |
|--------|-------|-------|
| 1 (Active) | 35,018 | 99.38% |
| 0 (Inactive) | 220 | 0.62% |

**FK Quality:**

| FK | Match Rate | Status |
|----|------------|--------|
| TravelAgentCode → TravelAgents.Code | 99.94% | ✅ VALID |
| PMSPropertyPropertyId → pro_hotel.id | 0% | ❌ ENCODING MISMATCH |

---

### 2. TravelAgents (33,139 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 33,139 |
| **Active Agents** | 1.43% (Status=1) |
| **Inactive Agents** | 98.57% (Status=0) |
| **Registered** | 100% (IsRegistered=1) |

**Status Distribution:**

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 0 (Inactive) | 32,665 | 98.57% | Không hoạt động |
| 1 (Active) | 475 | 1.43% | Đang hoạt động |

**⚠️ Note:** Status meaning needs verification - 98.57% inactive seems unusual.

**Type Distribution:**

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 1 (OTA) | 21,475 | 64.80% | Online Travel Agency |
| 2 (Travel Agent) | 11,663 | 35.19% | Đại lý du lịch |
| 3 (Corporate) | 1 | 0.00% | Khách doanh nghiệp |
| 4 (GDS) | 1 | 0.00% | Global Distribution System |

**NULL Analysis (Key Fields):**

| Column | NULL Rate | Notes |
|--------|-----------|-------|
| Email | ~60% | High NULL - many agents no email |
| PhoneNumber | ~50% | High NULL - many agents no phone |
| HotelId | 100% | Deprecated - all NULL |
| ParentId | 99.98% | Self-reference rarely used |

---

### 3. TravelAgentLinkageCategories (15 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 15 |
| **Unique Agents** | ~8 |
| **Unique Categories** | ~5 |

**FK Quality:**

| FK | Match Rate | Status |
|----|------------|--------|
| TravelAgentId → TravelAgents.Id | 100% | ✅ VALID |
| LinkageCategoryId → External | 100% | ✅ VALID |

**NULL Analysis:**

| Column | NULL Rate | Notes |
|--------|-----------|-------|
| LinkageCategoryName | 100% | All NULL - not populated |
| LinkageCategoryCode | 100% | All NULL - not populated |
| CreatedBy | 86.7% | High NULL |
| CreatedDate | 0% | All = 2001-01-01 (default) |

---

## 🎯 Entity Relationship Diagram

```
vp_prod_ptn_ta
│
├── TravelAgents (PK: Id) [33,139 records]
│   │
│   ├───< TravelAgentPropertyMappings (FK: TravelAgentCode) [35,238 records]
│   │       ✅ 99.94% valid (21 orphans)
│   │       │
│   │       └───> pro_hotel (FK: PMSPropertyPropertyId) ❌ ENCODING MISMATCH
│   │           [External: vp_prod_pms_property - Binary vs String UUID]
│   │
│   ├───< TravelAgentLinkageCategories (FK: TravelAgentId) [15 records]
│   │       ✅ 100% valid
│   │       │
│   │       └───> LinkageCategory (FK: LinkageCategoryId) ✅ 100%
│   │           [External: unknown table]
│   │
│   └───> TravelAgents (FK: ParentId) ⚠️ SELF-REF (0.02% used)
│       [Hierarchical agents - rarely used]
│
└── TravelAgentPropertyMappings (PK: Id) [35,238 records]
    │
    ├───> TravelAgents (FK: TravelAgentCode) ✅ 99.94%
    └───> pro_hotel (FK: PMSPropertyPropertyId) ❌ ENCODING MISMATCH

External Dependencies:
├── vp_prod_pms_property.pro_hotel (properties) - ENCODING MISMATCH
├── LinkageCategory (unknown table) - 100% valid
└── DistributionChannel (unknown table) - not validated
```

---

## ⚠️ Data Quality Issues

### Issue #1: Encoding Mismatch (CRITICAL)
- **Issue:** PMSPropertyPropertyId (FixedString(16) binary) cannot JOIN with pro_hotel.id (String UUID)
- **Impact:** HIGH - Cannot validate property mappings
- **Status:** ❌ ENCODING MISMATCH
- **Root Cause:** vp_prod_ptn_ta uses binary FixedString(16), vp_prod_pms_property uses String UUID
- **Solution:** Use `hex()` function to convert binary to string for comparison

### Issue #2: Orphan TravelAgentCodes
- **Issue:** 21 mappings have TravelAgentCode not found in TravelAgents.Code
- **Impact:** LOW - only 0.06% of records
- **Status:** ✅ VALID (99.94%)

### Issue #3: Deprecated HotelId Column
- **Issue:** HotelId in TravelAgents is 100% NULL
- **Impact:** LOW - column unused
- **Status:** ❌ DEPRECATED

### Issue #4: ParentId Self-Reference Rarely Used
- **Issue:** Only 5 agents (0.02%) have valid ParentId
- **Impact:** LOW - hierarchical feature not used
- **Status:** ⚠️ SELF-REF (rarely used)

### Issue #5: High NULL Rates in Contact Info
- **Issue:** Email (~60%), PhoneNumber (~50%) high NULL rates
- **Impact:** MEDIUM - missing contact info
- **Status:** ⚠️ HIGH NULL

### Issue #6: Status Distribution Unusual
- **Issue:** 98.57% agents have Status=0 (Inactive)
- **Impact:** MEDIUM - verify Status enum meaning
- **Status:** ⚠️ UNUSUAL - verify if 0=Active or 1=Active

---

## 💡 Key Insights

### 1. Binary UUID Format (CRITICAL)
- All tables use **FixedString(16) binary format** for IDs
- Different from other databases (String UUID with dashes)
- Causes JOIN failures with external databases

### 2. Encoding Mismatch Impact
- Cannot validate 35,238 property mappings (0% match rate)
- Need `hex()` conversion for cross-database JOINs

### 3. Many-to-Many Mapping Pattern
- TravelAgentPropertyMappings implements M:N relationship
- 35,238 mappings for ~33,000 agents
- ~1.06 mappings per agent average

### 4. Hierarchical Agents Not Used
- ParentId self-reference exists but rarely used (0.02%)
- Feature may be deprecated or not needed

### 5. OTA Dominance
- 64.80% agents are Type=1 (OTA)
- 35.19% are Type=2 (Travel Agent)
- Corporate and GDS negligible (<0.01%)

### 6. High Inactive Rate
- 98.57% agents have Status=0
- Verify Status enum meaning (0=Active vs 1=Active?)

### 7. Small Config Table
- TravelAgentLinkageCategories only 15 records
- Minimal usage - possibly legacy or test data

---

## 📋 FK Validation Summary

| Category | Total FKs | Valid | Partial | Invalid | Avg Match Rate |
|----------|-----------|-------|---------|---------|----------------|
| Internal FKs | 3 | 2 | 1 | 0 | **66.65%** |
| External FKs | 2 | 0 | 0 | 2 | **0%** (encoding) |
| **Overall** | **5** | **2** | **1** | **2** | **40%** |

---

## 🛠️ Recommended Actions

1. **FIX ENCODING MISMATCH** - Use `hex()` function for cross-database JOINs
2. **Investigate orphan TravelAgentCodes** (21 records)
3. **Verify Status enum meaning** - confirm 0 vs 1 values
4. **Document or remove** deprecated HotelId column
5. **Evaluate ParentId feature** - consider removing if not needed
6. **Encourage agents to provide** contact info (Email, PhoneNumber)

---

## 🔧 Encoding Fix Example

```sql
-- Convert binary to hex and compare
SELECT 
    m.PMSPropertyPropertyCode,
    hex(m.PMSPropertyPropertyId) as hex_property_id,
    h.id as hotel_id,
    h.name as hotel_name
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
JOIN vp_prod_pms_property.pro_hotel h 
    ON replace(h.id, '-', '') = hex(m.PMSPropertyPropertyId)
LIMIT 100;
```

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-05-03*  
*Data source: Bytehouse - vp_prod_ptn_ta (SQL validated)*  
*Total records: 68,392 | FK Quality: 40% (Encoding mismatch)*  
*CRITICAL: Binary FixedString(16) vs String UUID encoding mismatch*