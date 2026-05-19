# vp_prod_ops_accounts_receivable - Database Documentation Index

## 📊 Tổng quan Database

| Thuộc tính | Giá trị |
|------------|---------|
| **Database Name** | vp_prod_ops_accounts_receivable |
| **Mục đích** | Hệ thống quản lý khoản phải thu (Accounts Receivable) |
| **Số bảng** | 5 tables |
| **Tổng records** | ~32,600+ (ước tính từ samples) |
| **Phân loại** | Financial - Core AR System |

---

## 📁 Danh sách Tables

| # | Table | Records | Columns | Size | Phân loại |
|---|-------|---------|---------|------|-----------|
| 1 | [ARCreditLimit](./vp_prod_ops_accounts_receivable_ARCreditLimit.md) | ~6,601 | 7 | 15KB | Transaction - Credit Management |
| 2 | [ARInvoice](./vp_prod_ops_accounts_receivable_ARInvoice.md) | ~10,000+ | 55 | 26KB | Transaction - Core Financial |
| 3 | [AccountsReceivable](./vp_prod_ops_accounts_receivable_AccountsReceivable.md) | ~2,745 | 32 | 10KB | Master Data - Core |
| 4 | [CurrencyRate](./vp_prod_ops_accounts_receivable_CurrencyRate.md) | ~10,000+ | 16 | 7KB | Reference Data |
| 5 | [ProfileLinkAR](./vp_prod_ops_accounts_receivable_ProfileLinkAR.md) | ~3,256 | 13 | 8KB | Junction/Mapping |

**Tổng kích thước tài liệu:** ~66KB

---

## 🔗 ER Diagram Tổng quan

```
┌─────────────────────────────────────────────────────────────────┐
│                    vp_prod_ops_accounts_receivable              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────────┐                                          │
│  │ AccountsReceivable│                                         │
│  │──────────────────│                                         │
│  │ Id (PK)          │                                         │
│  │ AccountNumber    │                                         │
│  │ AccountName      │                                         │
│  │ ARType           │                                         │
│  │ CreditLimit      │                                         │
│  │ AgingTotal       │                                         │
│  └────────┬─────────┘                                         │
│           │ 1:N                                                │
│           │                                                    │
│           ▼                                                    │
│  ┌──────────────────┐         ┌──────────────────┐            │
│  │  ARCreditLimit   │         │    ARInvoice     │            │
│  │──────────────────│         │──────────────────│            │
│  │ Id (PK)          │         │ Id (PK)          │            │
│  │ ARId (FK)        │         │ ARId (FK)        │            │
│  │ CreditLimit      │         │ Amount           │            │
│  │ DueDate          │         │ AmountBalance    │            │
│  └──────────────────┘         │ ProfileId (FK)   │            │
│                               │ ReservationId    │            │
│                               │ Status           │            │
│                               │ Type             │            │
│                               └────────┬─────────┘            │
│                                        │                        │
│  ┌──────────────────┐                 │ 1:N                    │
│  │  ProfileLinkAR   │◄────────────────┘                        │
│  │──────────────────│         ┌──────────────────┐            │
│  │ Id (PK)          │         │  CurrencyRate    │            │
│  │ ProfileId (FK)   │         │──────────────────│            │
│  │ ARId (FK)        │         │ id (PK)          │            │
│  │ Type             │         │ code             │            │
│  │ Status           │         │ rate             │            │
│  └──────────────────┘         │ begin            │            │
│                               └──────────────────┘            │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘

Legend:
- PK = Primary Key
- FK = Foreign Key
- → = Relationship direction
```

---

## 📊 Thống kê chi tiết

### Sample Data Statistics

| Table | Sample Records | Avg NULL % | Data Quality |
|-------|---------------|------------|--------------|
| ARCreditLimit | 6,601 | 14.28% | ⚠️ Medium (high NULL in CreditLimit) |
| ARInvoice | 10,000 | 43.19% | ⚠️ Medium (many unused columns) |
| AccountsReceivable | 2,745 | 36.96% | ⚠️ Medium (high NULL in contact info) |
| CurrencyRate | 10,000 | 0.01% | ✅ Excellent |
| ProfileLinkAR | 3,256 | 16.37% | ✅ Good |

### Column Count Distribution

| Columns | Tables |
|---------|--------|
| 50+ | ARInvoice (55) |
| 30-49 | AccountsReceivable (32) |
| 10-29 | CurrencyRate (16), ProfileLinkAR (13), ARCreditLimit (7) |

---

## 🔍 Data Quality Summary

### ⚠️ Issues Phát hiện

#### ARInvoice
- **11 columns 100% NULL**: ExChangeId, RefPaidOffId, ReminderCount, ReminderLevel, ReminderLastSend, RefPaidOffForInvoiceId, BatchReferenceNote, BatchNo, membership_code, membership_name
- **CardNumber stored**: PCI-DSS compliance risk
- **High NULL rate**: 43.19% average

#### AccountsReceivable
- **Contact info missing**: Email 89.4%, Phone 91.4%, City 93.0% NULL
- **CreditLimit 92.2% NULL**: Không kiểm soát được exposure
- **ProfileId 100% NULL**: Không link với PmsProfile

#### ARCreditLimit
- **CreditLimit 66.6% NULL**: Hạn mức không được set
- **DueDate 33.3% NULL**: Thời hạn không rõ ràng

#### ProfileLinkAR
- **LastName 100% NULL**: Column không dùng
- **FirstName 43% NULL**: Redundant với Name column

### ✅ Good Points

