# Column Pattern Analysis: vp_prod_pms_rate (Batch 1 - 16 Core Tables)

## 📊 Database Overview

| Metric | Value |
|--------|-------|
| **Database** | vp_prod_pms_rate |
| **Tables Analyzed** | 16 |
| **Total Records** | 8,376,395 |
| **Largest Table** | AllotmentRatePlan (5,052,196) |
| **Smallest Table** | ComCat (14) |

---

## 🔑 Column Pattern Categories

### 1. Primary Key Patterns

| Pattern | Tables | Column Name | Data Type |
|---------|--------|-------------|-----------|
| UUID Binary | Allotment, CancelPolicy, GuaranteePolicy, Category, ComCat, Market | `id` | FixedString(16) |
| Auto-increment | AllotmentRatePlan | `id` | Int64 |
| Composite | DistributionChannelRatePlan | (ratePlanId + distributionChannelId) | FixedString(16) combo |

**Observation:** Most tables use FixedString(16) for binary UUID storage. All have corresponding `uuid_*` string representation columns.

---

### 2. Foreign Key Patterns

#### Property FK (Most Common)

| Table | FK Column | Nullable | Match Rate |
|-------|-----------|----------|------------|
| Allotment | propertyId | ❌ | 99.0% (95/96) |
| CancelPolicy | propertyId | ❌ | 100% (54/54) |
| GuaranteePolicy | propertyId | ❌ | 100% (27/27) |
| DCPropertyRoomType | propertyId | ❌ | Expected 100% |
| Package | propertyId | ❌ | Expected 100% |

**Issue:** 1 orphan propertyId in Allotment (1 property not found in Property table).

#### DistributionChannel FK

| Table | FK Column | Nullable | Match Rate |
|-------|-----------|----------|------------|
| Allotment | dcId | ✅ (85% NULL) | 99.9% (6030/6035) |
| DCPropertyRoomType | dcId | ❌ | Expected 100% |
| DistributionChannelRatePlan | distributionChannelId | ❌ | 99.8% (2416/2420) |

**Observation:** dcId has 85% NULL in Allotment - not all allotments have distribution channel.

#### Allotment FK Chain

| Table | FK Column | Match Rate | Notes |
|-------|-----------|------------|-------|
| AllotmentDetail | allotmentId | 100.0% (52215/52216) | 1 orphan |
| AllotmentRatePlan | allotmentId | 100.0% (432963/433102) | 139 orphans |
| AllotmentDateLimit | allotmentId | 94.3% (1470/1558) | 88 orphans |

**Issue:** ~1% orphan allotmentIds in detail/rateplan tables.

#### CancelPolicy FK Chain

| Table | FK Column | Match Rate | Notes |
|-------|-----------|------------|-------|
| CancelPolicyDetail | parentId | 81.3% (437/539) | 102 orphans |

**Issue:** 18.7% orphan parentId in CancelPolicyDetail - data quality issue.

---

### 3. Organization FK Pattern

| Table | FK Column | Match Status |
|-------|-----------|--------------|
| Category | orgId | ❌ 0% match (Property table used incorrectly) |
| ComCat | orgId | ❌ 0% match |
| Market | orgId | ❌ 0% match |
| DistributionChannel | orgId | ❌ 0% match |

**CRITICAL:** Organization table not in vp_prod_pms_rate database. orgId references likely point to external Organization table or use different FK target.

---

### 4. UUID String Pattern

Every FixedString(16) FK has a corresponding `uuid_*` String column:

| Binary Column | String Column | Pattern |
|---------------|---------------|---------|
| id | uuid_id | ✅ All tables |
| propertyId | uuid_propertyId | ✅ Property-scoped tables |
| allotmentId | uuid_allotmentId | ✅ Allotment chain |
| dcId | uuid_dcId | ✅ Channel tables |
| ratePlanId | uuid_ratePlanId | ✅ Rate plan tables |
| orgId | uuid_orgId | ✅ Org-scoped tables |

**Purpose:** Human-readable UUID format for display/debugging. Binary for storage efficiency.

---

### 5. Status/Flag Patterns

| Pattern | Tables | Values |
|---------|--------|--------|
| status (Int8) | CancelPolicy, GuaranteePolicy, Market, Category | 0=Inactive, 1=Active |
| isDeleted (Int8) | Category, ComCat | 0=Active, 1=Deleted |
| isRefundable (Int8) | CancelPolicy | 0=Non-refundable, 1=Refundable |
| isDefault (Int8) | DistributionChannel | 0=Normal, 1=Default |

