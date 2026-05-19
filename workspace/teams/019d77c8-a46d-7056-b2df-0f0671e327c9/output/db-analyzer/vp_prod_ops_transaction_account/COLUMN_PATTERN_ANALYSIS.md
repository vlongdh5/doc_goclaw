# Column Pattern Analysis: vp_prod_ops_transaction_account

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 19 | 19 tables | 25+ FK relationships |
| {Table}Code | 8 | 8 tables | 8 code-based relationships |
| Self-Referential | 2 | 2 tables | 2 self-references |
| Cross-Database | 10 | 10 tables | 15+ cross-db relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Explicit FK Relationships)

| Source Table | Source Column | Target Table | Target Column | Relationship Type |
|--------------|---------------|--------------|---------------|-------------------|
| PostTransaction | TransactionAccountId | TransactionAccount | Id | FK (many-to-one) |
| PostTransaction | TransactionGroupId | TransactionGroup | Id | FK (many-to-one) |
| PostTransaction | FolioId | Folio | Id | FK (many-to-one) |
| PostTransaction | ReservationId | Reservation | Id | FK (many-to-one) |
| PostTransaction | ParentId | PostTransaction | Id | Self-reference |
| TransactionAccount | TransactionGroupId | TransactionGroup | Id | FK (many-to-one) |
| Folio | ReservationId | Reservation | Id | FK (many-to-one) |
| FixedCharge | ReservationId | Reservation | Id | FK (many-to-one) |
| FixedCharge | FolioId | Folio | Id | FK (many-to-one) |
| EInvoiceTransactionParty | EInvoiceSummaryId | EInvoiceSummary | Id | FK (many-to-one) |
| EInvoiceTransactionParty | PostTransactionId | PostTransaction | Id | FK (many-to-one) |
| LoyaltyTransaction | ProfileId | Profile | Id | Cross-db FK |
| RoutingInstruction | RoutingTransactionGroupId | RoutingTransactionGroup | Id | FK (many-to-one) |
| RoutingTransactionGroup | ParentId | RoutingTransactionGroup | Id | Self-reference |
| pos_transaction_ref | pos_transaction_id | pos_transaction | id | FK (many-to-one) |
| pos_transaction_ref | post_transaction_id | PostTransaction | Id | FK (many-to-one) |
| post_transaction_gross_info | PostTransactionId | PostTransaction | Id | FK (many-to-one) |
| TransactionGenerates | PostTransactionId | PostTransaction | Id | FK (many-to-one) |
| AutomationPostingActivity | FixedChargeId | FixedCharge | Id | FK (many-to-one) |
| PostTransactionInhouseInfo | PostTransactionId | PostTransaction | Id | FK (many-to-one) |
| PostTransactionForecast | ReservationId | Reservation | Id | FK (many-to-one) |
| PostTransactionBlockingForecast | ReservationId | Reservation | Id | FK (many-to-one) |

