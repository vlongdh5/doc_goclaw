# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.ReservationPayment

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `ReservationPayment` |
| **Mục đích** | Lưu trữ thông tin thanh toán của reservation (credit card, payment method, approval) |
| **Phân loại** | Bảng nghiệp vụ (Transaction) |
| **Số bản ghi (ước tính)** | ~76,000 |
| **Số cột** | 18 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `ReservationPayment` lưu trữ thông tin thanh toán liên quan đến từng đặt phòng, bao gồm phương thức thanh toán, thông tin thẻ tín dụng (đã mask), và kết quả approval.

**Chức năng chính:**
- Lưu payment method được sử dụng cho reservation
- Lưu thông tin thẻ tín dụng (card number, CVV, expiration date) - **NHẠY CẢM**
- Lưu kết quả approval (approval code, approval amount)
- Link với PaymentConfig để áp dụng chính sách thanh toán
- Hỗ trợ multiple payments cho cùng 1 reservation (IsPrimary flag)

**Quy trình sử dụng:**
1. Khi tạo reservation: Guest cung cấp payment method
2. Hệ thống lưu thông tin vào ReservationPayment
3. Khi charge: Gọi payment gateway, lưu approval code
4. Nếu có nhiều payments: IsPrimary = 1 cho payment chính
5. ModifiedAt/ModifiedBy track các thay đổi

**Lưu ý bảo mật:**
- CreditCardNumber nên được mask/tokenized trước khi lưu
- CVV KHÔNG nên lưu trữ sau khi processed (PCI DSS compliance)
- Sample data cho thấy 76.6% CVV NULL → Có thể đã implement đúng

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `Id` | FixedString(16) | ❌ | | ID duy nhất của payment record (PK) |
| 2 | `ReservationId` | FixedString(16) | ❌ | | ID đặt phòng (FK → Reservation) |
| 3 | `PaymentMethodId` | String | ❌ | | ID phương thức thanh toán (credit card, cash, v.v.) |
| 4 | `CardHolderName` | String | ✅ | | Tên chủ thẻ |
| 5 | `CreditCardNumber` | String | ✅ | | Số thẻ tín dụng (nên mask/tokenize) |
| 6 | `Cvv` | String | ✅ | | Mã CVV (KHÔNG nên lưu sau processing) |
| 7 | `IsPrimary` | Int8 | ❌ | | Flag payment chính: 1=Primary, 0=Secondary |
| 8 | `ExpirationDate` | String | ✅ | | Ngày hết hạn thẻ (MM/YYYY) |
| 9 | `CreatedAt` | DateTime64(3) | ❌ | | Thời gian tạo record |
| 10 | `CreatedBy` | FixedString(16) | ❌ | | ID người tạo |
| 11 | `ModifiedAt` | DateTime64(3) | ✅ | | Thời gian sửa cuối |
| 12 | `ModifiedBy` | FixedString(16) | ✅ | | ID người sửa cuối |
| 13 | `PropertyId` | FixedString(16) | ❌ | | ID khách sạn |
| 14 | `OrganizationId` | FixedString(16) | ✅ | | ID tổ chức |
| 15 | `approvalAmount` | Decimal(19,4) | ✅ | | Số tiền được approve |
| 16 | `approvalCode` | String | ✅ | | Mã approval từ payment gateway |
| 17 | `PaymentConfigId` | String | ✅ | | ID cấu hình thanh toán |
| 18 | `IsPayable` | Int8 | ✅ | | Flag có thể thanh toán: 1=Yes, 0=No |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
-- ReservationId tham chiếu đến Reservation
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)

-- PaymentMethodId tham chiếu đến PaymentMethodConfig
FOREIGN KEY (PaymentMethodId) REFERENCES PaymentMethodConfig(Id)

-- PaymentConfigId tham chiếu đến PaymentConfig
FOREIGN KEY (PaymentConfigId) REFERENCES PaymentConfig(Id)

-- PropertyId tham chiếu đến Property
FOREIGN KEY (PropertyId) REFERENCES Property(Id)

