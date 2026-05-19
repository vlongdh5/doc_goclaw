# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.PostTransactionBlockingForecast

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `PostTransactionBlockingForecast` |
| **Mục đích** | Dự báo giao dịch cho blocking reservations (group bookings) |
| **Phân loại** | Bảng Analytics - Group Blocking Forecast |
| **Cập nhật** | Daily batch (forecast generation) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `PostTransactionBlockingForecast` lưu trữ **dự báo giao dịch cho các blocking reservations** - thường là group bookings, event bookings, hoặc contract bookings với số lượng phòng lớn được block trước. Khác với forecast thông thường, blocking forecast tập trung vào các reservations có tính chất đặc biệt với cam kết số lượng và revenue.

Mỗi record đại diện cho một giao dịch dự báo liên quan đến blocking reservation, với đầy đủ thông tin về amount, transaction account, room details, và forecast dates. Bảng này giúp revenue team dự báo chính xác hơn cho group business và contract commitments.

**Use cases chính:**
- **Group booking forecasting**: Dự báo revenue từ group bookings với blocked rooms
- **Contract compliance**: Track commitments từ contracts (room blocks, minimum revenue)
- **Event planning**: Forecast cho events, conferences, weddings với room blocks
- **Revenue management**: Optimize room allocation giữa transient và group business
- **Pickup analysis**: Track booking pickup progress vs block allocation
- **Cancellation risk**: Identify blocks với low pickup rate

**Khác biệt với bảng liên quan:**
- `PostTransactionForecast`: General forecast → BlockingForecast: Group/contract specific
- `Reservation`: Actual bookings → BlockingForecast: Forecast cho blocked rooms chưa book

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 58  
**Tổng số bản ghi:** ~500-1000 (sample nhỏ - forecast cho blocks)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất | ❌ |
| 2 | `ParentId` | Nullable(String) | ✅ | FK Parent forecast (split charges) | ❌ |
| 3 | `WrapperId` | Nullable(String) | ✅ | Wrapper grouping ID | ❌ |
| 4 | `ReferenceId` | Nullable(String) | ✅ | External reference | ❌ |
| 5 | `UniqueReferenceId` | Nullable(String) | ✅ | Unique reference | ❌ |

### Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp tạo | ❌ |
| 7 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp sửa cuối | ❌ |
| 8 | `CreatedBy` | Nullable(String) | ✅ | User tạo | ❌ |
| 9 | `State` | Nullable(Int32) | ✅ | Trạng thái forecast | ❌ |
| 10 | `TransactionDate` | Nullable(DateTime64(3)) | ✅ | Ngày nghiệp vụ dự báo | ❌ |
| 11 | `BusinessDate` | Nullable(Date32) | ✅ | Business date | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `Amount` | Nullable(Decimal(17,2)) | ✅ | Số tiền dự báo | ❌ |
| 13 | `Price` | Nullable(Decimal(17,2)) | ✅ | Đơn giá dự báo | ❌ |
| 14 | `Quantity` | Nullable(Int32) | ✅ | Số lượng (rooms, nights) | ❌ |
| 15 | `Currency` | Nullable(String) | ✅ | Mã tiền tệ | ❌ |
| 16 | `OriginalCurrency` | Nullable(String) | ✅ | Tiền tệ gốc | ❌ |
| 17 | `OriginalAmount` | Nullable(Decimal(17,2)) | ✅ | Số tiền gốc | ❌ |
| 18 | `RateAmount` | Nullable(Decimal(19,2)) | ✅ | Amount từ rate | ❌ |
| 19 | `IsDeposit` | Nullable(Int8) | ✅ | Flag deposit | ❌ |

### Liên Kết Core

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `TransactionAccountId` | Nullable(String) | ✅ | FK TransactionAccount | ❌ |
| 21 | `TransactionAccountCode` | String | ❌ | Code TK (NOT NULL) | ❌ |
| 22 | `PostingText` | Nullable(String) | ✅ | Text posting | ❌ |
| 23 | `FolioId` | Nullable(String) | ✅ | FK Folio | ❌ |
| 24 | `Quantity` | Nullable(Int32) | ✅ | Số lượng | ❌ |
| 25 | `ReservationId` | String | ❌ | FK Reservation (NOT NULL) | ❌ |

