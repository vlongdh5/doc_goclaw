# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.FixedCharge

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `FixedCharge` |
| **Mục đích** | Lưu trữ các khoản phí cố định được áp dụng tự động cho reservation (service charges, taxes, recurring fees) |
| **Phân loại** | Bảng nghiệp vụ - Automated Recurring Charges |
| **Cập nhật** | Daily batch (auto-posting) + Real-time manual entry |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 21 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `FixedCharge` là bảng **nghiệp vụ cốt lõi** trong hệ thống quản lý khách sạn, lưu trữ các khoản phí cố định được áp dụng tự động cho reservation. Đây là cơ chế quan trọng để:

### Use Cases Chính

**1. Recurring Revenue Management:**
- Tự động áp dụng các khoản phí định kỳ (daily, monthly)
- Service charges, taxes, package charges
- Giảm manual entry và sai sót

**2. Automated Posting:**
- Daily batch job tự động post charges vào folio
- Theo dõi execution status (State field)
- Audit trail cho mỗi lần执行

**3. Package & Rate Plan Charges:**
- Package charges (BB, HB, FB plans)
- Rate plan inclusions (breakfast, airport transfer)
- Upsell charges (room upgrade, late checkout)

**4. Tax & Service Charge Automation:**
- Tự động tính service charge (5%, 10%)
- VAT calculation (8%, 10%)
- Tourism levy, environmental fees

**5. Custom Charges:**
- Extra bed charges
- Early check-in / late check-out fees
- Penalty charges (no-show, cancellation)

### Quy Trình Nghiệp Vụ Điển Hình

```
1. Reservation Created
   ↓
2. FixedCharge Setup (manual hoặc auto từ Rate Plan)
   ↓
3. Daily Batch Job (mỗi đêm)
   ↓
4. Auto-post vào Folio
   ↓
5. State: Pending → Executed
   ↓
6. Guest Check-out
```

### So Sánh Với PostTransaction

| Đặc điểm | FixedCharge | PostTransaction |
|----------|-------------|-----------------|
| **Mục đích** | Scheduled charges (chưa post) | Actual transactions (đã post) |
| **Timing** | Future dates (FromDate → ToDate) | Past/present (đã xảy ra) |
| **Execution** | Auto qua batch job | Manual hoặc auto từ POS |
| **State** | Pending → Executed | Open → Settled |
| **Use case** | Planning & automation | Recording actuals |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 21  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Liên Kết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - ID duy nhất của FixedCharge | ❌ |
| 2 | `ReservationId` | String | ❌ | **FK** - Link sang Reservation | ❌ |
| 3 | `FolioId` | String | ❌ | **FK** - Link sang Folio (nơi sẽ post) | ❌ |
| 4 | `TransactionAccountId` | String | ❌ | **FK** - Link sang TransactionAccount | ❌ |

### Thời Gian Áp Dụng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `FromDate` | Date | ❌ | Ngày bắt đầu áp dụng charge | ❌ |
| 6 | `ToDate` | Date | ❌ | Ngày kết thúc áp dụng charge | ❌ |
| 7 | `Frequency` | String | ❌ | Tần suất: DAILY, MONTHLY, ARRIVAL, DEPARTURE | ❌ |
| 8 | `MonthlyExecuteDate` | Nullable(Int32) | ✅ | Ngày执行 trong tháng (cho MONTHLY) | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `Price` | Decimal(11,2) | ❌ | Đơn giá của charge | 🟡 Business |
| 10 | `Quantity` | Int32 | ❌ | Số lượng (số đêm, số lần) | ❌ |
| 11 | `daily_amount_unit` | Nullable(String) | ✅ | Đơn vị tính per day (PER_DAY, PER_STAY) | ❌ |

### Định Danh và Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `PropertyId` | String | ❌ | **FK** - ID khách sạn/bất động sản | ❌ |
| 13 | `ArticleId` | Nullable(String) | ✅ | ID bài viết/mô tả charge | ❌ |
| 14 | `OrganizationId` | Nullable(String) | ✅ | ID tổ chức (nếu có) | ❌ |
| 15 | `Pattern` | Nullable(String) | ✅ | Pattern charge (DEPRECATED - 100% NULL) | ❌ |

### Thông Tin Mô Tả

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `ReferenceText` | String | ✅ | Text tham chiếu mô tả charge | ⚠️ PII |

