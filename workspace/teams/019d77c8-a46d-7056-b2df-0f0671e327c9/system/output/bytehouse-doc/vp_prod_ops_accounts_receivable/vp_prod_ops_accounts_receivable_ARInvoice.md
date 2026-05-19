# vp_prod_ops_accounts_receivable.ARInvoice

## 1. Tổng quan + Mục đích

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | vp_prod_ops_accounts_receivable |
| **Table** | ARInvoice |
| **Mục đích** | Lưu trữ chi tiết các hóa đơn/invoice trong hệ thống khoản phải thu |
| **Phân loại** | Transaction - Core Financial |
| **Số records** | ~10,000+ (ước tính từ sample, thực tế có thể lớn hơn nhiều) |
| **Số cột** | 55 |
| **Ngày tạo** | Không rõ (cần kiểm tra system.tables) |

### Mô tả mục đích

Bảng **ARInvoice** là bảng giao dịch chính trong hệ thống Accounts Receivable, lưu trữ thông tin chi tiết của tất cả hóa đơn được tạo cho khách hàng/đối tác. Mỗi record đại diện cho một hóa đơn hoặc một phần của hóa đơn, bao gồm thông tin về số tiền, trạng thái thanh toán, và liên kết với các entity khác như reservation, folio, profile.

Đây là bảng **quan trọng nhất** trong database vp_prod_ops_accounts_receivable, phục vụ cho:
- Theo dõi công nợ phải thu
- Quản lý thanh toán và đối soát
- Báo cáo tài chính và aging report
- Integration với kế toán tổng hợp

**Chức năng chính:**
- Lưu trữ thông tin hóa đơn (số, ngày, số tiền)
- Theo dõi trạng thái thanh toán (paid/unpaid/partial)
- Link với Reservation, Folio, Profile
- Quản lý commission, payment method
- Reminder và collection tracking

---

## 2. Cấu trúc bảng chi tiết

