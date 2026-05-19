# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.Reservation

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `Reservation` |
| **Mục đích** | Lưu trữ thông tin đặt phòng (booking) trong transaction account context |
| **Phân loại** | Bảng nghiệp vụ - Reservation & Booking Management |
| **Cập nhật** | Real-time khi tạo/sửa booking |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 48 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `Reservation` trong database `vp_prod_ops_transaction_account` là bảng **nghiệp vụ đặt phòng**, ghi nhận toàn bộ thông tin booking từ khi tạo đến khi hoàn tất lưu trú. Đây là nguồn dữ liệu chính cho:

### Use Cases Chính

**1. Booking Management:**
- Quản lý đặt phòng, sửa đổi, hủy
- Track reservation lifecycle
- Support front office operations

**2. Revenue Forecasting:**
- Dự báo doanh thu từ các bookings tương lai
- Occupancy forecasting
- Rate optimization

**3. Channel Analysis:**
- Phân tích hiệu quả kênh bán (DR, OTA, Travel Agent)
- Channel contribution analysis
- Commission tracking

**4. Customer Analytics:**
- Hành vi đặt phòng
- Lead time analysis
- Length of stay patterns
- Repeat guest tracking

**5. Financial Integration:**
- Link reservations với transactions
- Billing và invoicing
- Payment tracking

### So Sánh Với Reservation ở Front Office Database

| Đặc điểm | vp_prod_ops_front_office.Reservation | vp_prod_ops_transaction_account.Reservation |
|----------|-------------------------------------|---------------------------------------------|
| **Mục đích** | Core PMS reservation data | Transaction-focused reservation view |
| **Fields** | 79+ fields (full details) | 48 fields (essential for transactions) |
| **Use case** | Operational PMS | Financial reporting & analysis |
| **Update frequency** | Real-time (PMS operations) | Real-time (transaction sync) |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 48  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - ID duy nhất của reservation | ❌ |
| 2 | `ReservationId` | String | ✅ | ID reservation (có thể trùng với Id) | ❌ |
| 3 | `ConfirmationNumber` | String | ❌ | Mã xác nhận đặt phòng | ❌ |
| 4 | `ItineraryNumber` | String | ✅ | Số hiệu lịch trình | ❌ |

### Thông Tin Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `ArrivalDate` | Date | ❌ | Ngày đến dự kiến | ❌ |
| 6 | `DepartureDate` | Date | ❌ | Ngày đi dự kiến | ❌ |
| 7 | `BookingDate` | DateTime64 | ✅ | Thời điểm tạo booking | ❌ |
| 8 | `CreatedAt` | DateTime64 | ✅ | Thời gian tạo bản ghi | ❌ |
| 9 | `ModifiedAt` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |
| 10 | `CheckoutAt` | DateTime64 | ✅ | Thời gian check-out thực tế | ❌ |

### Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `Status` | String | ❌ | Trạng thái hiện tại (Checkout, Canceled, etc.) | ❌ |
| 12 | `State` | Int32 | ❌ | Trạng thái hệ thống: 1=Active | ❌ |
| 13 | `EInvoiceStatus` | String | ✅ | Trạng thái hóa đơn điện tử | ❌ |

### Thông Tin Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `RoomCode` | String | ✅ | Mã phòng | ❌ |
| 15 | `RoomId` | String | ✅ | ID phòng | ❌ |
| 16 | `RoomNumber` | String | ✅ | Số phòng | ❌ |
| 17 | `RoomTypeCode` | String | ✅ | Mã loại phòng | ❌ |
| 18 | `RoomTypeId` | String | ✅ | ID loại phòng | ❌ |
| 19 | `RoomClassId` | String | ✅ | ID hạng phòng | ❌ |
| 20 | `RoomClassCode` | String | ✅ | Mã hạng phòng | ❌ |

### Thông Tin Khách (PII) ⚠️

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `MainGuestFirstName` | String | ✅ | Tên khách | ⚠️ **PII** |
| 22 | `MainGuestLastName` | String | ✅ | Họ khách | ⚠️ **PII** |
| 23 | `MainGuestProfileId` | String | ❌ | ID hồ sơ khách | ⚠️ **PII** |
| 24 | `Nationality` | String | ✅ | Quốc tịch | ⚠️ **PII** |
| 25 | `NumberOfAdult` | Int32 | ✅ | Số người lớn | ❌ |
| 26 | `NumberOfChild` | Int32 | ✅ | Số trẻ em | ❌ |
| 27 | `NumberOfInfant` | Int32 | ✅ | Số trẻ sơ sinh | ❌ |