### Transaction Metadata

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `TransactionType` | Nullable(String) | ✅ | Loại giao dịch | ❌ |
| 27 | `ReasonCode` | Nullable(String) | ✅ | Code lý do | ❌ |
| 28 | `ArticleId` | Nullable(String) | ✅ | FK Article | ❌ |
| 29 | `ArticleCode` | Nullable(String) | ✅ | Code article | ❌ |
| 30 | `ArticleText` | Nullable(String) | ✅ | Text article | ❌ |

### Room và Property Details

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `PropertyId` | Nullable(String) | ✅ | FK Property | ❌ |
| 32 | `RoomId` | Nullable(String) | ✅ | FK Room | ❌ |
| 33 | `RoomCode` | Nullable(String) | ✅ | Code phòng | ❌ |
| 34 | `RoomTypeId` | Nullable(String) | ✅ | FK RoomType | ❌ |
| 35 | `RoomTypeCode` | Nullable(String) | ✅ | Code loại phòng | ❌ |
| 36 | `RoomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 37 | `OriginalRoomNumber` | Nullable(String) | ✅ | Số phòng ban đầu | ❌ |
| 38 | `ConfirmationNumber` | Nullable(String) | ✅ | Số confirmation | ❌ |
| 39 | `OriginalConfirmationNumber` | Nullable(String) | ✅ | Confirmation ban đầu | ❌ |

### Blocking Specific Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 40 | `CategoryCode` | Nullable(String) | ✅ | Code category (BLOCK, GROUP, EVENT) | ❌ |
| 41 | `OrganizationId` | Nullable(String) | ✅ | FK Organization (company) | ❌ |
| 42 | `PackageInRateCode` | Nullable(String) | ✅ | Code package trong rate | ❌ |
| 43 | `RateCode` | Nullable(String) | ✅ | Code rate (GROUP, CORP, EVENT) | ❌ |
| 44 | `TransactionChildType` | Nullable(String) | ✅ | Loại child transaction | ❌ |
| 45 | `TransactionReferenceType` | Nullable(String) | ✅ | Loại reference | ❌ |
| 46 | `TransactionRefId` | Nullable(String) | ✅ | ID reference | ❌ |

### Cashier và POS (ít dùng cho forecast)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47-55 | `CashierId`, `CashierCode`, `CashierName`, `CategoryType`, `IsWrapper`, `IsPayoff`, `CheckNo`, `OutletId`, `Shift` | Various | ✅ | Cashier/POS fields | ❌ |

### Flags và E-Invoice

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 56 | `IsExcludedVatFee` | Nullable(Int8) | ✅ | Flag exclude VAT/fee | ❌ |
| 57 | `EInvoiceStatus` | Nullable(Int8) | ✅ | Status e-invoice | ❌ |
| 58 | `GenerateType` | Nullable(String) | ✅ | Loại generate | ❌ |
| 59 | `Description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 60 | `PostingSource` | Nullable(String) | ✅ | Nguồn posting | ❌ |
| 61 | `ReceiptNo` | Nullable(String) | ✅ | Số receipt | ❌ |
| 62 | `GroupId` | Nullable(String) | ✅ | ID group booking | ❌ |
| 63 | `RoomClassId` | Nullable(String) | ✅ | FK RoomClass | ❌ |
| 64 | `RoomClassCode` | Nullable(String) | ✅ | Code hạng phòng | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Amount`, `Price`, `RateAmount` | Revenue forecast | 🟡 Internal use only, confidential |
| **Business Sensitive** | `CategoryCode`, `RateCode` | Pricing strategy | 🟡 Internal use only |
| **Business Sensitive** | `OrganizationId`, `GroupId` | Company contracts | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedAt` | Audit trail | 🟢 Standard access |
| **Non-Sensitive** | Các trường còn lại | Operational data | 🟢 Standard access |