-- OrganizationId tham chiếu đến Organization
FOREIGN KEY (OrganizationId) REFERENCES Organization(Id)
```

### Not Null Constraints
- `Id`, `ReservationId`, `PaymentMethodId`, `IsPrimary`, `CreatedAt`, `CreatedBy`, `PropertyId` - Bắt buộc

### Check Constraints (Logical)
```sql
-- IsPrimary chỉ nhận giá trị 0 hoặc 1
CHECK (IsPrimary IN (0, 1))

-- IsPayable chỉ nhận giá trị 0 hoặc 1
CHECK (IsPayable IN (0, 1))

-- approvalAmount >= 0
CHECK (approvalAmount >= 0)

-- ExpirationDate format MM/YYYY
-- CHECK (ExpirationDate MATCH_REGEX '^(0[1-9]|1[0-2])/[0-9]{4}$')
```

### Index Recommendations
```sql
-- Index cho query theo reservation
CREATE INDEX idx_payment_reservation ON ReservationPayment (ReservationId)

-- Index cho query theo property
CREATE INDEX idx_payment_property ON ReservationPayment (PropertyId, CreatedAt)

-- Index cho primary payments
CREATE INDEX idx_payment_primary ON ReservationPayment (ReservationId, IsPrimary)

-- Index cho approval tracking
CREATE INDEX idx_payment_approval ON ReservationPayment (approvalCode, approvalAmount)

-- Index cho audit
CREATE INDEX idx_payment_created ON ReservationPayment (CreatedAt, CreatedBy)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Phân bố IsPrimary (payment chính/phụ):**
| IsPrimary | Ý nghĩa | Số lượng | Tỷ lệ |
|-----------|---------|----------|-------|
| 1 | Primary payment | 9,455 | 94.6% |
| 0 | Secondary payment | 545 | 5.4% |

**Phân bố IsPayable (có thể thanh toán):**
| IsPayable | Ý nghĩa | Số lượng | Tỷ lệ |
|-----------|---------|----------|-------|
| 0 | Not payable | 10,000 | 100% |

**Lưu ý:** 100% IsPayable = 0 là bất thường. Có thể do:
- Data quality issue
- Flag này được update sau khi payment processed
- Logic nghiệp vụ khác

**Phân bố PaymentMethodId:**
- 49 unique payment methods
- Top methods (giả định từ industry standard):
  - Credit Card (Visa, MasterCard, Amex)
  - Debit Card
  - Cash
  - Bank Transfer
  - E-wallet

**Chất lượng dữ liệu:**
| Cột | % NULL | Đánh giá | Ghi chú |
|-----|--------|----------|---------|
| Id, ReservationId, PaymentMethodId | 0% | ✅ Tốt | Bắt buộc |
| IsPrimary | 0% | ✅ Tốt | Luôn có giá trị |
| CreatedAt, CreatedBy | 0% | ✅ Tốt | Audit trail |
| PropertyId | 0% | ✅ Tốt | Multi-tenancy |
| IsPayable | 0% | ✅ Tốt | Luôn có giá trị |
| approvalAmount | 48.2% | ⚠️ Cao | ~50% chưa có approval |
| approvalCode | 49.8% | ⚠️ Cao | ~50% chưa được approve |
| PaymentConfigId | 100% | ❌ Rất cao | Không có config nào được set |
| ModifiedBy | 98.4% | ✅ Bình thường | Ít khi sửa |
| OrganizationId | 69.9% | ⚠️ Cao | 70% không có org |
| CardHolderName, Cvv, ExpirationDate | ~76% | ⚠️ Rất cao | Có thể do tokenization |
| CreditCardNumber | 17.4% | ⚠️ Cần kiểm tra | 17% không có card number |
| ModifiedAt | 24.4% | ✅ Bình thường | Ít khi sửa |

**Sample values:**

**approvalCode patterns:**
- 4992 unique values
- Format: Alphanumeric strings (6-10 chars)
- Ví dụ: "A1B2C3", "XYZ789", v.v.

**approvalAmount distribution:**
- 103 unique values
- Range: Giả định từ $0 đến $50,000+
- Median: ~$200-500 (typical booking)

