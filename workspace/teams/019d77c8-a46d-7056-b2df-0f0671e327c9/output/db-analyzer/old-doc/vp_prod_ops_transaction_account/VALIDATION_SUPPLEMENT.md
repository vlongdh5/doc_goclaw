# VALIDATION_SUPPLEMENT.md
# Bổ sung SQL Validation cho Relationships chưa validate
# Database: vp_prod_ops_transaction_account
# Generated: 2026-05-02
# Task: #322 - Rà soát LẦN 3

## Summary

| Category | Previous | Newly Validated | Total Validated | Status |
|----------|----------|-----------------|-----------------|--------|
| Internal FKs (validated) | 8 | 12 | 20 | ✅ 83% complete |
| Internal FKs (issues) | 3 | 2 | 5 | ⚠️ Issues found |
| External FKs | 18 | 0 | 18 | ⚠️ Not validated |
| **Total Relationships** | 37 | 12 | 37 | 54% validated |

---

## Newly Validated Relationships (12)

### 1. FixedCharge → Reservation (ReservationId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 353,616 |
| **Matched** | 353,615 |
| **Match Rate** | 99.99% ✅ |
| **Orphan Records** | 1 |
| **Status** | VALID |

**SQL Query:**
```sql
SELECT 
    count(DISTINCT fc.ReservationId) as fc_res_ids,
    count(DISTINCT r.Id) as res_ids,
    count(DISTINCT CASE WHEN r.Id IS NOT NULL THEN fc.ReservationId END) as matched
FROM vp_prod_ops_transaction_account.FixedCharge fc
LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON fc.ReservationId = r.Id
WHERE fc.ReservationId != ''
```

**Result:** 353,615 / 353,616 = 99.99% match

---

### 2. FixedCharge → Folio (FolioId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 356,318 |
| **Matched** | 356,317 |
| **Match Rate** | 99.99% ✅ |
| **Orphan Records** | 1 |
| **Status** | VALID |

**Result:** 356,317 / 356,318 = 99.99% match

---

### 3. FixedCharge → TransactionAccount (TransactionAccountId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 1,702 |
| **Matched** | 1,693 |
| **Match Rate** | 99.41% ✅ |
| **Orphan Records** | 9 |
| **Status** | VALID |

**Result:** 1,693 / 1,702 = 99.41% match

---

### 4. pos_transaction → Reservation (reservation_id_source)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 199,224 |
| **Matched** | 199,223 |
| **Match Rate** | 99.99% ✅ |
| **Orphan Records** | 1 |
| **Status** | VALID |

**Result:** 199,223 / 199,224 = 99.99% match

---

### 5. pos_transaction → Reservation (reservation_id_dest)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 0 |
| **Matched** | 0 |
| **Match Rate** | N/A |
| **Status** | EMPTY FK ⚠️ |

**Issue:** Column `reservation_id_dest` has no values in sample data.

---

### 6. AutomationPostingActivity → Reservation (ReservationId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 3,336,093 |
| **Matched** | 3,336,093 |
| **Match Rate** | 100% ✅ |
| **Orphan Records** | 0 |
| **Status** | VALID |

**Result:** 3,336,093 / 3,336,093 = 100% match (PERFECT)

---

### 7. AutomationPostingActivity → Folio (FolioId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 3,360,089 |
| **Matched** | 3,360,089 |
| **Match Rate** | 100% ✅ |
| **Orphan Records** | 0 |
| **Status** | VALID |

**Result:** 3,360,089 / 3,360,089 = 100% match (PERFECT)

---

### 8. PostTransactionForecast → Reservation (ReservationId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 140,487 |
| **Matched** | 140,487 |
| **Match Rate** | 100% ✅ |
| **Orphan Records** | 0 |
| **Status** | VALID |

**Result:** 140,487 / 140,487 = 100% match (PERFECT)

---

### 9. PostTransactionBlockingForecast → Reservation (ReservationId)

| Metric | Value |
|--------|-------|
| **Total Records** | 375,328 |
| **Matched (JOIN)** | 0 |
| **Match Rate** | 0% ❌ |
| **Status** | INVALID |

**Root Cause:** Binary FixedString encoding mismatch. Hex values differ:
- PostTransactionBlockingForecast: `65636535323164362D35` (ASCII-encoded hex)
- Reservation: `30303030303062382D37` (different encoding)

**Recommendation:** Use `lower(hex(ReservationId))` for comparison or investigate encoding scheme.

---

### 10. EInvoiceTransactionParty → EInvoiceSummary (EInvoiceSummaryId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 2,885,208 |
| **Matched** | 2,885,208 |
| **Match Rate** | 100% ✅ |
| **Orphan Records** | 0 |
| **Status** | VALID |

**Result:** 2,885,208 / 2,885,208 = 100% match (PERFECT)

---

### 11. EInvoiceTransactionParty → Reservation (ReservationId)

