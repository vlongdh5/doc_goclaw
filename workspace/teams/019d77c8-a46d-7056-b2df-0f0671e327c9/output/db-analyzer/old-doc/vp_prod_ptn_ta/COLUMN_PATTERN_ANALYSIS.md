# Column Pattern Analysis: vp_prod_ptn_ta

## 📊 Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ptn_ta` |
| **Tables Analyzed** | 3 |
| **Total Columns** | 70 |
| **Total Records** | 68,392 |
| **Primary Keys** | 3 |
| **Foreign Keys (Internal)** | 2 |
| **Foreign Keys (External)** | 2 (encoding mismatch) |
| **Data Types** | FixedString(16), String, DateTime64, Int8, Bool |

---

## 🗄️ Table Summary

| Table | Records | Columns | Purpose |
|-------|---------|---------|---------|
| TravelAgents | 33,139 | 55 | Thông tin đại lý du lịch |
| TravelAgentPropertyMappings | 35,238 | 6 | Mapping agents với properties |
| TravelAgentLinkageCategories | 15 | 9 | Liên kết agents với categories |
| **TOTAL** | **68,392** | **70** | |

---

## 🔑 Column Patterns by Table

### 1. TravelAgents (55 columns, 33,139 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `Id` | 1 | Primary Key (FixedString(16) Binary) |
| **Parent FK** | `ParentId` | 1 | FK → TravelAgents.Id (self-reference) |
| **Multi-tenant** | `OrganizationId`, `HotelId` | 2 | Tenant identification |
| **Channel FK** | `DistributionChannelId` | 1 | FK → DistributionChannel |
| **Identity** | `Code`, `Name`, `Alias` | 3 | Agent identification |
| **Business** | `BusinessName`, `RegisteredName`, `Description` | 3 | Business info |
| **Status/Type** | `Status`, `Type`, `IsRegistered` | 3 | Classification flags |
| **Address** | `Address`, `RegisteredAddress`, `PostalCode`, `City`, `Country`, `Nationality` | 6 | Location info |
| **Contact** | `PhoneNumber`, `Fax`, `Email`, `Website`, `CompanyDomainEmail`, `CcEmail` | 6 | Contact info |
| **Tax** | `TaxCode`, `TaxAddress`, `TaxEmail` | 3 | Tax info |
| **Banking** | `AccountName`, `AccountNumber`, `AccountNumberUsd`, `BankName`, `BankBranch`, `SwiftCode` | 6 | Banking info |
| **Payment Terms** | `ARNo`, `Limit`, `LimitNightForEmployee`, `PaymentTerm` | 4 | Credit terms |
| **Source/Market** | `SourceCode`, `SourceName`, `MarketCode`, `MarketName`, `Parent` | 5 | Market info |
| **Commission** | `IsApplyCommissionDeduction` | 1 | Commission flag |
| **License** | `BusinessLicenseUrl`, `Note` | 2 | Documents |
| **Hotel Info** | `HotelName`, `HotelCode` | 2 | Hotel reference |
| **External Ref** | `OperaId` | 1 | Opera PMS reference |
| **Audit** | `CreatedDate`, `CreatedBy`, `ModifiedDate`, `ModifiedBy` | 4 | Audit trail |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `Id` | 0% | FixedString(16) Binary | PK - Always present ✅ |
| `ParentId` | 0% | FixedString(16) Binary | 99.98% empty/zero - self-ref rarely used |
| `OrganizationId` | 0% | FixedString(16) Binary | Always present ✅ |
| `Code` | 0% | String | Always present ✅ |
| `Name` | 0% | String | Always present ✅ |
| `Alias` | 0% | String | Always present ✅ |
| `Address` | 0% | String | Always present ✅ |
| `TaxCode` | 0% | String | Always present ✅ |
| `Status` | ~0% | Int8 | 98.57% = 0 (Inactive), 1.43% = 1 (Active) |
| `Type` | ~0% | Int8 | 64.8% = 1 (OTA), 35.19% = 2 (Agent) |
| `Email` | ~60% | String | High NULL rate |
| `PhoneNumber` | ~50% | String | High NULL rate |
| `HotelId` | 100% | FixedString(16) | All NULL - deprecated |
| `IsRegistered` | 0% | Int8 | Always present ✅ |

**Status Distribution (SQL):**

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 0 (Inactive) | 32,665 | 98.57% | Không hoạt động |
| 1 (Active) | 475 | 1.43% | Đang hoạt động |