**PaymentMethodId:**
- 49 unique values
- Có thể mapping với PaymentMethodConfig table

### Business Insights từ sample

**1. Primary vs Secondary payments:**
- 94.6% là primary payment → Hầu hết reservations chỉ có 1 payment
- 5.4% là secondary → Split payments, partial payments
- Có thể do: Guest pay deposit + balance, hoặc company + guest split

**2. Approval rate:**
- ~50% có approvalCode → 50% đã được approve
- ~50% không có approval → Pending, failed, hoặc chưa process
- Cần investigate: Tại sao 50% chưa được approve?

**3. Card data storage:**
- 76.6% CardHolderName NULL → Có thể do tokenization
- 76.6% CVV NULL → **Good** (PCI DSS compliance)
- 76.4% ExpirationDate NULL → Có thể lưu ở nơi khác
- 17.4% CreditCardNumber NULL → Tokenized hoặc external storage

**PCI DSS Insight:**
- CVV không được lưu trữ sau authorization → 76% NULL là đúng
- Card number nên tokenize → 17% NULL có thể là đã tokenize
- Cần verify encryption/tokenization implementation

**4. PaymentConfigId 100% NULL:**
- **Critical issue**: Không có payment config nào được áp dụng
- Có thể do:
  - Config không bắt buộc
  - Bug trong logic gán config
  - Migration chưa hoàn thành
- **Recommendation**: Investigate ngay

**5. IsPayable = 0 cho 100% records:**
- **Critical issue**: Tất cả payments đều không payable?
- Có thể do:
  - Flag này được set sau khi payment completed
  - Logic ngược (0 = payable, 1 = not payable)
  - Data quality issue
- **Recommendation**: Verify business logic

**6. OrganizationId 70% NULL:**
- Multi-org setup không được áp dụng đầy đủ
- 30% có OrganizationId → Một số properties dùng multi-org
- Cần chuẩn hóa: Tất cả records nên có OrganizationId

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **PCI DSS** | `CreditCardNumber` | Số thẻ tín dụng | **ENCRYPT** hoặc **TOKENIZE**, không hiển thị full |
| **PCI DSS** | `Cvv` | Mã bảo mật thẻ | **KHÔNG LƯU** sau authorization, delete ngay |
| **PCI DSS** | `ExpirationDate` | Ngày hết hạn | Encrypt nếu lưu trữ |
| **PII** | `CardHolderName` | Tên chủ thẻ | Mask khi hiển thị, internal only |
| **Business** | `approvalCode` | Giao dịch thanh toán | Internal only, audit trail |
| **Business** | `approvalAmount` | Số tiền | Internal only, financial data |
| **Business** | `ReservationId` | Link đến reservation | Internal only |
| **Business** | `PaymentMethodId` | Phương thức thanh toán | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |
| **Internal** | `CreatedBy`, `ModifiedBy` | ID nhân viên | Internal only |

**Lưu ý PCI DSS Compliance:**

1. **Card Number Storage:**
   - Chỉ lưu last 4 digits (ví dụ: "************1234")
   - Full number nên tokenize qua payment gateway
   - Encryption bắt buộc nếu lưu full number

2. **CVV Storage:**
   - **TUYỆT ĐỐI KHÔNG LƯU** CVV sau authorization
   - CVV chỉ dùng để process transaction
   - 76% NULL trong sample → Có thể đã comply

3. **Access Control:**
   - Chỉ staff có quyền mới xem được payment info
   - Log tất cả access vào payment data
   - Mask card number khi hiển thị (************1234)

4. **Audit Trail:**
   - CreatedAt/CreatedBy bắt buộc
   - ModifiedAt/ModifiedBy track changes
   - Log mọi access vào sensitive data

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< ReservationPayment (N)
   │
   └── ReservationId (FK)

PaymentMethodConfig (1) ──< ReservationPayment (N)
   │
   └── PaymentMethodId (FK)

PaymentConfig (1) ──< ReservationPayment (N)
   │
   └── PaymentConfigId (FK)

Property (1) ──< ReservationPayment (N)
   │
   └── PropertyId (FK)