| STT | Cột | Kiểu dữ liệu | Nullable | Default | Mô tả |
|-----|-----|--------------|----------|---------|-------|
| 1 | Id | String | No | - | Primary Key - UUID định danh record |
| 2 | InvoiceId | String | Yes | - | UUID của hóa đơn (có thể NULL) |
| 3 | ARId | String | Yes | - | Foreign Key - Link đến AccountsReceivable.Id |
| 4 | InvoiceNo | String | Yes | - | Số hóa đơn (display format) |
| 5 | Amount | Decimal(24, 4) | Yes | - | Tổng số tiền hóa đơn |
| 6 | AmountBalance | Decimal(24, 4) | Yes | - | Số tiền còn phải thu |
| 7 | Commission | Decimal(20, 2) | Yes | - | Hoa hồng (nếu có) |
| 8 | Currency | String | Yes | - | Loại tiền (VND, USD, ...) |
| 9 | PaidOffDate | DateTime64(3) | Yes | - | Ngày thanh toán xong |
| 10 | PaymentNote | String | Yes | - | Ghi chú thanh toán |
| 11 | InvoiceDate | DateTime64(3) | Yes | - | Ngày tạo hóa đơn |
| 12 | DateCreated | DateTime64(3) | Yes | - | Timestamp tạo record |
| 13 | DateUpdate | DateTime64(3) | Yes | - | Timestamp cập nhật cuối |
| 14 | PostBy | String | Yes | - | User ID tạo hóa đơn |
| 15 | ExChangeId | String | Yes | - | ID giao dịch exchange (hiện NULL 100%) |
| 16 | Status | Int8 | Yes | - | Trạng thái (0: Draft, 1: Posted) |
| 17 | PaymentMethodId | String | Yes | - | Phương thức thanh toán |
| 18 | RefPaidOffId | String | Yes | - | Reference thanh toán |
| 19 | Type | Int8 | Yes | - | Loại hóa đơn (0: Invoice, 1: Payment, ...) |
| 20 | ProfileId | String | Yes | - | Foreign Key - Link đến Profile |
| 21 | PropertyId | String | Yes | - | ID khách sạn/property |
| 22 | ReminderCount | Int32 | Yes | - | Số lần nhắc nợ |
| 23 | ReminderLevel | Int32 | Yes | - | Cấp độ nhắc nợ |
| 24 | ReminderLastSend | DateTime64(3) | Yes | - | Lần nhắc nợ cuối |
| 25 | FolioId | String | Yes | - | Link đến Folio |
| 26 | FolioNo | String | Yes | - | Số folio |
| 27 | BatchId | String | Yes | - | Batch ID (kế toán) |
| 28 | RefPaidOffForInvoiceId | String | Yes | - | Reference cho invoice thanh toán |
| 29 | LinkARId | String | Yes | - | Link AR khác |
| 30 | GuestName | String | Yes | - | Tên khách |
| 31 | InvoiceNote | String | Yes | - | Ghi chú hóa đơn |
| 32 | BatchReferenceNote | String | Yes | - | Ghi chú batch |
| 33 | BatchNo | Int32 | Yes | - | Số batch |
| 34 | ReservationId | String | Yes | - | Link đến Reservation |
| 35 | ConfirmationNo | String | Yes | - | Số xác nhận đặt phòng |
| 36 | TransactionCode | String | Yes | - | Mã giao dịch |
| 37 | OrganizationId | String | Yes | - | ID tổ chức |
| 38 | MainGuest | String | Yes | - | Tên khách chính |
| 39 | OriginalId | String | Yes | - | ID hóa đơn gốc (nếu điều chỉnh) |
| 40 | CardNumber | String | Yes | - | Số thẻ tín dụng (masked) |
| 41 | TARecLoc | String | Yes | - | Travel Agency Record Locator |
| 42 | TransferredDate | DateTime64(3) | Yes | - | Ngày chuyển khoản |
| 43 | TransferredBy | String | Yes | - | Người chuyển |
| 44 | CashierId | String | Yes | - | ID thu ngân |
| 45 | CashierCode | String | Yes | - | Code thu ngân |
| 46 | CashierName | String | Yes | - | Tên thu ngân |
| 47 | CashierClosurerId | String | Yes | - | ID người chốt |
| 48 | EmployeeName | String | Yes | - | Tên nhân viên |
| 49 | ARInvoiceNo | Int64 | Yes | - | Số thứ tự AR invoice |
| 50 | DateBalance | DateTime64(3) | Yes | - | Ngày tính số dư |
| 51 | ta_invoice_type | String | Yes | - | Loại invoice TA (PAYMENT/DEPOSIT) |
| 52 | membership_code | String | Yes | - | Mã hội viên |
| 53 | membership_name | String | Yes | - | Tên hội viên |
| 54 | description | String | Yes | - | Mô tả |
| 55 | last_update_opensearch | DateTime64(3) | Yes | - | Sync timestamp với OpenSearch |

---

## 3. Constraints & Indexes

### Primary Key
```sql
Id -- UUID, unique cho mỗi record
```

### Foreign Keys (Logical)
```sql
ARId → AccountsReceivable.Id
ProfileId → PmsProfile.Id (front_office schema)
ReservationId → Reservation.Id (front_office schema)
FolioId → Folio.Id (front_office schema)
PropertyId → Property table (reference)
OrganizationId → Organization table (reference)
PaymentMethodId → PaymentMethod table (reference)
```

### Unique Constraints
- ARInvoiceNo có thể là unique trong phạm vi Organization/Property

### Index Recommendations
```sql
-- Index cho queries tìm kiếm theo AR
CREATE INDEX idx_arinvoice_arid ON ARInvoice (ARId)

-- Index cho queries theo reservation
CREATE INDEX idx_arinvoice_reservation ON ARInvoice (ReservationId)

-- Index cho queries theo profile
CREATE INDEX idx_arinvoice_profile ON ARInvoice (ProfileId)

-- Index cho queries theo property + date
CREATE INDEX idx_arinvoice_property_date ON ARInvoice (PropertyId, InvoiceDate)

-- Index cho queries theo status
CREATE INDEX idx_arinvoice_status ON ARInvoice (Status)

-- Index cho queries theo type
CREATE INDEX idx_arinvoice_type ON ARInvoice (Type)

-- Composite index cho aging report
CREATE INDEX idx_arinvoice_aging ON ARInvoice (ARId, Status, AmountBalance, InvoiceDate)

-- Index cho text search
CREATE INDEX idx_arinvoice_guest ON ARInvoice (GuestName)
CREATE INDEX idx_arinvoice_invoice_no ON ARInvoice (InvoiceNo)
```

---

## 4. Phân tích dữ liệu thực tế

### Thống kê tổng quan (sample 10,000 records)