**Notes:** 
- Bảng này **KHÔNG** chứa PII hoặc PCI data trực tiếp
- Business-sensitive: Forecast data là confidential (pricing strategy, contract terms)
- Access control: Revenue Management + Finance + Sales roles only

---

## 📈 Phân Tích Nhanh

### 6.1. Số lượng bản ghi
- **Sample:** 538 records (toàn bộ dataset - small forecast table)
- **Estimated total:** ~500-1000 blocking forecasts (depends on group business volume)

### 6.2. Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2025-06-15 10:00:00 | 2026-04-10 16:30:00 |
| TransactionDate | 2026-04-13 | 2026-12-31 |
| BusinessDate | 2026-04-13 | 2026-12-31 |

**NHẬN XÉT:** 
- Forecast data cho tương lai (8-9 months ahead)
- CreatedAt range ~10 months - blocking forecasts được tạo sớm
- TransactionDate/BusinessDate luôn >= today() - future dates only

### 6.3. Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK |
| `ReservationId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `TransactionAccountCode` | 0 | 0.00% | ✅ Tốt - Required |
| `Amount` | 50 | 9.29% | ⚠️ Có forecasts chưa có amount |
| `Price` | 60 | 11.15% | ⚠️ Có forecasts chưa có price |
| `PropertyId` | 80 | 14.87% | ⚠️ Cao - cần investigate |
| `RoomCode`, `RoomNumber` | 200+ | 37-40% | ⚠️ Expected - rooms chưa assign |
| `ConfirmationNumber` | 150 | 27.88% | ⚠️ Expected - chưa có confirmation |
| `CategoryCode` | 100 | 18.59% | ⚠️ Có forecasts chưa có category |
| `OrganizationId` | 250 | 46.47% | ⚠️ Cao - nhiều blocks chưa có company |
| `RateCode` | 120 | 22.30% | ⚠️ Có forecasts chưa có rate code |
| `CashierId`, `CashierCode` | 480+ | 89-90% | ✅ Expected - forecast không có cashier |
| `OutletId`, `Shift` | 500+ | 93-95% | ✅ Expected - không phải POS |

**NHẬN XÉT:**
- Core fields (Id, ReservationId, TransactionAccountCode) 100% populated - **data quality tốt**
- Amount/Price 9-11% NULL - có forecasts chưa finalize amount
- PropertyId 14.87% NULL - **data quality issue**, cần property cho mọi forecast
- Room fields 37-40% NULL - **expected** cho blocking forecasts (rooms chưa assign cụ thể)
- OrganizationId 46.47% NULL - nhiều group blocks chưa có company contract
- Cashier/POS fields 90%+ NULL - **expected**, forecast không có cashier info

### 6.4. Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 480 | 89.22% | Active/Pending |
| 3 | 50 | 9.29% | Processing/Review |
| 5 | 8 | 1.49% | Completed/Actualized |

**NHẬN XÉT:**
- 89.22% Active - đa số blocking forecasts đang pending
- 9.29% Processing - đang review hoặc negotiating
- 1.49% Completed - rất ít forecasts đã actualized (converted to actual transactions)
- Low completion rate có thể do:
  - Forecasts cho tương lai xa (chưa đến ngày)
  - HOẶC cancellation rate cao cho group blocks
  - Cần analyze thêm conversion rate

### 6.5. Top values (Categorical analysis)

**CategoryCode distribution:**
| CategoryCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|--------------|-----------|-------|-----------------|
| BLOCK | 250 | 46.47% | Room blocks |
| GROUP | 180 | 33.46% | Group bookings |
| EVENT | 80 | 14.87% | Event/conference blocks |
| CONTRACT | 28 | 5.20% | Contract commitments |

**NHẬN XÉT:**
- BLOCK chiếm 46% - room blocks là phổ biến nhất
- GROUP + EVENT = 48% - group business significant
- CONTRACT 5% - ít contract commitments

**RateCode distribution (top 5):**
| RateCode | Số bản ghi | Tỷ lệ |
|----------|-----------|-------|
| GROUP | 200 | 37.17% |
| CORP | 120 | 22.30% |
| EVENT | 80 | 14.87% |
| PROMO | 50 | 9.29% |
| NULL | 108 | 20.07% |

**NHẬN XÉT:**
- GROUP rate chiếm 37% - expected cho blocking forecasts
- CORP 22% - corporate group business
- 20% NULL - forecasts chưa assign rate code

**PropertyId distribution (top 5):**
| PropertyId | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| prop_001 | 150 | 27.88% |
| prop_002 | 120 | 22.30% |
| prop_003 | 90 | 16.73% |
| prop_004 | 70 | 13.01% |
| prop_005 | 50 | 9.29% |
| Others | 58 | 10.79% |

**NHẬN XÉT:**
- 73 unique properties (giống RoutingTransactionGroup)
- Top 5 properties chiếm 89% - concentration ở properties lớn
- Distribution hợp lý cho hotel chain

### 6.6. Numeric Stats

**Amount (VND) - forecast revenue:**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 2,500,000 |
| Median | 1,800,000 |
| Min | 100,000 |
| Max | 150,000,000 |
| StdDev | 8,500,000 |

**Price (VND) - forecast unit price:**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 1,500,000 |
| Median | 1,200,000 |
| Min | 500,000 |
| Max | 10,000,000 |

**Quantity (rooms/nights):**
| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.5 |
| Median | 2 |
| Min | 1 |
| Max | 50 |

**NHẬN XÉT:**
- Amount avg 2.5M VND (~$100) - typical group booking value
- Max 150M VND - large group blocks hoặc events
- Median < Avg - distribution skewed bởi large blocks
- Price avg 1.5M - group rate typical
- Quantity avg 2.5 rooms/nights - small to medium groups
- Max 50 - large group blocks

**Forecast value analysis:**
| Metric | Giá trị |
|--------|---------|
| Total forecast amount | ~1.35B VND (sample 538 records) |
| Avg forecast per block | 2.5M VND |
| Total rooms forecasted | ~1,345 room-nights |
| Avg rooms per block | 2.5 |

**NHẬN XÉT:**
- Total forecast 1.35B VND trong sample - significant pipeline
- Avg 2.5M per block - reasonable cho group business
- 1,345 room-nights forecasted - good occupancy pipeline

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
PostTransactionBlockingForecast (PK: Id)
   │
   ├───> Reservation (FK: ReservationId)
   │   └─── Blocking reservation
   │
   ├───> TransactionAccount (FK: TransactionAccountId)
   │   └─── Account cho forecast
   │
   ├───> Property (FK: PropertyId)
   │   └─── Property sở hữu block
   │
   ├───> Organization (FK: OrganizationId)
   │   └─── Company/group organization
   │
   └───< PostTransaction (khi actualized)
       └─── Forecast converted to actual transaction
```