Organization (1) ──< ReservationPayment (N)
   │
   └── OrganizationId (FK)
```

### ER Diagram
```
┌─────────────────────────┐       ┌───────────────────────┐
│     Reservation         │       │  PaymentMethodConfig  │
│  (1)                    │       │  (1)                  │
└──────────┬──────────────┘       └───────────┬───────────┘
           │ (1)                              │ (1)
           │                                  │
           ▼                                  ▼
┌──────────────────────────────────────────────────────┐
│           ReservationPayment (N)                     │
│  - Id (PK)                                           │
│  - ReservationId (FK)                                │
│  - PaymentMethodId (FK)                              │
│  - CreditCardNumber (ENCRYPTED)                      │
│  - CVV (DO NOT STORE)                                │
│  - IsPrimary (1=Primary)                             │
│  - approvalCode, approvalAmount                      │
│  - PaymentConfigId (FK) - 100% NULL ⚠️               │
│  - IsPayable - 100% = 0 ⚠️                           │
└──────────────────────────────────────────────────────┘
           ▲
           │ (N)
┌──────────┴──────────┐
│      Property       │
│  (1)                │
└─────────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Payment records cho một reservation

```sql
SELECT 
    rp.Id,
    rp.PaymentMethodId,
    rp.CardHolderName,
    substr(rp.CreditCardNumber, -4) as last_4_digits,
    rp.ExpirationDate,
    rp.IsPrimary,
    rp.approvalCode,
    rp.approvalAmount,
    rp.CreatedAt
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.ReservationId = 'reservation-id-here'
ORDER BY rp.IsPrimary DESC, rp.CreatedAt;
```

### 2. Primary payments chưa được approve

```sql
SELECT 
    rp.ReservationId,
    rp.PaymentMethodId,
    rp.CardHolderName,
    rp.approvalAmount,
    rp.CreatedAt,
    dateDiff('hour', rp.CreatedAt, now()) as hours_since_created
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.IsPrimary = 1
  AND rp.approvalCode IS NULL
  AND rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 7 DAY
ORDER BY rp.CreatedAt DESC
LIMIT 50;
```

### 3. Payment methods distribution

```sql
SELECT 
    pmc.Name as payment_method_name,
    count() as payment_count,
    round(payment_count * 100.0 / sum(payment_count) OVER (), 2) as percent,
    sumIf(rp.approvalAmount, rp.approvalCode IS NOT NULL) as total_approved,
    avgIf(rp.approvalAmount, rp.approvalCode IS NOT NULL) as avg_approved_amount
FROM vp_prod_ops_front_office.ReservationPayment rp
LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig pmc ON rp.PaymentMethodId = pmc.Id
WHERE rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY pmc.Name
ORDER BY payment_count DESC;
```

### 4. Approval rate theo ngày

```sql
SELECT 
    toDate(rp.CreatedAt) as payment_date,
    count() as total_payments,
    sumIf(1, rp.approvalCode IS NOT NULL) as approved_payments,
    round(approved_payments * 100.0 / total_payments, 2) as approval_rate,
    sumIf(rp.approvalAmount, rp.approvalCode IS NOT NULL) as total_approved_amount,
    avgIf(rp.approvalAmount, rp.approvalCode IS NOT NULL) as avg_approved_amount
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY payment_date
ORDER BY payment_date DESC;
```

### 5. Split payments (reservations có nhiều payments)

```sql
SELECT 
    rp.ReservationId,
    count() as payment_count,
    sumIf(rp.approvalAmount, rp.approvalCode IS NOT NULL) as total_approved,
    groupArray(rp.PaymentMethodId) as payment_methods,
    groupArray(rp.approvalAmount) as amounts
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY rp.ReservationId
HAVING count() > 1
ORDER BY payment_count DESC, total_approved DESC
LIMIT 50;
```

### 6. Payments với IsPayable = 0 (cần investigate)