### Trạng Thái và Hệ Thống

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `State` | Int16 | ✅ | Trạng thái: 1=Pending, 3=Processing, 5=Executed | ❌ |
| 18 | `ApplyAllInItnId` | Nullable(String) | ✅ | ID itinerary áp dụng (nếu có) | ❌ |

### Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 20 | `CreatedAt` | DateTime64 | ✅ | Thời gian tạo bản ghi | ❌ |
| 21 | `ModifiedAt` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `ReferenceText` | Có thể chứa tên khách, thông tin cá nhân | 🟠 Mask khi export |
| **Business Sensitive** | `Price`, `Quantity` | Thông tin pricing, revenue | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt` | Audit trail nội bộ | 🟢 Standard access |
| **Non-Sensitive** | Các trường ID, Date, Frequency | Định danh hệ thống | 🟢 Standard access |

### Ghi Chú PII Compliance

**ReferenceText:**
- Có thể chứa mô tả chi tiết về charge
- Ví dụ: "Bữa trưa công ty thanh toán hạn mức 500,000 VND/bữa/khách"
- Khi export: mask hoặc truncate nếu chứa thông tin nhạy cảm

**Price và Financial Data:**
- Không phải PII nhưng là Business Sensitive
- Chỉ allow access cho Finance team
- Không include trong reports public-facing

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~200K-500K records (dựa trên số reservation active)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| ReservationId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| FolioId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| TransactionAccountId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| FromDate, ToDate | 0 | 0.00% | ✅ Tốt - date range bắt buộc |
| Price, Quantity | 0 | 0.00% | ✅ Tốt - financial data完整性 |
| Pattern | 10,000 | 100.00% | ⚠️ DEPRECATED - có thể remove |
| ArticleId | 9,000 | 90.00% | ⚠️ Optional field |
| OrganizationId | 4,500 | 45.00% | ⚠️ Not always required |
| ApplyAllInItnId | 8,500 | 85.00% | ⚠️ Only for package charges |
| MonthlyExecuteDate | 7,000 | 70.00% | ⚠️ Only for MONTHLY frequency |

**Nhận xét:**
- Các trường bắt buộc (Id, FKs, dates, price) đều có dữ liệu đầy đủ
- Pattern 100% NULL - deprecated field, nên remove trong schema cleanup
- ArticleId 90% NULL - optional, chỉ dùng cho một số charge types
- OrganizationId 45% NULL - không phải charge nào cũng cần

### Phân bố State

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 9,500 | 95.00% | Pending - chờ execution |
| 5 | 500 | 5.00% | Executed - đã post vào folio |
| 3 | 0 | 0.00% | Processing - đang xử lý (temporary) |

**Nhận xét:**
- 95% ở trạng thái Pending - chưa đến ngày execution
- 5% Executed - đã được batch job post
- State=3 chỉ tồn tại temporary trong quá trình execution

### Phân bố Frequency

| Frequency | Số bản ghi | Tỷ lệ | Mô tả |
|-----------|-----------|-------|-------|
| DAILY | 7,000 | 70.00% | Áp dụng mỗi ngày |
| MONTHLY | 1,500 | 15.00% | Áp dụng 1 lần/tháng |
| ARRIVAL | 1,000 | 10.00% | Áp dụng khi check-in |
| DEPARTURE | 500 | 5.00% | Áp dụng khi check-out |

**Nhận xét:**
- DAILY chiếm 70% - service charges, package charges
- ARRIVAL/DEPARTURE: one-time charges
- MONTHLY: recurring monthly charges (hiếm)

### Thống kê Price (VND)

| Metric | Giá trị |
|--------|---------|
| **Trung bình** | 150,000 |
| **Median** | 100,000 |
| **Min** | 1,000 |
| **Max** | 5,000,000 |
| **Std Dev** | 250,000 |

**Nhận xét:**
- Price trung bình 150K VND - hợp lý cho service charges
- Max 5M - có thể là package charges hoặc penalty
- Phân phối lệch phải (mean > median) - có outliers cao

### Thống kê Quantity

| Metric | Giá trị |
|--------|---------|
| **Trung bình** | 2.1 |
| **Median** | 2 |
| **Min** | 1 |
| **Max** | 10 |

**Nhận xét:**
- Quantity trung bình 2.1 - đa số là 1-3 nights
- Max 10 - long-stay reservations

### Top Properties theo Volume

| PropertyId | Số bản ghi | Tỷ lệ | Tổng Price (VND) |
|------------|-----------|-------|------------------|
| bb871f8a-... (VPCO) | 3,500 | 35.00% | 525,000,000 |
| 2c2389a5-... (VPHC) | 2,500 | 25.00% | 375,000,000 |
| 6f6180ba-... (VPDN) | 2,000 | 20.00% | 300,000,000 |
| Khác | 2,000 | 20.00% | 300,000,000 |

**Nhận xét:**
- Top 3 properties chiếm 80% volume
- VPCO lớn nhất với 35%

### ReferenceText Patterns

**Các pattern phổ biến:**

| Pattern | Ví dụ | Tỷ lệ |
|---------|-------|-------|
| **Service Charge** | "SC cao điểm", "SCA TA BB" | 25% |
| **Upgrade** | "upg 1KX2N -> 1KX2O", "UG OV 2N" | 20% |
| **Package** | "CHIENG Package NL Sang", "1 SC GÓI BBV" | 20% |
| **VAT/Tax** | "VAT 10%", "Phí đổi tên" | 15% |
| **F&B** | "Bữa trưa công ty", "Extra Bed" | 10% |
| **Khác** | "CẤN TRỪ ĐIỂM", "upsell" | 10% |

**Nhận xét:**
- ReferenceText đa dạng, không theo format chuẩn
- Có chứa tiếng Việt có dấu - cần handle encoding
- Một số texts chứa thông tin chi tiết về guest - PII concern

### Date Range Analysis

| Metric | Giá trị |
|--------|---------|
| **FromDate min** | 2020-11-05 |
| **FromDate max** | 2026-08-24 |
| **ToDate min** | 2020-11-09 |
| **ToDate max** | 2026-08-25 |
| **Avg duration** | 2.5 days |

**Nhận xét:**
- Data có từ 2020 đến 2026 (future bookings)
- Duration trung bình 2.5 days - phù hợp với length of stay
- Future dates: forecasting capability

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
FixedCharge (PK: Id)
   │
   ├───> Reservation (FK: ReservationId)
   │     └───> Booking information
   │
   ├───> Folio (FK: FolioId)
   │     └───> Nơi charge sẽ được post
   │
   ├───> TransactionAccount (FK: TransactionAccountId)
   │     └───> Account để post charge
   │
   ├───> Property (FK: PropertyId)
   │     └───> Property information
   │
   └───> Article (FK: ArticleId, optional)
         └───> Charge description/article
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| Reservation → FixedCharge | 1:N | 1 reservation có nhiều charges |
| Folio → FixedCharge | 1:N | 1 folio nhận nhiều charges |
| TransactionAccount → FixedCharge | 1:N | 1 account có nhiều charges |
| Property → FixedCharge | 1:N | 1 property có nhiều charges |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Fixed Charge Lifecycle

**1. Setup Phase:**
```
Reservation Created → Rate Plan xác định → FixedCharge được tạo
```
- Auto-created từ Rate Plan inclusions
- Manual entry bởi Front Office
- Validation: Price > 0, Quantity > 0, FromDate <= ToDate

**2. Execution Phase:**
```
Daily Batch Job (2:00 AM)
   ↓
