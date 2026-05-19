# vp_prod_ops_accounts_receivable.AccountsReceivable

## 1. Tổng quan + Mục đích

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | vp_prod_ops_accounts_receivable |
| **Table** | AccountsReceivable |
| **Mục đích** | Lưu trữ thông tin tài khoản phải thu (khách hàng/đối tác nợ) |
| **Phân loại** | Master Data - Core |
| **Số records** | ~2,745 (ước tính từ sample) |
| **Số cột** | 32 |
| **Ngày tạo** | Không rõ |

### Mô tả mục đích

Bảng **AccountsReceivable** là bảng master data chính, lưu trữ thông tin về các tài khoản phải thu - tức là các khách hàng, công ty, đại lý có khoản nợ với hệ thống. Mỗi record đại diện cho một tài khoản AR với thông tin chi tiết về hạn mức tín dụng, địa chỉ, liên hệ, và aging summary.

**Chức năng chính:**
- Quản lý thông tin khách hàng nợ (AR accounts)
- Thiết lập hạn mức tín dụng và điều khoản thanh toán
- Theo dõi aging summary (tổng nợ theo số ngày quá hạn)
- Link với Profile trong front_office schema
- Phân loại theo ARType (CO, TA, IN, GO, CC, ...)

---

## 2. Cấu trúc bảng chi tiết

| STT | Cột | Kiểu dữ liệu | Nullable | Mô tả |
|-----|-----|--------------|----------|-------|
| 1 | Id | String | No | Primary Key - UUID |
| 2 | AccountType | String | Yes | Loại tài khoản (DEBTOR, CC) |
| 3 | AccountNumber | String | No | Số tài khoản (business key) |
| 4 | AccountName | String | Yes | Tên tài khoản |
| 5 | CreditLimit | Decimal(15, 2) | Yes | Hạn mức tín dụng |
| 6 | Email | String | Yes | Email liên hệ |
| 7 | Flagged | Int8 | Yes | Cờ cảnh báo (0/1) |
| 8 | FlaggedNote | String | Yes | Ghi chú cảnh báo |
| 9 | PrimaryAccount | Int8 | Yes | Tài khoản chính (0/1) |
| 10 | ARAddress | String | Yes | Địa chỉ |
| 11 | City | String | Yes | Thành phố |
| 12 | PostalCode | String | Yes | Mã bưu điện |
| 13 | Country | String | Yes | Quốc gia |
| 14 | PhoneNumber | String | Yes | Số điện thoại |
| 15 | LastReminderSend | DateTime64(3) | Yes | Lần nhắc nợ cuối |
| 16 | LastReminderText | String | Yes | Nội dung nhắc nợ |
| 17 | PropertyId | String | Yes | ID property |
| 18 | TaxIdNumber | String | Yes | Mã số thuế |
| 19 | ProfileId | String | Yes | Link đến PmsProfile |
| 20 | DateCreated | DateTime64(3) | Yes | Ngày tạo |
| 21 | DateModified | DateTime64(3) | Yes | Ngày sửa |
| 22 | AmountAgingLevel1 | Decimal(15, 1) | Yes | Nợ 0-30 ngày |
| 23 | AmountAgingLevel2 | Decimal(15, 1) | Yes | Nợ 31-60 ngày |
| 24 | AmountAgingLevel3 | Decimal(15, 1) | Yes | Nợ 61-90 ngày |
| 25 | AmountAgingLevel4 | Decimal(15, 1) | Yes | Nợ 91-120 ngày |
| 26 | AmountAgingLevel5 | Decimal(15, 1) | Yes | Nợ >120 ngày |
| 27 | AgingTotal | Decimal(15, 1) | Yes | Tổng nợ |
| 28 | AgingDateUpdated | DateTime64(3) | Yes | Ngày cập nhật aging |
| 29 | Status | Int8 | Yes | Trạng thái (0/1) |
| 30 | ARType | String | No | Loại AR (CO, TA, IN, GO, CC, ...) |
| 31 | DueDate | Int32 | Yes | Số ngày thanh toán |
| 32 | OrganizationId | String | Yes | ID tổ chức |

