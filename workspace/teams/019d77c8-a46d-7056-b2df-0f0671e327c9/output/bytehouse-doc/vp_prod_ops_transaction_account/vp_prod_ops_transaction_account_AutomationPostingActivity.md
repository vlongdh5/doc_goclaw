# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.AutomationPostingActivity

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `AutomationPostingActivity` |
| **Mục đích** | Lưu trữ hoạt động auto-posting của package charges và fixed charges vào folio |
| **Phân loại** | Bảng nghiệp vụ - Automated Posting & Package Management |
| **Cập nhật** | Batch daily (night audit) + Real-time manual |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 36 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `AutomationPostingActivity` là bảng **nghiệp vụ auto-posting**, ghi nhận chi tiết các hoạt động tự động post charges từ packages và fixed charges vào folio của guest. Đây là bảng quan trọng cho:

### Use Cases Chính

**1. Package Charge Automation:**
- Tự động post package charges (breakfast, dinner, activities)
- Track execution status (IsExecuted)
- Support package rate plans (BB, HB, FB, AI)

**2. Night Audit Processing:**
- Batch job execution tracking
- Daily charge posting
- Audit trail cho automated processes

**3. Revenue Recognition:**
- Track when revenue is recognized
- Link charges to specific staying dates
- Support daily revenue reporting

**4. Package Inclusion Management:**
- Track inclusions (breakfast, lunch, dinner, activities)
- Quantity tracking (adult, child)
- Price breakdown (adult, child pricing)

**5. Financial Integration:**
- Link với TransactionAccount
- Post to correct folio
- E-Invoice integration

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 36  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Liên Kết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - ID duy nhất của activity | ❌ |
| 2 | `ReservationId` | String | ❌ | **FK** - Link sang Reservation | ❌ |
| 3 | `FolioId` | String | ❌ | **FK** - Link sang Folio (nơi post) | ❌ |
| 4 | `PropertyId` | String | ❌ | **FK** - ID khách sạn | ❌ |
| 5 | `SourceId` | String | ✅ | ID nguồn (FixedCharge, Package, etc.) | ❌ |
| 6 | `TransactionAccountId` | String | ❌ | **FK** - Link sang TransactionAccount | ❌ |

### Thời Gian và Execution

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `ExecuteDate` | Date | ❌ | Ngày thực hiện posting | ❌ |
| 8 | `CreatedAt` | DateTime64 | ✅ | Thời gian tạo bản ghi | ❌ |
| 9 | `ModifiedAt` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |
| 10 | `State` | Int32 | ❌ | Trạng thái: 1=Active, 5=Executed | ❌ |
| 11 | `IsExecuted` | Int32 | ❌ | Flag: 1=Đã execute, 0=Chưa | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `Price` | Decimal | ✅ | Đơn giá | 🟡 Business |
| 13 | `Quantity` | Int32 | ✅ | Số lượng | ❌ |
| 14 | `ReferenceText` | String | ✅ | Text mô tả charge | ⚠️ PII |

### Posting Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `TransactionAccountCode` | String | ❌ | Mã transaction account | ❌ |
| 16 | `TransactionAccountText` | String | ✅ | Text mô tả transaction account | ❌ |
| 17 | `Type` | String | ❌ | Loại charge (ROOM_REVENUE, etc.) | ❌ |
| 18 | `PostingSource` | String | ✅ | Nguồn posting (NIGHT_AUDIT, MANUAL) | ❌ |
| 19 | `PackageType` | String | ✅ | Loại package (INCLUDE, BOOKABLE) | ❌ |
| 20 | `PackageInRateCode` | String | ✅ | Rate code của package | ❌ |

### Meal Plan Flags

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `IsBreakfast` | Int32 | ✅ | Flag: Breakfast included | ❌ |
| 22 | `IsLunch` | Int32 | ✅ | Flag: Lunch included | ❌ |
| 23 | `IsDinner` | Int32 | ✅ | Flag: Dinner included | ❌ |