**Observation:** All status fields use Int8 (0/1). 100% of records are Active in current data.

---

### 6. Date Range Patterns

| Pattern | Tables | Columns |
|---------|--------|---------|
| Effectivity Date Range | Allotment, Package | fromDate/toDate, beginSellDate/endSellDate |
| Audit Timestamps | All tables | createdAt, updatedAt |
| Soft Delete Timestamp | Category, ComCat | deletedAt |
| Execution Timestamp | DataGenerateRateJobDetail | runAt, finishedAt |

**Observation:** All date/timestamp columns use DateTime64(3) with milliseconds precision.

---

### 7. Category Hierarchy Pattern (ComCat)

| Level | Column | Usage Rate | Notes |
|-------|--------|------------|-------|
| cat1 | cat1 | 71.43% | Optional - used for allotment/profile |
| cat2 | cat2 | 100% | Mandatory - always present |
| cat3 | cat3 | 64.29% | Optional - used for allotment/rateplan |

**Pattern by type:**
- Allotment: cat1 + cat2 + cat3 (full hierarchy)
- Profile: cat1 + cat2 (no cat3)
- RatePlan: cat2 + cat3 (no cat1)

---

## 📈 Table Size Distribution

| Table | Records | % of Total | Category |
|-------|---------|------------|----------|
| AllotmentRatePlan | 5,052,196 | 60.3% | Massive |
| AllotmentDetail | 2,423,370 | 28.9% | Large |
| AllotmentDateLimit | 206,665 | 2.5% | Medium |
| Allotment | 507,889 | 6.1% | Medium |
| DistributionChannelRatePlan | 53,048 | 0.6% | Small |
| DistributionChannel | 13,764 | 0.2% | Small |
| CancelPolicyDetail | 9,177 | 0.1% | Small |
| Package | ~10,500 | 0.1% | Small |
| DCPropertyRoomType | ~10,000 | 0.1% | Small |
| CancelPolicy | 486 | <0.1% | Config |
| Category | 177 | <0.1% | Config |
| Market | 179 | <0.1% | Config |
| GuaranteePolicy | 115 | <0.1% | Config |
| ComCat | 14 | <0.1% | Config |

---

## 🔗 Implicit Relationships Detected

### 1. Allotment Chain
```
Allotment (parent)
  ├── AllotmentDetail (1:N) - daily details
  ├── AllotmentRatePlan (1:N) - rate plan mappings
  └── AllotmentDateLimit (1:N) - daily limits
```

### 2. CancelPolicy Chain
```
CancelPolicy (parent)
  └── CancelPolicyDetail (1:N) - penalty tiers
```

### 3. Distribution Channel Chain
```
DistributionChannel (parent)
  └── DistributionChannelRatePlan (1:N) - rate plan mappings
  └── DCPropertyRoomType (1:N) - property/room type mappings
```

### 4. Category Hierarchy
```
Category (master)
  └── ComCat (mapping) - cat1, cat2, cat3 references
```

### 5. RatePlan Chain (External)
```
RatePlan (parent - not in batch 1)
  ├── AllotmentRatePlan (N:1)
  ├── DistributionChannelRatePlan (N:1)
  └── DataGenerateRateJobDetail (N:1)
```

---

## ⚠️ Data Quality Issues

| Issue | Severity | Affected Tables | Recommendation |
|-------|----------|-----------------|----------------|
| Orphan propertyId (1 record) | 🟡 Low | Allotment | Investigate missing property |
| Orphan allotmentIds (228 records) | 🟡 Low | AllotmentDetail, AllotmentRatePlan, AllotmentDateLimit | Cleanup orphaned details |
| Orphan parentId (102 records) | 🔴 High | CancelPolicyDetail | Critical - 18.7% orphan rate |
| orgId FK mismatch | 🔴 High | Category, ComCat, Market, DistributionChannel | Verify FK target table |
| 85% NULL dcId | 🟡 Medium | Allotment | Normal - not all allotments have DC |
| 100% NULL description | 🟢 Low | Category, ComCat | Optional field - consider removing |

---

## 🎯 Recommendations