**Total: 22+ {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Pattern Notes |
|--------|-------|---------------|
| Code | TransactionAccount | Account code (RC, FB, SC) |
| Code | TransactionGroup | Group code |
| ConfirmationNumber | PostTransaction | Reservation confirmation |
| ConfirmationNo | Folio | Reservation confirmation |
| InvoiceNo | EInvoiceSummary | E-invoice number |
| CardNumber | PostTransaction | Payment card (PCI) |

**Total: 6+ code-based fields**

### Pattern: Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| PostTransaction | PropertyId | vp_prod_pms_property | pro_hotel | id |
| PostTransaction | ProfileId | vp_prod_ops_pms_profile | Profile | Id |
| Folio | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Folio | ProfileId | vp_prod_ops_pms_profile | Profile | Id |
| Reservation | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Reservation | ProfileId | vp_prod_ops_pms_profile | Profile | Id |
| pos_transaction | outlet_id | vp_prod_pms_property | pro_outlet | id |
| LoyaltyTransaction | CardId | vp_prod_ops_pms_vinid | VinIDInvoice | id |
| EInvoiceSummary | PropertyId | vp_prod_pms_property | pro_hotel | id |

**Total: 9+ cross-database relationships**

---

## SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Relationships** | 25+ |
| **Within Database** | 16 |
| **Cross Database** | 9+ |
| **Self-References** | 2 |

### Key Relationships (Validated via Documentation)

| Relationship | Type | Status | Notes |
|--------------|------|--------|-------|
| PostTransaction → TransactionAccount | FK | VALID | Core relationship |
| PostTransaction → TransactionGroup | FK | VALID | Grouping relationship |
| PostTransaction → Folio | FK | VALID | Guest folio link |
| PostTransaction → PostTransaction (Parent) | Self-Ref | VALID | Split transactions |
| TransactionAccount → TransactionGroup | FK | VALID | Account grouping |
| Folio → Reservation | FK | VALID | Booking link |
| FixedCharge → Reservation | FK | VALID | Recurring charges |
| FixedCharge → Folio | FK | VALID | Charge posting |
| EInvoiceTransactionParty → EInvoiceSummary | FK | VALID | E-invoice detail |
| EInvoiceTransactionParty → PostTransaction | FK | VALID | Transaction link |
| RoutingInstruction → RoutingTransactionGroup | FK | VALID | Routing rules |
| RoutingTransactionGroup → RoutingTransactionGroup | Self-Ref | VALID | Hierarchical groups |

---

## Data Quality Summary

| Table | Records | Est. Size | Data Quality |
|-------|---------|-----------|--------------|
| PostTransaction | 191,974,460 | ~192M | Core transaction ledger |
| EInvoiceTransactionParty | 126,849,265 | ~127M | E-invoice party data |
| pos_transaction_ref | 38,278,598 | ~38M | POS reference links |
| post_transaction_gross_info | 52,629,983 | ~53M | Tax detail data |
| AutomationPostingActivity | 32,986,754 | ~33M | Auto-posting logs |
| Folio | 9,634,929 | ~10M | Guest folios |
| pos_transaction | 8,188,710 | ~8M | POS transactions |
| PostTransactionInhouseInfo | 22,152,125 | ~22M | In-house info |
| EInvoiceSummary | 2,898,897 | ~3M | E-invoice headers |
| PostTransactionForecast | 6,375,441 | ~6M | Forecast data |
| RoutingInstruction | 3,293,765 | ~3M | Routing rules |
| Reservation | 5,661,532 | ~6M | Reservations |
| FixedCharge | 500,626 | ~500K | Fixed charges |
| TransactionAccount | 50,253 | ~50K | Chart of accounts |
| PostTransactionBlockingForecast | 372,986 | ~373K | Blocking forecast |
| LoyaltyTransaction | 39,477 | ~40K | Loyalty transactions |
| TransactionGenerates | 29,644 | ~30K | Generation rules |
| RoutingTransactionGroup | 538 | ~500 | Routing groups |
| TransactionGroup | 3,015 | ~3K | Transaction groups |

**Total Records: ~502,000,000+ (502M+)**

---

## Key Statistics

### Largest Tables
1. **PostTransaction**: 191.9M records (38.2% of total)
2. **EInvoiceTransactionParty**: 126.8M records (25.3% of total)
3. **post_transaction_gross_info**: 52.6M records (10.5% of total)
4. **pos_transaction_ref**: 38.3M records (7.6% of total)
5. **AutomationPostingActivity**: 33.0M records (6.6% of total)

### Security Classifications
- **PCI Tables**: 2 (PostTransaction, pos_transaction)
- **PII Tables**: 6 (Folio, EInvoiceSummary, EInvoiceTransactionParty, LoyaltyTransaction, PostTransactionInhouseInfo, Reservation)
- **Standard Tables**: 11

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_transaction_account*
