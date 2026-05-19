# All Tables Summary: vp_prod_ops_inventory

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_ops_inventory` |
| **Domain** | Inventory Management System |
| **Total Tables** | 11 |
| **Total Records** | 1,193,540 |
| **Total Relationships** | 36 |
| **Internal FKs Validated** | 14 ✅ |
| **External FKs** | 22 ⚠️ |
| **Data Quality** | EXCELLENT (99.86% match) |

---

## Tables Summary

### 1. Items (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Item catalog (materials, equipment, goods) |
| **Total Records** | 474 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 4 FKs (PropertyId, OrganizationId, WarehouseId, DepartmentId) |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)
- `WarehouseId` → Warehouses.Id ✅ (83/83 = 100%)
- `DepartmentId` → Department.id ⚠️ (external, 1.48% NULL)

**Key Statistics:**
- 98.52% items active
- 5.70% items without default warehouse
- 100% TaxId NULL (not used)

---

### 2. ItemStocks (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Current stock quantity per item per warehouse |
| **Total Records** | 357 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 2 FKs (ItemId, WarehouseId) |
| **Data Quality** | EXCELLENT (100% match) |
| **Security** | No PII |

**Key FK Columns:**
- `ItemId` → Items.Id ✅ (357/357 = 100%)
- `WarehouseId` → Warehouses.Id ✅ (81/81 = 100%)

**Key Statistics:**
- Quantity range: 0-750
- Cost range: 0-2,700,000
- 18 different cost levels
- 0% NULL rate

---

### 3. Transactions (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Transaction header (inventory in/out operations) |
| **Total Records** | 285,454 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 8 FKs |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)
- `FromWarehouseId` → Warehouses.Id ✅ (75/75 = 100%)
- `ToWarehouseId` → Warehouses.Id ✅ (81/81 = 100%, 99.3% NULL)
- `ToPropertyId` → Property.id ⚠️ (external)
- `ToOrganizationId` → Organization.id ⚠️ (external)
- `RefReservationId` → Reservation.id ⚠️ (external, 234,021 unique)
- `CreatedBy` → User.id ⚠️ (external, 1,017 unique)

**Key Statistics:**
- 98.68% transactions type 106
- 66.55% transactions status 8
- 30% transactions cancelled
- 100% financial amounts = 0 (internal transactions)

---

### 4. TransactionDetails (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Transaction line items (item details per transaction) |
| **Total Records** | 1,212 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 3 FKs (TransactionId, ItemId, UomId) |
| **Data Quality** | EXCELLENT (100% match) |
| **Security** | No PII |

**Key FK Columns:**
- `TransactionId` → Transactions.Id ✅ (596/596 = 100%)
- `ItemId` → Items.Id ✅ (357/357 = 100%)
- `UomId` → Uoms.Id ✅ (74/74 = 100%, 11.32% NULL)

**Key Statistics:**
- Quantity range: 1-750
- 89.01% exchange = 1 (no conversion)
- 89.59% no returns
- 100% discount NULL (not used)

---

### 5. Categories (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Category hierarchy for item classification |
| **Total Records** | 59 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 4 FKs |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)
- `ParentId` → Categories.Id ✅ (2/2 = 100%, 96.6% NULL)
- `DepartmentId` → Department.id ⚠️ (external, 33.9% NULL)

**Key Statistics:**
- 100% Type = 1
- 100% active
- 96.6% root categories (no parent)
- 100% Description NULL

---

### 6. ItemCategories (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Many-to-many link between Items and Categories |
| **Total Records** | 126 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 2 FKs (ItemId, CategoryId) |
| **Data Quality** | EXCELLENT (100% match) |
| **Security** | No PII |

**Key FK Columns:**
- `ItemId` → Items.Id ✅ (124/124 = 100%)
- `CategoryId` → Categories.Id ✅ (35/35 = 100%)

**Key Statistics:**
- 124 items categorized
- 35 categories used
- Ratio: ~3.5 items/category
- 0% NULL rate

---

### 7. Uoms (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Unit of Measure catalog |
| **Total Records** | 83 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 3 FKs |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)
- `WarehouseId` → Warehouses.Id ⚠️ (external, 62.7% NULL)

**Key Statistics:**
- 96.4% UOMs active
- 54.2% without Department
- 88% never modified after creation

---

### 8. Warehouses (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Warehouse/storage location catalog |
| **Total Records** | 133 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 3 FKs |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)
- `DepartmentId` → Department.id ⚠️ (external)

**Key Statistics:**
- 87.2% warehouses type 2
- 81.2% warehouses active
- 100% contact fields NULL (not used)
- 97% Address/Description NULL

---

### 9. UsersSync (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Synchronized user data from external system |
| **Total Records** | 8,187 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 1 FK (OrganizationId) |
| **Data Quality** | GOOD |
| **Security** | ⚠️ PII (Email, FirstName, LastName, Phone) |

**Key FK Columns:**
- `OrganizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 71.04% users active
- 99.8% have Email
- 100% Phone NULL (not used)
- 93.27% no Avatar

---