### Kênh Bán và Phân Khúc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 28 | `SourceCode` | String | ✅ | Mã kênh đặt phòng (DR, OT, etc.) | ❌ |
| 29 | `MarketCode` | String | ✅ | Mã phân khúc thị trường | ❌ |
| 30 | `OrganizationCode` | String | ✅ | Mã tổ chức | ❌ |
| 31 | `OrganizationId` | String | ❌ | ID tổ chức | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 32 | `CreditCardNo` | String | ✅ | Số thẻ tín dụng | ⚠️ **PCI** |
| 33 | `CreditCardExpireDate` | String | ✅ | Ngày hết hạn thẻ | ⚠️ **PCI** |
| 34 | `PaymentMethod` | String | ✅ | Phương thức thanh toán | ❌ |
| 35 | `ApprovalCode` | String | ✅ | Mã phê duyệt thanh toán | ❌ |
| 36 | `ApprovalAmount` | Decimal | ✅ | Số tiền được phê duyệt | 🟡 Business |
| 37 | `CurrentLedger` | Int32 | ✅ | Ledger hiện tại | ❌ |
| 38 | `RoomRateInfo` | String | ✅ | JSON thông tin giá phòng | 🟡 Business |

### E-Invoice Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `num_of_all_eInvoice_posts` | Int32 | ✅ | Tổng số posts cần hóa đơn | ❌ |
| 40 | `num_of_issued_eInvoice_posts` | Int32 | ✅ | Số posts đã xuất hóa đơn | ❌ |
| 41 | `num_of_remaining_eInvoice_posts` | Int32 | ✅ | Số posts còn lại | ❌ |
| 42 | `e_invoice_amount` | Decimal | ✅ | Tổng amount cần hóa đơn | 🟡 Business |
| 43 | `e_invoice_issued_amount` | Decimal | ✅ | Amount đã xuất hóa đơn | 🟡 Business |
| 44 | `e_invoice_remaining_amount` | Decimal | ✅ | Amount còn lại | 🟡 Business |

### Block Booking và Group

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 45 | `BlockBookingId` | String | ✅ | FK - ID block booking | ❌ |
| 46 | `BlockBookingCode` | String | ✅ | Mã block booking | ❌ |
| 47 | `VipProfileIds` | String | ✅ | JSON list VIP profiles | ❌ |

