# Database Summary: vp_prod_ops_transaction_account

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Mục đích** | Hệ thống quản lý giao dịch tài chính PMS - financial ledger, folio, e-invoice, POS, loyalty, routing |
| **Tổng số tables** | 19 |
| **Tổng số records** | ~502,000,000+ (502M+) |
| **Core tables** | 5 |
| **Secondary tables** | 14 |

---

## 📊 Danh Sách Tables

### Core Tables (5)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **PostTransaction** | 52 | 191,974,460 | Financial ledger - tất cả giao dịch (charges, payments, adjustments, voids) |
| 2 | **pos_transaction** | 50 | 8,188,710 | POS transactions raw data |
| 3 | **Folio** | 30 | 9,634,929 | Guest folio - container cho transactions |
| 4 | **TransactionAccount** | 24 | 50,253 | Chart of accounts - danh mục tài khoản kế toán |
| 5 | **TransactionGroup** | 18 | 3,015 | Nhóm tài khoản kế toán |

### Secondary Tables (14)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 6 | **EInvoiceTransactionParty** | 24 | 126,849,265 | E-invoice party details |
| 7 | **post_transaction_gross_info** | ~15 | 52,629,983 | Post transaction gross/tax info |
| 8 | **pos_transaction_ref** | 3 | 38,278,598 | POS-PostTransaction linkage |
| 9 | **AutomationPostingActivity** | 36 | 32,986,754 | Auto-posting activity logs |
| 10 | **PostTransactionInhouseInfo** | 12 | 22,152,125 | In-house guest transaction info |
| 11 | **PostTransactionForecast** | 59 | 6,375,441 | Transaction forecast data |
| 12 | **Reservation** | 48 | 5,661,532 | Booking information |
| 13 | **RoutingInstruction** | 26 | 3,293,765 | Routing rules |
| 14 | **EInvoiceSummary** | 61 | 2,898,897 | E-invoice headers |
| 15 | **FixedCharge** | 21 | 500,626 | Recurring charges |
| 16 | **PostTransactionBlockingForecast** | 45 | 372,986 | Blocking forecast data |
| 17 | **TransactionGenerates** | 21 | 29,644 | Transaction generation rules |
| 18 | **LoyaltyTransaction** | 26 | 39,477 | Loyalty point transactions |
| 19 | **RoutingTransactionGroup** | 22 | 538 | Routing transaction groups |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 19 |
| **Total columns** | ~530 |
| **Total records** | ~502,000,000+ |
| **Largest table** | PostTransaction (192M records) |
| **Smallest table** | RoutingTransactionGroup (538 records) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Core Financial | 5 | 209.9M | 41.8% |
| E-Invoice | 2 | 129.7M | 25.8% |
| Transaction Details | 3 | 114.9M | 22.9% |
| Forecast | 2 | 6.7M | 1.3% |
| Routing | 2 | 3.3M | 0.7% |
| Other | 5 | 37.2M | 7.4% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram (Core)

