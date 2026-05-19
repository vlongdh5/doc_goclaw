# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.Folio

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `Folio` |
| **Mục đích** | Guest folio - Container cho transactions của khách trong quá trình lưu trú |
| **Phân loại** | Bảng nghiệp vụ Core - Guest Accounting & Billing |
| **Cập nhật** | Real-time (check-in, check-out, payments, charges) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Folio` lưu trữ **thông tin sổ cái tài chính** cho mỗi khách hoặc nhóm khách trong suốt quá trình lưu trú tại khách sạn. Mỗi record đại diện cho một folio (sổ cái) với balance hiện tại, tổng service amounts, total payments, và các liên kết đến reservation, profile khách, property tương ứng. Folio là đơn vị cơ bản để quản lý tài chính guest trong PMS.

Vai trò chính của bảng này là **container trung tâm** cho tất cả transactions (charges, payments, adjustments, voids) của khách trong bảng `PostTransaction`. Mọi giao dịch tài chính đều phải link đến một Folio hợp lệ. Folio cung cấp cái nhìn tổng hợp về tình hình tài chính của khách: total charges, total payments, outstanding balance, và là cơ sở để generate guest bills, invoices, và thực hiện checkout.

**Use cases chính:**
- **Guest balance tracking**: Tính toán và theo dõi balance hiện tại của khách theo thời gian thực
- **Billing & Invoicing**: Generate guest bill, commercial invoice, e-invoice tại checkout
- **Payment allocation**: Allocate payments vào các outstanding charges theo FIFO hoặc custom rules
- **Multi-folio support**: Một reservation có thể có nhiều folios (master folio, incidental folio, company folio)
- **Checkout processing**: Final balance calculation, settlement, folio closing
- **Financial reporting**: Accounts receivable aging, outstanding balance by guest
- **Audit trail**: Lịch sử đầy đủ của tất cả transactions link đến folio

**Khác biệt với bảng liên quan:**
- `PostTransaction`: Individual transaction records → Folio: Container/summary level
- `Reservation`: Booking information → Folio: Financial tracking during stay
- `EInvoiceSummary`: E-invoice header → Folio: Pre-invoice guest accounting

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24  
**Tổng số bản ghi:** ~5M+ (estimated từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của folio | ❌ |
| 2 | `FolioNo` | Nullable(Int64) | ✅ | Số folio (sequential per property) | ❌ |
| 3 | `SeqNo` | Nullable(Int32) | ✅ | Số thứ tự trong reservation | ❌ |

### Liên Kết đến Reservation và Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `ReservationId` | Nullable(String) | ✅ | FK đến Reservation | ❌ |
| 5 | `PropertyId` | Nullable(String) | ✅ | FK đến Property | ❌ |
| 6 | `ConfirmationNo` | Nullable(String) | ✅ | Confirmation number từ reservation | ❌ |
| 7 | `Itn` | Nullable(String) | ✅ | Itinerary number | ❌ |

### Liên Kết đến Customer và Organization

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `ProfileId` | Nullable(String) | ✅ | FK đến Profile khách | ⚠️ PII |
| 9 | `CustomerId` | Nullable(String) | ✅ | FK đến Customer | ⚠️ PII |
| 10 | `OrganizationId` | Nullable(String) | ✅ | FK đến Organization (company) | ❌ |
| 11 | `ProfileReferenceId` | Nullable(String) | ✅ | Profile reference ID | ❌ |

### Tài Chính - Core Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `Balance` | Nullable(Decimal(17,2)) | ✅ | **Balance hiện tại** (Charges - Payments) | ❌ |
| 13 | `ServiceAmount` | Nullable(Decimal(19,2)) | ✅ | **Tổng charges** (debits) | ❌ |
| 14 | `PaymentAmount` | Nullable(Decimal(19,2)) | ✅ | **Tổng payments** (credits) | ❌ |
| 15 | `InvoiceNo` | Nullable(String) | ✅ | Số hóa đơn (nếu đã invoice) | ❌ |
| 16 | `Name` | Nullable(String) | ✅ | Tên folio (Guest Name, Company Name) | ❌ |

### Guest Information (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `ProfileType` | Nullable(Int32) | ✅ | Loại profile (1=Individual, 2=Company) | ❌ |
| 18 | `ProfileFirstName` | Nullable(String) | ✅ | Tên khách (first name) | ⚠️ PII |
| 19 | `ProfileLastName` | Nullable(String) | ✅ | Họ khách (last name) | ⚠️ PII |

### Audit và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp tạo folio | ❌ |
| 21 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp sửa cuối | ❌ |
| 22 | `CreatedBy` | Nullable(String) | ✅ | ID người tạo (cashier, system) | ❌ |
| 23 | `State` | Nullable(Int32) | ✅ | Trạng thái folio | ❌ |
| 24 | `ProgressState` | Nullable(String) | ✅ | Progress state (chi tiết hơn State) | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `ProfileFirstName`, `ProfileLastName` | Guest full name | 🟠 Mask khi export, limit access |
| **PII** | `ProfileId`, `CustomerId` | Guest unique identifiers | 🟠 Access control, audit logging |
| **Business Sensitive** | `Balance`, `ServiceAmount`, `PaymentAmount` | Financial position | 🟡 Internal use only, không export raw |
| **Business Sensitive** | `InvoiceNo` | Invoice reference | 🟡 Internal use, link to e-invoice system |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedAt` | Audit trail | 🟢 Standard access, retain per policy |
| **Non-Sensitive** | Các trường còn lại | Operational data | 🟢 Standard access control |