**Type Distribution (SQL):**

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 1 (OTA) | 21,475 | 64.80% | Online Travel Agency |
| 2 (Travel Agent) | 11,663 | 35.19% | Đại lý du lịch |
| 3 (Corporate) | 1 | 0.00% | Khách doanh nghiệp |
| 4 (GDS) | 1 | 0.00% | Global Distribution System |

---

### 2. TravelAgentPropertyMappings (6 columns, 35,238 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `Id` | 1 | Primary Key (FixedString(16) Binary) |
| **Agent FK** | `TravelAgentCode` | 1 | FK → TravelAgents.Code |
| **Property FK** | `PMSPropertyPropertyId`, `PMSPropertyPropertyCode` | 2 | Property reference |
| **Unique Key** | `UniqueId` | 1 | Unique mapping identifier |
| **Status** | `IsActive` | 1 | Active flag |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `Id` | 0% | FixedString(16) Binary | PK - Always present ✅ |
| `TravelAgentCode` | 0% | String | FK → TravelAgents.Code ✅ 99.94% valid |
| `PMSPropertyPropertyCode` | 0% | String | Property code - always present ✅ |
| `PMSPropertyPropertyId` | 0% | FixedString(16) Binary | FK → pro_hotel.id ❌ 0% match (encoding mismatch) |
| `UniqueId` | 21.4% | String | Optional |
| `IsActive` | 0% | Int8 | Always present ✅ |

**IsActive Distribution (SQL):**

| IsActive | Count | Tỷ lệ | Mô tả |
|----------|-------|-------|-------|
| 1 (Active) | 35,018 | 99.38% | Đang hoạt động |
| 0 (Inactive) | 220 | 0.62% | Không hoạt động |

---

### 3. TravelAgentLinkageCategories (9 columns, 15 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `Id` | 1 | Primary Key (FixedString(16) Binary) |
| **Agent FK** | `TravelAgentId` | 1 | FK → TravelAgents.Id |
| **Category FK** | `LinkageCategoryId` | 1 | FK → LinkageCategory (external) |
| **Category Info** | `LinkageCategoryName`, `LinkageCategoryCode` | 2 | Category details |
| **Audit** | `CreatedDate`, `CreatedBy`, `ModifiedDate`, `ModifiedBy` | 4 | Audit trail |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `Id` | 0% | FixedString(16) Binary | PK - Always present ✅ |
| `TravelAgentId` | 0% | FixedString(16) Binary | FK → TravelAgents.Id ✅ 100% valid |
| `LinkageCategoryId` | 0% | FixedString(16) Binary | FK → external table ✅ 100% valid |
| `LinkageCategoryName` | 100% | String | All NULL - not populated |
| `LinkageCategoryCode` | 100% | String | All NULL - not populated |
| `CreatedDate` | 0% | DateTime64 | All = 2001-01-01 (default) |
| `CreatedBy` | 86.7% | FixedString(16) | High NULL rate |

---

## 🔗 Foreign Key Validation Summary

### Internal FKs (within vp_prod_ptn_ta)

| Source Table | Column | Target Table | Target Column | Match Rate | Status |
|--------------|--------|--------------|---------------|------------|--------|
| TravelAgentPropertyMappings | TravelAgentCode | TravelAgents | Code | **99.94%** (35,217/35,238) | ✅ VALID (21 orphans) |
| TravelAgentLinkageCategories | TravelAgentId | TravelAgents | Id | **100%** (15/15) | ✅ VALID |
| TravelAgents | ParentId | TravelAgents | Id | **0.02%** (5/33,139) | ⚠️ SELF-REF (rarely used) |

### External FKs (to vp_prod_pms_property)

| Source Table | Column | Target Table | Target Column | Match Rate | Status |
|--------------|--------|--------------|---------------|------------|--------|
| TravelAgentPropertyMappings | PMSPropertyPropertyId | pro_hotel | id | **0%** (0/35,238) | ❌ ENCODING MISMATCH |
| TravelAgents | HotelId | pro_hotel | id | **N/A** (100% NULL) | ❌ DEPRECATED |

### Encoding Mismatch Analysis

**CRITICAL ISSUE:** Binary FixedString(16) vs UUID String

| Source Format | Target Format | Example |
|---------------|---------------|---------|
| `FixedString(16)` Binary | `String` UUID | `hex(PMSPropertyPropertyId)` = `7B6EC0D0FE286E89...` vs `id` = `e894baa6-4bc4-0911-...` |

**Root Cause:**
- vp_prod_ptn_ta uses **FixedString(16)** binary format for IDs
- vp_prod_pms_property uses **String** UUID format (with dashes)
- Direct JOIN fails due to format mismatch