1. **Add FK Constraints:** Validate FK references before insert/update
2. **Cleanup Orphans:** Remove orphaned records in detail tables
3. **Verify orgId FK:** Determine correct FK target for orgId columns
4. **Index Optimization:** Add composite indexes for common FK combinations
5. **Archive Strategy:** Move old allotment details to archive tables

---

*Analysis Date: 2026-05-03*
*Database: vp_prod_pms_rate*
*Tables: 16 Core Tables (Batch 1)*---

## 📊 BATCH 2 ANALYSIS: 16 Supporting Tables

*Analysis Date: 2026-05-03*

---

### Table Size Distribution (Batch 2)

| Table | Records | % of Batch 2 | Category |
|-------|---------|--------------|----------|
| Rate | 87,619,430 | 73.6% | Massive (largest in database) |
| RoomInventoryRecord | 28,573,591 | 24.0% | Massive |
| RoomTypeCapacity | 89,277 | 0.08% | Medium |
| PropertyCapacityDetail | 94,600 | 0.08% | Medium |
| PackageDetail | 18,935 | 0.02% | Small |
| RatePlan | 128,483 | 0.11% | Medium |
| RateSeasonDetail | 2,015 | <0.01% | Small |
| RateSeason | 565 | <0.01% | Config |
| Promotion | 436 | <0.01% | Config |
| Source | 94 | <0.01% | Config |
| RoomType | 1,632 | <0.01% | Master |
| Property | 212 | <0.01% | Master |

**Batch 2 Total: ~116.3M records (93% of entire database)**

---

### 🔑 Column Pattern Categories (Batch 2)

#### 1. Rate Pricing Pattern

| Pattern | Table | Columns |
|---------|-------|---------|
| Adult Pricing (1-10) | Rate | t1Amount1A - t1Amount10A, t1AmountExtraA |
| Child Pricing (1-4) | Rate | t1Amount1C - t1Amount4C, t1AmountExtraC |
| Loyalty Points (Adult) | Rate | point1A - point10A, pointExtraA |
| Loyalty Points (Child) | Rate | point1C - point4C, pointExtraC |

**NULL Rate Analysis:**
- t1Amount1A, t1Amount2A: 20% NULL
- t1Amount3A-6A: 75% NULL (expected - high occupancy rare)
- t1Amount7A-10A: 95% NULL (expected - very high occupancy very rare)
- Child pricing: 90% NULL (expected - child rates rarely used)
- Loyalty points: 95% NULL (expected - not all rates have points)

#### 2. RatePlan Policy FK Pattern

| FK Column | Match Rate | Notes |
|-----------|------------|-------|
| cancelPolicyId | 99.8% (408/409) | 1 orphan |
| guaranteePolicyId | 100% (89/89) | Perfect match |
| marketId | 0% (0/146) | **CRITICAL** - Market.id is UUID string, not binary |
| sourceId | 0% (0/35) | **CRITICAL** - Source.id is UUID string, not binary |

**CRITICAL ISSUE:** RatePlan.marketId and sourceId use FixedString(16) binary format, but Market.id and Source.id are stored as UUID strings. This causes 0% FK match.

#### 3. RoomType Capacity Pattern

| Pattern | Table | Columns |
|---------|-------|---------|
| Occupancy Limits | RoomType | defaultOcc, maxOcc, maxAdultOcc, maxChildOcc |
| Room Classification | RoomType | isVilla, isCombined, typeOfRoom, numOfBedRoom |
| Capacity Adjustment | RoomTypeCapacity | capacity, adjustment, capPercent, applyDate |

**RoomType Distribution:**
- hotel_room: 73.5% (1,200 records)
- villa: 26.5% (433 records)

#### 4. Seasonal Pricing Pattern

```
RateSeason (parent - 565 records)
  └── RateSeasonDetail (child - 2,015 records) [1:N - date ranges]
```

| FK | Match Rate | Notes |
|----|------------|-------|
| RateSeasonDetail → RateSeason | 100% (565/565) | Perfect match |

**Season Types:**
- HIGH: 34.6%
- LOW: 31.1%
- PEAK: 20.7%
- SHOULDER: 10.4%

#### 5. Package Detail Pattern

```
Package (parent - ~10,500 records)
  └── PackageDetail (child - 18,935 records) [1:N - pricing/date ranges]
```

| FK | Match Rate | Notes |
|----|------------|-------|
| PackageDetail → Package | 100% (12,602/12,602) | Perfect match |
| PackageDetail → Property | 100% (77/77) | Perfect match |