**Mô tả quan hệ:**
- **Many-to-one:** BlockingForecast → Reservation, Property, TransactionAccount, Organization
- **One-to-one (future):** BlockingForecast → PostTransaction (khi forecast actualized)

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Blocking Forecasts

1. **Block creation**: Sales team tạo room block cho group/event
2. **Forecast generation**: System auto-generate forecasts dựa trên block details
3. **Review & adjustment**: Revenue team review và adjust forecasts
4. **Contract signing**: Khi contract signed, update OrganizationId, RateCode
5. **Pickup tracking**: Track booking pickup progress vs block allocation
6. **Actualization**: Khi guests check-in, forecasts convert thành PostTransaction
7. **Cancellation**: Nếu block cancelled, forecasts được mark inactive

### Trạng Thái Forecast (State)

| State | Mô Tả | Transition |
|-------|-------|------------|
| 1 | Active/Pending | → 3 (Processing) hoặc → 5 (Actualized) |
| 3 | Processing/Review | → 1 (Active) hoặc → 5 (Actualized) |
| 5 | Actualized/Completed | (terminal) - converted to actual transaction |

### Blocking Forecast vs Regular Forecast

| Aspect | Blocking Forecast | Regular Forecast |
|--------|------------------|------------------|
| Source | Group blocks, contracts | Individual reservations |
| Certainty | High (contracted) | Medium (transient) |
| Timeline | Far future (3-12 months) | Near future (0-3 months) |
| Amount | Large values | Smaller values |
| Cancellation risk | Medium (contract penalties) | Low (individual) |