**Solution:** Use `hex()` function to convert binary to string, then compare

---

## 📈 Data Type Distribution

| Data Type | Count | % | Tables |
|-----------|-------|---|--------|
| FixedString(16) | 20 | 29% | All tables (Binary UUID) |
| String | 35 | 50% | All tables |
| DateTime64 | 4 | 6% | TravelAgents, TravelAgentLinkageCategories |
| Int8 | 8 | 11% | All tables |
| Bool | 2 | 3% | TravelAgents |
| Int32 | 1 | 1% | TravelAgents |

---

## 💡 Naming Conventions

### Consistent Patterns:

1. **Primary Keys**: `Id` (FixedString(16) Binary)
2. **Foreign Keys**: `{Entity}Id` or `{Entity}Code` pattern
3. **Audit Columns**: `CreatedDate`, `CreatedBy`, `ModifiedDate`, `ModifiedBy`
4. **Status Flags**: `Status`, `IsActive`, `IsRegistered`
5. **Type Classification**: `Type` (int enum)
6. **Multi-tenant**: `OrganizationId`, `HotelId`
7. **Boolean Flags**: `Is{Something}` (IsRegistered, IsActive, IsApplyCommissionDeduction)

### Key Observations:

- ✅ Binary UUID format (FixedString(16)) for all IDs - different from other databases
- ✅ Clear FK naming: `{Entity}Id` for binary FKs, `{Entity}Code` for string FKs
- ✅ Comprehensive audit trail in TravelAgents
- ✅ Self-reference pattern (ParentId) for hierarchical agents
- ⚠️ HotelId 100% NULL - deprecated column
- ⚠️ ParentId 99.98% empty - self-reference rarely used
- ❌ Encoding mismatch with external databases (binary vs string UUID)

---

## 🎯 Relationship Diagram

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
│   │       └───> LinkageCategory (FK: LinkageCategoryId) [External: unknown table]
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

### 1. Encoding Mismatch (CRITICAL)
- **Issue:** PMSPropertyPropertyId (FixedString(16) binary) cannot JOIN with pro_hotel.id (String UUID)
- **Impact:** High - cannot validate property mappings
- **Status:** ❌ ENCODING MISMATCH
- **Recommendation:** Use `hex()` function for conversion, or update schema

### 2. Orphan TravelAgentCodes
- **Issue:** 21 mappings have TravelAgentCode not found in TravelAgents.Code
- **Impact:** Low - only 0.06% of records
- **Status:** ✅ VALID (99.94%)
- **Recommendation:** Investigate specific orphan codes

### 3. Deprecated HotelId Column
- **Issue:** HotelId in TravelAgents is 100% NULL
- **Impact:** Low - column unused
- **Status:** ❌ DEPRECATED
- **Recommendation:** Remove or document as deprecated

### 4. ParentId Self-Reference Rarely Used
- **Issue:** Only 5 agents (0.02%) have valid ParentId
- **Impact:** Low - hierarchical feature not used
- **Status:** ⚠️ SELF-REF (rarely used)
- **Recommendation:** Evaluate if feature needed

### 5. High NULL Rates in Contact Info
- **Issue:** Email (~60%), PhoneNumber (~50%) high NULL rates
- **Impact:** Medium - missing contact info
- **Status:** ⚠️ HIGH NULL
- **Recommendation:** Encourage agents to provide contact info

### 6. Status Distribution Unusual
- **Issue:** 98.57% agents have Status=0 (Inactive)
- **Impact:** Medium - most agents inactive?
- **Status:** ⚠️ UNUSUAL
- **Recommendation:** Verify Status enum meaning (0=Active vs 1=Active?)

---

## 📊 Key Insights

1. **Binary UUID Format:** All tables use FixedString(16) binary format (different from String UUID in other databases)

2. **Encoding Mismatch:** Cannot directly JOIN with vp_prod_pms_property due to format difference

3. **Many-to-Many Mapping:** TravelAgentPropertyMappings implements M:N relationship between agents and properties

4. **Hierarchical Agents:** ParentId self-reference exists but rarely used (0.02%)

5. **High Inactive Rate:** 98.57% agents have Status=0 - verify meaning

6. **OTA Dominance:** 64.8% agents are Type=1 (OTA), 35.19% are Type=2 (Travel Agent)

7. **Small Config Table:** TravelAgentLinkageCategories only 15 records - minimal usage

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-05-03*  
*Data source: Bytehouse - vp_prod_ptn_ta (SQL validated)*  
*Encoding mismatch detected: Binary FixedString(16) vs String UUID*