# Column Pattern Analysis: vp_prod_ops_inventory

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `ItemId` | 5 | 5 tables | 5 relationships (all validated) |
| `WarehouseId` | 5 | 5 tables | 5 relationships (all validated) |
| `TransactionId` | 4 | 4 tables | 4 relationships (99.86% validated) |
| `CategoryId` | 2 | 2 tables | 1 relationship (validated) |
| `UomId` | 2 | 2 tables | 2 relationships (validated) |
| `OrganizationId` | 7 | 7 tables | 7 external relationships |
| `PropertyId` | 7 | 7 tables | 7 external relationships |
| `ParentId` | 1 | 1 table | 1 self-referential (validated) |
| `ReservationId` | 2 | 2 tables | 2 external relationships |

---

## Detailed Pattern Analysis

### Pattern: ItemId (Item Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ItemId | ItemStocks | Items | Id | ✅ VALID (357/357 = 100%) |
| ItemId | ItemCategories | Items | Id | ✅ VALID (124/124 = 100%) |
| ItemId | TransactionDetails | Items | Id | ✅ VALID (357/357 = 100%) |
| ItemId | RunnerPreOrderRawDetails | Items | Id | ✅ VALID (166/166 = 100%) |

**SQL Validation:**
```sql
-- ItemStocks -> Items
SELECT count(DISTINCT s.ItemId) as source_ids,
       count(DISTINCT i.Id) as target_ids,
       count(DISTINCT CASE WHEN i.Id IS NOT NULL THEN s.ItemId END) as matched
FROM vp_prod_ops_inventory.ItemStocks s
LEFT JOIN vp_prod_ops_inventory.Items i ON s.ItemId = i.Id
```

**Result:** 357/357 = 100% ✅

---

### Pattern: WarehouseId (Warehouse Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| WarehouseId | ItemStocks | Warehouses | Id | ✅ VALID (81/81 = 100%) |
| WarehouseId | Transactions (From) | Warehouses | Id | ✅ VALID (75/75 = 100%) |
| WarehouseId | Transactions (To) | Warehouses | Id | ✅ VALID (81/81 = 100%) |
| WarehouseId | Items | Warehouses | Id | ✅ VALID (83/83 = 100%) |

**SQL Validation:**
```sql
-- ItemStocks -> Warehouses
SELECT count(DISTINCT s.WarehouseId) as source_ids,
       count(DISTINCT w.Id) as target_ids,
       count(DISTINCT CASE WHEN w.Id IS NOT NULL THEN s.WarehouseId END) as matched
FROM vp_prod_ops_inventory.ItemStocks s
LEFT JOIN vp_prod_ops_inventory.Warehouses w ON s.WarehouseId = w.Id
```

**Result:** 81/81 = 100% ✅

---

### Pattern: TransactionId (Transaction Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| TransactionId | TransactionDetails | Transactions | Id | ✅ VALID (596/596 = 100%) |
| TransactionId | RunnerPreOrderEnriches | Transactions | Id | ⚠️ 99.86% (386 orphan records) |
| TransactionId | RunnerPreOrderRawDetails | Transactions | Id | ⚠️ 99.86% (516 orphan records) |

**SQL Validation:**
```sql
-- RunnerPreOrderEnriches -> Transactions
SELECT count(DISTINCT rpe.TransactionId) as source_ids,
       count(DISTINCT t.Id) as target_ids,
       count(DISTINCT CASE WHEN t.Id IS NOT NULL THEN rpe.TransactionId END) as matched
FROM vp_prod_ops_inventory.RunnerPreOrderEnriches rpe
LEFT JOIN vp_prod_ops_inventory.Transactions t ON rpe.TransactionId = t.Id
```

**Result:** 284,715/285,101 = 99.86% ⚠️

**Orphan Check:**
```sql
SELECT count(*) as orphan_count
FROM vp_prod_ops_inventory.RunnerPreOrderEnriches rpe
WHERE rpe.TransactionId NOT IN (SELECT Id FROM vp_prod_ops_inventory.Transactions)
```

**Result:** 386 orphan records ⚠️

---

### Pattern: CategoryId (Category Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| CategoryId | ItemCategories | Categories | Id | ✅ VALID (35/35 = 100%) |

**SQL Validation:**
```sql
SELECT count(DISTINCT ic.CategoryId) as source_ids,
       count(DISTINCT c.Id) as target_ids,
       count(DISTINCT CASE WHEN c.Id IS NOT NULL THEN ic.CategoryId END) as matched
FROM vp_prod_ops_inventory.ItemCategories ic
LEFT JOIN vp_prod_ops_inventory.Categories c ON ic.CategoryId = c.Id
```

**Result:** 35/35 = 100% ✅

---

### Pattern: UomId (UOM Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| UomId | TransactionDetails | Uoms | Id | ✅ VALID (74/74 = 100%) |
| UomId | RunnerPreOrderRawDetails | Uoms | Id | ✅ VALID (12/12 = 100%) |

**Note:** UomId is nullable - only non-null values validated.