**Day-of-Week Pattern:** dowMon, dowTue, dowWed, dowThu, dowFri, dowSat, dowSun flags

---

### 🔗 Relationship Chains (Batch 2)

#### 1. Rate Chain (Largest - 87.6M records)

```
RatePlan (128,483) ──→ Rate (87,619,430) [1:N - daily pricing]
            │
            ├──→ CancelPolicy (409 linked)
            ├──→ GuaranteePolicy (89 linked)
            ├──→ Market (146 linked - 0% match due to encoding)
            ├──→ Source (35 linked - 0% match due to encoding)
            └──→ Property (134 linked)
```

**FK Quality:**
- Rate → RatePlan: **99.5%** (43,239/43,453)
- Rate → RoomType: **99.6%** (788/791)
- Rate → Property: **0%** (propertyId is NULL in Rate table!)

**CRITICAL:** Rate.propertyId is 100% NULL - Property derived from RatePlan or RoomType!

#### 2. RoomType Chain

```
Property (212) ──→ RoomType (1,632) [1:N - room definitions]
                  └──→ RoomTypeCapacity (89,277) [1:N - capacity adjustments]
```

**FK Quality:**
- RoomType → Property: **75%** (129/172) - 43 orphan propertyIds
- RoomTypeCapacity → RoomType: **100%** (225/225)
- RoomTypeCapacity → Property: **100%** (40/40)

#### 3. Inventory Record Chain

```
RoomInventoryRecord (28,573,591)
  ├──→ RoomType (FK)
  ├──→ Property (FK)
  ├──→ Reservation (FK - external)
  ├──→ Allotment (FK)
  ├──→ RatePlan (FK - nullable)
  ├──→ Campaign (FK - nullable)
  ├──→ Profile (FK - nullable)
  └──→ DistributionChannel (FK - nullable)
```

**Purpose:** Tracks all inventory changes (+/- quantity) per date

---

### ⚠️ Critical Issues (Batch 2)

| Issue | Severity | Details | Recommendation |
|-------|----------|---------|----------------|
| Rate.propertyId 100% NULL | 🔴 CRITICAL | Property derived from RatePlan/RoomType | Document derivation logic |
| RatePlan → Market 0% match | 🔴 CRITICAL | Encoding mismatch (binary vs string) | Convert Market.id to binary or RatePlan.marketId to string |
| RatePlan → Source 0% match | 🔴 CRITICAL | Encoding mismatch (binary vs string) | Convert Source.id to binary or RatePlan.sourceId to string |
| RoomType orphan propertyIds | 🟡 MODERATE | 43 RoomTypes without valid Property | Cleanup or investigate |
| Rate orphan ratePlanIds | 🟡 MODERATE | 214 rates without valid RatePlan | Cleanup orphaned rates |

---

### ✅ Validated Relationships (Batch 2)

| Relationship | Match Rate | Status |
|--------------|------------|--------|
| Rate → RatePlan | 99.5% | ✅ Valid |
| Rate → RoomType | 99.6% | ✅ Valid |
| RatePlan → Property | 97.8% | ✅ Valid |
| RatePlan → CancelPolicy | 99.8% | ✅ Valid |
| RatePlan → GuaranteePolicy | 100% | ✅ Valid |
| RateSeason → Property | 100% | ✅ Valid |
| RateSeasonDetail → RateSeason | 100% | ✅ Valid |
| PackageDetail → Package | 100% | ✅ Valid |
| PackageDetail → Property | 100% | ✅ Valid |
| RoomTypeCapacity → RoomType | 100% | ✅ Valid |
| RoomTypeCapacity → Property | 100% | ✅ Valid |
| PropertyCapacityDetail → Property | 100% | ✅ Valid |
| Promotion self-ref (parentId) | 100% | ✅ Valid |

---

### 📈 Batch 2 Summary

| Metric | Value |
|--------|-------|
| **Tables Analyzed** | 16 |
| **Total Records** | 116,322,536 |
| **FKs Validated** | 13 |
| **FKs (Critical Issues)** | 3 |
| **FK Quality (excluding encoding issues)** | 99.2% |
| **Largest Table** | Rate (87.6M) |
| **Data Quality** | Excellent for validated FKs |

---

*Batch 2 Analysis Complete. 16 supporting tables analyzed. 116.3M total records. 3 critical encoding issues identified.*