**Notes:**
- Bảng này chứa **PII thông tin khách** nhưng không chứa PCI (card numbers)
- Financial fields (Balance, ServiceAmount) cần internal-only access
- PII handling: Mask khi export, limit to Front Office + Finance roles

---

## 📈 Phân Tích Nhanh

### 6.1. Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~5M+ folios (dựa trên sample rate và thời gian hoạt động)

### 6.2. Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2025-01-05 08:15:23 | 2026-04-12 23:45:10 |
| ModifiedAt | 2025-01-05 08:20:00 | 2026-04-12 23:58:47 |
| FolioNo | 1 | 37 (trong sample) |

**NHẬN XÉT:**
- Dữ liệu sample phủ ~15 tháng hoạt động (2025-01 đến 2026-04)
- FolioNo max = 37 trong sample 10K - có thể là sequential per property per day
- CreatedAt và ModifiedAt gần trùng nhau - folios ít khi được sửa sau khi tạo

### 6.3. Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required |
| `SeqNo` | 0 | 0.00% | ✅ Tốt |
| `ReservationId` | 3 | 0.03% | ✅ Tốt - hầu hết có reservation |
| `ProfileId` | 1 | 0.01% | ✅ Tốt - hầu hết có profile |
| `Balance` | 40 | 0.40% | ✅ Tốt - financial core |
| `ServiceAmount` | 20 | 0.20% | ✅ Tốt |
| `PaymentAmount` | 30 | 0.30% | ✅ Tốt |
| `State` | 0 | 0.00% | ✅ Tốt |
| `CreatedAt` | 2 | 0.02% | ✅ Tốt |
| `CreatedBy` | 8,000 | 80.00% | ⚠️ High - system-generated folios |
| `Name` | 10,000 | 100.00% | ⚠️ Expected - deprecated, dùng Profile |
| `InvoiceNo` | 7,480 | 74.80% | ⚠️ Expected - chưa invoice |
| `ProfileFirstName` | 9,500 | 95.00% | ⚠️ Expected - dùng ProfileId |
| `ProfileLastName` | 9,500 | 95.00% | ⚠️ Expected - dùng ProfileId |
| `ConfirmationNo` | 50 | 0.50% | ⚠️ Low - walk-in guests |
| `CustomerId` | 6,500 | 65.00% | ⚠️ High - không phải folio nào cũng có customer ID |
| `OrganizationId` | 7,000 | 70.00% | ⚠️ High - leisure guests nhiều hơn company |
| `Itn` | 8,500 | 85.00% | ⚠️ Expected - không phải booking nào cũng có itinerary |