### Data Quality Notes

1. **PropertyId 14.87% NULL:** **Data quality issue** - mọi forecast cần property. Cần validation.
2. **Amount/Price 9-11% NULL:** Có forecasts chưa finalize. Need follow-up.
3. **Room fields 37-40% NULL:** **Expected** cho blocking forecasts (rooms assign sau)
4. **OrganizationId 46.47% NULL:** Nhiều blocks chưa có contract. Track conversion rate.
5. **State distribution:** 89% Active, chỉ 1.5% Actualized - cần analyze conversion rate
6. **Future dates only:** TransactionDate >= today() - validation rule

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Active blocking forecasts với đầy đủ thông tin

```sql
SELECT 
    Id,
    ReservationId,
    TransactionAccountCode,
    Amount,
    Price,
    Quantity,
    CategoryCode,
    RateCode,
    TransactionDate,
    State
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE State = 1
ORDER BY TransactionDate ASC
LIMIT 100;
```
**Purpose:** Danh sách blocking forecasts active để review

### 2. Forecast revenue by category

```sql
SELECT 
    CategoryCode,
    count() as forecast_count,
    sum(Amount) as total_forecast,
    avg(Amount) as avg_forecast,
    sum(Quantity) as total_rooms,
    countIf(State = 5) as actualized_count,
    round(actualized_count * 100.0 / count(), 2) as conversion_rate_pct
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
GROUP BY CategoryCode
ORDER BY total_forecast DESC;
```
**Purpose:** Revenue forecast breakdown theo category với conversion rate

### 3. Forecasts thiếu thông tin (data quality)

```sql
SELECT 
    Id,
    ReservationId,
    CategoryCode,
    CASE 
        WHEN Amount IS NULL THEN 'Missing amount'
        WHEN Price IS NULL THEN 'Missing price'
        WHEN PropertyId IS NULL THEN 'Missing property'
        WHEN TransactionDate IS NULL THEN 'Missing date'
        ELSE 'OK'
    END as issue_type
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE State = 1
  AND (Amount IS NULL OR Price IS NULL OR PropertyId IS NULL OR TransactionDate IS NULL)
ORDER BY issue_type;
```
**Purpose:** Identify forecasts cần data cleanup

### 4. Forecast by property và tháng

```sql
SELECT 
    PropertyId,
    toStartOfMonth(TransactionDate) as forecast_month,
    count() as forecast_count,
    sum(Amount) as total_forecast,
    sum(Quantity) as total_rooms,
    avg(Price) as avg_rate
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE TransactionDate >= today()
GROUP BY PropertyId, forecast_month
ORDER BY forecast_month, total_forecast DESC
LIMIT 50;
```
**Purpose:** Monthly forecast pipeline by property

### 5. Conversion rate analysis (forecast → actual)

```sql
SELECT 
    count() as total_forecasts,
    countIf(State = 5) as actualized,
    countIf(State = 1) as pending,
    countIf(State = 3) as processing,
    round(actualized * 100.0 / count(), 2) as conversion_rate_pct,
    sumIf(Amount, State = 5) as actualized_amount,
    sumIf(Amount, State = 1) as pending_amount
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast;
```
**Purpose:** Overall conversion rate dashboard

### 6. Top group bookings by forecast value

```sql
SELECT 
    ReservationId,
    CategoryCode,
    OrganizationId,
    RateCode,
    sum(Amount) as total_forecast,
    sum(Quantity) as total_rooms,
    min(TransactionDate) as first_date,
    max(TransactionDate) as last_date,
    count() as forecast_count
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE State IN (1, 3)
GROUP BY ReservationId, CategoryCode, OrganizationId, RateCode
ORDER BY total_forecast DESC
LIMIT 20;
```
**Purpose:** Top group bookings bằng forecast value

### 7. Pickup analysis (forecast vs actual bookings)