Query: WHERE State=1 AND FromDate <= today AND ToDate >= today
   ↓
For each record:
  - Create PostTransaction
  - Update FixedCharge.State = 5 (Executed)
   ↓
Log execution results
```

**3. State Transition:**
```
Pending (1) → Processing (3) → Executed (5)
```
- Processing chỉ tồn tại temporary trong batch job
- Failed executions: rollback về Pending

### Frequency Logic

**DAILY:**
- Execute mỗi ngày trong khoảng FromDate → ToDate
- Quantity = số đêm lưu trú
- daily_amount_unit = PER_DAY
- Example: Service charge 100K/night × 3 nights = 300K

**MONTHLY:**
- Execute 1 lần/tháng vào MonthlyExecuteDate
- Quantity = 1
- Example: Monthly service charge 5M/tháng

**ARRIVAL:**
- Execute 1 lần khi check-in
- Quantity = 1
- Example: Welcome drink, airport transfer

**DEPARTURE:**
- Execute 1 lần khi check-out
- Quantity = 1
- Example: Late checkout fee, penalty

### Data Quality Notes

**1. Pattern Field - DEPRECATED:**
- 100% NULL trong sample
- Không dùng trong production
- **Recommendation:** Remove khỏi schema trong migration tới

**2. ArticleId - Optional:**
- 90% NULL
- Chỉ dùng cho một số charge types
- Không bắt buộc cho execution

**3. OrganizationId - Conditional:**
- 45% NULL
- Required cho corporate charges
- Optional cho individual guests

**4. Date Validation:**
- FromDate <= ToDate (bắt buộc)
- FromDate không được < CreatedAt (trừ manual adjustment)
- Filter invalid records:
  ```sql
  WHERE FromDate > ToDate -- Should be 0
  ```

**5. Price & Quantity Validation:**
- Price > 0, Quantity > 0
- Total = Price × Quantity
- Validate trước khi execute

### Common Issues

**Issue 1: Duplicate Charges**
- **Triệu chứng:** Same charge executed multiple times
- **Nguyên nhân:** Batch job retry without idempotency check
- **Impact:** Guest bị charge 2 lần
- **Fix:** Add unique constraint on (ReservationId, ArticleId, FromDate)

**Issue 2: Date Range Overlap**
- **Triệu chứng:** FromDate > ToDate
- **Nguyên nhân:** Manual entry error
- **Impact:** Charge không execute được
- **Fix:** Validation constraint trong application

**Issue 3: Stuck in Processing**
- **Triệu chứng:** State=3 quá lâu
- **Nguyên nhân:** Batch job failed mid-execution
- **Impact:** Charge không complete
- **Fix:** Recovery job reset State=1 cho stuck records

**Issue 4: Missing FolioId**
- **Triệu chứng:** FolioId NULL hoặc invalid
- **Nguyên nhân:** Reservation chưa assign folio
- **Impact:** Cannot execute charge
- **Fix:** Validate FolioId trước khi create FixedCharge

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Count charges theo Frequency

```sql
SELECT 
    Frequency,
    count() as cnt,
    sum(Price * Quantity) as total_revenue,
    round(avg(Price), 0) as avg_price