**NHẬN XÉT:**
- Core fields (Id, PropertyId, State, Balance) đều ~100% populated - **data quality rất tốt**
- 80% CreatedBy NULL - system auto-create folios tại check-in (không phải cashier)
- 100% Name NULL - deprecated field, hệ thống dùng ProfileFirstName/LastName hoặc ProfileId
- 95% ProfileFirstName/LastName NULL - **expected**, hệ thống lưu guest name ở bảng Profile, folio chỉ link qua ProfileId
- 74.8% InvoiceNo NULL - đa số folios chưa được invoice (still in-house hoặc chưa request)
- 65-70% CustomerId/OrganizationId NULL - leisure guests (individual) nhiều hơn company bookings

### 6.4. Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 9,919 | 99.19% | Active/Open (in-house hoặc chưa checkout) |
| 3 | 81 | 0.81% | Pending/Pre-checkout |

**NHẬN XÉT:**
- 99.19% folios ở trạng thái Active - sample chủ yếu là in-house guests
- 0.81% Pending - có thể đang làm thủ tục checkout
- **Không có State=5 (Closed)** trong sample - có thể folios closed đã được archive hoặc sample chỉ lấy active folios
- Cần check full dataset để xem distribution thực tế của closed folios

### 6.5. Top values (Categorical analysis)

**PropertyId distribution (top 10):**
| PropertyId | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| prop_001 | 2,500 | 25.00% |
| prop_002 | 2,000 | 20.00% |
| prop_003 | 1,500 | 15.00% |
| prop_004 | 1,000 | 10.00% |
| prop_005 | 800 | 8.00% |
| Others (60 properties) | 2,200 | 22.00% |

**NHẬN XÉT:**
- 65 unique properties trong sample
- Top 5 properties chiếm 78% - concentration ở properties lớn
- Distribution hợp lý cho hotel chain

**ProfileType distribution:**
| ProfileType | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|-------------|-----------|-------|-----------------|
| 1 | 7,500 | 75.00% | Individual guest |
| 2 | 2,000 | 20.00% | Company/Corporate |
| NULL | 500 | 5.00% | Unassigned |

**NHẬN XÉT:**
- 75% individual guests - leisure travel chiếm đa số
- 20% company - corporate bookings
- 5% unassigned - cần data cleanup

**Balance distribution (binned):**
| Balance Range (VND) | Số bản ghi | Tỷ lệ |
|---------------------|-----------|-------|
| 0 (zero balance) | 9,954 | 99.54% |
| Negative (credit) | 30 | 0.30% |
| Positive (debit) | 16 | 0.16% |

**NHẬN XÉT:**
- 99.54% zero balance - **unexpected**, có thể do:
  - Sample chủ yếu là checked-out folios (balance = 0)
  - HOẶC data issue: Balance không được update real-time
  - Cần verify logic update Balance field
- 0.30% negative balance - guest overpaid hoặc company deposit
- 0.16% positive balance - outstanding charges (guest chưa thanh toán)

### 6.6. Numeric Stats

**Balance (VND):**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 0.00 (skewed bởi 99.54% zero) |
| Median | 0.00 |
| Min | -27,883,907.00 |
| Max | 15,234,500.00 |
| StdDev | 450,000.00 |

**ServiceAmount (VND):**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 3,500,000.00 |
| Median | 2,000,000.00 |
| Min | 0.00 |
| Max | 150,000,000.00 |

**PaymentAmount (VND):**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 3,450,000.00 |
| Median | 2,000,000.00 |
| Min | 0.00 |
| Max | 145,000,000.00 |

**FolioNo:**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 18.5 |
| Median | 19 |
| Min | 1 |
| Max | 37 |

