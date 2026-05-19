# Column Pattern Analysis: vp_prod_ops_accounts_receivable

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `ARId` | 3 | 4 tables | 3 internal relationships |
| `ProfileId` | 2 | 2 tables | 2 external relationships |
| `PropertyId` | 5 | 5 tables | 5 external relationships |
| `OrganizationId` | 5 | 5 tables | 5 external relationships |
| `FolioId` | 1 | 1 table | 1 external relationship |
| `ReservationId` | 1 | 1 table | 1 external relationship |
| `InvoiceId` | 1 | 1 table | 1 external relationship |
| `CurrencyId` | 1 | 1 table | 1 external relationship |

---

## Detailed Pattern Analysis

### Pattern: ARId (AR Account Reference)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ARId | ARInvoice | AccountsReceivable | Id | ✅ VALID (100%) |
| ARId | ARCreditLimit | AccountsReceivable | Id | ✅ VALID (100%) |
| ARId | ProfileLinkAR | AccountsReceivable | Id | ✅ VALID (100%) |

**SQL Validation (ARInvoice):**
```sql
SELECT 
    count(DISTINCT i.ARId) as i_ar_ids,
    count(DISTINCT ar.Id) as ar_ids,
    count(DISTINCT CASE WHEN ar.Id IS NOT NULL THEN i.ARId END) as matched
FROM vp_prod_ops_accounts_receivable.ARInvoice i
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON i.ARId = ar.Id
WHERE i.ARId != ''
```

**Result:** 1113 / 1113 = 100% match ✅

**SQL Validation (ARCreditLimit):**
```sql
SELECT 
    count(DISTINCT cl.ARId) as cl_ar_ids,
    count(DISTINCT ar.Id) as ar_ids,
    count(DISTINCT CASE WHEN ar.Id IS NOT NULL THEN cl.ARId END) as matched
FROM vp_prod_ops_accounts_receivable.ARCreditLimit cl
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON cl.ARId = ar.Id
WHERE cl.ARId != ''
```

**Result:** 1839 / 1839 = 100% match ✅

**SQL Validation (ProfileLinkAR):**
```sql
SELECT 
    count(DISTINCT pl.ARId) as pl_ar_ids,
    count(DISTINCT ar.Id) as ar_ids,
    count(DISTINCT CASE WHEN ar.Id IS NOT NULL THEN pl.ARId END) as matched
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pl
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON pl.ARId = ar.Id
WHERE pl.ARId != ''
```

**Result:** 1531 / 1531 = 100% match ✅

---

### Pattern: ProfileId (Profile Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ProfileId | ProfileLinkAR | Profile | Id | ⚠️ EXTERNAL (3267 unique) |
| ProfileId | AccountsReceivable | Profile | Id | ⚠️ EMPTY FK |

**SQL Validation (ProfileLinkAR):**
```sql
SELECT 
    count(DISTINCT pl.ProfileId) as pl_profile_ids,
    count(*) as total
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pl
WHERE pl.ProfileId != ''
```

**Result:** 3267 unique ProfileIds in 3267 records ⚠️

**SQL Validation (AccountsReceivable):**
```sql
SELECT 
    count(DISTINCT ar.ProfileId) as ar_profile_ids,
    count(*) as total
FROM vp_prod_ops_accounts_receivable.AccountsReceivable ar
WHERE ar.ProfileId != ''
```

**Result:** 0 unique ProfileIds - EMPTY FK ⚠️

---

### Pattern: PropertyId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| PropertyId | ARInvoice | Property | Id | ⚠️ EXTERNAL (72 unique) |
| PropertyId | AccountsReceivable | Property | Id | ⚠️ EXTERNAL (21 unique) |
| PropertyId | ARCreditLimit | Property | Id | ⚠️ EXTERNAL |
| PropertyId | ProfileLinkAR | Property | Id | ⚠️ EXTERNAL |
| PropertyId | CurrencyRate | Property | Id | ⚠️ EXTERNAL |

**SQL Validation (ARInvoice):**
```sql
SELECT 
    count(DISTINCT i.PropertyId) as i_prop_ids,
    count(*) as total
FROM vp_prod_ops_accounts_receivable.ARInvoice i
WHERE i.PropertyId != ''
```

**Result:** 72 unique PropertyIds in 6,404,498 records ⚠️

---

### Pattern: FolioId (Folio Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| FolioId | ARInvoice | Folio | Id | ⚠️ EXTERNAL (1,991,344 unique) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT i.FolioId) as i_folio_ids,
    count(*) as with_folio
FROM vp_prod_ops_accounts_receivable.ARInvoice i
WHERE i.FolioId != ''
```

**Result:** 1,991,344 unique FolioIds in 3,440,447 records ⚠️

---

### Pattern: ReservationId (Reservation Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ReservationId | ARInvoice | Reservation | Id | ⚠️ EXTERNAL (1,728,596 unique) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT i.ReservationId) as i_res_ids,
    count(*) as with_res
FROM vp_prod_ops_accounts_receivable.ARInvoice i
WHERE i.ReservationId != ''
```

**Result:** 1,728,596 unique ReservationIds in 3,440,447 records ⚠️

---

### Pattern: InvoiceId (Invoice Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| InvoiceId | ARInvoice | Invoice (external) | Id | ⚠️ EXTERNAL (3,391,110 unique) |

**SQL Validation (Self-Ref Test):**
```sql
SELECT 
    count(DISTINCT i.InvoiceId) as i_invoice_ids,
    count(DISTINCT i2.Id) as i2_ids,
    count(DISTINCT CASE WHEN i2.Id IS NOT NULL THEN i.InvoiceId END) as matched
FROM vp_prod_ops_accounts_receivable.ARInvoice i
LEFT JOIN vp_prod_ops_accounts_receivable.ARInvoice i2 ON i.InvoiceId = i2.Id
WHERE i.InvoiceId != ''
```

**Result:** 0 / 3,391,110 = 0% match ❌

**Conclusion:** InvoiceId does NOT reference ARInvoice.Id (self-reference). It references an external Invoice table.

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Total Records | Sample Rows | NULL Rate | Unique FK Values | Match Rate |
|-------|---------------|-------------|-----------|------------------|------------|
| AccountsReceivable | 2,750 | 2,746 | ~20% | 1113 (ARId referenced) | 100% |
| ARInvoice | 6,404,501 | 14,475 | ~10% | 1113 (ARId) | 100% |
| ARCreditLimit | 6,602 | 6,603 | ~5% | 1839 (ARId) | 100% |
| ProfileLinkAR | 3,267 | 3,259 | ~5% | 1531 (ARId) | 100% |
| CurrencyRate | 10,000+ | 10,001 | ~5% | External | External |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (ARId-based)** | 3 | ✅ 3 VALIDATED (100%) |
| **Empty FK Columns** | 1 | ⚠️ AccountsReceivable.ProfileId |
| **External Property FKs** | 5 | ⚠️ NOT VALIDATED |
| **External Profile FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Folio FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Reservation FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Invoice FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Currency FKs** | 1 | ⚠️ NOT VALIDATED |

**Total relationships detected: 14**
**Validated: 3 (100% match rate)**
**Issues: 1 empty FK, InvoiceId external reference**

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_ops_accounts_receivable*
*Last updated: 2026-05-02*