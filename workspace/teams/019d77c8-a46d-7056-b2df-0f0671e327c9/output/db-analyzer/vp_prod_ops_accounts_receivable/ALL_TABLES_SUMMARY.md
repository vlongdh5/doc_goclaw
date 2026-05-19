# ALL TABLES SUMMARY - vp_prod_ops_accounts_receivable

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_ops_accounts_receivable |
| **Total Tables** | 5 |
| **Core Tables** | 2 (AccountsReceivable, ARInvoice) |
| **Config Tables** | 2 (ARCreditLimit, ProfileLinkAR) |
| **Secondary Tables** | 1 (CurrencyRate) |
| **Total Records** | 6,888,961 |

---

## Core Table: AccountsReceivable

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 2,750 |
| **Columns** | 32 |
| **Primary Key** | Id (String) |
| **Purpose** | AR accounts (customers, travel agents, companies) |
| **Status** | Core table |

### Key Columns

#### Identification
- Id, AccountNumber, ARType: CO(41.57%), TA(39.60%), IN(9.40%), GO(4.92%), CC(3.79%)

#### Account Information
- AccountType: DEBTOR(96.21%), CC(3.79%)
- AccountName, CreditLimit (NULL 92.53%), Flagged (0: 51%, 1: 49%), FlaggedNote
- PrimaryAccount, Status: Active(91%), Inactive(9%)

#### Contact Information (PII)
- Email (NULL 89.33%), PhoneNumber (NULL 91.44%)
- ARAddress, City, PostalCode, Country, TaxIdNumber

#### Aging Information
- AmountAgingLevel1-5, AgingTotal (NULL 94.3%)
- AgingDateUpdated, LastReminderSend, LastReminderText

#### Organization
- PropertyId, OrganizationId, ProfileId (100% NULL - deprecated)

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: Id, AccountNumber, ARType, Status) | 0.00% |
| CreditLimit NULL | 92.53% |
| Email NULL | 89.33% |
| PhoneNumber NULL | 91.44% |
| AgingTotal > 0 | 5.7% |

---

## Core Table: ARInvoice

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 6,407,482 |
| **Columns** | 55 |
| **Primary Key** | Id (String) |
| **Purpose** | AR invoices with payment tracking |
| **Status** | Core table |

### Key Columns

#### Identification
- Id, InvoiceId (FK), ARId (FK), InvoiceNo (NULL 1.10%), ARInvoiceNo

#### Financial
- Amount, AmountBalance, Commission, Currency: VND(94.02%)

#### Payment
- PaidOffDate (41.6% paid), PaymentNote, PaymentMethodId
- RefPaidOffId, RefPaidOffForInvoiceId, DateBalance

#### Invoice Details
- InvoiceDate, FolioId, FolioNo, BatchId, BatchNo, BatchReferenceNote
- InvoiceNote, Type: 0(52%), 1(24.18%), 2(23.30%), Status: Active(98.26%), Void(1.74%)

#### Guest Information (PII)
- ProfileId, GuestName, MainGuest, CardNumber, CardExpiryDate

#### Reservation
- ReservationId, ConfirmationNo, RoomId, RoomNo

#### Organization
- PropertyId, OrganizationId

#### Audit
- CreatedDate, UpdatedDate, CreatedBy, UpdatedBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: Id, ARId, Amount, Status) | 0.00% |
| InvoiceNo NULL | 1.10% |
| Paid invoices | 41.6% |
| Unpaid invoices | 58.4% |
| 8 fields 100% NULL (deprecated) |

---

## Config Table: ARCreditLimit

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 6,572 |
| **Columns** | 7 |
| **Primary Key** | Id (String) |
| **Purpose** | Credit limits for AR accounts |
| **Status** | Config table |

### Key Columns
- Id, ARId (FK), CreditLimit (NULL 66.60%), DueDate (NULL 33.33%)
- PropertyId, OrganizationId, DateUpdated

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: Id, ARId, PropertyId, OrganizationId) | 0.00% |
| CreditLimit NULL | 66.60% |
| DueDate NULL | 33.33% |
| DueDate=0 | 50%, 30: 25%, 15: 11.36% |
| 1,851 unique ARIds, ratio 3.6 records/AR |

---

## Config Table: ProfileLinkAR

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 3,267 |
| **Columns** | 13 |
| **Primary Key** | Id (String) |
| **Purpose** | Links between Profiles and AR accounts |
| **Status** | Config table |