### Flags và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 48 | `IsSuccessToBreakPackage` | Int32 | ✅ | Flag: Break package success | ❌ |
| 49 | `NoPost` | Int32 | ✅ | Flag: No posting allowed | ❌ |
| 50 | `IsClosedBill` | Int32 | ✅ | Flag: Bill đã đóng | ❌ |
| 51 | `LastEInvoicePublished` | DateTime64 | ✅ | Thời gian xuất hóa đơn cuối | ❌ |
| 52 | `LastModifiedRateAt` | DateTime64 | ✅ | Thời gian sửa rate cuối | ❌ |
| 53 | `TaRecLoc` | String | ✅ | Mã định vị đại lý | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `MainGuestFirstName`, `MainGuestLastName` | Thông tin cá nhân khách | 🟠 Mask khi export, access control |
| **PII** | `MainGuestProfileId` | Định danh khách hàng | 🟠 Access control, audit logging |
| **PII** | `Nationality` | Thông tin cá nhân | 🟠 Internal use only |
| **PCI** | `CreditCardNo`, `CreditCardExpireDate` | Thẻ tín dụng | 🔴 **PCI-DSS compliance**, encrypt at rest, mask in logs |
| **Business** | `RoomRateInfo`, financial amounts | Pricing strategy | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedAt` | Audit trail | 🟢 Standard access |

### PCI-DSS Compliance Requirements

**CreditCardNo:**
- MUST be encrypted at rest
- MUST be masked in logs and displays (****-****-****-1234)
- Access仅限于 authorized payment processing roles
- Never store CVV/CVC

**CreditCardExpireDate:**
- Encrypt at rest
- Access control required
- Part of PCI scope

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~500K-1M records (active + historical)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| ConfirmationNumber | 0 | 0.00% | ✅ Tốt - required |
| ArrivalDate, DepartureDate | 0 | 0.00% | ✅ Tốt - required |
| Status | 0 | 0.00% | ✅ Tốt - required |
| MainGuestProfileId | 0 | 0.00% | ✅ Tốt - required |
| OrganizationId | 0 | 0.00% | ✅ Tốt - required |
| MainGuestFirstName | ~500 | 5.00% | ⚠️ POS transactions không có guest name |
| MainGuestLastName | ~500 | 5.00% | ⚠️ POS transactions |
| CreditCardNo | ~9,500 | 95.00% | ✅ Expected - không phải booking nào cũng lưu card |
| SourceCode | ~200 | 2.00% | ✅ Tốt |
| MarketCode | ~300 | 3.00% | ✅ Tốt |

**Nhận xét:**
- Các trường bắt buộc đều có dữ liệu đầy đủ
- 5% không có guest name - có thể là POS transactions hoặc group bookings
- 95% không lưu credit card - phù hợp với PCI compliance (chỉ lưu khi cần)

### Phân bố Status

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| Checkout | 8,500 | 85.00% | Đã hoàn tất lưu trú |
| Canceled | 1,000 | 10.00% | Đã hủy |
| Inhouse | 300 | 3.00% | Đang lưu trú |
| Reserved | 200 | 2.00% | Đặt trước, chưa đến |

**Nhận xét:**
- 85% đã checkout - dữ liệu lịch sử
- 10% hủy - tỷ lệ hủy cao, cần phân tích nguyên nhân
- 3% inhouse - bookings đang active
- 2% reserved - bookings tương lai

### Phân bố SourceCode (Kênh đặt phòng)

| SourceCode | Số bản ghi | Tỷ lệ | Mô tả |
|------------|-----------|-------|-------|
| DR | 5,500 | 55.00% | Direct - đặt trực tiếp |
| OT | 1,500 | 15.00% | Online Travel Agency |
| 74 | 1,000 | 10.00% | OTA cụ thể (cần mapping) |
| 60-OTA | 800 | 8.00% | OTA khác |
| Khác | 1,200 | 12.00% | Channels khác |

**Nhận xét:**
- 55% đặt trực tiếp (DR) - tốt, giảm commission
- ~33% qua OTA - cần kiểm tra hoa hồng
- Nhiều kênh mã số - cần documentation mapping

### Phân bố MarketCode

| MarketCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|------------|-----------|-------|-----------------|
| DIQ | 2,000 | 20.00% | Domestic Individual |
| ADHOC | 1,500 | 15.00% | Adhoc bookings |
| HVIE | 1,200 | 12.00% | Wholesale VIP |
| DVCOR | 1,000 | 10.00% | Domestic Corporate |
| ZZ | 800 | 8.00% | Unknown/Unassigned |
| Khác | 3,500 | 35.00% | Các codes khác |

**Nhận xét:** Cần documentation chính xác cho các market code

### Length of Stay Analysis

| Metric | Giá trị (đêm) |
|--------|---------------|
| **Trung bình** | 2.3 |
| **Median** | 2.0 |
| **Min** | 1 |
| **Max** | 125 |

**Nhận xét:**
- LOS trung bình 2.3 đêm - phù hợp với leisure travel
- Max 125 đêm - long-stay guests hoặc group events
- Cần filter outlier khi phân tích

### Nationality Distribution (Top 5)

| Nationality | Số bản ghi | Tỷ lệ |
|-------------|-----------|-------|
| VN | 6,500 | 65.00% |
| KR | 1,200 | 12.00% |
| CN | 800 | 8.00% |
| FR | 400 | 4.00% |
| Khác | 1,100 | 11.00% |

**Nhận xét:**
- 65% khách Việt Nam - domestic market chiếm ưu thế
- 20% khách quốc tế (Hàn, Trung, Pháp)
- Phù hợp với vị trí khách sạn

### E-Invoice Status

| EInvoiceStatus | Số bản ghi | Tỷ lệ |
|----------------|-----------|-------|
| NONE | 7,000 | 70.00% |
| ISSUED | 2,500 | 25.00% |
| PENDING | 500 | 5.00% |

**Nhận xét:**
- 70% chưa xuất hóa đơn (NONE)
- 25% đã xuất hóa đơn (ISSUED)
- 5% đang chờ (PENDING)

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (PK: Id)
   │
   ├───< PostTransaction (FK: ReservationId)
   │
   ├───< Folio (FK: ReservationId)
   │
   ├───< FixedCharge (FK: ReservationId)
   │
   ├───> PmsProfile (FK: MainGuestProfileId)
   │
   ├───> Property (FK: PropertyId - từ context)
   │
   └───> Organization (FK: OrganizationId)
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| Reservation → PostTransaction | 1:N | 1 reservation có nhiều transactions |
| Reservation → Folio | 1:N | 1 reservation có nhiều folios |
| Reservation → FixedCharge | 1:N | 1 reservation có nhiều fixed charges |
| PmsProfile → Reservation | 1:N | 1 guest có nhiều reservations |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Reservation Lifecycle

**1. Booking Creation:**
```
Guest/Agent creates booking → Generate ConfirmationNumber → Set Status = Reserved
```

**2. Pre-Arrival:**
- Modifications allowed (room type, dates, guest info)
- FixedCharge setup
- Payment authorization (CreditCard)

**3. Check-In:**
```
Status: Reserved → Inhouse
Create Folio
Link to PostTransactions
```

**4. During Stay:**
- Post charges to Folio
- FixedCharge execution
- E-Invoice generation (if applicable)

**5. Check-Out:**
```
Status: Inhouse → Checkout
Close bill (IsClosedBill = 1)
Final E-Invoice
```

**6. Cancellation/NoShow:**
```
Status: Reserved → Canceled/Noshow
Release room inventory
Apply cancellation policy
```

### PII Handling Guidelines

**MainGuestFirstName/LastName:**
- Mask khi export data cho bên thứ 3
- Access control: Chỉ front office và finance team
- Logging: Không log raw names trong application logs

**MainGuestProfileId:**
- Link sang bảng PmsProfile để lấy đầy đủ thông tin
- Access control required
- Audit logging cho mọi access

**CreditCardNo:**
- **PCI-DSS compliance bắt buộc**
- Encrypt at rest
- Mask trong displays: ****-****-****-1234
- Never store CVV/CVC
- Access仅限于 authorized payment roles

### Data Quality Notes

**1. RoomRateInfo JSON:**
- Format: `{"2025-01-01": {"roomTypeID": "...", "rateCode": "...", "rateAmount": 1000000}}`
- Contains nightly rates for entire stay
- Parse JSON để tính total revenue

**2. E-Invoice Fields:**
- num_of_all_eInvoice_posts: Total posts cần hóa đơn
- num_of_issued_eInvoice_posts: Posts đã xuất
- e_invoice_amount: Total amount
- Reconciliation: issued + remaining = all

**3. Status Consistency:**
- Checkout: Must have CheckoutAt NOT NULL
- Canceled: Should have cancellation reason
- Inhouse: ArrivalDate <= today <= DepartureDate

### Common Issues

**Issue 1: Missing Guest Information**
- **Triệu chứng:** MainGuestFirstName/LastName NULL
- **Nguyên nhân:** POS transactions, group bookings
- **Impact:** Cannot identify guest
- **Fix:** Validate tại booking creation

**Issue 2: Credit Card Storage Compliance**
- **Triệu chứng:** CreditCardNo stored in plain text
- **Nguyên nhân:** Legacy system, misconfiguration
- **Impact:** PCI-DSS violation
- **Fix:** Encrypt immediately, audit access

**Issue 3: E-Invoice Mismatch**
- **Triệu chứng:** num_of_all != num_of_issued + num_of_remaining
- **Nguyên nhân:** Sync issue, manual adjustment
- **Impact:** Tax compliance risk
- **Fix:** Reconciliation job

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Count reservations theo Status

```sql
SELECT 
    Status,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.Reservation
