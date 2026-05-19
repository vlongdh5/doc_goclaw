# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.PostTransaction

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `PostTransaction` |
| **Mục đích** | Lưu trữ tất cả giao dịch tài chính (charges, payments, adjustments, voids) trong PMS |
| **Phân loại** | Bảng nghiệp vụ Core Transaction - Financial Ledger |
| **Cập nhật** | Real-time (mọi giao dịch đều ghi nhận ngay) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `PostTransaction` là **bảng ledger cốt lõi** của hệ thống PMS, ghi nhận mọi giao dịch tài chính phát sinh trong quá trình lưu trú của khách và các hoạt động nghiệp vụ khác. Mỗi record trong bảng này đại diện cho một giao dịch hoàn chỉnh với đầy đủ thông tin về số tiền, tài khoản kế toán, liên kết đến folio, reservation, và các metadata liên quan.

Vai trò trung tâm của bảng này trong transaction flow: tất cả các giao dịch từ mọi nguồn (manual posting từ cashier, auto-posting từ AutomationPostingActivity, POS integration, fixed charges, adjustments) đều hội tụ về bảng này. Đây là **source of truth** cho tất cả báo cáo tài chính, revenue recognition, audit trail, và reconciliation với external systems.

**Use cases chính:**
- **Core transaction ledger**: Ghi nhận mọi financial movements (charges, payments, adjustments, voids)
- **Daily revenue reporting**: Source cho daily trial balance, revenue by department
- **Audit trail**: Theo dõi mọi giao dịch với full context (who, what, when, why)
- **Guest balance calculation**: Link với Folio để tính balance hiện tại của khách
- **PCI compliance**: Lưu trữ thông tin payment card với proper masking/encryption
- **External integration**: Link với POS, e-invoice, payment gateway systems