| Metric | Giá trị |
|--------|---------|
| Tổng số records mẫu | 10,000 |
| Tỷ lệ NULL trung bình | 43.19% |
| Số cột | 55 |

### Phân tích columns quan trọng

#### Core Financial Columns

| Column | Unique | NULL % | Statistics |
|--------|--------|--------|------------|
| Amount | 5,719 | 0.0% | Số tiền hóa đơn |
| AmountBalance | 5,633 | 0.0% | Số tiền còn phải thu |
| Commission | 1 | 52.5% | 100% = 0.0 (không có commission) |
| Currency | 1 | 6.0% | 100% = VND |

#### Status & Type Distribution

**Status:**
| Status | Count | Percentage | Ý nghĩa |
|--------|-------|------------|---------|
| 1 | 9,826 | 98.3% | Posted/Active |
| 0 | 174 | 1.7% | Draft/Pending |

**Type:**
| Type | Count | Percentage | Ý nghĩa |
|------|-------|------------|---------|
| 0 | 5,200 | 52.0% | Invoice |
| 1 | 2,418 | 24.2% | Payment |
| 2 | 2,330 | 23.3% | Adjustment/Credit |
| 5 | 38 | 0.4% | Other |
| 6 | 10 | 0.1% | Other |

#### Organization Distribution

| OrganizationId | Count | Percentage |
|----------------|-------|------------|
| 00000001-0000-0000-0000-000000000000 | 6,560 | 65.6% |
| 206e6567-5056-452e-b791-b0da17a28441 | 3,407 | 34.1% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 22 | 0.2% |
| f1f9aef7-9e37-47fc-b0dd-e11266777d58 | 11 | 0.1% |

### ⚠️ HIGH NULL Columns (>50%)

| Column | NULL % | Nhận xét |
|--------|--------|----------|
| ExChangeId | 100.0% | Không sử dụng |
| RefPaidOffId | 100.0% | Không sử dụng |
| ReminderCount | 100.0% | Không sử dụng |
| ReminderLevel | 100.0% | Không sử dụng |
| ReminderLastSend | 100.0% | Không sử dụng |
| RefPaidOffForInvoiceId | 100.0% | Không sử dụng |
| BatchReferenceNote | 100.0% | Không sử dụng |
| BatchNo | 100.0% | Không sử dụng |
| membership_code | 100.0% | Không sử dụng |
| membership_name | 100.0% | Không sử dụng |
| OriginalId | 99.1% | Hiếm khi dùng |
| TransferredDate | 99.5% | Hiếm khi dùng |
| TransferredBy | 99.5% | Hiếm khi dùng |
| InvoiceNote | 67.5% | Không bắt buộc |
| CardNumber | 62.8% | Chỉ khi thanh toán thẻ |
| ProfileId | 61.8% | Không phải invoice nào cũng link profile |
| PaidOffDate | 58.4% | Chưa thanh toán xong |
| EmployeeName | 58.5% | Không bắt buộc |
| ta_invoice_type | 50.7% | Chỉ dùng cho TA invoices |
| PaymentNote | 52.0% | Không bắt buộc |
| Commission | 52.5% | Không có commission |

### Data Quality Insights

1. **Amount và AmountBalance luôn có giá trị (0% NULL)**:
   - ✅ Good: Dữ liệu tài chính đầy đủ
   - Tuy nhiên cần kiểm tra cases AmountBalance > Amount (overdue)

2. **Status = 1 chiếm 98.3%**:
   - Hầu hết invoices đã posted
   - Only 1.7% ở trạng thái draft

3. **Type distribution hợp lý**:
   - 52% Invoice, 24% Payment, 23% Adjustment
   - Phản ánh đúng quy trình business

4. **Nhiều columns không sử dụng (100% NULL)**:
   - Có thể cleanup hoặc remove khỏi schema
   - Giảm storage và complexity

5. **Currency = 100% VND**:
   - Chỉ sử dụng VNĐ trong sample
   - Cần kiểm tra có multi-currency không

6. **Reminder columns 100% NULL**:
   - Feature reminder chưa được sử dụng
   - Hoặc dùng system khác để send reminders

---

## 5. Mối quan hệ với bảng khác

### ER Diagram (simplified)

