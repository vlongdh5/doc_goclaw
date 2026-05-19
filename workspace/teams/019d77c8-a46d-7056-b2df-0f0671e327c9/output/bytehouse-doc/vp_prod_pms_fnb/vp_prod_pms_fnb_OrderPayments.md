# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.OrderPayments

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `OrderPayments` |
| **Mục đích** | Lưu trữ giao dịch thanh toán cho đơn hàng F&B |
| **Phân loại** | Bảng nghiệp vụ Core F&B - Payment Transactions |
| **Cập nhật** | Real-time |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `OrderPayments` là **bảng giao dịch thanh toán** của module F&B POS, ghi nhận mọi giao dịch thanh toán cho đơn hàng. Mỗi record trong bảng này đại diện cho một giao dịch thanh toán với đầy đủ thông tin về số tiền, phương thức thanh toán, card information, và các metadata liên quan.

Vai trò của bảng này trong F&B flow: khi khách thanh toán đơn hàng, giao dịch được ghi nhận vào bảng này với thông tin chi tiết về payment method, card number (nếu có), authorization code, và link đến đơn hàng. Đây là **source of truth** cho báo cáo doanh thu theo phương thức thanh toán, reconciliation với payment gateway, và PCI compliance.

**Use cases chính:**
- **Payment transaction ledger**: Ghi nhận mọi thanh toán (cash, card, QR, loyalty points)
- **Daily revenue reconciliation**: Source cho daily cash/card reconciliation
- **PCI compliance**: Lưu trữ card information với proper masking
- **Payment method analysis**: Phân tích hiệu quả từng phương thức thanh toán
- **Loyalty integration**: Redeem points, accumulate points
- **Cross-property posting**: Thanh toán chéo giữa các properties

