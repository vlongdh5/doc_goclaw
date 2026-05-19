# All Tables Summary: vp_prod_ops_accounts_receivable

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Domain** | Accounts Receivable Management (Hotel Financial) |
| **Total Tables** | 5 |
| **Total Relationships** | 25 |
| **Internal FKs Validated** | 3 ✅ |
| **External FKs** | 20 ⚠️ |
| **Data Quality** | EXCELLENT (100% match on internal FKs) |

---

## Tables Summary

### 1. AccountsReceivable (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | AR account master - company/travel agent accounts |
| **Total Records** | 2,750 |
| **Primary Key** | `Id` |
| **Foreign Keys** | 3 FKs (PropertyId, ProfileId, OrganizationId) |
| **Data Quality** | GOOD |
| **Security** | ⚠️ PII (Email, PhoneNumber) |

**Key FK Columns:**
- `Id` → Referenced by ARInvoice.ARId ✅ (100%)
- `Id` → Referenced by ARCreditLimit.ARId ✅ (100%)
- `Id` → Referenced by ProfileLinkAR.ARId ✅ (100%)
- `PropertyId` → Property.id ⚠️ (external - 21 unique)
- `ProfileId` → Profile.id ⚠️ (EMPTY FK)
- `OrganizationId` → Organization.id ⚠️ (external)

**Key Columns:**
- `AccountNumber` - AR account number
- `ARType` - AR type (CO, TA, IN, GO, CC)
- `AccountName` - Account name
- `CreditLimit` - Credit limit amount
- `Flagged` - Flag status
- `AmountAgingLevel1-5` - Aging amounts
- `AgingTotal` - Total aging

---

### 2. ARInvoice (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | AR invoice details - billing and payment tracking |
| **Total Records** | 6,404,501 |
| **Primary Key** | `Id` |
| **Foreign Keys** | 10 FKs (ARId, InvoiceId, PropertyId, FolioId, ReservationId, ProfileId, etc.) |
| **Data Quality** | EXCELLENT |
| **Security** | ⚠️ PII (GuestName, CardNumber) |

**Key FK Columns:**
- `ARId` → AccountsReceivable.Id ✅ (100%)
- `InvoiceId` → Invoice.id ⚠️ (EXTERNAL - 3.39M unique, 0% self-ref match)
- `PropertyId` → Property.id ⚠️ (external - 72 unique)
- `FolioId` → Folio.id ⚠️ (external - 1.99M unique)
- `ReservationId` → Reservation.id ⚠️ (external - 1.73M unique)
- `ProfileId` → Profile.id ⚠️ (external)
- `PaymentMethodId` → PaymentMethod.id ⚠️ (external)
- `CashierId` → Cashier/User.id ⚠️ (external)

---

### 3. ARCreditLimit (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Credit limit configuration for AR accounts |
| **Total Records** | 6,602 |
| **Primary Key** | `Id` |
| **Foreign Keys** | 3 FKs (ARId, PropertyId, OrganizationId) |
| **Data Quality** | EXCELLENT |

**Key FK Columns:**
- `ARId` → AccountsReceivable.Id ✅ (100%)
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)

---

### 4. ProfileLinkAR (Config Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Link between Profiles and AR accounts |
| **Total Records** | 3,267 |
| **Primary Key** | `Id` |
| **Foreign Keys** | 4 FKs (ARId, ProfileId, PropertyId, OrganizationId) |
| **Data Quality** | EXCELLENT |

**Key FK Columns:**
- `ARId` → AccountsReceivable.Id ✅ (100%)
- `ProfileId` → Profile.id ⚠️ (external - 3267 unique)
- `PropertyId` → Property.id ⚠️ (external)
- `OrganizationId` → Organization.id ⚠️ (external)

---

### 5. CurrencyRate (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Currency exchange rate configuration |
| **Total Records** | 10,000+ |
| **Primary Key** | `id` |
| **Foreign Keys** | 3 FKs (propertyId, organizationId, currencyId) |
| **Data Quality** | GOOD |

**Key FK Columns:**
- `propertyId` → Property.id ⚠️ (external)
- `organizationId` → Organization.id ⚠️ (external)
- `currencyId` → Currency.id ⚠️ (external)

---

## Validation Results Summary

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
| **External Organization FKs** | 5 | ⚠️ NOT VALIDATED |

---

## Key Findings

1. **Excellent Internal FK Quality**: All 3 ARId relationships show 100% match
2. **Perfect AR Link**: ARInvoice, ARCreditLimit, ProfileLinkAR all link perfectly to AccountsReceivable
3. **Large Invoice Dataset**: ARInvoice has 6.4M records - largest table
4. **InvoiceId External**: InvoiceId does NOT self-reference - links to external Invoice table
5. **Empty Profile FK**: AccountsReceivable.ProfileId has no data (0% filled)
6. **High Folio/Reservation Links**: 3.4M ARInvoices have FolioId and ReservationId
7. **Multi-Property Support**: 72 properties in ARInvoice, 21 in AccountsReceivable

---

## Critical Issue: InvoiceId External Reference

**Problem:** ARInvoice.InvoiceId has 3,391,110 unique values but 0% match with ARInvoice.Id (self-reference test).

**Impact:** InvoiceId references an external Invoice table, not ARInvoice itself.

**Evidence:**
- Self-reference JOIN: 0 matched out of 3,391,110 InvoiceIds
- InvoiceId format: UUID values
- ARInvoice.Id format: UUID values (different values)

**Conclusion:** InvoiceId is an external FK to vp_prod_ops_front_office.EInvoiceSummary or similar Invoice table.

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-05-02*
*Database: vp_prod_ops_accounts_receivable*