```
┌─────────────────────┐
│ AccountsReceivable  │
│─────────────────────│
│ Id (PK)             │
│ AccountNumber       │
│ AccountName         │
└──────────┬──────────┘
           │ 1:N
           │
           ▼
┌─────────────────────┐       ┌─────────────────────┐
│     ARInvoice       │       │    PmsProfile       │
│─────────────────────│       │─────────────────────│
│ Id (PK)             │       │ Id (PK)             │
│ ARId (FK) ◄─────────┤       │ Name                │
│ ProfileId (FK) ◄────┼──────►│ Email               │
│ ReservationId (FK) ◄┼───┐   │ Phone               │
│ FolioId (FK) ◄──────┼───┼──►│                     │
│ Amount              │   │   └─────────────────────┘
│ AmountBalance       │   │
│ Status              │   │
│ Type                │   │
└──────────┬──────────┘   │
           │              │
           │ N:1          │ N:1
           ▼              ▼
┌─────────────────────┐   ┌─────────────────────┐
│    Reservation      │   │       Folio         │
│─────────────────────│   │─────────────────────│
│ Id (PK)             │   │ Id (PK)             │
│ ConfirmationNo      │   │ FolioNo             │
└─────────────────────┘   └─────────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| AccountsReceivable | 1:N | Một AR có thể có nhiều invoices |
| PmsProfile | 1:N | Một profile có thể có nhiều invoices |
| Reservation | 1:N | Một reservation có thể có nhiều invoices |
| Folio | 1:N | Một folio có thể có nhiều invoices |
| ARCreditLimit | N:1 | Invoice thuộc AR có hạn mức tín dụng |

### Link đến bảng liên quan

- [AccountsReceivable](./vp_prod_ops_accounts_receivable_AccountsReceivable.md)
- [ARCreditLimit](./vp_prod_ops_accounts_receivable_ARCreditLimit.md)
- [ProfileLinkAR](./vp_prod_ops_accounts_receivable_ProfileLinkAR.md)

---

## 6. PII & Bảo mật

### PII Classification

| Mức độ | Column | Lý do | Xử lý |
|--------|--------|-------|-------|
| 🔴 HIGH | GuestName | Tên khách hàng | Mask trong logs, restrict access |
| 🔴 HIGH | MainGuest | Tên khách chính | Mask trong logs, restrict access |
| 🔴 HIGH | CardNumber | Số thẻ tín dụng | **CRITICAL** - Must be masked/encrypted |
| 🟡 MEDIUM | InvoiceNo | Có thể link đến customer | Internal use only |
| 🟡 MEDIUM | ReservationId | Link đến reservation PII | Access control needed |
| 🟡 MEDIUM | ConfirmationNo | Booking reference | Internal use only |
| 🟡 MEDIUM | ProfileId | Link đến profile PII | Access control needed |
| 🟢 LOW | Id | Internal UUID | Không cần masking |
| 🟢 LOW | ARId | Internal reference | Không cần masking |
| 🟢 LOW | Amount, AmountBalance | Financial data | Mask trong public reports |
| 🟢 LOW | Status, Type | Business data | Không cần masking |

### Đánh giá rủi ro

**Mức độ rủi ro: CAO** 🔴

Bảng này chứa:
- **CardNumber**: Thông tin thẻ tín dụng (PCI-DSS compliance required)
- **GuestName, MainGuest**: PII trực tiếp
- **Financial data**: Amount, Balance
- **Link đến PII tables**: Profile, Reservation

### PCI-DSS Compliance (cho CardNumber)

1. **Storage**:
   - CardNumber phải được mask (****-****-****-1234)
   - Hoặc encrypted với strong encryption
   - Không lưu CVV, PIN

2. **Access Control**:
   - Chỉ Finance/Payment team được access
   - Audit trail cho tất cả queries
   - No export raw data

3. **Logging**:
   - Mask CardNumber trong logs
   - Log tất cả access

### Khuyến nghị Access Control

| Role | Read | Write | Export | CardNumber |
|------|------|-------|--------|------------|
| Finance Manager | ✅ | ✅ | ✅ | Masked |
| Accountant | ✅ | ✅ | ❌ | Masked |
| Front Office | Limited | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ | Masked |
| Developer | ❌ | ❌ | ❌ | ❌ |

### Security Recommendations

1. **Mask CardNumber**:
   ```sql
   SELECT 
       Id,
       InvoiceNo,
       CASE WHEN CardNumber IS NOT NULL 
            THEN CONCAT('****-****-****-', RIGHT(CardNumber, 4))
            ELSE NULL 
       END AS CardNumberMasked
   FROM ARInvoice
   ```

2. **Encrypt sensitive columns**:
   - CardNumber: AES-256 encryption
   - Consider encrypting GuestName, MainGuest

3. **Row-level security**:
   ```sql
   -- Only allow access to own Organization's data
   WHERE OrganizationId = current_user_organization()
   ```

4. **Audit trail**:
   - Log SELECT, INSERT, UPDATE, DELETE
   - Track who accessed what data when

5. **Data retention**:
   - Financial records: 7-10 years (legal requirement)
   - Card data: Delete after payment processed (PCI-DSS)

---

## 7. Query mẫu

### Query 1: Lấy tất cả invoices của một AR
```sql
SELECT 
    Id,
    InvoiceNo,
    InvoiceDate,
    Amount,
    AmountBalance,
    Status,
    Type,
    GuestName,
    DateCreated
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE ARId = 'your-ar-id-here'
ORDER BY InvoiceDate DESC;
```

### Query 2: Aging Report - Công nợ theo số ngày quá hạn
```sql
SELECT 
    ARId,
    SUM(AmountBalance) AS TotalBalance,
    SUM(CASE WHEN DateBalance < NOW() - INTERVAL 90 DAY THEN AmountBalance ELSE 0 END) AS Over90Days,
    SUM(CASE WHEN DateBalance BETWEEN NOW() - INTERVAL 90 DAY AND NOW() - INTERVAL 60 DAY THEN AmountBalance ELSE 0 END) AS Days60To90,
    SUM(CASE WHEN DateBalance BETWEEN NOW() - INTERVAL 60 DAY AND NOW() - INTERVAL 30 DAY THEN AmountBalance ELSE 0 END) AS Days30To60,
    SUM(CASE WHEN DateBalance BETWEEN NOW() - INTERVAL 30 DAY AND NOW() THEN AmountBalance ELSE 0 END) AS Current
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status = 1 
  AND AmountBalance > 0