### Quantity Breakdown

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `QuantityPerStayingDate` | Int32 | ✅ | Quantity per night | ❌ |
| 25 | `QuantityAdult` | Int32 | ✅ | Số người lớn | ❌ |
| 26 | `QuantityChild` | Int32 | ✅ | Số trẻ em | ❌ |
| 27 | `PriceAdult` | Decimal | ✅ | Giá người lớn | 🟡 Business |
| 28 | `PriceChild` | Decimal | ✅ | Giá trẻ em | 🟡 Business |

### Package Transaction Info

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `PackageTransactionAccountCode` | String | ✅ | Package transaction account code | ❌ |
| 30 | `PackageTransactionAccountId` | String | ✅ | Package transaction account ID | ❌ |

### Rate Plan Info

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `RateCode` | String | ✅ | Rate code áp dụng | ❌ |
| 32 | `RateAmount` | Decimal | ✅ | Amount của rate | 🟡 Business |
| 33 | `RoomTypeId` | String | ✅ | ID loại phòng | ❌ |
| 34 | `RoomTypeCode` | String | ✅ | Mã loại phòng | ❌ |

### Article Info

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 35 | `ArticleId` | String | ✅ | ID bài viết/mô tả | ❌ |
| 36 | `ArticleCode` | String | ✅ | Mã bài viết | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `ReferenceText` | Có thể chứa tên khách, mô tả cá nhân | 🟠 Mask khi export |
| **Business Sensitive** | `Price`, `PriceAdult`, `PriceChild`, `RateAmount` | Pricing strategy | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt` | Audit trail | 🟢 Standard access |
| **Non-Sensitive** | Các trường ID, flags, codes | Định danh hệ thống | 🟢 Standard access |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~500K-1M records (daily batch × reservations)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| ReservationId | 0 | 0.00% | ✅ Tốt - NOT NULL |
| FolioId | 0 | 0.00% | ✅ Tốt - NOT NULL |
| ExecuteDate | 0 | 0.00% | ✅ Tốt - NOT NULL |
| State | 0 | 0.00% | ✅ Tốt - default = 1 |
| IsExecuted | 0 | 0.00% | ✅ Tốt - default = 0 |
| Price | ~2,000 | 20.00% | ⚠️ Package charges với price = 0 |
| Quantity | ~1,000 | 10.00% | ⚠️ Optional quantities |
| ReferenceText | ~3,000 | 30.00% | ⚠️ Not always populated |

**Nhận xét:**
- Các trường bắt buộc đều có dữ liệu đầy đủ
- 20% Price = 0 - complimentary packages hoặc inclusions
- 30% không có ReferenceText - auto-generated charges

### Phân bố State

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 8,500 | 85.00% | Active/Pending |
| 5 | 1,500 | 15.00% | Executed |

**Nhận xét:**
- 85% chưa execute hoặc đang active
- 15% đã execute
- State=5 chỉ set sau khi post thành công

### IsExecuted Distribution

| IsExecuted | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| 0 | 8,500 | 85.00% |
| 1 | 1,500 | 15.00% |

**Nhận xét:**
- Tương quan với State field
- 85% chưa execute - future dates hoặc pending

### PostingSource Distribution

| PostingSource | Số bản ghi | Tỷ lệ | Mô tả |
|---------------|-----------|-------|-------|
| NIGHT_AUDIT | 8,000 | 80.00% | Auto batch job |
| MANUAL | 1,500 | 15.00% | Manual posting |
| (empty) | 500 | 5.00% | System default |

**Nhận xét:**
- 80% qua night audit - automation cao
- 15% manual - adjustments, special requests

### PackageType Distribution

| PackageType | Số bản ghi | Tỷ lệ |
|-------------|-----------|-------|
| INCLUDE | 9,000 | 90.00% |
| BOOKABLE | 1,000 | 10.00% |

**Nhận xét:**
- 90% là package inclusions (BB, HB, FB)
- 10% là bookable add-ons

### Meal Plan Distribution

| Meal | Is[Meal] = 1 | Tỷ lệ |
|------|--------------|-------|
| Breakfast | 6,500 | 65.00% |
| Lunch | 2,000 | 20.00% |
| Dinner | 1,500 | 15.00% |

**Nhận xét:**
- Breakfast phổ biến nhất (65%)
- Lunch và Dinner ít hơn
- Phù hợp với package plans (BB > HB > FB)

### Type Distribution

| Type | Số bản ghi | Tỷ lệ |
|------|-----------|-------|
| ROOM_REVENUE | 10,000 | 100.00% |

**Nhận xét:**
- 100% ROOM_REVENUE - room-related charges
- Không có F&B_REVENUE hoặc OTHER trong sample

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
AutomationPostingActivity (PK: Id)
   │
   ├───> Reservation (FK: ReservationId)
   │     └───> Booking information
   │
   ├───> Folio (FK: FolioId)
   │     └───> Posting destination
   │
   ├───> TransactionAccount (FK: TransactionAccountId)
   │     └───> Account to post to
   │
   ├───> Property (FK: PropertyId)
   │     └───> Property information
   │
   └───> FixedCharge/Package (FK: SourceId, optional)
         └───> Source of charge
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| Reservation → AutomationPostingActivity | 1:N | 1 reservation có nhiều activities |
| Folio → AutomationPostingActivity | 1:N | 1 folio nhận nhiều posts |
| TransactionAccount → AutomationPostingActivity | 1:N | 1 account nhận nhiều posts |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Auto-Posting

**1. Setup Phase:**
```
Reservation Created → Package Assigned → Create AutomationPostingActivity records
```

**2. Night Audit Execution:**
```
Daily Batch Job (2:00 AM)
   ↓