---

## 3. Constraints & Indexes

### Primary Key
```sql
Id -- UUID unique
```

### Unique Constraints
```sql
AccountNumber -- Business key, nên là unique
```

### Foreign Keys
```sql
ProfileId → PmsProfile.Id
PropertyId → Property table
OrganizationId → Organization table
```

### Index Recommendations
```sql
CREATE INDEX idx_ar_account_number ON AccountsReceivable (AccountNumber)
CREATE INDEX idx_ar_type ON AccountsReceivable (ARType)
CREATE INDEX idx_ar_status ON AccountsReceivable (Status)
CREATE INDEX idx_ar_property ON AccountsReceivable (PropertyId)
CREATE INDEX idx_ar_profile ON AccountsReceivable (ProfileId)
```

---

## 4. Phân tích dữ liệu thực tế

### Thống kê (sample 2,745 records)

| Metric | Giá trị |
|--------|---------|
| Tổng records | 2,745 |
| NULL trung bình | 36.96% |
| Số cột | 32 |

### ARType Distribution

| ARType | Count | % | Ý nghĩa |
|--------|-------|---|---------|
| CO | 1,141 | 41.6% | Corporate |
| TA | 1,087 | 39.6% | Travel Agency |
| IN | 258 | 9.4% | Individual |
| GO | 135 | 4.9% | Government |
| CC | 104 | 3.8% | Credit Card |
| Khác | 20 | 0.7% | Other |

### AccountType Distribution

| AccountType | Count | % |
|-------------|-------|---|
| DEBTOR | 2,641 | 96.2% |
| CC | 104 | 3.8% |

### Status Distribution

| Status | Count | % |
|--------|-------|---|
| 1 | 2,497 | 91.0% |
| 0 | 248 | 9.0% |

### ⚠️ HIGH NULL Columns

| Column | NULL % | Nhận xét |
|--------|--------|----------|
| FlaggedNote | 100.0% | Không dùng |
| LastReminderText | 100.0% | Không dùng |
| ProfileId | 100.0% | Không link profile |
| CreditLimit | 92.2% | Không set limit |
| City | 93.0% | Không có địa chỉ |
| PhoneNumber | 91.4% | Không có phone |
| Email | 89.4% | Không có email |
| PostalCode | 89.3% | Không có postal code |

### Aging Analysis

| Column | NULL % | Top Value |
|--------|--------|-----------|
| AmountAgingLevel1-5 | 5.7% | 0.0 (94%+) |
| AgingTotal | 5.7% | 0.0 (94%+) |

→ 94% ARs không có nợ (balance = 0)

### DueDate Distribution

| DueDate | Count | % |
|---------|-------|---|
| 0 | 2,668 | 97.2% |
| 30 | 70 | 2.6% |
| 60 | 3 | 0.1% |
| 45 | 2 | 0.1% |
| 7 | 1 | 0.0% |

### Flagged Distribution

| Flagged | Count | % |
|---------|-------|---|
| 0 | 1,404 | 51.1% |
| 1 | 1,341 | 48.9% |

→ ~50% ARs được flag (có thể là risk flag)

---

## 5. Mối quan hệ với bảng khác

```
┌─────────────────────┐
│ AccountsReceivable  │
│─────────────────────│
│ Id (PK)             │
│ AccountNumber       │
│ ARType              │
│ ProfileId (FK)      │
└──────────┬──────────┘
           │ 1:N
           │
           ▼
┌─────────────────────┐
│    ARInvoice        │
│─────────────────────│
│ Id (PK)             │
│ ARId (FK)           │
│ Amount              │
│ AmountBalance       │
└─────────────────────┘
```

### Link tables
- [ARInvoice](./vp_prod_ops_accounts_receivable_ARInvoice.md)
- [ARCreditLimit](./vp_prod_ops_accounts_receivable_ARCreditLimit.md)
- [ProfileLinkAR](./vp_prod_ops_accounts_receivable_ProfileLinkAR.md)

---

## 6. PII & Bảo mật