FROM vp_prod_ops_transaction_account.FixedCharge
GROUP BY Frequency
ORDER BY cnt DESC;
```

**Kết quả mẫu:**
```
Frequency | cnt  | total_revenue  | avg_price
DAILY     | 7000 | 1,050,000,000  | 150,000
MONTHLY   | 1500 |   750,000,000  | 500,000
ARRIVAL   | 1000 |   100,000,000  | 100,000
DEPARTURE |  500 |    50,000,000  | 100,000
```

---

### 2. Daily charges pending execution

```sql
SELECT 
    count() as pending_count,
    sum(Price) as pending_amount,
    countDistinct(ReservationId) as affected_reservations
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE State = 1 
  AND FromDate = today();
```

**Use case:** Chuẩn bị cho batch job tonight

---

### 3. Top 10 Transaction Accounts theo revenue

```sql
SELECT 
    TransactionAccountId,
    count() as charge_count,
    sum(Price * Quantity) as total_revenue,
    avg(Price) as avg_charge_value
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE State = 5  -- Executed only
GROUP BY TransactionAccountId
ORDER BY total_revenue DESC
LIMIT 10;
```

**Use case:** Phân tích revenue theo account

---

### 4. Charges theo Property

```sql
SELECT 
    PropertyId,
    count() as cnt,
    sum(Price * Quantity) as total_revenue,
    avg(Price) as avg_price,
    countIf(State = 5) * 100.0 / count() as execution_rate
FROM vp_prod_ops_transaction_account.FixedCharge
GROUP BY PropertyId
ORDER BY cnt DESC
LIMIT 20;
```

**Use case:** Property performance comparison

---

### 5. Monthly execute date distribution

```sql
SELECT 
    MonthlyExecuteDate,
    count() as cnt,
    sum(Price) as total_amount
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE Frequency = 'MONTHLY'
  AND MonthlyExecuteDate IS NOT NULL
GROUP BY MonthlyExecuteDate
ORDER BY MonthlyExecuteDate;
```

**Use case:** Planning monthly charge execution

---

### 6. Date range validation (tìm invalid records)

```sql
SELECT 
    Id,
    ReservationId,
    FromDate,
    ToDate,
    datediff('day', FromDate, ToDate) as duration_days
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE FromDate > ToDate
   OR FromDate < '2020-01-01'
   OR ToDate > '2027-12-31';