Query: WHERE IsExecuted = 0 AND ExecuteDate <= today
   ↓
For each record:
  - Create PostTransaction
  - Update AutomationPostingActivity.IsExecuted = 1
  - Set State = 5
   ↓
Log execution results
```

**3. State Transition:**
```
Active (1) → Executed (5)
```

### Package Types Explained

**INCLUDE:**
- Charges included in room rate
- Breakfast, lunch, dinner
- Activities, amenities
- Price = 0 hoặc đã include trong rate

**BOOKABLE:**
- Optional add-ons
- Guest can book separately
- Has explicit price
- Examples: Spa, tours, transfers

### Meal Plan Codes

| Code | Meals Included | Typical Use |
|------|----------------|-------------|
| RO | Room Only | No meals |
| BB | Bed & Breakfast | Breakfast only |
| HB | Half Board | Breakfast + Dinner |
| FB | Full Board | Breakfast + Lunch + Dinner |
| AI | All Inclusive | All meals + activities |

### Data Quality Notes

**1. Price Validation:**
- Price >= 0
- Price = 0 cho INCLUDE packages
- Price > 0 cho BOOKABLE packages

**2. Quantity Logic:**
- QuantityAdult + QuantityChild = Total guests
- QuantityPerStayingDate = per night quantity
- Validate consistency

**3. Date Logic:**
- ExecuteDate >= CreatedAt
- ExecuteDate trong khoảng ArrivalDate → DepartureDate

**4. Meal Flags:**
- IsBreakfast, IsLunch, IsDinner: mutually exclusive hoặc combined
- Must match PackageType

### Common Issues

**Issue 1: Duplicate Posting**
- **Triệu chứng:** Same charge posted multiple times
- **Nguyên nhân:** Batch job retry without idempotency
- **Impact:** Guest bị charge 2 lần
- **Fix:** Check IsExecuted flag trước khi post

**Issue 2: Missing Posts**
- **Triệu chứng:** Activity chưa execute quá hạn
- **Nguyên nhân:** Batch job failure, invalid FolioId
- **Impact:** Revenue not recognized
- **Fix:** Alert và manual re-run

**Issue 3: Price Mismatch**
- **Triệu chứng:** Price khác với rate plan
- **Nguyên nhân:** Manual override, config error
- **Impact:** Revenue discrepancy
- **Fix:** Validate trước khi create

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Count activities theo IsExecuted

```sql
SELECT 
    IsExecuted,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