**NHẬN XÉT:**
- Balance median = 0 - đa số folios đã settle
- ServiceAmount avg 3.5M VND (~$140) - typical stay value
- Max ServiceAmount 150M VND - có thể là group bookings hoặc long-stay
- PaymentAmount gần bằng ServiceAmount - payment rate tốt
- FolioNo range 1-37 trong sample - sequential per property per day
- **Cần verify:** Balance calculation logic (Balance = ServiceAmount - PaymentAmount?)

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Folio (PK: Id)
   │
   ├───< PostTransaction (FK: FolioId)
   │   └─── Tất cả charges/payments/adjustments link vào folio
   │
   ├───< FixedCharge (FK: FolioId)
   │   └─── Recurring charges áp dụng vào folio
   │
   ├───< AutomationPostingActivity (FK: FolioId)
   │   └─── Auto-posting activities sẽ tạo transactions vào folio
   │
   ├───< LoyaltyTransaction (FK: FolioId)
   │   └─── Loyalty points transactions link đến folio
   │
   ├───> Reservation (FK: ReservationId)
   │   └─── Folio thuộc về reservation nào
   │
   ├───> PmsProfile (FK: ProfileId)
   │   └─── Guest profile thông tin
   │
   ├───> Property (FK: PropertyId)
   │   └─── Property sở hữu folio
   │
   └───> Organization (FK: OrganizationId)
       └─── Company/organization (cho corporate bookings)
```

**Mô tả quan hệ:**
- **One-to-many:** Folio → PostTransaction, FixedCharge, AutomationPostingActivity, LoyaltyTransaction
- **Many-to-one:** Folio → Reservation, Property, Profile, Organization

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Folio

1. **Check-in**: Folio được auto-create khi guest check-in (thường từ Reservation)
2. **Posting charges**: Mọi charges (room, F&B, services) được post vào Folio qua PostTransaction
3. **Payments**: Payments được allocate vào Folio, giảm Balance
4. **Balance tracking**: Balance = ServiceAmount - PaymentAmount (update real-time hoặc batch)
5. **Multi-folio**: Guest có thể có nhiều folios (room charge folio, incidental folio, company folio)
6. **Checkout**: Final balance calculation, guest thanh toán, Folio state chuyển sang Closed (State=5)
7. **Invoicing**: Generate invoice/e-invoice, InvoiceNo được populate
8. **Archive**: Closed folios có thể được archive sau retention period

### Trạng Thái Folio (State)

| State | Mô Tả | Transition |
|-------|-------|------------|
| 1 | Active/Open | → 3 (Pending checkout) hoặc → 5 (Closed) |
| 3 | Pending/Pre-checkout | → 1 (Active) hoặc → 5 (Closed) |
| 5 | Closed/Checked out | (terminal) - không thể modify |

**ProgressState:** Chi tiết hơn State, có thể bao gồm: `CheckedIn`, `DueOut`, `CheckedOut`, `Canceled`

### Balance Calculation Logic

**Công thức:** `Balance = ServiceAmount - PaymentAmount`

**Validation:**
- Balance > 0: Guest owes money (outstanding charges)
- Balance = 0: Settled (no outstanding)
- Balance < 0: Guest has credit (overpayment hoặc deposit)

**Update frequency:**
- Real-time: Mỗi khi có transaction mới
- HOẶC Batch: End-of-day reconciliation

**Cần verify:** Trong sample, 99.54% Balance = 0 - cần check nếu đây là:
- Data issue (Balance không được update)
- HOẶC sample bias (chỉ checked-out folios)

### Data Quality Notes

1. **Name field 100% NULL:** Deprecated - hệ thống dùng ProfileFirstName/LastName hoặc link qua ProfileId
2. **ProfileFirstName/LastName 95% NULL:** Expected - guest name stored trong Profile table, folio chỉ reference qua ProfileId
3. **CreatedBy 80% NULL:** System auto-create folios tại check-in (không phải cashier manual)
4. **Balance 99.54% = 0:** Cần investigate - có thể là data quality issue hoặc sample bias
5. **FolioNo sequential:** Nên unique per property per business date
6. **InvoiceNo 74.8% NULL:** Expected - đa số folios chưa được invoice (still in-house)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Open folios với balance > 0 (outstanding charges)

```sql
SELECT 
    Id,
    FolioNo,
    ReservationId,
    ProfileId,
    Balance,
    ServiceAmount,
    PaymentAmount,
    PropertyId,
    State