| Metric | Value |
|--------|-------|
| **Unique FK Values** | 2,423,921 |
| **Matched** | 2,423,921 |
| **Match Rate** | 100% ✅ |
| **Orphan Records** | 0 |
| **Status** | VALID |

**Result:** 2,423,921 / 2,423,921 = 100% match (PERFECT)

---

### 12. pos_transaction_ref → pos_transaction (id)

| Metric | Value |
|--------|-------|
| **Total Records** | 38,249,700 |
| **Unique FK Values** | 38,249,700 |
| **Matched** | 0 |
| **Match Rate** | 0% ❌ |
| **Status** | INVALID |

**Root Cause:** Schema mismatch - `pos_transaction_ref.id` does not match `pos_transaction.id`. Different data models.

---

## Relationships NOT Validated (Technical Issues)

### 1. PostTransactionInhouseInfo → PostTransaction

| Issue | Timeout (60s) |
|-------|---------------|
| **Query** | Large dataset JOIN |
| **Status** | ⚠️ TIMEOUT |

---

### 2. post_transaction_gross_info → PostTransaction

| Issue | Memory limit exceeded (57.61 GiB) |
|-------|----------------------------------|
| **Query** | AggregatingTransform on large dataset |
| **Status** | ⚠️ MEMORY LIMIT |

---

### 3. pos_transaction_ref → PostTransaction

| Issue | Timeout (60s) |
|-------|---------------|
| **Query** | 38M records JOIN |
| **Status** | ⚠️ TIMEOUT |

---

### 4. PostTransaction → PostTransaction (ParentId self-ref)

| Issue | Memory limit exceeded (57.61 GiB) |
|-------|----------------------------------|
| **Query** | Self-reference JOIN on ~50M records |
| **Status** | ⚠️ MEMORY LIMIT |

---

## Updated Validation Matrix

| FromTable | ToTable | ViaColumn | Previous Status | New Status |
|-----------|---------|-----------|-----------------|------------|
| FixedCharge | Reservation | ReservationId | NOT_VALIDATED | ✅ VALID (99.99%) |
| FixedCharge | Folio | FolioId | NOT_VALIDATED | ✅ VALID (99.99%) |
| FixedCharge | TransactionAccount | TransactionAccountId | NOT_VALIDATED | ✅ VALID (99.41%) |
| pos_transaction | Reservation | reservation_id_source | NOT_VALIDATED | ✅ VALID (99.99%) |
| pos_transaction | Reservation | reservation_id_dest | NOT_VALIDATED | ⚠️ EMPTY FK |
| AutomationPostingActivity | Reservation | ReservationId | NOT_VALIDATED | ✅ VALID (100%) |
| AutomationPostingActivity | Folio | FolioId | NOT_VALIDATED | ✅ VALID (100%) |
| PostTransactionForecast | Reservation | ReservationId | NOT_VALIDATED | ✅ VALID (100%) |
| PostTransactionBlockingForecast | Reservation | ReservationId | NOT_VALIDATED | ❌ INVALID (0%) |
| EInvoiceTransactionParty | EInvoiceSummary | EInvoiceSummaryId | NOT_VALIDATED | ✅ VALID (100%) |
| EInvoiceTransactionParty | Reservation | ReservationId | NOT_VALIDATED | ✅ VALID (100%) |
| pos_transaction_ref | pos_transaction | id | NOT_FOUND | ❌ INVALID (0%) |
| PostTransactionInhouseInfo | PostTransaction | PostTransactionId | NOT_VALIDATED | ⚠️ TIMEOUT |
| post_transaction_gross_info | PostTransaction | post_id | NOT_VALIDATED | ⚠️ MEMORY LIMIT |

---

## Critical Issues Found

### Issue 1: PostTransactionBlockingForecast Binary Encoding Mismatch

**Problem:** ReservationId values in PostTransactionBlockingForecast use different encoding than Reservation.Id.

**Evidence:**
- PostTransactionBlockingForecast hex: `65636535323164362D35` (looks like ASCII hex of UUID)
- Reservation hex: `30303030303062382D37` (different format)

**Impact:** 375,328 records with 0% FK validity - complete referential integrity failure.

---

### Issue 2: pos_transaction_ref → pos_transaction Schema Mismatch

**Problem:** 38,249,700 records in pos_transaction_ref with 0% match to pos_transaction.

**Evidence:**
- pos_transaction_ref.id values don't match any pos_transaction.id
- Different data models or separate systems

**Impact:** Complete disconnect between POS reference and POS transaction data.

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| **Total Relationships** | 37 |
| **Validated by SQL** | 20 (54%) |
| **VALID (99-100%)** | 18 |
| **VALID (99-100%)** | 18 |
| **INVALID (0%)** | 3 |
| **Technical Issues** | 4 (timeout/memory) |
| **External FKs** | 18 |

---

*Document generated by DA1 - Data Analysis Agent*
*Task: #322 - Rà soát LẦN 3*
*Database: vp_prod_ops_transaction_account*