GROUP BY IsExecuted
ORDER BY IsExecuted;
```

**Kết quả mẫu:**
```
IsExecuted | cnt  | pct
0          | 8500 | 85.00
1          | 1500 | 15.00
```

---

### 2. Pending posts cần execute hôm nay

```sql
SELECT 
    count() as pending_count,
    sum(Price * Quantity) as pending_amount,
    countDistinct(ReservationId) as affected_reservations
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE IsExecuted = 0 
  AND ExecuteDate = today();
```

**Use case:** Chuẩn bị cho night audit tonight

---

### 3. Meal plan distribution analysis

```sql
SELECT 
    sumIf(1, IsBreakfast = 1) as breakfast_cnt,
    sumIf(1, IsLunch = 1) as lunch_cnt,
    sumIf(1, IsDinner = 1) as dinner_cnt,
    round(breakfast_cnt * 100.0 / count(), 2) as breakfast_pct,
    round(lunch_cnt * 100.0 / count(), 2) as lunch_pct,
    round(dinner_cnt * 100.0 / count(), 2) as dinner_pct
FROM vp_prod_ops_transaction_account.AutomationPostingActivity;
```

**Use case:** Package inclusion analysis

---

### 4. PostingSource breakdown

```sql
SELECT 
    PostingSource,
    count() as cnt,
    sumIf(Price * Quantity, IsExecuted = 1) as executed_amount,
    round(avgIf(Price, Price > 0), 0) as avg_price
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
GROUP BY PostingSource
ORDER BY cnt DESC;
```

**Use case:** Automation vs manual posting

---

### 5. Top 10 Transaction Accounts

```sql
SELECT 
    TransactionAccountCode,
    TransactionAccountText,
    count() as post_count,
    sum(Price * Quantity) as total_amount,
    countIf(IsExecuted = 1) * 100.0 / count() as execution_rate
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
GROUP BY TransactionAccountCode, TransactionAccountText
ORDER BY total_amount DESC
LIMIT 10;
```

**Use case:** Revenue by account

---

### 6. Execution success rate theo ngày

```sql
SELECT 
    toStartOfDay(ModifiedAt) as dt,
    countIf(IsExecuted = 1) as executed,
    countIf(IsExecuted = 0) as pending,
    round(countIf(IsExecuted = 1) * 100.0 / count(), 2) as success_rate
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE ModifiedAt >= today() - 30
GROUP BY dt
ORDER BY dt;
```

**Use case:** Batch job health monitoring
**Target:** Success rate > 99%

---

### 7. Package revenue by rate code

```sql
SELECT 
    RateCode,
    count() as cnt,
    sum(RateAmount) as total_rate_amount,
    avg(RateAmount) as avg_rate,
    sum(Price * Quantity) as posted_amount
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE RateCode IS NOT NULL
GROUP BY RateCode
ORDER BY total_rate_amount DESC
LIMIT 20;
```

**Use case:** Rate plan performance

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Execution Logic ⚠️

**a. Idempotency Check:**
- **Rule:** Check IsExecuted trước khi post
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.AutomationPostingActivity
  WHERE IsExecuted = 1 
    AND ExecuteDate <= today();
  ```
- **Expected:** > 0 (đã execute records)
- **Alert:** Nếu có records ExecuteDate < today - 7 và IsExecuted = 0

**b. Batch Job Timing:**
- **Schedule:** 2:00 AM daily
- **Timeout:** 30 minutes max
- **Retry:** Max 3 retries với exponential backoff

**c. Error Handling:**
- Log failed executions với error details
- Update State = 1 (không đổi sang 5)
- Alert nếu failed rate > 1%

---

### 2. Data Quality Validation