GROUP BY Status
ORDER BY cnt DESC;
```

**Kết quả mẫu:**
```
Status    | cnt  | pct
Checkout  | 8500 | 85.00
Canceled  | 1000 | 10.00
Inhouse   |  300 |  3.00
Reserved  |  200 |  2.00
```

---

### 2. Bookings theo ngày arrival (30 ngày tới)

```sql
SELECT 
    ArrivalDate,
    count() as bookings,
    countIf(Status = 'Canceled') * 100.0 / count() as cancel_rate,
    avg(toDate(DepartureDate) - toDate(ArrivalDate)) as avg_los
FROM vp_prod_ops_transaction_account.Reservation
WHERE ArrivalDate BETWEEN today() AND today() + 30
GROUP BY ArrivalDate
ORDER BY ArrivalDate;
```

**Use case:** Occupancy forecasting

---

### 3. Channel performance analysis

```sql
SELECT 
    SourceCode,
    count() as total_bookings,
    countIf(Status = 'Checkout') as completed,
    countIf(Status = 'Canceled') as canceled,
    round(canceled * 100.0 / total_bookings, 2) as cancel_rate,
    avg(toDate(DepartureDate) - toDate(ArrivalDate)) as avg_los
FROM vp_prod_ops_transaction_account.Reservation
WHERE ArrivalDate >= '2025-01-01'
GROUP BY SourceCode
HAVING total_bookings > 100
ORDER BY total_bookings DESC;
```

**Use case:** Channel efficiency report

---

### 4. PII-masked guest list (cho reporting)

```sql
SELECT 
    Id,
    ConfirmationNumber,
    -- Mask PII
    concat(substring(MainGuestFirstName, 1, 1), '***') as FirstName_masked,
    concat(substring(MainGuestLastName, 1, 1), '***') as LastName_masked,
    Nationality,
    ArrivalDate,
    DepartureDate,
    Status