**SQL Validation:**
```sql
SELECT count(DISTINCT td.UomId) as source_ids,
       count(DISTINCT u.Id) as target_ids,
       count(DISTINCT CASE WHEN u.Id IS NOT NULL THEN td.UomId END) as matched
FROM vp_prod_ops_inventory.TransactionDetails td
LEFT JOIN vp_prod_ops_inventory.Uoms u ON td.UomId = u.Id
WHERE td.UomId IS NOT NULL AND td.UomId != ''
```

**Result:** 74/74 = 100% ✅

---

### Pattern: ParentId (Self-Referential - Categories)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ParentId | Categories | Categories | Id | ✅ VALID (2/2 = 100%) |

**Note:** Self-referential relationship for category hierarchy. 96.6% NULL (root categories).

**SQL Validation:**
```sql
SELECT count(DISTINCT c.ParentId) as source_ids,
       count(DISTINCT p.Id) as target_ids,
       count(DISTINCT CASE WHEN p.Id IS NOT NULL THEN c.ParentId END) as matched
FROM vp_prod_ops_inventory.Categories c
LEFT JOIN vp_prod_ops_inventory.Categories p ON c.ParentId = p.Id
WHERE c.ParentId IS NOT NULL AND c.ParentId != ''
```

**Result:** 2/2 = 100% ✅

---

### Pattern: OrganizationId (Organization Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| OrganizationId | Items | Organization | id | ⚠️ EXTERNAL |
| OrganizationId | Categories | Organization | id | ⚠️ EXTERNAL |
| OrganizationId | Uoms | Organization | id | ⚠️ EXTERNAL |
| OrganizationId | Warehouses | Organization | id | ⚠️ EXTERNAL |
| OrganizationId | UsersSync | Organization | id | ⚠️ EXTERNAL |
| OrganizationId | Transactions | Organization | id | ⚠️ EXTERNAL |
| ToOrganizationId | Transactions | Organization | id | ⚠️ EXTERNAL |

---

### Pattern: PropertyId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| PropertyId | Items | Property | id | ⚠️ EXTERNAL |
| PropertyId | Categories | Property | id | ⚠️ EXTERNAL |
| PropertyId | Uoms | Property | id | ⚠️ EXTERNAL |
| PropertyId | Warehouses | Property | id | ⚠️ EXTERNAL |
| PropertyId | Transactions | Property | id | ⚠️ EXTERNAL |
| ToPropertyId | Transactions | Property | id | ⚠️ EXTERNAL |

---

### Pattern: ReservationId (Reservation Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ReservationId | RunnerPreOrderEnriches | Reservation | id | ⚠️ EXTERNAL (268,249 unique) |
| RefReservationId | Transactions | Reservation | id | ⚠️ EXTERNAL (234,021 unique) |

---

### Pattern: UserId (User Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| CreatedBy | Transactions | User | id | ⚠️ EXTERNAL (1,017 unique) |
| ModifiedBy | Transactions | User | id | ⚠️ EXTERNAL |
| CancelledBy | Transactions | User | id | ⚠️ EXTERNAL |
| OrderUserId | Transactions | User | id | ⚠️ EXTERNAL |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Validated)** | 12 | ✅ 100% match |
| **Internal FKs (Partial)** | 2 | ⚠️ 99.86% match (386+516 orphan) |
| **Self-Referential FKs** | 1 | ✅ 100% match |
| **External Property FKs** | 7 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 7 | ⚠️ NOT VALIDATED |
| **External Reservation FKs** | 2 | ⚠️ NOT VALIDATED |
| **External User FKs** | 4 | ⚠️ NOT VALIDATED |

**Total relationships detected: 35**
**Internal validated: 14 (12 perfect, 2 minor issues)**
**External: 21**

---

## Orphan Records Analysis

| Table | FK Column | Orphan Count | Total Records | Orphan Rate |
|-------|-----------|--------------|---------------|-------------|
| RunnerPreOrderEnriches | TransactionId | 386 | 285,101 | 0.14% |
| RunnerPreOrderRawDetails | TransactionId | 516 | 285,459 | 0.18% |

**Impact:** Low orphan rate (<0.2%) - acceptable data quality

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Total Records | Sample Rows | NULL Rate | Unique FK Values |
|-------|---------------|-------------|-----------|------------------|
| Items | 474 | 474 | ~1.5% | 474 (Id) |
| ItemStocks | 357 | 357 | 0% | 357 (ItemId), 81 (WarehouseId) |
| Transactions | 285,454 | 10,000 | ~0.2% | 75 (FromWarehouseId), 81 (ToWarehouseId) |
| TransactionDetails | 1,212 | 1,210 | ~11% | 596 (TransactionId), 357 (ItemId) |
| Categories | 59 | 59 | ~96.6% (ParentId) | 59 (Id) |
| ItemCategories | 126 | 126 | 0% | 124 (ItemId), 35 (CategoryId) |
| Uoms | 83 | 83 | ~54% | 83 (Id) |
| Warehouses | 133 | 133 | ~97% | 133 (Id) |
| UsersSync | 8,187 | 8,163 | ~8.6% | 8,187 (Id) |
| RunnerPreOrderEnriches | 285,101 | 10,000 | ~82% | 285,101 (TransactionId) |
| RunnerPreOrderRawDetails | 616,927 | 10,000 | ~99.8% | 285,459 (TransactionId) |

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_ops_inventory*
*Last updated: 2026-05-02*