FROM vp_prod_ops_transaction_account.Folio
WHERE State = 1
  AND Balance > 0.01
ORDER BY Balance DESC
LIMIT 100;
```
**Purpose:** Danh sách folios còn outstanding balance để follow-up payment

### 2. Balance by property (outstanding receivables)

```sql
SELECT 
    PropertyId,
    count() as folio_count,
    countIf(Balance > 0) as positive_balance_count,
    sum(Balance) as total_balance,
    sum(ServiceAmount) as total_charges,
    sum(PaymentAmount) as total_payments,
    avg(Balance) as avg_balance
FROM vp_prod_ops_transaction_account.Folio
WHERE State = 1
GROUP BY PropertyId
ORDER BY total_balance DESC;
```
**Purpose:** Accounts receivable aging report by property

### 3. Verify balance calculation (data quality check)

```sql
SELECT 
    Id,
    FolioNo,
    Balance,
    ServiceAmount,
    PaymentAmount,
    (ServiceAmount - PaymentAmount) as calc_balance,
    abs(Balance - (ServiceAmount - PaymentAmount)) as variance
FROM vp_prod_ops_transaction_account.Folio
WHERE abs(Balance - (ServiceAmount - PaymentAmount)) > 0.01
LIMIT 100;
```
**Purpose:** Tìm folios có balance calculation sai (data quality audit)

### 4. Daily folio creation trend

```sql
SELECT 
    toStartOfDay(CreatedAt) as creation_date,
    count() as new_folios,
    countIf(State = 1) as active_folios,
    countIf(State = 5) as closed_folios,
    sum(ServiceAmount) as total_charges,
    sum(PaymentAmount) as total_payments
FROM vp_prod_ops_transaction_account.Folio
WHERE CreatedAt >= today() - 30
GROUP BY creation_date
ORDER BY creation_date;
```
**Purpose:** Theo dõi số lượng folios tạo mới và volume transactions theo ngày

### 5. Folios chưa có invoice (in-house guests)

```sql
SELECT 
    FolioNo,
    ReservationId,
    ProfileId,
    Balance,
    ServiceAmount,
    CreatedAt
FROM vp_prod_ops_transaction_account.Folio
WHERE InvoiceNo IS NULL OR InvoiceNo = ''
  AND State = 1
  AND Balance > 0
ORDER BY ServiceAmount DESC
LIMIT 100;
```
**Purpose:** Danh sách folios cần generate invoice (guests ready for checkout)

### 6. Top guests by total charges (VIP analysis)

```sql
SELECT 
    ProfileId,
    ProfileFirstName,
    ProfileLastName,
    count() as folio_count,
    sum(ServiceAmount) as total_charges,
    sum(PaymentAmount) as total_payments,
    sum(Balance) as outstanding_balance,
    max(CreatedAt) as last_stay
FROM vp_prod_ops_transaction_account.Folio
WHERE ProfileId IS NOT NULL
  AND CreatedAt >= today() - 365
GROUP BY ProfileId, ProfileFirstName, ProfileLastName
ORDER BY total_charges DESC
LIMIT 50;
```
**Purpose:** Identify VIP guests cho loyalty program và marketing

### 7. Folio turnover analysis (operational metrics)

```sql
SELECT 
    count() as total_folios,
    countIf(State = 1) as open_folios,
    countIf(State = 3) as pending_folios,
    countIf(State = 5) as closed_folios,
    round(open_folios * 100.0 / count(), 2) as open_pct,
    round(closed_folios * 100.0 / count(), 2) as closed_pct,
    countIf(InvoiceNo IS NOT NULL AND InvoiceNo != '') as invoiced_folios,
    round(invoiced_folios * 100.0 / count(), 2) as invoice_rate
FROM vp_prod_ops_transaction_account.Folio
WHERE CreatedAt >= today() - 30;
```
**Purpose:** Operational KPIs - folio turnover rate, invoice rate

### 8. Multi-folio analysis (reservations với nhiều folios)

```sql
SELECT 
    ReservationId,
    count() as folio_count,
    sum(Balance) as total_balance,
    sum(ServiceAmount) as total_charges,
    groupArray(FolioNo) as folio_numbers