GROUP BY ARId
HAVING TotalBalance > 0
ORDER BY Over90Days DESC;
```

### Query 3: Top 20 ARs có công nợ cao nhất
```sql
SELECT 
    ARId,
    COUNT(*) AS InvoiceCount,
    SUM(Amount) AS TotalAmount,
    SUM(AmountBalance) as TotalBalance,
    AVG(Amount) AS AvgInvoiceAmount,
    MAX(InvoiceDate) AS LastInvoiceDate
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status = 1
GROUP BY ARId
ORDER BY TotalBalance DESC
LIMIT 20;
```

### Query 4: Invoice theo Property và Month
```sql
SELECT 
    PropertyId,
    toYYYYMM(InvoiceDate) AS InvoiceMonth,
    COUNT(*) AS InvoiceCount,
    SUM(Amount) AS TotalAmount,
    SUM(AmountBalance) AS OutstandingBalance,
    SUM(CASE WHEN Status = 1 AND AmountBalance = 0 THEN Amount ELSE 0 END) AS PaidAmount
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE InvoiceDate >= NOW() - INTERVAL 12 MONTH
GROUP BY PropertyId, toYYYYMM(InvoiceDate)
ORDER BY PropertyId, InvoiceMonth;
```

### Query 5: Payment vs Invoice breakdown by Type
```sql
SELECT 
    Type,
    CASE Type 
        WHEN 0 THEN 'Invoice'
        WHEN 1 THEN 'Payment'
        WHEN 2 THEN 'Adjustment'
        ELSE 'Other'
    END AS TypeName,
    COUNT(*) AS RecordCount,
    SUM(Amount) AS TotalAmount,
    AVG(Amount) AS AvgAmount
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status = 1
GROUP BY Type
ORDER BY RecordCount DESC;
```

### Query 6: Tìm invoices chưa thanh toán quá 30 ngày
```sql
SELECT 
    Id,
    InvoiceNo,
    ARId,
    GuestName,
    Amount,
    AmountBalance,
    InvoiceDate,
    DateBalance,
    datediff('day', DateBalance, NOW()) AS DaysOverdue
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status = 1 
  AND AmountBalance > 0
  AND DateBalance < NOW() - INTERVAL 30 DAY