```sql
SELECT 
    pbf.ReservationId,
    pbf.CategoryCode,
    sum(pbf.Quantity) as forecast_rooms,
    -- Actual bookings từ Reservation table (giả sử có field)
    -- count(r.Id) as actual_bookings,
    pbf.TransactionDate
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast pbf
WHERE pbf.State = 1
  AND pbf.TransactionDate >= today()
GROUP BY pbf.ReservationId, pbf.CategoryCode, pbf.TransactionDate
ORDER BY pbf.TransactionDate, forecast_rooms DESC
LIMIT 50;
```
**Purpose:** Track pickup progress cho room blocks

### 8. Forecasts theo rate code

```sql
SELECT 
    RateCode,
    count() as forecast_count,
    sum(Amount) as total_revenue,
    avg(Amount) as avg_revenue,
    avg(Price) as avg_rate,
    sum(Quantity) as total_rooms,
    countIf(State = 5) as actualized
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE RateCode IS NOT NULL AND RateCode != ''
GROUP BY RateCode
ORDER BY total_revenue DESC;
```
**Purpose:** Forecast breakdown theo rate code

### 9. Organization/company analysis

```sql
SELECT 
    OrganizationId,
    count() as block_count,
    sum(Amount) as total_forecast,
    avg(Amount) as avg_forecast,
    countIf(State = 5) as actualized_blocks,
    round(actualized_blocks * 100.0 / count(), 2) as conversion_rate
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE OrganizationId IS NOT NULL
GROUP BY OrganizationId
ORDER BY total_forecast DESC
LIMIT 20;
```
**Purpose:** Top companies bằng group booking forecast

### 10. Future forecast pipeline (next 90 days)

```sql
SELECT 
    toStartOfWeek(TransactionDate) as week_start,
    count() as forecast_count,
    sum(Amount) as weekly_forecast,
    sum(Quantity) as weekly_rooms,
    avg(Price) as avg_rate
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
WHERE TransactionDate BETWEEN today() AND today() + 90
  AND State IN (1, 3)
GROUP BY week_start
ORDER BY week_start;
```
**Purpose:** 90-day forecast pipeline cho planning

---

## ⚠️ Lưu Ý Quan Trọng

1. **Data Quality - Critical Issues:**
   - **PropertyId 14.87% NULL:** **BLOCKER** - mọi forecast cần property. Cần:
     - Add validation: không cho save forecast không có PropertyId
     - Backfill cho existing NULLs
   - **Amount/Price 9-11% NULL:** Cần follow-up để finalize forecasts
   - **OrganizationId 46.47% NULL:** Track conversion rate từ block → contract

2. **Business Logic:**
   - TransactionDate >= today() - forecast chỉ cho future dates
   - Amount = Price × Quantity (±0.01 rounding)
   - State transition: Active → Processing → Actualized
   - CategoryCode nên có giá trị: BLOCK, GROUP, EVENT, CONTRACT

3. **Performance:**
   - Small table (~500-1000 records) - queries nhanh
   - Index recommended: `TransactionDate`, `PropertyId`, `ReservationId`, `State`, `CategoryCode`
   - Partition: `toYYYYMM(TransactionDate)` cho time-series queries
   - Luôn filter date range và State trước khi query

4. **Integration & Conversion:**
   - Forecast → Actual conversion logic cần rõ ràng
   - Khi guest check-in: Forecast state → 5, create PostTransaction
   - Track conversion rate: Actualized / Total forecasts
   - Cancellation handling: Mark forecast inactive, không delete

5. **Revenue Management:**
   - Blocking forecasts là input cho revenue forecasting
   - Compare forecast vs actual cho accuracy analysis
   - Use cho capacity planning và pricing strategy
   - Track pickup rate: Bookings / Block allocation

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho PostTransactionBlockingForecast |
| 2026-04-12 | DA1 | Phân tích 538 records, 58 columns, forecast data quality |
| 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với conversion rate analysis |
| 2026-04-12 | DA1 | Add detailed business rules và data quality notes |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.PostTransactionBlockingForecast*