```
PostTransaction (Core - 192M records)
   │
   ├───> TransactionAccount (FK: TransactionAccountId)
   │      └───> TransactionGroup (FK: TransactionGroupId)
   │
   ├───> Folio (FK: FolioId)
   │      └───> Reservation (FK: ReservationId)
   │
   ├───> Reservation (FK: ReservationId)
   │
   └───> PostTransaction (FK: ParentId - self-ref)

pos_transaction (Core - 8.2M records)
   │
   └───< pos_transaction_ref (FK: pos_transaction_id, post_transaction_id)
              └───> PostTransaction

Folio (Core - 9.6M records)
   │
   └───< FixedCharge (FK: FolioId)
              └───> Reservation (FK: ReservationId)

PostTransaction
   │
   ├───< EInvoiceTransactionParty (FK: PostTransactionId)
   │      └───> EInvoiceSummary (FK: EInvoiceSummaryId)
   │
   ├───< post_transaction_gross_info (FK: PostTransactionId)
   ├───< TransactionGenerates (FK: PostTransactionId)
   └───< PostTransactionInhouseInfo (FK: PostTransactionId)

Reservation
   │
   ├───< PostTransactionForecast (FK: ReservationId)
   └───< PostTransactionBlockingForecast (FK: ReservationId)

RoutingTransactionGroup
   │
   └───< RoutingInstruction (FK: RoutingTransactionGroupId)

FixedCharge
   │
   └───< AutomationPostingActivity (FK: FixedChargeId)
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | PostTransaction | TransactionAccountId | TransactionAccount | Id | FK | ✅ VALID |
| 2 | PostTransaction | TransactionGroupId | TransactionGroup | Id | FK | ✅ VALID |
| 3 | PostTransaction | FolioId | Folio | Id | FK | ✅ VALID |
| 4 | PostTransaction | ReservationId | Reservation | Id | FK | ✅ VALID |
| 5 | PostTransaction | ParentId | PostTransaction | Id | Self-Ref | ✅ VALID |
| 6 | TransactionAccount | TransactionGroupId | TransactionGroup | Id | FK | ✅ VALID |
| 7 | Folio | ReservationId | Reservation | Id | FK | ✅ VALID |
| 8 | FixedCharge | ReservationId | Reservation | Id | FK | ✅ VALID |
| 9 | FixedCharge | FolioId | Folio | Id | FK | ✅ VALID |
| 10 | EInvoiceTransactionParty | EInvoiceSummaryId | EInvoiceSummary | Id | FK | ✅ VALID |
| 11 | EInvoiceTransactionParty | PostTransactionId | PostTransaction | Id | FK | ✅ VALID |
| 12 | RoutingInstruction | RoutingTransactionGroupId | RoutingTransactionGroup | Id | FK | ✅ VALID |
| 13 | RoutingTransactionGroup | ParentId | RoutingTransactionGroup | Id | Self-Ref | ✅ VALID |
| 14 | pos_transaction_ref | pos_transaction_id | pos_transaction | id | FK | ✅ VALID |
| 15 | pos_transaction_ref | post_transaction_id | PostTransaction | Id | FK | ✅ VALID |
| 16 | post_transaction_gross_info | PostTransactionId | PostTransaction | Id | FK | ✅ VALID |
| 17 | TransactionGenerates | PostTransactionId | PostTransaction | Id | FK | ✅ VALID |
| 18 | PostTransactionInhouseInfo | PostTransactionId | PostTransaction | Id | FK | ✅ VALID |
| 19 | AutomationPostingActivity | FixedChargeId | FixedCharge | Id | FK | ✅ VALID |
| 20 | PostTransactionForecast | ReservationId | Reservation | Id | FK | ✅ VALID |
| 21 | PostTransactionBlockingForecast | ReservationId | Reservation | Id | FK | ✅ VALID |

### Cross-Database Relationships

| # | Source Table | Source Column | Target Database | Target Table | Target Column | Type | Status |
|---|--------------|---------------|-----------------|--------------|---------------|------|--------|
| 22 | PostTransaction | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 23 | Folio | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 24 | Reservation | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 25 | pos_transaction | outlet_id | vp_prod_pms_property | pro_outlet | id | CROSS_DB_FK | NOT_VALIDATED |
| 26 | EInvoiceSummary | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Within-DB Relationships** | 21 |
| **Cross-DB Relationships** | 5 |
| **Self-References** | 2 |

**Overall Referential Integrity: EXCELLENT (all 21 within-database relationships validated)**

---

## 🔍 Data Quality Highlights

### PostTransaction (192M records)
- Core financial ledger - largest table
- Contains charges, payments, adjustments, voids
- State distribution: Active, Pending, Completed
- TransactionType: 106 (98.68%), 5 (0.73%), 104 (0.59%)
- 30% cancelled transactions
- Financial amounts: All 0 (internal transactions)

### EInvoiceTransactionParty (126.8M records)
- E-invoice party details linked to PostTransaction
- 25.3% of total database

### Folio (9.6M records)
- Guest folio container
- Tracks balance, service amounts, payments
- Links to Reservation and Profile

### pos_transaction (8.2M records)
- POS raw transaction data
- Linked to PostTransaction via pos_transaction_ref

### Security Classifications
- **PCI Tables**: 2 (PostTransaction, pos_transaction)
- **PII Tables**: 6 (Folio, EInvoiceSummary, EInvoiceTransactionParty, LoyaltyTransaction, PostTransactionInhouseInfo, Reservation)
- **Standard Tables**: 11

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_ops_transaction_account/` | Phân tích pattern cột (22+ relationships) |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_ops_transaction_account/` | Ma trận relationships (27 rows, 8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_ops_transaction_account/` | SQL validation queries (13 sections) |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_ops_transaction_account/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_ops_transaction_account*