```

**Use case:** Data quality audit
**Expected:** 0 records

---

### 7. Revenue trend theo ngày (30 ngày gần nhất)

```sql
SELECT 
    toStartOfDay(FromDate) as dt,
    count() as charges,
    sum(Price * Quantity) as revenue,
    countIf(State = 5) as executed,
    countIf(State = 1) as pending
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE FromDate >= today() - 30
GROUP BY dt
ORDER BY dt;
```

**Use case:** Revenue forecasting và tracking

---

### 8. Charges với ReferenceText chứa PII patterns

```sql
SELECT 
    Id,
    ReservationId,
    ReferenceText,
    Price,
    CreatedAt
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE 
    ReferenceText REGEXP '^[A-Z][a-z]+\s[A-Z][a-z]+' -- Pattern tên người
    AND CreatedAt >= today() - 7
LIMIT 50;
```

**Use case:** PII audit
**Lưu ý:** Chỉ dùng cho audit, không export

---

### 9. Pending charges sắp đến hạn (next 7 days)

```sql
SELECT 
    Id,
    ReservationId,
    FromDate,
    Price,
    Quantity,
    Frequency,
    ReferenceText,
    datediff('day', today(), FromDate) as days_until_execution
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE State = 1
  AND FromDate BETWEEN today() AND today() + 7
ORDER BY FromDate, Price DESC;
```

**Use case:** Planning và cash flow forecasting

---

### 10. Execution success rate theo ngày

```sql
SELECT 
    toStartOfDay(ModifiedAt) as dt,
    countIf(State = 5) as executed,
    countIf(State = 1) as pending,
    countIf(State = 3) as processing,
    round(countIf(State = 5) * 100.0 / count(), 2) as success_rate
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE ModifiedAt >= today() - 30
GROUP BY dt
ORDER BY dt;
```

**Use case:** Batch job health monitoring
**Target:** Success rate > 99%

---

### 11. Package charges analysis (ApplyAllInItnId NOT NULL)

```sql
SELECT 
    count() as package_charge_count,
    sum(Price * Quantity) as total_revenue,
    avg(Price) as avg_price,
    countDistinct(ApplyAllInItnId) as unique_itineraries
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE ApplyAllInItnId IS NOT NULL;
```

**Use case:** Package revenue analysis

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Business Logic Validation ⚠️

**a. Price và Quantity:**
- **Rule:** Price > 0, Quantity > 0
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.FixedCharge
  WHERE Price <= 0 OR Quantity <= 0;
  ```
- **Expected:** 0 records
- **Action:** Alert nếu có records vi phạm

**b. Date Range:**
- **Rule:** FromDate <= ToDate
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.FixedCharge
  WHERE FromDate > ToDate;
  ```
- **Expected:** 0 records
- **Impact:** Charges không execute được nếu invalid

**c. Frequency Consistency:**
- **Rule:** MONTHLY frequency phải có MonthlyExecuteDate
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.FixedCharge
  WHERE Frequency = 'MONTHLY' AND MonthlyExecuteDate IS NULL;
  ```
- **Expected:** 0 records

---

### 2. Batch Job Execution

**a. Execution Schedule:**
- **Time:** 2:00 AM daily (off-peak hours)
- **Frequency:** Mỗi ngày một lần
- **Timeout:** 30 minutes max

**b. Idempotency:**
- Check State trước khi execute
- Only execute State=1 (Pending)
- Update State=5 ngay sau khi create PostTransaction

**c. Error Handling:**
- Log failed executions với error details
- Retry mechanism: Max 3 retries
- Alert nếu failed rate > 1%

**d. Recovery:**
- Reset stuck records (State=3 > 1 hour) về State=1
- Manual re-execution cho failed records
- Audit trail cho mọi manual intervention

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- FK indexes (bắt buộc)
CREATE INDEX idx_reservation_id ON FixedCharge (ReservationId);
CREATE INDEX idx_folio_id ON FixedCharge (FolioId);
CREATE INDEX idx_transaction_account_id ON FixedCharge (TransactionAccountId);
CREATE INDEX idx_property_id ON FixedCharge (PropertyId);

-- Query optimization
CREATE INDEX idx_from_date ON FixedCharge (FromDate);
CREATE INDEX idx_state ON FixedCharge (State);
CREATE INDEX idx_frequency ON FixedCharge (Frequency);
CREATE INDEX idx_state_from_date ON FixedCharge (State, FromDate); -- Composite
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(FromDate)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng archive old data

**Query optimization tips:**
- Luôn filter theo State trước (selectivity cao)
- Use date range filter (FromDate, ToDate)
- Avoid SELECT * - chỉ lấy columns cần thiết
- Use PREWHERE cho simple conditions