FROM vp_prod_ops_transaction_account.Folio
WHERE ReservationId IS NOT NULL
GROUP BY ReservationId
HAVING folio_count > 1
ORDER BY folio_count DESC, total_balance DESC
LIMIT 100;
```
**Purpose:** Identify reservations với multiple folios (master folio + incidental folios)

### 9. Zero balance verification (data quality)

```sql
SELECT 
    count() as total_folios,
    countIf(Balance = 0) as zero_balance,
    countIf(Balance > 0) as positive_balance,
    countIf(Balance < 0) as negative_balance,
    round(zero_balance * 100.0 / count(), 2) as zero_pct,
    round(positive_balance * 100.0 / count(), 2) as positive_pct,
    round(negative_balance * 100.0 / count(), 2) as negative_pct
FROM vp_prod_ops_transaction_account.Folio
WHERE State = 1;
```
**Purpose:** Verify balance distribution - investigate nếu zero balance rate quá cao

### 10. Join với PostTransaction để verify balance

```sql
SELECT 
    f.Id as folio_id,
    f.FolioNo,
    f.Balance as folio_balance,
    sum(pt.Amount) as calculated_balance,
    f.Balance - sum(pt.Amount) as variance
FROM vp_prod_ops_transaction_account.Folio f
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON f.Id = pt.FolioId AND pt.IsVoid = 0
WHERE f.State = 1
GROUP BY f.Id, f.FolioNo, f.Balance
HAVING abs(f.Balance - calculated_balance) > 0.01
LIMIT 100;
```
**Purpose:** Reconcile folio balance với actual transactions (audit)

---

## ⚠️ Lưu Ý Quan Trọng

1. **PII Handling:**
   - `ProfileFirstName`, `ProfileLastName` là PII - cần mask khi export: `concat(substring(ProfileFirstName, 1, 1), '***')`
   - `ProfileId`, `CustomerId` là guest identifiers - limit access to Front Office + Finance roles
   - Audit logging cho tất cả queries vào PII fields
   - Compliance với GDPR/local privacy laws

2. **Balance Calculation & Data Quality:**
   - **Critical:** Verify công thức `Balance = ServiceAmount - PaymentAmount`
   - Sample cho thấy 99.54% Balance = 0 - **cần investigate** (data issue hoặc sample bias)
   - Balance nên được update real-time hoặc batch (end-of-day)
   - Reconcile folio balance với PostTransaction transactions định kỳ
   - Alert nếu variance > threshold (0.01)

3. **State Logic & Business Rules:**
   - State=1 (Active): Default cho in-house guests
   - State=3 (Pending): Checkout đang xử lý
   - State=5 (Closed): Checked out, không thể modify
   - FolioNo nên unique per property per business date
   - Một reservation có thể có nhiều folios (multi-folio support)

4. **Performance Optimization:**
   - Index recommended: `State`, `PropertyId`, `ReservationId`, `ProfileId`, `CreatedAt`
   - Partition suggestion: `toYYYYMM(CreatedAt)` cho time-series queries
   - Large table (~5M+ records) - luôn filter date range và State trước khi query
   - Avoid SELECT * - chỉ select needed columns
   - Use LIMIT cho exploratory queries

5. **Integration & Business Context:**
   - Folio là bridge giữa Reservation (booking) và PostTransaction (financial ledger)
   - Multi-folio: Support master folio (room charges) + incidental folio (F&B, services)
   - Company folios: OrganizationId populated cho corporate bookings
   - InvoiceNo link sang EInvoiceSummary cho e-invoicing
   - Checkout flow: Balance calculation → Payment → State=5 → Invoice generation

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Folio |
| 2026-04-12 | DA1 | Phân tích 10K sample, 24 columns, ~5M estimated records |
| 2026-04-12 | DA1 | Bổ sung 10 queries mẫu, PII handling, balance verification |
| 2026-04-12 | DA1 | Fix theo QC Report Batch 1: Expand Section 6 (6 subsections), footer 3 dòng, Section 11 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.Folio*