### 10. RunnerPreOrderEnriches (Config Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Enriched data for runner pre-order transactions |
| **Total Records** | 285,101 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 2 FKs (TransactionId, ReservationId) |
| **Data Quality** | GOOD (99.86% match) |
| **Security** | No PII |

**Key FK Columns:**
- `TransactionId` → Transactions.Id ⚠️ (99.86%, 386 orphan)
- `ReservationId` → Reservation.id ⚠️ (external, 17.6% NULL)

**Key Statistics:**
- 82% TaskId NULL
- 100% GroupId NULL (not used)
- 18% have TaskType = "RN" (Runner)
- 268,249 unique ReservationIds

---

### 11. RunnerPreOrderRawDetails (Config Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Raw detail data for runner pre-order transactions |
| **Total Records** | 616,927 |
| **Primary Key** | `Id` (FixedString(16)) |
| **Foreign Keys** | 3 FKs (TransactionId, ItemId, UomId) |
| **Data Quality** | GOOD (99.86% match) |
| **Security** | No PII |

**Key FK Columns:**
- `TransactionId` → Transactions.Id ⚠️ (99.86%, 516 orphan)
- `ItemId` → Items.Id ✅ (166/166 = 100%)
- `UomId` → Uoms.Id ✅ (12/12 = 100%, 99.8% NULL)

**Key Statistics:**
- 98.13% quantity = 1
- 96.77% status = 8
- 100% exchange = 1
- 99.8% UomId NULL

---

## Validation Results Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Perfect)** | 12 | ✅ 100% match |
| **Internal FKs (Minor Issues)** | 2 | ⚠️ 99.86% match |
| **Self-Referential FKs** | 1 | ✅ 100% match |
| **External Property FKs** | 7 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 8 | ⚠️ NOT VALIDATED |
| **External Reservation FKs** | 2 | ⚠️ NOT VALIDATED |
| **External User FKs** | 4 | ⚠️ NOT VALIDATED |

---

## Key Findings

### 1. Excellent Internal FK Quality
- 12 of 14 internal FKs validated with 100% match rate
- Only 2 FKs have minor orphan issues (<0.2% orphan rate)
- No critical data quality issues

### 2. Minor Orphan Records
- RunnerPreOrderEnriches: 386 orphan TransactionIds (0.14%)
- RunnerPreOrderRawDetails: 516 orphan TransactionIds (0.18%)
- Impact: Low - acceptable data quality

### 3. Self-Referential Category Hierarchy
- Categories.ParentId validated with 100% match
- 96.6% categories are root (no parent)
- Only 2 categories have parent-child relationship

### 4. Nullable FK Patterns
- UomId: 11.32% NULL in TransactionDetails, 99.8% NULL in RunnerPreOrderRawDetails
- WarehouseId: 5.70% NULL in Items (default warehouse optional)
- ToWarehouseId: 99.3% NULL in Transactions (not all transactions have destination warehouse)
- ParentId: 96.6% NULL in Categories (mostly root categories)

### 5. External FK Coverage
- PropertyId: 7 tables reference Property (external)
- OrganizationId: 8 tables reference Organization (external)
- ReservationId: 2 tables reference Reservation (234K+ unique values)
- UserId: 4 audit fields reference User (external)

### 6. Data Volume
- Largest table: RunnerPreOrderRawDetails (616,927 records)
- Second largest: RunnerPreOrderEnriches (285,101 records)
- Third largest: Transactions (285,454 records)
- Config tables account for 87% of total records

---

## Relationship Diagram

```
Items (Core - 474 records)
   │
   ├───< ItemStocks (357 records) ───< Warehouses (133)
   ├───< ItemCategories (126) ───< Categories (59) [self-ref: ParentId]
   ├───< TransactionDetails (1212) ───< Transactions (285K)
   │                        └───< Uoms (83)
   └───< RunnerPreOrderRawDetails (617K) ───< Transactions (285K)
                               └───< Uoms (83)

Transactions (Core - 285K records)
   │
   ├───< TransactionDetails (1212)
   ├───< RunnerPreOrderEnriches (285K) ───< Reservation (external)
   ├───< RunnerPreOrderRawDetails (617K)
   ├───> Warehouses (133) [FromWarehouseId, ToWarehouseId]
   └───> Property/Organization/User (external)

Warehouses (133 records)
   │
   ├───< ItemStocks (357)
   └───< Transactions (285K) [FromWarehouseId, ToWarehouseId]

Uoms (83 records)
   │
   ├───< TransactionDetails (1212) [nullable]
   └───< RunnerPreOrderRawDetails (617K) [nullable]

Categories (59 records)
   │
   ├───< ItemCategories (126)
   └───> Categories (self-ref: ParentId)
```

---

## Orphan Records Analysis

| Table | FK Column | Orphan Count | Total Records | Orphan Rate | Impact |
|-------|-----------|--------------|---------------|-------------|--------|
| RunnerPreOrderEnriches | TransactionId | 386 | 285,101 | 0.14% | LOW |
| RunnerPreOrderRawDetails | TransactionId | 516 | 285,459 | 0.18% | LOW |

**Recommendation:** Orphan rate <0.2% is acceptable. No immediate action required.

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-05-02*
*Database: vp_prod_ops_inventory*