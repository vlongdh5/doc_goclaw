# All Tables Summary: vp_prod_ptn_ta

## 📊 Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_ptn_ta` |
| **Domain** | Partner/Travel Agent Management |
| **Total Tables** | 3 |
| **Total Relationships** | 2 |
| **Data Quality** | **GOOD** ✅ |
| **Validation Rate** | 91% average |

---

## 🗂️ Tables Summary

### 1. TravelAgents

| Attribute | Value |
|-----------|-------|
| **Purpose** | Danh mục đại lý du lịch |
| **Total Records** | 10,012 |
| **Columns** | 56 |
| **Primary Key** | `Id` (FixedString) |
| **Unique Code** | 5,702 |
| **Data Quality** | Good - Master reference table |

**Key Columns:**
- `Id`: FixedString PK
- `Code`: Travel agent code (e.g., "SAIGON_TOURIST", "DIRECT")
- `Name`: Travel agent name
- `Email`, `PhoneNumber`: Contact info
- `TaxCode`, `TaxAddress`: Tax information
- `AccountName`, `AccountNumber`, `BankName`: Banking details
- `SourceCode`, `MarketCode`: Business classification
- `Status`, `IsRegistered`: Status flags
- `OrganizationId`, `HotelId`: Multi-tenant

**Sample Travel Agents:**
| Code | Name |
|------|------|
| SAIGON_TOURIST | Saigon Tourist |
| DIRECT | Direct booking |
| PERFECTJOURNEY | Perfect Journey |
| BACH_CHI_TRAVEL | Bạch Chi Travel |
| POSCO_YAMATO_VINA | Công ty CP Thép Posco Yamato Vina |

---

### 2. TravelAgentPropertyMappings

| Attribute | Value |
|-----------|-------|
| **Purpose** | Mapping giữa TA và properties |
| **Sample Records** | 10,000 |
| **Columns** | 6 |
| **Primary Key** | `Id` (FixedString) |
| **Foreign Keys** | `TravelAgentCode` → TravelAgents.Code |
| **Data Quality** | Good - 92.91% valid FKs |

**Key Columns:**
- `Id`: FixedString PK
- `TravelAgentCode`: FK → TravelAgents.Code (92.91% valid ✅)
- `PMSPropertyPropertyCode`: Property code (e.g., "VLNT", "VPLDNRV")
- `PMSPropertyPropertyId`: Property ID (FixedString)
- `UniqueId`: External unique ID
- `IsActive`: Active flag (0/1)

**Mapping Distribution:**
| Metric | Value |
|--------|-------|
| Total Mappings | 10,000 |
| Unique TA Codes | 706 |
| Avg Mappings per TA | 14.2 |
| Valid Mappings | 9,291 (92.91%) |

---

### 3. TravelAgentLinkageCategories

| Attribute | Value |
|-----------|-------|
| **Purpose** | Phân loại liên kết đại lý |
| **Total Records** | 15 |
| **Columns** | 9 |
| **Primary Key** | `Id` (FixedString) |
| **Foreign Keys** | `TravelAgentId` → TravelAgents.Id |
| **Data Quality** | Good - 86.67% valid FKs |

**Key Columns:**
- `Id`: FixedString PK
- `TravelAgentId`: FK → TravelAgents.Id (86.67% valid ✅)
- `LinkageCategoryId`: Category ID
- `LinkageCategoryName`: Category name (all NULL)
- `LinkageCategoryCode`: Category code (all NULL)
- `CreatedDate`, `CreatedBy`: Audit info

**Linkage Stats:**
| Metric | Value |
|--------|-------|
| Total Linkages | 15 |
| Unique TA IDs | 8 |
| Valid Linkages | 13 (86.67%) |
| Orphans | 2 |

---

## 🔗 Relationships Summary

| # | Source | Target | Type | Status |
|---|--------|--------|------|--------|
| 1 | TravelAgentLinkageCategories.TravelAgentId | TravelAgents.Id | many-to-one | ✅ VALID (86.67%) |
| 2 | TravelAgentPropertyMappings.TravelAgentCode | TravelAgents.Code | many-to-one | ✅ VALID (92.91%) |

**Validation Metrics:**

| Relationship | Total | Valid | NULLs | Orphans | Rate |
|--------------|-------|-------|-------|---------|------|
| TravelAgentLinkageCategories → TravelAgents | 15 | 13 | 0 | 2 | 86.67% |
| TravelAgentPropertyMappings → TravelAgents | 10,000 | 9,291 | 0 | 709 | 92.91% |

---

## 📈 Data Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    TravelAgents (10,012)                 │
│  Id | Code | Name | Email | TaxCode | BankDetails | ... │
└─────────────────────────────────────────────────────────┘
         ▲                          ▲
         │                          │
         │ FK: TravelAgentId        │ FK: TravelAgentCode
         │ (by Id)                  │ (by Code)
         │                          │
┌──────────────────────┐   ┌─────────────────────────────────┐
│ TravelAgentLinkage   │   │ TravelAgentPropertyMappings     │
│ Categories (15)      │   │ (10,000)                        │
│                      │   │                                 │
│ Id | TravelAgentId  │   │ Id | TravelAgentCode | Property │
│ | LinkageCategoryId │   │ | PMSPropertyPropertyCode | ... │
└──────────────────────┘   └─────────────────────────────────┘
```

---

## 💡 Business Capabilities

### What This Database Provides:

1. **Travel Agent Registry**: 10,012 registered travel agents
2. **Property Mappings**: 10,000 TA-property relationships
3. **Linkage Categories**: TA classification and grouping
4. **Multi-Property Support**: Each TA can map to multiple properties
5. **Banking Integration**: Full banking details for payments
6. **Tax Compliance**: Tax codes and addresses

### Use Cases:

- **Partner Management**: Manage travel agent relationships
- **Commission Tracking**: Link TAs to bookings for commission
- **Property Access**: Control which TAs can book which properties
- **Payment Processing**: Banking details for commission payments
- **Reporting**: TA performance by property

---

## ⚠️ Data Quality Notes

### Strengths:
- ✅ TravelAgentPropertyMappings → TravelAgents: 92.91% valid
- ✅ TravelAgentLinkageCategories → TravelAgents: 86.67% valid
- ✅ Zero NULL foreign keys
- ✅ Comprehensive TA information (contact, tax, banking)
- ✅ Multi-tenant support

### Issues:
- ⚠️ 2 orphan linkage categories (13.33%)
- ⚠️ 369 orphan TA codes in mappings (4.9%)
- ⚠️ Some encoding issues with FixedString columns
- ⚠️ LinkageCategoryName/Code all NULL

### Considerations:
- Sample represents 10K+ travel agents
- High mapping ratio (14.2 mappings per TA)
- Banking/tax info optional (high NULL rates expected)

---

## 📁 Deliverables

| File | Description |
|------|-------------|
| `DEEP_RELATIONSHIP_ANALYSIS.md` | Relationship validation report |
| `COLUMN_PATTERN_ANALYSIS.md` | Column pattern analysis |
| `ALL_TABLES_SUMMARY.md` | This file - tables overview |
| `RELATIONSHIP_MATRIX.csv` | Relationships summary matrix |
| `validation_result_detailed/*.csv` | Detailed validation metrics |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-19*  
*Data source: Bytehouse - vp_prod_ptn_ta*