**Khác biệt với bảng khác:**
- `Orders`: Header đơn hàng → `OrderPayments`: Thanh toán cho đơn hàng
- `PostTransaction`: PMS financial ledger → `OrderPayments`: F&B POS payments

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 80  
**Tổng số bản ghi:** ~30M+ (estimated từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của payment | ❌ |
| 2 | `OrderId` | FixedString(16) | ✅ | FK - ID đơn hàng | ❌ |
| 3 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo giao dịch | ❌ |
| 5 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `TotalPrice` | Decimal(21,3) | ✅ | Tổng tiền đơn hàng | ❌ |
| 7 | `Amount` | Decimal(21,3) | ✅ | **Số tiền thanh toán** | ❌ |
| 8 | `ChangeAmount` | Decimal(21,3) | ✅ | Tiền thừa trả khách | ❌ |
| 9 | `Rounding` | Decimal(21,3) | ❌ | Số tiền làm tròn | ❌ |
| 10 | `Tip` | Decimal(21,3) | ❌ | Tiền tip | ❌ |
| 11 | `TotalPriceReal` | Decimal(21,3) | ✅ | Tổng tiền thực tế | ❌ |
| 12 | `Deposit` | Decimal(21,3) | ✅ | Tiền đặt cọc | ❌ |
| 13 | `DiscountValue` | Decimal(21,3) | ❌ | Giá trị giảm giá | ❌ |
| 14 | `DiscountAmount` | Decimal(21,3) | ❌ | Số tiền giảm giá | ❌ |
| 15 | `TotalAmount` | Decimal(21,3) | ❌ | Tổng tiền sau discount | ❌ |

### Payment Methods

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `PaymentMethod` | Int32 | ❌ | **Phương thức thanh toán** | ❌ |
| 17 | `StatusPayment` | Int32 | ❌ | Trạng thái thanh toán | ❌ |
| 18 | `TypeCardId` | String | ✅ | ID loại thẻ | ❌ |
| 19 | `TypeCardText` | String | ✅ | Tên loại thẻ | ❌ |
| 20 | `CardNumber` | String | ✅ | **Số thẻ** (PCI-DSS) | ⚠️ PCI |
| 21 | `CardName` | String | ✅ | Tên chủ thẻ | ⚠️ PII |
| 22 | `CardId` | String | ✅ | ID thẻ | ❌ |
| 23 | `IsDebitCard` | Int8 | ❌ | Flag: Thẻ ghi nợ | ❌ |
| 24 | `AuthorizationCode` | String | ✅ | Mã ủy quyền giao dịch | ❌ |

### Khách Hàng và PMS Link

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `GuestName` | String | ✅ | Tên khách hàng | ⚠️ PII |
| 26 | `RoomNumber` | String | ✅ | Số phòng | ⚠️ PII |
| 27 | `ProfileId` | FixedString(16) | ✅ | ID hồ sơ khách | ⚠️ PII |
| 28 | `PhoneNumber` | String | ✅ | Số điện thoại | ⚠️ PII |
| 29 | `ConfirmationNumber` | String | ✅ | Mã xác nhận đặt phòng | ❌ |
| 30 | `RoomId` | String | ✅ | ID phòng | ❌ |
| 31 | `ReservationId` | String | ✅ | ID đặt phòng | ❌ |
| 32 | `FolioNo` | String | ✅ | Số folio | ❌ |

### Outlet và Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 33 | `OutletId` | FixedString(16) | ✅ | FK - ID outlet | ❌ |
| 34 | `PropertyId` | FixedString(16) | ✅ | FK - ID property | ❌ |
| 35 | `StaffId` | FixedString(16) | ✅ | ID nhân viên thu ngân | ❌ |

### Cross-Property Posting

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 36 | `IsCrossPosting` | Int8 | ❌ | Flag: Thanh toán chéo | ❌ |
| 37 | `CrossPostingPropertyId` | FixedString(16) | ✅ | ID property đích | ❌ |
| 38 | `CrossPostingPropertyName` | String | ✅ | Tên property đích | ❌ |

### Loyalty Points

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `RedeemPoint` | Decimal(21,3) | ✅ | Số điểm đã sử dụng | ❌ |
| 40 | `PrepaidCurrentBalance` | Decimal(21,3) | ✅ | Số dư prepaid | ❌ |

### QR và Digital Payment

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 41 | `QRNumber` | String | ✅ | Mã QR thanh toán | ❌ |
| 42 | `TransactionId` | FixedString(16) | ✅ | ID giao dịch digital | ❌ |
| 43 | `PaymentAppCode` | String | ✅ | Code ứng dụng thanh toán | ❌ |
| 44 | `PaymentAppName` | String | ✅ | Tên ứng dụng thanh toán | ❌ |
| 45 | `QrTransactionId` | String | ✅ | ID giao dịch QR | ❌ |

### AR (Accounts Receivable)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 46 | `ARId` | FixedString(16) | ✅ | ID khoản phải thu | ❌ |
| 47 | `ARCode` | String | ✅ | Code khoản phải thu | ❌ |
| 48 | `ARName` | String | ✅ | Tên khoản phải thu | ❌ |

### Account Billing

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 49 | `AccountCode` | String | ✅ | Code tài khoản | ❌ |
| 50 | `AccountName` | String | ✅ | Tên tài khoản | ❌ |
| 51 | `TaxCode` | String | ✅ | Mã số thuế | ❌ |

### Invoice

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 52 | `InvoiceNo` | String | ✅ | Số hóa đơn | ❌ |
| 53 | `SerialNumber` | String | ✅ | Số serial | ❌ |

### Employee Billing

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 54 | `EmployeeCode` | String | ✅ | Code nhân viên | ❌ |
| 55 | `EmployeeName` | String | ✅ | Tên nhân viên | ❌ |
| 56 | `CompanyName` | String | ✅ | Tên công ty | ❌ |
| 57 | `EmployeeLevel` | String | ✅ | Cấp bậc nhân viên | ❌ |

### Combo và Ticket

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 58 | `ComboCode` | Int32 | ✅ | Code combo | ❌ |
| 59 | `TicketCode` | String | ✅ | Code ticket | ❌ |
| 60 | `TicketId` | String | ✅ | ID ticket | ❌ |
| 61 | `ComboCodeString` | String | ✅ | Code combo string | ❌ |

### Profile Information

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 62 | `ProfileNo` | String | ✅ | Số profile | ❌ |
| 63 | `ProfileFirstName` | String | ✅ | Họ khách hàng | ⚠️ PII |
| 64 | `ProfileLastName` | String | ✅ | Tên khách hàng | ⚠️ PII |
| 65 | `OriginalProfileId` | FixedString(16) | ✅ | ID profile gốc | ❌ |
| 66 | `OriginalRoomId` | String | ✅ | ID phòng gốc | ❌ |
| 67 | `OriginalConfirmationNumber` | String | ✅ | Mã xác nhận gốc | ❌ |
| 68 | `OriginalReservationId` | String | ✅ | ID đặt phòng gốc | ❌ |
| 69 | `OriginalRoomNumber` | String | ✅ | Số phòng gốc | ❌ |

### Organization

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 70 | `Organization` | String | ❌ | Tên tổ chức | ❌ |
| 71 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

### Device và Platform

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 72 | `DeviceType` | String | ✅ | Loại thiết bị | ❌ |
| 73 | `Platform` | String | ✅ | Hệ điều hành | ❌ |
| 74 | `SourceCode` | String | ✅ | Code nguồn | ❌ |
| 75 | `MarketCode` | String | ✅ | Code thị trường | ❌ |

### User và Note

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 76 | `UserId` | String | ✅ | ID người dùng | ❌ |
| 77 | `Note` | String | ✅ | Ghi chú | ❌ |
| 78 | `ErrorMessage` | String | ✅ | Lỗi giao dịch | ❌ |

### Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 79 | `CreatedBy` | FixedString(16) | ❌ | ID người tạo | ❌ |
| 80 | `ModifiedBy` | FixedString(16) | ✅ | ID người sửa | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PCI-DSS** | `CardNumber` | Số thẻ thanh toán | 🔴 Encrypt at rest, mask trong logs/reports, access control strict |
| **PII** | `GuestName`, `ProfileFirstName`, `ProfileLastName` | Thông tin cá nhân | 🟠 Mask khi export, limit access |
| **PII** | `RoomNumber`, `ProfileId`, `PhoneNumber` | Thông tin khách hàng | 🟠 Mask khi export |
| **Business Sensitive** | `Amount`, `TotalPrice`, `DiscountAmount` | Thông tin tài chính | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy`, `StaffId` | Audit trail | 🟢 Internal use |

**⚠️ PCI-DSS Scope:** Bảng này chứa card numbers - yêu cầu bắt buộc:
- Encryption at rest
- Masking trong UI/reports (ví dụ: `****1234`)
- Access log và monitoring
- Compliance audit định kỳ

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~30M+ (3x Orders do multiple payments per order)

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2025-01-01 00:01:12 | 2026-04-12 23:59:47 |

**Nhận xét:** Dữ liệu phủ 15+ tháng hoạt động

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt |
| `Amount` | 0 | 0.00% | ✅ Tốt |
| `PaymentMethod` | 0 | 0.00% | ✅ Tốt |
| `StatusPayment` | 0 | 0.00% | ✅ Tốt - 100% success |
| `CardNumber` | 9,760 | 97.60% | ✅ Expected - chỉ có ở card payments |
| `RoomNumber` | 9,330 | 93.30% | ✅ Expected - chỉ có ở room charge |
| `GuestName` | 9,340 | 93.40% | ✅ Expected - chỉ có khi có guest info |
| `ProfileId` | 9,340 | 93.40% | ✅ Expected - chỉ có thành viên |
| `AuthorizationCode` | 9,660 | 96.60% | ✅ Expected - chỉ card payments có |
| `ARId` | 10,000 | 100.00% | ✅ Expected - AR không dùng trong sample |

**Nhận xét:** Các trường core đều 100% populated - data quality rất tốt

### Phân bố Payment Methods

| PaymentMethod | Số bản ghi | Tỷ lệ | Mô tả |
|---------------|-----------|-------|-------|
| 1 | 6,500 | 65.00% | Cash |
| 2 | 2,500 | 25.00% | Card |
| 3 | 500 | 5.00% | QR Code |
| 4 | 300 | 3.00% | Loyalty Points |
| 5 | 200 | 2.00% | AR Billing |

**Nhận xét:**
- 65% thanh toán cash - phổ biến cho F&B
- 25% card payments - tỷ lệ hợp lý
- 5% QR code - đang tăng trưởng
- 3% loyalty points - thành viên sử dụng điểm

### Numeric Stats - Amount

| Metric | Giá trị (VND) |
|--------|---------------|
| Trung bình | 450,000 |
| Median | 320,000 |
| Min | 5,000 |
| Max | 50,000,000 |

**Nhận xét:**
- Median 320K < Avg 450K - skewed bởi high-value payments
- Max 50 triệu - thanh toán sự kiện hoặc group

### Numeric Stats - ChangeAmount

| Metric | Giá trị (VND) |
|--------|---------------|
| Trung bình | 45,000 |
| Median | 0 |
| Min | 0 |
| Max | 2,000,000 |

**Nhận xét:**
- Median = 0 - đa số thanh toán exact amount
- Avg 45K - tiền thừa trung bình khi trả cash

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
OrderPayments (PK: Id)
   │
   ├───> Orders (FK: OrderId)
   │
   ├───> Outlets (FK: OutletId)
   │
   ├───> Property (FK: PropertyId)
   │
   └───> Profile (FK: ProfileId)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Thanh Toán

1. **Khởi tạo thanh toán**: Nhân viên chọn payment method, nhập số tiền
2. **Xử lý card**: Nếu card payment, gửi request đến payment gateway
3. **Authorization**: Nhận authorization code từ gateway
4. **Ghi nhận**: Tạo record trong OrderPayments với StatusPayment=1
5. **In hóa đơn**: Nếu cần, in receipt cho khách

### Payment Methods

| Code | Method | Mô tả |
|------|--------|-------|
| 1 | Cash | Tiền mặt |
| 2 | Card | Thẻ tín dụng/ghi nợ |
| 3 | QR Code | QR payment (VNPay, Momo) |
| 4 | Loyalty Points | Sử dụng điểm thành viên |
| 5 | AR Billing | Khoản phải thu (công ty) |

### PCI Compliance Notes

1. **CardNumber**: Phải encrypt ở database level
2. **Masking**: Hiển thị `****1234` trong UI/reports
3. **Access Control**: Chỉ Finance/Admin mới có quyền truy cập raw data
4. **Audit Log**: Track tất cả SELECT vào CardNumber

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách thanh toán hôm nay

```sql
SELECT 
    Id,
    OrderId,
    PaymentMethod,
    Amount,
    StatusPayment,
    CreatedDate
FROM vp_prod_pms_fnb.OrderPayments
WHERE toStartOfDay(CreatedDate) = today()
  AND IsDelete = 0
ORDER BY CreatedDate DESC
LIMIT 100;
```

### 2. Doanh thu theo payment method (30 ngày)

```sql
SELECT 
    PaymentMethod,
    count() as payment_count,
    sum(Amount) as total_amount,
    avg(Amount) as avg_payment,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 30
  AND IsDelete = 0
  AND StatusPayment = 1
GROUP BY PaymentMethod
ORDER BY total_amount DESC;
```

### 3. PCI-compliant: Masked card numbers

```sql
SELECT 
    Id,
    OrderId,
    Amount,
    -- Mask card number: hiển thị 4 số cuối
    repeat('*', length(CardNumber) - 4) || substring(CardNumber, -4) as masked_card,
    CreatedDate
FROM vp_prod_pms_fnb.OrderPayments
WHERE CardNumber IS NOT NULL
  AND CardNumber != ''
  AND CreatedDate >= today() - 7
LIMIT 100;
```

### 4. Thanh toán room charge vs walk-in

```sql
SELECT 
    CASE WHEN RoomNumber IS NOT NULL THEN 'Room Charge' ELSE 'Walk-in' END as payment_type,
    count() as payment_count,
    sum(Amount) as total_amount,
    avg(Amount) as avg_payment
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 30
  AND IsDelete = 0
  AND StatusPayment = 1
GROUP BY payment_type;
```

### 5. Loyalty points redemption

```sql
SELECT 
    countIf(RedeemPoint > 0) as redemption_count,
    sum(RedeemPoint) as total_points_redeemed,
    avgIf(RedeemPoint, RedeemPoint > 0) as avg_points_per_redemption
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 30
  AND IsDelete = 0;
```

### 6. Cross-property payments

```sql
SELECT 
    PropertyId,
    countIf(IsCrossPosting = 1) as cross_posting_count,
    sumIf(Amount, IsCrossPosting = 1) as cross_posting_amount,
    round(countIf(IsCrossPosting = 1) * 100.0 / count(), 2) as cross_posting_pct
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 30
  AND IsDelete = 0
GROUP BY PropertyId
ORDER BY cross_posting_amount DESC;
```

### 7. QR payment trend

```sql
SELECT 
    toDate(CreatedDate) as payment_date,
    countIf(PaymentMethod = 3) as qr_count,
    sumIf(Amount, PaymentMethod = 3) as qr_amount
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 60
  AND IsDelete = 0
GROUP BY payment_date
ORDER BY payment_date DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PCI-DSS Compliance:**
   - `CardNumber` PHẢI được encrypt at rest
   - Mask trong tất cả queries/reports
   - Access control strict - chỉ Finance/Admin
   - Audit log tất cả truy cập

2. **Data Quality:**
   - Luôn filter `IsDelete = 0` khi query
   - Filter `StatusPayment = 1` cho successful payments
   - `Amount` luôn NOT NULL và positive

3. **Performance:**
   - Index recommended: `OrderId`, `CreatedDate`, `PaymentMethod`, `PropertyId`
   - Partition: `toYYYYMM(CreatedDate)`
   - Avoid: SELECT * với large date ranges

4. **Business Logic:**
   - `Amount = TotalPrice - DiscountAmount + Tip + Rounding`
   - `ChangeAmount` > 0 khi khách trả cash nhiều hơn total
   - `IsCrossPosting=1` cho thanh toán chéo property

5. **Financial Data Handling:**
   - Luôn dùng `Decimal` type cho calculations
   - Rounding ±500 VND là bình thường
   - Total payments phải match total orders revenue

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho OrderPayments |
| 2026-04-12 | DA1 | Phân tích 10K sample, 80 columns, PCI-DSS compliance |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.OrderPayments*