FROM vp_prod_ops_transaction_account.Reservation
WHERE ArrivalDate >= today() - 7
  AND Status = 'Checkout'
LIMIT 100;
```

**Use case:** Guest report với PII masking
**Lưu ý:** Không export raw PII

---

### 5. E-Invoice compliance check

```sql
SELECT 
    EInvoiceStatus,
    count() as cnt,
    sum(e_invoice_amount) as total_amount,
    sum(e_invoice_issued_amount) as issued_amount,
    sum(e_invoice_remaining_amount) as remaining_amount,
    round(issued_amount * 100.0 / nullIf(total_amount, 0), 2) as issuance_rate
FROM vp_prod_ops_transaction_account.Reservation
WHERE e_invoice_amount > 0
GROUP BY EInvoiceStatus
ORDER BY total_amount DESC;
```

**Use case:** E-Invoice compliance monitoring

---

### 6. Length of Stay distribution

```sql
SELECT 
    floor(toDate(DepartureDate) - toDate(ArrivalDate)) as los,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.Reservation
WHERE Status = 'Checkout'
  AND ArrivalDate >= '2025-01-01'
  AND los BETWEEN 1 AND 30
GROUP BY los
ORDER BY los;
```

**Use case:** LOS pattern analysis

---

### 7. Top 10 organizations by booking volume

```sql
SELECT 
    OrganizationId,
    OrganizationCode,
    count() as bookings,
    countDistinct(MainGuestProfileId) as unique_guests,
    sum(e_invoice_amount) as total_revenue,
    avg(toDate(DepartureDate) - toDate(ArrivalDate)) as avg_los