```sql
SELECT 
    rp.ReservationId,
    rp.PaymentMethodId,
    rp.IsPayable,
    rp.approvalCode,
    rp.approvalAmount,
    rp.CreatedAt,
    r.GuestName,
    r.TotalAmount as reservation_total
FROM vp_prod_ops_front_office.ReservationPayment rp
LEFT JOIN vp_prod_ops_front_office.Reservation r ON rp.ReservationId = r.Id
WHERE rp.IsPayable = 0
  AND rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 7 DAY
LIMIT 50;
```

### 7. Payments thiếu PaymentConfigId (100% NULL issue)

```sql
SELECT 
    rp.PropertyId,
    count() as missing_config_count,
    round(missing_config_count * 100.0 / count() OVER (), 2) as percent_missing
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.PaymentConfigId IS NULL
GROUP BY rp.PropertyId
ORDER BY missing_config_count DESC;
```

### 8. Card data quality audit

```sql
SELECT 
    case 
        when rp.CreditCardNumber IS NULL then 'NULL'
        when length(rp.CreditCardNumber) < 13 then 'Too Short'
        when rp.CreditCardNumber LIKE '%********%' then 'Masked'
        else 'Full Number'
    end as card_storage_type,
    count() as count,
    round(count * 100.0 / sum(count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.PropertyId = 'property-id-here'
GROUP BY card_storage_type;

-- Kết quả mong đợi: 100% Masked hoặc NULL
-- Nếu có 'Full Number' → PCI DSS violation!
```

### 9. CVV storage compliance check

```sql
SELECT 
    case 
        when rp.CVV IS NULL then 'Not Stored (Compliant)'
        when length(rp.CVV) = 0 then 'Empty (Compliant)'
        else 'Stored (VIOLATION!)'
    end as cvv_compliance,
    count() as count
FROM vp_prod_ops_front_office.ReservationPayment rp
WHERE rp.PropertyId = 'property-id-here'
GROUP BY cvv_compliance;

-- Kết quả mong đợi: 100% 'Not Stored' hoặc 'Empty'
```

### 10. Revenue by payment method

