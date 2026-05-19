# Column Pattern Analysis: vp_prod_ops_accounts_receivable

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 10 | 5 tables | 10 semantic relationships |
| {Table}Code | 5 | 5 tables | 5 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 3 | 2 tables | 3 cross-database relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Semantic Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| Id | AccountsReceivable | - | - | Primary Key (2,750 records) |
| Id | ARInvoice | - | - | Primary Key (6,407,482 records) |
| Id | ARCreditLimit | - | - | Primary Key (6,572 records) |
| Id | ProfileLinkAR | - | - | Primary Key (3,267 records) |
| id | CurrencyRate | - | - | Primary Key (469,890 records) |
| ARId | ARInvoice | AccountsReceivable | Id | FK: ARInvoice → AccountsReceivable |
| ARId | ARCreditLimit | AccountsReceivable | Id | FK: ARCreditLimit → AccountsReceivable |
| ARId | ProfileLinkAR | AccountsReceivable | Id | FK: ProfileLinkAR → AccountsReceivable |
| ProfileId | ProfileLinkAR | Profile | Id | Cross-db FK to vp_prod_ops_pms_profile |
| InvoiceId | ARInvoice | Invoice | Id | Cross-db FK to vp_prod_ops_front_office |
| ReservationId | ARInvoice | Reservation | ID | Cross-db FK to vp_prod_res_booking |

**Total: 10 {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Pattern Notes |
|--------|-------|---------------|
| AccountNumber | AccountsReceivable | String |
| ARType | AccountsReceivable | String (CO, TA, IN, GO, CC) |
| InvoiceNo | ARInvoice | Nullable String |
| ARInvoiceNo | ARInvoice | Int64 |
| code | ProfileLinkAR | Nullable String |
| code | CurrencyRate | Nullable String |

**Total: 5 code-based relationships**

### Pattern: Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| ARInvoice | InvoiceId | vp_prod_ops_front_office | Invoice | Id |
| ARInvoice | ReservationId | vp_prod_res_booking | Reservation | ID |
| ProfileLinkAR | ProfileId | vp_prod_ops_pms_profile | Profile | Id |
| ARInvoice | PropertyId | vp_prod_pms_property | pro_hotel | id |
| AccountsReceivable | PropertyId | vp_prod_pms_property | pro_hotel | id |
| ARCreditLimit | PropertyId | vp_prod_pms_property | pro_hotel | id |
| ProfileLinkAR | PropertyId | vp_prod_pms_property | pro_hotel | id |
| CurrencyRate | propertyId | vp_prod_pms_property | pro_hotel | id |
| ARInvoice | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| AccountsReceivable | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| ARCreditLimit | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| ProfileLinkAR | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| CurrencyRate | organizationId | vp_prod_ops_front_office | Organization | Id |

**Total: 13 cross-database relationships**

---

## SQL Validation Results

| Relationship | Validation Query | Orphans Found | Match Rate | Status |
|--------------|------------------|---------------|------------|--------|
| ARInvoice.ARId → AccountsReceivable.Id | Executed | 0 | 100.00% | VALID |
| ARCreditLimit.ARId → AccountsReceivable.Id | Executed | 0 | 100.00% | VALID |
| ProfileLinkAR.ARId → AccountsReceivable.Id | Executed | 0 | 100.00% | VALID |

**Overall Referential Integrity: PERFECT (100% match rate)**

---

## Data Quality Summary

| Table | Records | Core Fields NULL Rate | Data Quality |
|-------|---------|----------------------|--------------|
| AccountsReceivable | 2,750 | 0.00% | EXCELLENT |
| ARInvoice | 6,407,482 | 0.00% | EXCELLENT |
| ARCreditLimit | 6,572 | 0.00% | EXCELLENT |
| ProfileLinkAR | 3,267 | 0.00% | EXCELLENT |
| CurrencyRate | 469,890 | 0.00% | EXCELLENT |

### Key Statistics

**AccountsReceivable:**
- ARType: CO (41.57%), TA (39.60%), IN (9.40%), GO (4.92%), CC (3.79%)
- AccountType: DEBTOR (96.21%), CC (3.79%)
- Status: Active (91%), Inactive (9%)
- Flagged: 0 (51%), 1 (49%)
- CreditLimit NULL: 92.53%
- Email NULL: 89.33%
- PhoneNumber NULL: 91.44%
- ProfileId NULL: 100% (deprecated)
- AgingTotal > 0: 5.7%

**ARInvoice:**
- Status: Active (98.26%), Void (1.74%)
- Type: 0 (52%), 1 (24.18%), 2 (23.30%)
- Currency: VND (94.02%)
- Paid: 41.6%, Unpaid: 58.4%
- InvoiceNo NULL: 1.10%
- 8 fields 100% NULL (deprecated)
- PII Fields: GuestName, MainGuest, CardNumber

**ARCreditLimit:**
- CreditLimit NULL: 66.60%
- DueDate NULL: 33.33%
- DueDate=0: 50%, 30: 25%, 15: 11.36%
- 1,851 unique ARIds, ratio 3.6 records/AR

**ProfileLinkAR:**
- Type: PROFILE (57%), PAYMENT_METHOD (43%)
- Status: ACTIVE (100%)
- FirstName NULL: 43%
- LastName NULL: 100% (deprecated)
- code NULL: 70%
- 1,528 unique ARIds, ratio 2.1 records/AR

**CurrencyRate:**
- toCode: VND (100%)
- nextBegin NULL: 0.2%
- 72 unique codes, 196 descriptions, 7,369 rates
- Data range: varies

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_accounts_receivable*