ORDER BY DaysOverdue DESC
LIMIT 100;
```

### Query 7: Revenue by Organization (current month)
```sql
SELECT 
    OrganizationId,
    COUNT(*) AS InvoiceCount,
    SUM(Amount) AS TotalRevenue,
    SUM(AmountBalance) AS OutstandingAR,
    ROUND(SUM(AmountBalance) * 100.0 / SUM(Amount), 2) AS ARPercentage
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE toYYYYMM(InvoiceDate) = toYYYYMM(NOW())
  AND Status = 1
GROUP BY OrganizationId
ORDER BY TotalRevenue DESC;
```

### Query 8: Join với AccountsReceivable để xem thông tin đầy đủ
```sql
SELECT 
    ar.AccountNumber,
    ar.AccountName,
    ar.ARType,
    ar.Status AS ARStatus,
    COUNT(inv.Id) AS InvoiceCount,
    SUM(inv.Amount) AS TotalInvoiced,
    SUM(inv.AmountBalance) AS TotalOutstanding,
    MAX(inv.InvoiceDate) AS LastInvoiceDate
FROM vp_prod_ops_accounts_receivable.ARInvoice inv
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar 
    ON inv.ARId = ar.Id
WHERE inv.Status = 1
GROUP BY ar.Id, ar.AccountNumber, ar.AccountName, ar.ARType, ar.Status
ORDER BY TotalOutstanding DESC
LIMIT 50;
```

### Query 9: Daily Invoice Summary (last 30 days)
```sql
SELECT 
    toDate(InvoiceDate) AS InvoiceDay,
    COUNT(*) AS InvoiceCount,
    SUM(Amount) AS TotalAmount,
    SUM(CASE WHEN Type = 0 THEN Amount ELSE 0 END) AS InvoiceAmount,
    SUM(CASE WHEN Type = 1 THEN Amount ELSE 0 END) AS PaymentAmount,
    SUM(CASE WHEN Type = 2 THEN Amount ELSE 0 END) AS AdjustmentAmount
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE InvoiceDate >= NOW() - INTERVAL 30 DAY
  AND Status = 1