- **CurrencyRate**: 0.01% NULL - excellent data quality
- **ARInvoice Amount/AmountBalance**: 0% NULL - financial data đầy đủ
- **ProfileLinkAR Status**: 100% ACTIVE - clean data
- **Primary Keys**: Tất cả tables có UUID PK

---

## 🔐 PII & Security Summary

### PII Classification by Table

| Table | PII Level | Sensitive Columns |
|-------|-----------|-------------------|
| ARInvoice | 🔴 HIGH | GuestName, MainGuest, CardNumber |
| AccountsReceivable | 🟡 MEDIUM | AccountName, Email, Phone, TaxIdNumber |
| ProfileLinkAR | 🟡 MEDIUM | FirstName, Name |
| ARCreditLimit | 🟢 LOW | CreditLimit (financial) |
| CurrencyRate | 🟢 LOW | None |

### Security Recommendations

1. **PCI-DSS Compliance** (ARInvoice):
   - Mask CardNumber
   - Encrypt at rest
   - Audit all access

2. **Access Control**:
   - Row-level security theo OrganizationId
   - Role-based access (Finance, Accountant, Front Office)

3. **Audit Trail**:
   - Log tất cả changes
   - Track SELECT queries trên sensitive data

4. **Data Retention**:
   - Financial records: 7-10 years
   - Card data: Delete after payment processed

---

## 💡 Khuyến nghị Chung

### Schema Improvements

1. **Remove unused columns**:
   - ARInvoice: 11 columns @ 100% NULL
   - ProfileLinkAR: LastName (100% NULL), FirstName (redundant)

2. **Add constraints**:
   - Unique constraint trên AccountNumber
   - Check constraints cho Status, Type values

3. **Index optimization**:
   - Add indexes cho foreign keys
   - Composite indexes cho common queries

### Data Quality Improvements

1. **Contact info**:
   - Require Email/Phone khi tạo AR
   - Validate và cleanup existing data

2. **Credit Limit**:
   - Set default CreditLimit = 0
   - Require approval for NULL/empty limits

3. **Profile linkage**:
   - Investigate为什么 ProfileId 100% NULL
   - Implement proper Profile-AR linking

### Performance

1. **Partitioning**:
   - ARInvoice: Partition by InvoiceDate (monthly)
   - CurrencyRate: Partition by begin (yearly)

2. **Archival**:
   - Move old records (> 2 years) to archive tables
   - Keep active records in main tables

3. **Materialized Views**:
   - Aging summary by AR
   - Daily/monthly revenue summary

---

## 📝 Quick Reference

### Common Queries

```sql
-- Top ARs by outstanding balance
SELECT ARId, SUM(AmountBalance) AS TotalBalance
FROM ARInvoice
WHERE Status = 1 AND AmountBalance > 0
GROUP BY ARId
ORDER BY TotalBalance DESC
LIMIT 20;

-- Aging report
SELECT 
    ar.AccountNumber,
    ar.AccountName,
    SUM(inv.AmountBalance) AS TotalBalance,
    SUM(CASE WHEN inv.DateBalance < NOW() - INTERVAL 90 DAY THEN inv.AmountBalance ELSE 0 END) AS Over90
FROM AccountsReceivable ar
LEFT JOIN ARInvoice inv ON ar.Id = inv.ARId
WHERE inv.Status = 1
GROUP BY ar.Id
HAVING TotalBalance > 0;

-- Current exchange rate
SELECT code, rate, begin
FROM CurrencyRate
WHERE code = 'USD'
  AND begin <= NOW()
  AND (nextBegin IS NULL OR nextBegin > NOW())
ORDER BY begin DESC
LIMIT 1;
```

### Key Business Rules

1. **AR Types**: CO (Corporate), TA (Travel Agency), IN (Individual), GO (Government), CC (Credit Card)

2. **Invoice Types**: 0 = Invoice, 1 = Payment, 2 = Adjustment

3. **Status**: 0 = Draft, 1 = Posted/Active

4. **Aging Levels**: Level 1 (0-30 days) → Level 5 (>120 days)

---

## 📂 File List

| File | Size | Description |
|------|------|-------------|
| [INDEX.md](./INDEX.md) | This file | Database overview & index |
| [vp_prod_ops_accounts_receivable_ARCreditLimit.md](./vp_prod_ops_accounts_receivable_ARCreditLimit.md) | 15KB | Credit limit management |
| [vp_prod_ops_accounts_receivable_ARInvoice.md](./vp_prod_ops_accounts_receivable_ARInvoice.md) | 26KB | Invoice transactions (CORE) |
| [vp_prod_ops_accounts_receivable_AccountsReceivable.md](./vp_prod_ops_accounts_receivable_AccountsReceivable.md) | 10KB | AR master data |
| [vp_prod_ops_accounts_receivable_CurrencyRate.md](./vp_prod_ops_accounts_receivable_CurrencyRate.md) | 7KB | Exchange rates |
| [vp_prod_ops_accounts_receivable_ProfileLinkAR.md](./vp_prod_ops_accounts_receivable_ProfileLinkAR.md) | 8KB | Profile-AR mapping |

**Sample Data Files:** `tmp/vp_prod_ops_accounts_receivable_*_sample.csv`

---

## ✅ Checklist Hoàn thành

- [x] Khám phá database structure
- [x] Chạy bytehouse_describe.py cho 5/5 tables
- [x] Viết tài liệu cho 5/5 tables (đủ 8 sections)
- [x] Tạo INDEX.md tổng hợp
- [x] Kiểm tra chất lượng tài liệu
- [x] Báo cáo hoàn thành

---

**Generated:** 2026-04-11  
**Database:** vp_prod_ops_accounts_receivable  
**Total Tables:** 5  
**Documentation Status:** ✅ Complete