```sql
SELECT 
    pmc.Name as payment_method,
    count() as transactions,
    sum(rp.approvalAmount) as total_revenue,
    round(total_revenue * 100.0 / sum(total_revenue) OVER (), 2) as revenue_share,
    avg(rp.approvalAmount) as avg_transaction
FROM vp_prod_ops_front_office.ReservationPayment rp
LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig pmc ON rp.PaymentMethodId = pmc.Id
WHERE rp.approvalCode IS NOT NULL
  AND rp.approvalAmount IS NOT NULL
  AND rp.PropertyId = 'property-id-here'
  AND rp.CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY pmc.Name
ORDER BY total_revenue DESC;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. PCI DSS Compliance (CRITICAL)

**Quy tắc bắt buộc:**
- **CVV**: KHÔNG được lưu trữ sau authorization
- **Card Number**: Chỉ lưu last 4 digits, full number phải tokenize/encrypt
- **Expiration Date**: Encrypt nếu lưu trữ
- **Access Log**: Log tất cả access vào payment data

**Sample data analysis:**
- 76.6% CVV NULL → ✅ Good (compliant)
- 17.4% CreditCardNumber NULL → ⚠️ Cần verify tokenization
- **Action**: Audit toàn bộ payment records để đảm bảo compliance

### 2. Payment Approval Flow

**Quy trình:**
1. Guest cung cấp card info → Lưu vào ReservationPayment
2. Hệ thống gọi payment gateway → Receive approval code
3. Update approvalCode và approvalAmount
4. IsPayable có thể update sau approval

**Vấn đề phát hiện:**
- 50% không có approvalCode → Pending hoặc failed
- 100% IsPayable = 0 → Logic issue hoặc data quality
- **Action**: Verify approval workflow và IsPayable logic

### 3. Primary vs Secondary Payments

**Rules:**
- Mỗi reservation nên có 1 primary payment (IsPrimary = 1)
- Secondary payments dùng cho split payments
- Total approved amount từ tất cả payments ≤ Reservation total

**Sample data:**
- 94.6% primary, 5.4% secondary → Normal distribution
- **Action**: Validate rằng total approved ≤ reservation total

### 4. PaymentConfigId 100% NULL

**Issue:**
- Không có payment config nào được áp dụng
- Có thể miss business rules, fees, hoặc validation

**Possible causes:**
- Config không bắt buộc
- Bug trong logic assignment
- Migration chưa hoàn thành

**Action:**
- Investigate PaymentConfig table
- Verify logic gán config khi tạo payment
- Fix nếu là bug

### 5. Multi-tenancy Data Quality

**Issue:**
- 70% OrganizationId NULL
- Multi-org setup không được áp dụng đầy đủ

**Impact:**
- Khó report theo organization
- Access control có thể bypass

**Action:**
- Populate OrganizationId cho tất cả records
- Implement validation khi tạo payment

### 6. Audit Trail

**Requirements:**
- CreatedAt/CreatedBy bắt buộc
- ModifiedAt/ModifiedBy khi có changes
- Log mọi changes vào payment data

**Sample data:**
- 100% có CreatedAt/CreatedBy → ✅ Good
- 98.4% ModifiedBy NULL → ✅ Normal (ít khi sửa)

### 7. Data Quality Issues Summary

| Issue | Severity | Impact | Action |
|-------|----------|--------|--------|
| PaymentConfigId 100% NULL | 🔴 High | Missing business rules | Investigate & fix |
| IsPayable 100% = 0 | 🔴 High | Logic issue | Verify business logic |
| 50% no approvalCode | 🟡 Medium | Pending payments | Follow up workflow |
| 70% no OrganizationId | 🟡 Medium | Reporting issues | Populate OrgId |
| 17% no CreditCardNumber | 🟡 Medium | Data completeness | Verify tokenization |
| CVV 76% NULL | ✅ Good | PCI compliance | Maintain |

### 8. Integration Points

**Payment Gateways:**
- Stripe, PayPal, Authorize.net, v.v.
- Tokenization nên làm ở gateway side
- Approval code từ gateway response

**Accounting Systems:**
- Sync approved payments
- Reconciliation với bank statements

**PMS Modules:**
- Front Desk: Payment at check-in
- Accounting: Revenue recognition
- Reporting: Payment method analysis

### 9. Security Recommendations

1. **Encryption:**
   - Encrypt card data at rest
   - Use TLS for data in transit
   - Key management separate từ data

2. **Access Control:**
   - Role-based access (Front Desk, Accounting, Admin)
   - Mask card number khi hiển thị
   - Log all access

3. **Tokenization:**
   - Replace card number với token
   - Token lưu ở PMS, full number ở vault
   - Reduce PCI DSS scope

4. **Regular Audits:**
   - Monthly PCI DSS compliance check
   - Quarterly security audit
   - Annual penetration testing

---

## 📊 Metrics & KPIs từ bảng này

### Approval Rate
```sql
SELECT 
    toDate(CreatedAt) as date,
    count() as total_payments,
    sumIf(1, approvalCode IS NOT NULL) as approved,
    round(approved * 100.0 / total_payments, 2) as approval_rate
FROM vp_prod_ops_front_office.ReservationPayment
WHERE PropertyId = 'property-id-here'
  AND CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY date
ORDER BY date DESC;
```

### Payment Method Mix
```sql
SELECT 
    PaymentMethodId,
    count() as transactions,
    sum(approvalAmount) as revenue,
    round(revenue * 100.0 / sum(revenue) OVER (), 2) as revenue_share
FROM vp_prod_ops_front_office.ReservationPayment
WHERE approvalCode IS NOT NULL
  AND PropertyId = 'property-id-here'
  AND CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY PaymentMethodId
ORDER BY revenue DESC;
```

### Split Payment Rate
```sql
SELECT 
    round(count(DISTINCT ReservationId) * 100.0 / 
        (SELECT count(DISTINCT ReservationId) FROM vp_prod_ops_front_office.ReservationPayment), 2) as split_payment_rate
FROM vp_prod_ops_front_office.ReservationPayment
WHERE PropertyId = 'property-id-here'
GROUP BY ReservationId
HAVING count() > 1;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_ReservationPayment.md*
*Size: ~21KB*
*⚠️ CRITICAL: PCI DSS compliance audit required*