| Mức độ | Column | Xử lý |
|--------|--------|-------|
| 🔴 HIGH | AccountName | Mask trong logs |
| 🟡 MEDIUM | Email, PhoneNumber | Restrict access |
| 🟡 MEDIUM | ARAddress, City, PostalCode | Internal only |
| 🟡 MEDIUM | TaxIdNumber | **Sensitive** - tax ID |
| 🟢 LOW | AccountNumber | Internal key |

### Security Recommendations
- Mask TaxIdNumber trong reports
- Row-level security theo OrganizationId
- Audit trail cho changes

---

## 7. Query mẫu

### Query 1: Danh sách ARs theo type
```sql
SELECT 
    ARType,
    COUNT(*) AS Count,
    SUM(CASE WHEN Status = 1 THEN 1 ELSE 0 END) AS Active
FROM AccountsReceivable
GROUP BY ARType
ORDER BY Count DESC;
```

### Query 2: ARs có nợ quá hạn
```sql
SELECT 
    AccountNumber,
    AccountName,
    ARType,
    AgingTotal,
    AmountAgingLevel5 AS Over90Days
FROM AccountsReceivable
WHERE AgingTotal > 0 AND AmountAgingLevel5 > 0
ORDER BY AmountAgingLevel5 DESC
LIMIT 50;
```

### Query 3: Top ARs theo CreditLimit
```sql
SELECT 
    AccountNumber,
    AccountName,
    CreditLimit,
    AgingTotal,
    CreditLimit - AgingTotal AS AvailableCredit
FROM AccountsReceivable
WHERE CreditLimit IS NOT NULL AND CreditLimit > 0
ORDER BY CreditLimit DESC
LIMIT 20;
```

### Query 4: ARs được flag
```sql
SELECT 
    AccountNumber,
    AccountName,
    ARType,
    Flagged,
    FlaggedNote,
    DateModified
FROM AccountsReceivable
WHERE Flagged = 1
ORDER BY DateModified DESC
LIMIT 100;
```

### Query 5: Aging summary by ARType
```sql
SELECT 
    ARType,
    COUNT(*) AS TotalARs,
    SUM(AgingTotal) AS TotalDebt,
    AVG(AgingTotal) AS AvgDebt,
    SUM(AmountAgingLevel5) AS Over90Days
FROM AccountsReceivable
WHERE Status = 1
GROUP BY ARType
ORDER BY TotalDebt DESC;
```

---

## 8. Business Rules & Lưu ý

### Business Rules

1. **ARType Classification**:
   - CO (Corporate): Công ty, khách hàng doanh nghiệp
   - TA (Travel Agency): Đại lý du lịch
   - IN (Individual): Khách lẻ
   - GO (Government): Cơ quan nhà nước
   - CC (Credit Card): Công ty thẻ tín dụng

2. **Status**:
   - 1 = Active
   - 0 = Inactive/Suspended

3. **Flagged**:
   - 1 = Có cảnh báo rủi ro
   - ~50% ARs được flag trong sample

4. **Aging Levels** (giả định):
   - Level 1: 0-30 days
   - Level 2: 31-60 days
   - Level 3: 61-90 days
   - Level 4: 91-120 days
   - Level 5: >120 days

### Data Quality Issues

1. **High NULL rate trong contact info**:
   - Email 89.4%, Phone 91.4%, City 93.0% NULL
   - **Impact**: Khó liên hệ khi có nợ quá hạn
   - **Recommendation**: Require contact info khi tạo AR

2. **CreditLimit 92.2% NULL**:
   - Hầu hết ARs không có hạn mức
   - **Risk**: Không kiểm soát được exposure

3. **ProfileId 100% NULL**:
   - Không link với PmsProfile
   - **Question**: AR và Profile có phải là 2 hệ thống riêng?

4. **AgingTotal = 0 cho 94% ARs**:
   - Tốt: Hầu hết không có nợ
   - Hoặc: Aging chưa được cập nhật đúng

### Compliance Notes

- **TaxIdNumber**: Sensitive, cần bảo vệ
- **Financial data**: Audit trail required
- **Retention**: 7-10 years

---

**Tài liệu được tạo tự động** | **2026-04-11**