### Key Columns
- Id, ProfileId (FK), ARId (FK)
- FirstName (PII - NULL 43%), LastName (PII - NULL 100%), Name (PII)
- Type: PROFILE(57%), PAYMENT_METHOD(43%)
- code (NULL 70%), PropertyId, OrganizationId, Status: ACTIVE(100%)
- DateCreated, DateModified

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: Id, ProfileId, ARId, Name, Type, Status) | 0.00% |
| FirstName NULL | 43% |
| LastName NULL | 100% (deprecated) |
| code NULL | 70% |
| 1,528 unique ARIds, ratio 2.1 records/AR |

---

## Secondary Table: CurrencyRate

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 469,890 |
| **Columns** | 16 |
| **Primary Key** | id (String) |
| **Purpose** | Foreign exchange rates |
| **Status** | Secondary table |

### Key Columns
- id, code, description, begin, rate, nextBegin (NULL 0.2%)
- fromCode, toCode: VND(100%)
- fromRateAmount, toRateAmount
- propertyId, organizationId, currencyId
- createdAt, updateAt, createdBy

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields) | 0.00% |
| nextBegin NULL | 0.2% |
| 72 unique codes, 196 descriptions, 7,369 rates |

---

## Relationship Summary

### Within Database (vp_prod_ops_accounts_receivable)

| From Table | To Table | Via Column | Cardinality |
|------------|----------|------------|-------------|
| ARInvoice | AccountsReceivable | ARId → Id | n:1 |
| ARCreditLimit | AccountsReceivable | ARId → Id | n:1 |
| ProfileLinkAR | AccountsReceivable | ARId → Id | n:1 |

### Cross-Database Relationships

| From Table | From Column | To Database | To Table | To Column |
|------------|-------------|-------------|----------|-----------|
| ARInvoice | InvoiceId | vp_prod_ops_front_office | Invoice | Id |
| ARInvoice | ReservationId | vp_prod_res_booking | Reservation | ID |
| ProfileLinkAR | ProfileId | vp_prod_ops_pms_profile | Profile | Id |
| AccountsReceivable | PropertyId | vp_prod_pms_property | pro_hotel | id |
| ARInvoice | PropertyId | vp_prod_pms_property | pro_hotel | id |
| ARCreditLimit | PropertyId | vp_prod_pms_property | pro_hotel | id |
| ProfileLinkAR | PropertyId | vp_prod_pms_property | pro_hotel | id |
| CurrencyRate | propertyId | vp_prod_pms_property | pro_hotel | id |
| AccountsReceivable | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| ARInvoice | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| ARCreditLimit | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| ProfileLinkAR | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| CurrencyRate | organizationId | vp_prod_ops_front_office | Organization | Id |

---

## SQL Validation Results

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| ARInvoice.ARId → AccountsReceivable.Id | 0 | 100.00% | ✅ VALID |
| ARCreditLimit.ARId → AccountsReceivable.Id | 0 | 100.00% | ✅ VALID |
| ProfileLinkAR.ARId → AccountsReceivable.Id | 0 | 100.00% | ✅ VALID |

**Overall Referential Integrity: PERFECT (100% match rate)**

---

## Data Quality Summary

| Table | Records | Columns | Core Quality | Overall Grade |
|-------|---------|---------|--------------|---------------|
| AccountsReceivable | 2,750 | 32 | EXCELLENT | A |
| ARInvoice | 6,407,482 | 55 | EXCELLENT | A |
| ARCreditLimit | 6,572 | 7 | EXCELLENT | A |
| ProfileLinkAR | 3,267 | 13 | EXCELLENT | A |
| CurrencyRate | 469,890 | 16 | EXCELLENT | A |

### Referential Integrity Grade: A+
- All within-database relationships validated with SQL
- All relationships: 100% match rate (0 orphans)

### PII Fields Summary

**AccountsReceivable:**
- Email, PhoneNumber

**ARInvoice:**
- GuestName, MainGuest, CardNumber

**ProfileLinkAR:**
- FirstName, LastName, Name

### Key Observations

**AccountsReceivable:**
- 2,750 AR accounts
- Company (CO) and Travel Agent (TA) dominate (81%)
- 49% flagged accounts (need attention)
- 92.5% without credit limit
- 5.7% have aging balances

**ARInvoice:**
- 6.4M+ invoices
- 58.4% outstanding (unpaid)
- 98.3% active invoices
- VND currency dominant (94%)
- 8 deprecated fields (100% NULL)

**ARCreditLimit:**
- 6,572 credit limit records
- 66.6% without limit amount
- 33.3% without due date
- Multiple records per AR (history tracking)

**ProfileLinkAR:**
- 3,267 profile-AR links
- 57% PROFILE, 43% PAYMENT_METHOD
- LastName field deprecated (100% NULL)

**CurrencyRate:**
- 469K+ exchange rate records
- All rates to VND (100%)
- 72 currency codes

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_accounts_receivable*