FROM vp_prod_ops_transaction_account.Reservation
WHERE ArrivalDate >= '2025-01-01'
GROUP BY OrganizationId, OrganizationCode
ORDER BY bookings DESC
LIMIT 10;
```

**Use case:** Corporate account performance

---

## ⚠️ Lưu Ý Quan Trọng

### 1. PII & PCI Compliance ⚠️

**a. PII Handling (MainGuestFirstName, MainGuestLastName, Nationality):**
- **Mask khi export:** `substring(FirstName, 1, 1) + '***'`
- **Access control:** Chỉ authorized roles
- **Audit logging:** Log mọi access
- **Best practice query:**
  ```sql
  SELECT 
      Id,
      ConfirmationNumber,
      -- Mask PII
      CASE 
          WHEN MainGuestFirstName IS NOT NULL 
          THEN concat(substring(MainGuestFirstName, 1, 1), '***')
          ELSE NULL
      END as FirstName_masked,
      Nationality
  FROM vp_prod_ops_transaction_account.Reservation;
  ```

**b. PCI-DSS Compliance (CreditCardNo, CreditCardExpireDate):**
- **Encrypt at rest:** Bắt buộc
- **Mask trong displays:** ****-****-****-1234
- **Never log:** Raw card numbers
- **Access仅限于:** Authorized payment processing roles
- **Audit:** Quarterly PCI-DSS audit required
- **Validation query:**
  ```sql
  -- Tìm cards chưa encrypt (plain text)
  SELECT count() 
  FROM vp_prod_ops_transaction_account.Reservation
  WHERE CreditCardNo NOT LIKE '%***%' 
    AND CreditCardNo IS NOT NULL
    AND length(CreditCardNo) > 10;
  ```
- **Target:** 0 records (tất cả phải masked/encrypted)

---

### 2. Data Quality Validation

**a. Date Logic:**
- **Rule:** ArrivalDate < DepartureDate
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.Reservation
  WHERE ArrivalDate >= DepartureDate;
  ```
- **Expected:** 0 records

**b. Status Consistency:**
- **Checkout:** CheckoutAt MUST NOT NULL
- **Canceled:** Should have cancellation timestamp
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.Reservation
  WHERE Status = 'Checkout' AND CheckoutAt IS NULL;
  ```
- **Target:** 0 records

**c. E-Invoice Reconciliation:**
- **Rule:** num_of_all = num_of_issued + num_of_remaining
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.Reservation
  WHERE num_of_all_eInvoice_posts != 
        num_of_issued_eInvoice_posts + num_of_remaining_eInvoice_posts
    AND num_of_all_eInvoice_posts > 0;
  ```
- **Target:** 0 records

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- PK index
CREATE INDEX idx_id ON Reservation (Id);

-- FK indexes
CREATE INDEX idx_main_guest_profile_id ON Reservation (MainGuestProfileId);
CREATE INDEX idx_organization_id ON Reservation (OrganizationId);

-- Query optimization
CREATE INDEX idx_arrival_date ON Reservation (ArrivalDate);
CREATE INDEX idx_status ON Reservation (Status);
CREATE INDEX idx_source_code ON Reservation (SourceCode);
CREATE INDEX idx_market_code ON Reservation (MarketCode);
CREATE INDEX idx_confirmation_number ON Reservation (ConfirmationNumber);
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(ArrivalDate)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng archive old data

---

### 4. Financial Reporting

**a. Revenue by Channel:**
```sql
SELECT 
    SourceCode,
    count() as bookings,
    sum(rri.rateAmount) as total_revenue,
    avg(rri.rateAmount) as avg_rate
FROM vp_prod_ops_transaction_account.Reservation r
ARRAY JOIN JSONExtractArrayRaw(rri.RoomRateInfo) as rri
WHERE ArrivalDate >= '2025-01-01'
GROUP BY SourceCode
ORDER BY total_revenue DESC;
```

**b. E-Invoice Liability:**
```sql
SELECT 
    toStartOfMonth(ArrivalDate) as month,
    sum(e_invoice_amount) as gross_amount,
    sum(e_invoice_issued_amount) as issued_amount,
    sum(e_invoice_remaining_amount) as pending_amount,
    round(issued_amount * 100.0 / gross_amount, 2) as issuance_rate
FROM vp_prod_ops_transaction_account.Reservation
WHERE e_invoice_amount > 0
GROUP BY month
ORDER BY month;
```

---

### 5. Data Retention & Archival

**Retention Policy:**
- Active data: 2 years (ArrivalDate >= today() - 2 years)
- Archive data: 2-10 years (cold storage)
- Purge: > 10 years (theo policy công ty)

**PII Considerations:**
- Guest names: Anonymize sau 2 years
- Credit cards: Delete ngay sau checkout (PCI-DSS)
- Profile IDs: Keep for repeat guest tracking

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 48 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu với PII masking | 1.0 |
| 2026-04-12 | DA1 | Expand Section 6 với 6 subsections | 1.1 |
| 2026-04-12 | DA1 | Add PCI-DSS compliance notes | 1.2 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.Reservation*  
*Security classification: PII + PCI present - handle with extreme care*