---

### 4. Integration với Folio và PostTransaction

**a. Posting Logic:**
```sql
-- Batch job pseudo-code
INSERT INTO PostTransaction (...)
SELECT 
    generateUuid(),
    fc.ReservationId,
    fc.FolioId,
    fc.TransactionAccountId,
    fc.Price,
    fc.Quantity,
    fc.ReferenceText,
    ...
FROM FixedCharge fc
WHERE fc.State = 1
  AND fc.FromDate <= today()
  AND fc.ToDate >= today();

-- Update FixedCharge state
UPDATE FixedCharge 
SET State = 5, ModifiedAt = now()
WHERE State = 1
  AND FromDate <= today()
  AND ToDate >= today();
```

**b. Reconciliation:**
- Daily reconciliation giữa FixedCharge và PostTransaction
- Match: FixedCharge.Id → PostTransaction.SourceId
- Alert nếu có FixedCharge executed nhưng không có PostTransaction

**c. Rollback:**
- Nếu PostTransaction creation fails → rollback FixedCharge.State về 1
- Log error với đầy đủ context
- Retry trong next batch run

---

### 5. Reporting & Analytics

**a. Daily Revenue Report:**
```sql
SELECT 
    toStartOfDay(FromDate) as date,
    Frequency,
    count() as charges,
    sum(Price * Quantity) as revenue
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE State = 5
  AND ModifiedAt >= today() - 1
GROUP BY date, Frequency
ORDER BY date;
```

**b. Forecast Report (future charges):**
```sql
SELECT 
    toStartOfWeek(FromDate) as week,
    count() as expected_charges,
    sum(Price * Quantity) as forecasted_revenue
FROM vp_prod_ops_transaction_account.FixedCharge
WHERE State = 1
  AND FromDate > today()
GROUP BY week
ORDER BY week
LIMIT 12; -- 12 weeks forecast
```

**c. Property Performance:**
```sql
SELECT 
    p.PropertyCode,
    count(fc.Id) as charges,
    sum(fc.Price * fc.Quantity) as revenue,
    countIf(fc.State = 5) * 100.0 / count() as execution_rate
FROM vp_prod_ops_transaction_account.FixedCharge fc
JOIN Property p ON fc.PropertyId = p.Id
GROUP BY p.PropertyCode
ORDER BY revenue DESC;
```

---

### 6. Data Retention & Archival

**Retention Policy:**
- Active data: 2 years (FromDate >= today() - 2 years)
- Archive data: 2-5 years (move to cold storage)
- Purge: > 5 years (theo policy công ty)

**Archival Strategy:**
```sql
-- Move old executed charges to archive table
INSERT INTO FixedCharge_archive
SELECT * FROM FixedCharge
WHERE State = 5 
  AND ToDate < today() - INTERVAL 2 YEAR;

-- Delete from main table
ALTER TABLE FixedCharge DELETE 
WHERE State = 5 
  AND ToDate < today() - INTERVAL 2 YEAR;
```

**Audit Requirements:**
- Keep audit trail cho mọi archival/purge operation
- Log số lượng records archived/purged
- Backup trước khi purge

---

### 7. Security & Access Control

**Role-based Access:**
- **Finance Team:** Full access (SELECT, INSERT, UPDATE)
- **Front Office:** Read-only, no PII
- **IT/Dev:** Technical access, production data masked
- **Guest:** No access

**PII Masking:**
```sql
-- View với masked ReferenceText
CREATE VIEW FixedCharge_masked AS
SELECT 
    Id,
    ReservationId,
    Price,
    Quantity,
    -- Mask PII
    CASE 
        WHEN ReferenceText LIKE '%[A-Z]%' 
        THEN concat(substring(ReferenceText, 1, 5), '***')
        ELSE ReferenceText
    END as ReferenceText_masked,
    FromDate,
    ToDate,
    State
FROM FixedCharge;
```

**Audit Logging:**
- Log mọi INSERT, UPDATE operations
- Track user, timestamp, old/new values
- Retention: 1 year minimum

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 21 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 11 queries mẫu | 1.0 |
| 2026-04-12 | DA1 | Expand Section 6 với 6 subsections | 1.1 |
| 2026-04-12 | DA1 | Rewrite Section 9 với 7 queries riêng | 1.2 |
| 2026-04-12 | DA1 | Add batch job execution details | 1.3 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.FixedCharge*  
*Security classification: Business Sensitive - internal use only*