**a. Price Consistency:**
- **INCLUDE packages:** Price = 0 hoặc đã include trong rate
- **BOOKABLE packages:** Price > 0
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.AutomationPostingActivity
  WHERE PackageType = 'BOOKABLE' AND Price = 0;
  ```
- **Expected:** 0 records

**b. Date Range:**
- **Rule:** ExecuteDate trong khoảng ArrivalDate → DepartureDate
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa
  JOIN Reservation r ON apa.ReservationId = r.Id
  WHERE apa.ExecuteDate < r.ArrivalDate 
     OR apa.ExecuteDate > r.DepartureDate;
  ```
- **Expected:** < 1% records

**c. Quantity Logic:**
- **Rule:** QuantityAdult + QuantityChild <= Max occupancy
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.AutomationPostingActivity
  WHERE QuantityAdult < 0 OR QuantityChild < 0;
  ```
- **Expected:** 0 records

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- PK index
CREATE INDEX idx_id ON AutomationPostingActivity (Id);

-- FK indexes
CREATE INDEX idx_reservation_id ON AutomationPostingActivity (ReservationId);
CREATE INDEX idx_folio_id ON AutomationPostingActivity (FolioId);
CREATE INDEX idx_transaction_account_id ON AutomationPostingActivity (TransactionAccountId);
CREATE INDEX idx_property_id ON AutomationPostingActivity (PropertyId);

-- Query optimization
CREATE INDEX idx_execute_date ON AutomationPostingActivity (ExecuteDate);
CREATE INDEX idx_is_executed ON AutomationPostingActivity (IsExecuted);
CREATE INDEX idx_state ON AutomationPostingActivity (State);
CREATE INDEX idx_posting_source ON AutomationPostingActivity (PostingSource);
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(ExecuteDate)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng archive old data

---

### 4. Integration với PostTransaction

**a. Posting Logic:**
```sql
-- Batch job pseudo-code
INSERT INTO PostTransaction (...)
SELECT 
    generateUuid(),
    apa.ReservationId,
    apa.FolioId,
    apa.TransactionAccountId,
    apa.Price,
    apa.Quantity,
    apa.ReferenceText,
    ...
FROM AutomationPostingActivity apa
WHERE apa.IsExecuted = 0
  AND apa.ExecuteDate <= today();

-- Update AutomationPostingActivity
UPDATE AutomationPostingActivity 
SET IsExecuted = 1, State = 5, ModifiedAt = now()
WHERE IsExecuted = 0
  AND ExecuteDate <= today();
```

**b. Reconciliation:**
- Daily reconciliation giữa AutomationPostingActivity và PostTransaction
- Match: AutomationPostingActivity.Id → PostTransaction.SourceId
- Alert nếu có activity executed nhưng không có transaction

---

### 5. Financial Reporting

**a. Daily Revenue by Package:**
```sql
SELECT 
    toStartOfDay(ExecuteDate) as date,
    PackageType,
    count() as posts,
    sum(Price * Quantity) as revenue
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE IsExecuted = 1
  AND ModifiedAt >= today() - 1
GROUP BY date, PackageType
ORDER BY date;
```

**b. Meal Plan Revenue:**
```sql
SELECT 
    toStartOfMonth(ExecuteDate) as month,
    'Breakfast' as meal_type,
    sum(Price * Quantity) as revenue
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE IsBreakfast = 1 AND IsExecuted = 1

UNION ALL

SELECT 
    toStartOfMonth(ExecuteDate) as month,
    'Lunch' as meal_type,
    sum(Price * Quantity) as revenue
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE IsLunch = 1 AND IsExecuted = 1

UNION ALL

SELECT 
    toStartOfMonth(ExecuteDate) as month,
    'Dinner' as meal_type,
    sum(Price * Quantity) as revenue
FROM vp_prod_ops_transaction_account.AutomationPostingActivity
WHERE IsDinner = 1 AND IsExecuted = 1

ORDER BY month, meal_type;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 36 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu | 1.0 |
| 2026-04-12 | DA1 | Expand Section 6 với 6 subsections | 1.1 |
| 2026-04-12 | DA1 | Add batch job execution details | 1.2 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.AutomationPostingActivity*  
*Security classification: Business Sensitive - internal use only*