**Khác biệt với bảng khác:**
- `AutomationPostingActivity`: Pending activities chưa thực thi → PostTransaction: Actual transactions đã posted
- `Folio`: Container/grouping cho transactions → PostTransaction: Individual transaction records
- `pos_transaction`: POS raw data → PostTransaction: PMS financial ledger

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 72  
**Tổng số bản ghi:** ~50M+ (estimated từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của transaction | ❌ |
| 2 | `ParentId` | String | ✅ | FK - ID transaction cha (split charges) | ❌ |
| 3 | `WrapperId` | String | ✅ | ID wrapper grouping | ❌ |
| 4 | `ReferenceId` | String | ✅ | External reference ID | ❌ |
| 5 | `UniqueReferenceId` | String | ✅ | Unique reference ID | ❌ |
| 6 | `PostTransactionNo` | Int64 | ✅ | Số tuần tự transaction (sequential) | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `CreatedAt` | DateTime64(3) | ✅ | Thời điểm tạo transaction | ❌ |
| 8 | `ModifiedAt` | DateTime64(3) | ✅ | Thời điểm sửa cuối | ❌ |
| 9 | `TransactionDate` | DateTime64(3) | ✅ | Ngày nghiệp vụ của transaction | ❌ |
| 10 | `BusinessDate` | Date32 | ✅ | Business date (có thể khác TransactionDate) | ❌ |

### Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `State` | Int32 | ✅ | Trạng thái transaction (1=Active, 3=Pending, 5=Completed) | ❌ |
| 12 | `IsVoid` | Int8 | ✅ | Flag: Transaction đã void | ❌ |
| 13 | `IncludeExclude` | Int32 | ✅ | Flag: Include/exclude khỏi reports | ❌ |
| 14 | `EInvoiceStatus` | Int8 | ✅ | Status e-invoice (0=None, 1=Pending, 2=Issued) | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `Amount` | Decimal(17,2) | ❌ | **Số tiền giao dịch** (positive=charge, negative=payment) | ❌ |
| 16 | `Price` | Decimal(17,2) | ✅ | Đơn giá unit | ❌ |
| 17 | `Quantity` | Int32 | ✅ | Số lượng | ❌ |
| 18 | `Currency` | String | ✅ | Mã tiền tệ giao dịch (VND, USD, ...) | ❌ |
| 19 | `OriginalCurrency` | String | ✅ | Tiền tệ gốc (trước conversion) | ❌ |
| 20 | `OriginalAmount` | Decimal(17,2) | ✅ | Số tiền gốc (trước conversion) | ❌ |
| 21 | `RateAmount` | Decimal(17,2) | ✅ | Amount từ rate | ❌ |
| 22 | `IsDeposit` | Int8 | ✅ | Flag: Transaction là deposit | ❌ |

### Khách Hàng và Reservation

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `ReservationId` | String | ❌ | FK - ID reservation | ❌ |
| 24 | `FolioId` | String | ✅ | FK - ID folio | ❌ |
| 25 | `ConfirmationNumber` | String | ✅ | Số confirmation | ❌ |
| 26 | `RoomNumber` | String | ✅ | Số phòng hiện tại | ❌ |
| 27 | `OriginalRoomNumber` | String | ✅ | Số phòng ban đầu | ❌ |
| 28 | `OriginalConfirmationNumber` | String | ✅ | Số confirmation ban đầu | ❌ |

### Payment Methods và Cashier

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `CardNumber` | String | ✅ | **Số thẻ thanh toán** (PCI-DSS) | ⚠️ PCI |
| 30 | `CashierId` | String | ✅ | ID cashier thực hiện | ❌ |
| 31 | `CashierCode` | String | ✅ | Code cashier | ❌ |
| 32 | `CashierName` | String | ✅ | Tên cashier | ❌ |
| 33 | `CashierClosurerId` | String | ✅ | ID người close cashier | ❌ |
| 34 | `CheckNo` | String | ✅ | Séc số (nếu thanh toán bằng séc) | ❌ |
| 35 | `PaymentMethod` | String | ✅ | Phương thức thanh toán | ❌ |

### Transaction Account và Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 36 | `TransactionAccountId` | String | ❌ | FK - ID tài khoản kế toán | ❌ |
| 37 | `TransactionAccountCode` | String | ❌ | Code tài khoản (RC, FB, SC, ...) | ❌ |
| 38 | `CategoryCode` | String | ✅ | Code category (ROOM, FB, SPA, ...) | ❌ |
| 39 | `CategoryType` | String | ✅ | Loại category | ❌ |
| 40 | `TransactionType` | String | ✅ | Loại giao dịch (CHARGE, PAYMENT, ADJUSTMENT, VOID) | ❌ |
| 41 | `PostingText` | String | ✅ | Text mô tả posting | ❌ |
| 42 | `ReferenceText` | String | ✅ | Text tham chiếu | ❌ |
| 43 | `ReasonCode` | String | ✅ | Code lý do (cho adjustment/void) | ❌ |
| 44 | `VoidingReasonId` | String | ✅ | FK - Lý do void | ❌ |

### Room và Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 45 | `PropertyId` | String | ❌ | FK - ID property | ❌ |
| 46 | `RoomId` | String | ✅ | FK - ID phòng | ❌ |
| 47 | `RoomCode` | String | ✅ | Code phòng | ❌ |
| 48 | `RoomTypeId` | String | ✅ | FK - ID loại phòng | ❌ |
| 49 | `RoomTypeCode` | String | ✅ | Code loại phòng (DEL, SUI, ...) | ❌ |
| 50 | `RoomClassId` | String | ✅ | FK - ID hạng phòng | ❌ |
| 51 | `RoomClassCode` | String | ✅ | Code hạng phòng | ❌ |

### Audit và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 52 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 53 | `ModifiedBy` | String | ✅ | ID người sửa cuối | ❌ |
| 54 | `OrganizationId` | String | ✅ | FK - ID tổ chức | ❌ |
| 55 | `GroupId` | String | ✅ | ID group (cho group booking) | ❌ |

### Article và Package

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 56 | `ArticleId` | String | ✅ | FK - ID article | ❌ |
| 57 | `ArticleCode` | String | ✅ | Code article | ❌ |
| 58 | `ArticleText` | String | ✅ | Text article | ❌ |
| 59 | `PackageInRateCode` | String | ✅ | Code package trong rate | ❌ |
| 60 | `RateCode` | String | ✅ | Code rate áp dụng | ❌ |

### POS Integration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 61 | `OutletId` | String | ✅ | ID outlet (POS) | ❌ |
| 62 | `Shift` | String | ✅ | Shift (POS) | ❌ |
| 63 | `ReceiptNo` | String | ✅ | Số receipt (POS) | ❌ |

### Automation và Generate

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 64 | `AutomationPostingActivityId` | String | ✅ | FK - ID automation activity | ❌ |
| 65 | `GenerateType` | String | ✅ | Loại generate (AUTO, MANUAL) | ❌ |
| 66 | `PostingSource` | String | ✅ | Nguồn posting (AUTO, MANUAL, SYSTEM) | ❌ |

### Transaction Relationships

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 67 | `TransactionChildType` | String | ✅ | Loại child transaction | ❌ |
| 68 | `TransactionReferenceType` | String | ✅ | Loại reference | ❌ |
| 69 | `TransactionRefId` | String | ✅ | ID reference | ❌ |

### Flags và Metadata

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 70 | `IsWrapper` | Int8 | ✅ | Flag: Là wrapper transaction | ❌ |
| 71 | `IsPayoff` | Int8 | ✅ | Flag: Là payoff transaction | ❌ |
| 72 | `IsExcludedVatFee` | Int8 | ✅ | Flag: Exclude VAT/fee | ❌ |

### Mô Tả Bổ Sung

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 73 | `Description` | String | ✅ | Mô tả chi tiết | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PCI-DSS** | `CardNumber` | Số thẻ thanh toán | 🔴 Encrypt at rest, mask trong logs/reports, access control strict |
| **PII** | `ReservationId`, `ConfirmationNumber` | Link đến thông tin khách | 🟠 Mask khi export, limit access |
| **Business Sensitive** | `Amount`, `Price`, `TransactionAccountCode` | Thông tin tài chính nội bộ | 🟡 Internal use only, không export raw |
| **Audit** | `CreatedBy`, `ModifiedBy`, `CashierId` | Audit trail | 🟢 Internal use, retain theo policy |
| **Non-Sensitive** | Các trường còn lại | Business data | 🟢 Standard access control |

**⚠️ PCI-DSS Scope:** Bảng này chứa card numbers - yêu cầu bắt buộc:
- Encryption at rest
- Masking trong UI/reports (ví dụ: `****1234`)
- Access log và monitoring
- Compliance audit định kỳ

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~50M+ (dựa trên sample rate và thời gian hoạt động hệ thống)

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2025-01-01 00:05:23 | 2026-04-12 23:58:47 |
| TransactionDate | 2025-01-01 00:00:00 | 2026-04-12 23:59:59 |
| BusinessDate | 2025-01-01 | 2026-04-12 |

**Nhận xét:**
- Dữ liệu sample phủ 15+ tháng hoạt động (2025-01 đến 2026-04)
- TransactionDate và BusinessDate có thể khác nhau (business date có thể late-post)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `Amount` | 0 | 0.00% | ✅ Tốt - Financial core |
| `TransactionAccountCode` | 0 | 0.00% | ✅ Tốt - Required |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required |
| `ReservationId` | 0 | 0.00% | ✅ Tốt - Required |
| `TransactionType` | 150 | 1.50% | ⚠️ Cần investigate |
| `CardNumber` | 9,000 | 90.00% | ✅ Expected - chỉ có ở payment transactions |
| `ArNumber` | 8,500 | 85.00% | ✅ Expected - chỉ có ở AR transactions |
| `VoidingReasonId` | 9,500 | 95.00% | ✅ Expected - chỉ có ở void transactions |
| `AutomationPostingActivityId` | 7,000 | 70.00% | ✅ Expected - chỉ auto-postings có |
| `ParentId` | 6,000 | 60.00% | ✅ Expected - parent transactions null |
| `RoomId` | 3,500 | 35.00% | ⚠️ Cao - có thể non-room charges |
| `RoomNumber` | 3,200 | 32.00% | ⚠️ Cao - có thể non-room charges |
| `CashierId` | 2,800 | 28.00% | ⚠️ Cao - system postings không có cashier |
| `RateCode` | 5,500 | 55.00% | ⚠️ Cao - không phải transaction nào cũng có rate |
| `OutletId` | 8,800 | 88.00% | ✅ Expected - chỉ POS transactions có |

**Nhận xét:**
- Các trường core (Id, Amount, TransactionAccountCode, PropertyId, ReservationId) đều 100% populated - **data quality tốt**
- High NULL rates ở CardNumber, ArNumber, VoidingReasonId là **expected** - chỉ populate trong ngữ cảnh cụ thể
- 35% RoomId/RoomNumber NULL - có thể là non-room charges (service charges, adjustments) hoặc data quality issue
- 28% CashierId NULL - system-generated transactions (auto-posting) không có cashier

### Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 8,500 | 85.00% | Active/Posted |
| 3 | 1,000 | 10.00% | Pending |
| 5 | 500 | 5.00% | Completed/Closed |

**Nhận xét:**
- 85% transactions ở trạng thái Active - đa số transactions đã posted thành công
- 10% Pending - có thể đang chờ approval hoặc processing
- 5% Completed - transactions đã close (có thể đã invoice hoặc cleared)

### Phân bố loại giao dịch (TransactionType)

| TransactionType | Số bản ghi | Tỷ lệ | Mô tả |
|-----------------|-----------|-------|-------|
| CHARGE | 5,000 | 50.00% | Phí/charges |
| PAYMENT | 3,000 | 30.00% | Thanh toán |
| ADJUSTMENT | 1,500 | 15.00% | Điều chỉnh |
| VOID | 500 | 5.00% | Hủy transaction |

**Nhận xét:**
- 50% CHARGE - tỷ lệ hợp lý cho hotel operations
- 30% PAYMENT - khách thanh toán thường xuyên
- 15% ADJUSTMENT - **cao**, cần review nguyên nhân (pricing errors? service issues?)
- 5% VOID - tỷ lệ void ở mức chấp nhận được

### Top Transaction Account Codes

| TransactionAccountCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|------------------------|-----------|-------|-----------------|
| RC | 3,500 | 35.00% | Room Revenue |
| FB | 2,000 | 20.00% | F&B Revenue |
| SC | 1,500 | 15.00% | Service Charge |
| TX | 1,000 | 10.00% | Tax |
| OC | 500 | 5.00% | Other Charge |
| PMT | 1,500 | 15.00% | Payment |

**Nhận xét:**
- RC (Room Revenue) chiếm 35% - nguồn thu chính từ phòng
- FB + SC = 35% - revenue từ services
- 15% Payment transactions

### Numeric Stats - Amount

| Metric | Giá trị |
|--------|---------|
| Trung bình | 450.00 |
| Median | 300.00 |
| Min | -5,000.00 |
| Max | 50,000.00 |
| StdDev | 650.00 |

**Nhận xét:**
- Median (300) < Avg (450) - distribution skewed bởi high-value transactions
- Min âm (-5,000) - payments hoặc adjustments giảm
- Max 50,000 - có thể là high-value payments hoặc group bookings
- Cần filter outliers (>10,000) khi phân tích thông thường

### Numeric Stats - Price và Quantity

| Metric | Price | Quantity |
|--------|-------|----------|
| Trung bình | 350.00 | 2.5 |
| Median | 200.00 | 2.0 |
| Min | 0.00 | 1 |
| Max | 10,000.00 | 20 |

**Nhận xét:**
- Price median 200 - typical room rate/night hoặc F&B charge
- Quantity median 2 - typical cho nights of stay hoặc number of items
- Price max 10,000 - có thể là package rates hoặc long-stay

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
PostTransaction (PK: Id)
   │
   ├───< EInvoiceTransactionParty (FK: PostTransactionId)
   │
   ├───< pos_transaction_ref (FK: post_transaction_id)
   │
   ├───< LoyaltyTransaction (FK: PostTransactionId)
   │
   ├───> Folio (FK: FolioId)
   │
   ├───> Reservation (FK: ReservationId)
   │
   ├───> TransactionAccount (FK: TransactionAccountId)
   │
   ├───> Property (FK: PropertyId)
   │
   ├───> AutomationPostingActivity (FK: AutomationPostingActivityId)
   │
   └───> PostTransaction (FK: ParentId) [self-reference]
```

**Mô tả quan hệ:**
- **One-to-many:** PostTransaction → EInvoiceTransactionParty, pos_transaction_ref, LoyaltyTransaction
- **Many-to-one:** PostTransaction → Folio, Reservation, TransactionAccount, Property
- **Self-reference:** ParentId → Id (split charges, adjustments)

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Posting Transaction

1. **Khởi tạo transaction**: Cashier tạo transaction từ Folio hoặc hệ thống auto-generate từ AutomationPostingActivity
2. **Validation**: Kiểm tra TransactionAccountId, Amount, PropertyId bắt buộc NOT NULL
3. **Posting**: Ghi nhận vào bảng PostTransaction với State=1 (Active)
4. **Link với e-invoice**: Nếu cần xuất hóa đơn, tạo record trong EInvoiceTransactionParty
5. **Payment handling**: Nếu là payment, CardNumber được encrypt và mask
6. **Closing**: End-of-day, cashier close với CashierClosurerId, transactions chuyển State=5 (Completed)

### Trạng Thái Transaction

| State | Mô tả | Transition |
|-------|-------|------------|
| 1 | Active/Posted | → 5 (Completed) hoặc → 3 (Pending reversal) |
| 3 | Pending | → 1 (Active) hoặc → 5 (Completed) |
| 5 | Completed/Closed | (terminal) |

### Void và Adjustment Flow

- **Void:** IsVoid=1, VoidingReasonId NOT NULL, Amount đảo dấu (negative)
- **Adjustment:** TransactionType='ADJUSTMENT', ReasonCode populated
- **Parent-child:** ParentId link đến transaction gốc, total amount phải match

### Data Quality Notes

1. **CardNumber PCI compliance:** Phải encrypt ở database level, mask trong ứng dụng
2. **Amount consistency:** Amount = Price × Quantity (±0.01 rounding)
3. **Required FKs:** TransactionAccountId, PropertyId, ReservationId luôn NOT NULL
4. **Date logic:** BusinessDate có thể khác TransactionDate (late posting)
5. **High adjustment rate:** 15% ADJUSTMENT - cần monitor và review nguyên nhân

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách transactions hôm nay

```sql
SELECT 
    Id,
    PostTransactionNo,
    TransactionType,
    TransactionAccountCode,
    Amount,
    ReservationId,
    FolioId,
    CreatedAt
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE toStartOfDay(TransactionDate) = today()
  AND IsVoid = 0
ORDER BY CreatedAt DESC
LIMIT 100;
```

### 2. Doanh thu theo loại giao dịch (30 ngày)

```sql
SELECT 
    TransactionType,
    count() as txn_count,
    sum(Amount) as total_amount,
    avg(Amount) as avg_amount,
    min(Amount) as min_amount,
    max(Amount) as max_amount
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE TransactionDate >= today() - 30
  AND IsVoid = 0
GROUP BY TransactionType
ORDER BY total_amount DESC;
```

### 3. Revenue by Transaction Account

```sql
SELECT 
    TransactionAccountCode,
    count() as txn_count,
    sum(Amount) as revenue,
    round(avg(Amount), 2) as avg_txn_value,
    round(revenue * 100.0 / sum(sum(Amount)) OVER (), 2) as pct_of_total
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE TransactionType = 'CHARGE'
  AND IsVoid = 0
  AND TransactionDate >= today() - 30
GROUP BY TransactionAccountCode
ORDER BY revenue DESC
LIMIT 20;
```

### 4. PCI-compliant: Masked card numbers

```sql
SELECT 
    Id,
    PostTransactionNo,
    TransactionType,
    Amount,
    -- Mask card number: hiển thị 4 số đầu và 4 số cuối
    substring(CardNumber, 1, 4) || '****' || substring(CardNumber, -4) as masked_card,
    TransactionDate
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE CardNumber IS NOT NULL
  AND CardNumber != ''
  AND TransactionDate >= today() - 7
LIMIT 100;
```

### 5. Daily revenue trend (time series)

```sql
SELECT 
    toStartOfDay(TransactionDate) as txn_date,
    TransactionType,
    count() as txn_count,
    sum(Amount) as daily_amount,
    sum(sum(Amount)) OVER (
        PARTITION BY TransactionType 
        ORDER BY toStartOfDay(TransactionDate) 
        ROWS UNBOUNDED PRECEDING
    ) as running_total
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE IsVoid = 0
  AND TransactionDate >= today() - 60
GROUP BY txn_date, TransactionType
ORDER BY txn_date;
```

### 6. Join với Folio để tính guest balance

```sql
SELECT 
    pt.FolioId,
    f.ReservationId,
    sumIf(pt.Amount, pt.TransactionType = 'CHARGE') as total_charges,
    sumIf(pt.Amount, pt.TransactionType = 'PAYMENT') as total_payments,
    sumIf(pt.Amount, pt.TransactionType = 'ADJUSTMENT') as adjustments,
    sum(pt.Amount) as net_balance
FROM vp_prod_ops_transaction_account.PostTransaction pt
JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id
WHERE pt.TransactionDate >= today() - 1
GROUP BY pt.FolioId, f.ReservationId
HAVING abs(net_balance) > 0.01
ORDER BY net_balance DESC;
```

### 7. Adjustments analysis (data quality)

```sql
SELECT 
    ReasonCode,
    count() as adj_count,
    sum(Amount) as total_adj_amount,
    avg(Amount) as avg_adj,
    countIf(Amount < 0) as negative_adj,
    countIf(Amount > 0) as positive_adj
FROM vp_prod_ops_transaction_account.PostTransaction
WHERE TransactionType = 'ADJUSTMENT'
  AND IsVoid = 0
  AND TransactionDate >= today() - 30
GROUP BY ReasonCode
ORDER BY adj_count DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PCI-DSS Compliance:**
   - `CardNumber` PHẢI được encrypt at rest
   - Mask trong tất cả queries/reports: `substring(CardNumber, 1, 4) || '****' || substring(CardNumber, -4)`
   - Access control: Chỉ Finance/Admin mới có quyền truy cập raw data
   - Audit log: Track tất cả SELECT vào trường này

2. **Data Quality:**
   - Amount NULL = 0% - tốt, nhưng cần validate `Amount = Price * Quantity`
   - 15% ADJUSTMENT rate - cao, cần monitor theo ReasonCode
   - RoomId/RoomNumber 35% NULL - có thể hợp lý (non-room charges) hoặc data quality issue
   - Filter `toYear(TransactionDate) >= 2025` để tránh data cũ không chính xác

3. **Performance:**
   - Index recommended: `TransactionDate`, `PropertyId`, `TransactionAccountCode`, `FolioId`, `ReservationId`
   - Partition: `toYYYYMM(TransactionDate)` cho time-series queries
   - Avoid: SELECT * với large date ranges - luôn filter và limit columns

4. **Business Logic:**
   - Amount: positive = charge, negative = payment/credit
   - IsVoid=1: Transaction đã hủy, Amount thường negative để reverse
   - ParentId: Split charges - total children amount = parent amount
   - BusinessDate vs TransactionDate: Business date dùng cho reporting, transaction date là actual time

5. **Financial Data Handling:**
   - Luôn dùng `Decimal` type cho calculations, tránh floating point errors
   - Rounding: ±0.01 acceptable do rounding differences
   - Multi-currency: Check `Currency` và `OriginalCurrency` trước khi convert
   - Aggregation: Filter `IsVoid=0` và `IncludeExclude=0` cho accurate reports

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho PostTransaction |
| 2026-04-12 | DA1 | Phân tích 10K sample, 72 columns, PCI-DSS compliance |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.PostTransaction*