GROUP BY toDate(InvoiceDate)
ORDER BY InvoiceDay;
```

### Query 10: Find duplicate invoices (potential data quality issue)
```sql
SELECT 
    InvoiceNo,
    ARId,
    PropertyId,
    COUNT(*) AS DuplicateCount,
    SUM(Amount) AS TotalAmount,
    GROUP_ARRAY(Id) AS RecordIds
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE InvoiceNo IS NOT NULL
GROUP BY InvoiceNo, ARId, PropertyId
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;
```

---

## 8. Business Rules & Lưu ý

### Business Rules

1. **Invoice Type Classification**:
   - Type = 0: Sales Invoice (tăng công nợ)
   - Type = 1: Payment/Receipt (giảm công nợ)
   - Type = 2: Credit Note/Adjustment (giảm công nợ)
   - Type = 5, 6: Special transactions

2. **Status Workflow**:
   - 0 = Draft: Chưa posted, có thể edit/delete
   - 1 = Posted: Đã chốt, không được xóa, chỉ được điều chỉnh qua Type 2

3. **AmountBalance Calculation**:
   ```
   AmountBalance = Amount - SUM(Payments) - SUM(Credits)
   AmountBalance = 0: Fully paid
   AmountBalance > 0: Outstanding
   AmountBalance < 0: Overpayment/Credit
   ```

4. **Invoice Numbering**:
   - InvoiceNo nên là unique trong phạm vi Property/Organization
   - ARInvoiceNo là sequence number tự động tăng

5. **Multi-currency Support**:
   - Currency column hỗ trợ multi-currency
   - Sample hiện tại 100% VND
   - Cần tỷ giá từ CurrencyRate table khi report

6. **Commission Handling**:
   - Commission = 0.0 hoặc NULL: Không có hoa hồng
   - Commission > 0: Hoa hồng cho TA/Agent
   - Cần tracking riêng cho commission payable

7. **Reminder System**:
   - ReminderCount, ReminderLevel, ReminderLastSend hiện không dùng (100% NULL)
   - Có thể dùng system external hoặc chưa implement

8. **Batch Processing**:
   - BatchId, BatchNo dùng cho kế toán batch
   - 100% NULL trong sample - có thể không dùng hoặc dùng system khác

### Data Quality Issues

1. **High NULL rate trong nhiều columns**:
   - **Issue**: 11 columns có 100% NULL, nhiều columns >50% NULL
   - **Impact**: Storage waste, schema complexity
   - **Recommendation**: 
     - Review và remove unused columns
     - Or document rõ khi nào dùng

2. **CardNumber storage**:
   - **Issue**: CardNumber stored (62.8% NULL)
   - **Risk**: PCI-DSS compliance
   - **Recommendation**: 
     - Verify masking/encryption
     - Consider tokenization
     - Delete after payment processed

3. **Potential duplicate InvoiceNo**:
   - **Issue**: InvoiceNo có thể duplicate across ARs
   - **Risk**: Confusion, wrong payments
   - **Recommendation**: 
     - Add unique constraint on (InvoiceNo, PropertyId)
     - Or use ARInvoiceNo as primary business key

4. **Missing payment linkage**:
   - **Issue**: PaidOffDate 58.4% NULL, nhưng AmountBalance có thể = 0
   - **Risk**: Không track được payment date chính xác
   - **Recommendation**: 
     - Link payments explicitly qua RefPaidOffId
     - Update PaidOffDate khi AmountBalance = 0

5. **Inconsistent ProfileId usage**:
   - **Issue**: ProfileId 61.8% NULL
   - **Question**: Invoice không link Profile là của ai?
   - **Recommendation**: 
     - Require ProfileId for all customer invoices
     - Or document cases khi ProfileId không cần

6. **Currency hardcoded to VND**:
   - **Issue**: 100% VND trong sample
   - **Question**: Có hỗ trợ foreign currency không?
   - **Recommendation**: 
     - Test multi-currency scenarios
     - Ensure CurrencyRate integration works

### Compliance Notes

1. **PCI-DSS** (Payment Card Industry):
   - CardNumber phải được bảo vệ đặc biệt
   - Annual audit required
   - Non-compliance = heavy fines

2. **Financial Reporting**:
   - Invoices là legal documents
   - Retention: 7-10 years
   - Audit trail required

3. **GDPR/Privacy** (nếu có EU customers):
   - GuestName, MainGuest là personal data
   - Right to access, right to delete
   - Data processing agreement needed

4. **Tax Compliance**:
   - InvoiceNo có thể là tax invoice number
   - Must follow local tax authority rules
   - Sequential numbering required

5. **SOX/Internal Control**:
   - Segregation of duties: Creator ≠ Approver
   - Approval workflow for large amounts
   - Regular reconciliation

### Performance Considerations

1. **Table size**:
   - Sample 10K records, thực tế có thể hàng triệu
   - Consider partitioning by InvoiceDate (monthly/yearly)

2. **Index strategy**:
   - Critical: ARId, Status, AmountBalance (aging queries)
   - Important: PropertyId, InvoiceDate (reporting)
   - Optional: GuestName (search)

3. **Archival**:
   - Move paid invoices > 2 years sang archive table
   - Keep active (AmountBalance > 0) in main table

4. **Materialized Views**:
   - Create MV for aging summary by AR
   - Create MV for daily/monthly revenue summary
   - Refresh periodically

---

## Appendix: Sample Data Statistics

**File sample:** `tmp/vp_prod_ops_accounts_receivable_ARInvoice_sample.csv`  
**Records:** 10,000  
**Generated:** 2026-04-11

### Quick Stats

```
Total columns: 55
Total rows: 10,000
Average NULL rate: 43.19%

Key metrics:
- Total Amount: SUM(Amount) from sample
- Total Balance: SUM(AmountBalance) from sample
- Paid rate: COUNT(AmountBalance = 0) / COUNT(*)
- Avg invoice: AVG(Amount)
```

### Column Summary

| Category | Columns | Notes |
|----------|---------|-------|
| **Core** | Id, ARId, InvoiceNo | Business keys |
| **Financial** | Amount, AmountBalance, Commission | Money |
| **Dates** | InvoiceDate, PaidOffDate, DateCreated, DateUpdate | Timestamps |
| **References** | ProfileId, ReservationId, FolioId | Foreign keys |
| **PII** | GuestName, MainGuest, CardNumber | ⚠️ Sensitive |
| **Unused** | 11 columns @ 100% NULL | Cleanup candidate |

---

**Tài liệu được tạo tự động bởi database-documentation skill**  
**Last updated:** 2026-04-11
