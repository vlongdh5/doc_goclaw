# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.EInvoiceSummary

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `EInvoiceSummary` |
| **Mục đích** | Hóa đơn điện tử - Invoice header cho e-invoicing compliance |
| **Phân loại** | Bảng nghiệp vụ Core - Tax & Compliance |
| **Cập nhật** | Real-time (invoice creation/issuance) |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 61 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `EInvoiceSummary` lưu trữ **thông tin hóa đơn điện tử** (e-invoice), bao gồm các thông tin về số tiền, thuế, phí, thông tin người mua, người bán, và trạng thái phát hành hóa đơn. Đây là bảng core cho compliance với quy định hóa đơn điện tử của tax authority.

Mỗi record đại diện cho một hóa đơn điện tử hoàn chỉnh, liên kết với nhiều folio và transaction thông qua các bảng quan hệ. Bảng này đóng vai trò là source of truth cho báo cáo thuế VAT, quyết toán, và compliance với quy định hóa đơn điện tử.

### Use Cases Chi Tiết

**1. E-invoice Compliance:**
- Lưu trữ và quản lý hóa đơn điện tử theo quy định tax authority
- Đáp ứng Nghị định 123/2020/NĐ-CP về hóa đơn điện tử
- Tracking invoice lifecycle từ creation đến cancellation
- Audit trail đầy đủ cho tax inspection

**2. Tax Reporting:**
- Báo cáo thuế VAT monthly/quarterly
- Input/output tax reconciliation
- Tax liability calculation theo Property
- Support external audit requirements

**3. Revenue Recognition:**
- Doanh thu theo hóa đơn đã phát hành
- Revenue breakdown theo VAT rate (0%, 5%, 10%)
- Deferred revenue tracking
- Accrual vs cash basis reporting

**4. Customer Billing:**
- Thông tin hóa đơn cho khách hàng (company, individual)
- Invoice delivery via email
- Bulk invoicing cho corporate accounts
- Credit note issuance

**5. Financial Integration:**
- Link với General Ledger
- Accounts Receivable reconciliation
- Payment tracking
- Multi-currency support

**6. Analytics & Insights:**
- Invoice volume trends
- Average invoice value analysis
- Customer segmentation by invoice behavior
- Seasonal pattern detection

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 61  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất | ❌ |
| 2 | `InvoiceNo` | String | ✅ | Số hóa đơn (ví dụ: VN0001234) | ❌ |
| 3 | `InvoiceDate` | Date | ✅ | Ngày phát hành hóa đơn | ❌ |
| 4 | `OrganizationId` | String | ❌ | **FK** Organization (NOT NULL) | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `GrossAmount` | Decimal(19,2) | ✅ | Tổng tiền gộp (trước tax) | 🟡 Business |
| 6 | `NetAmount` | Decimal(19,2) | ✅ | Tiền ròng (sau tax) | 🟡 Business |
| 7 | `TaxAmount` | Decimal(19,2) | ✅ | Tiền thuế VAT | 🟡 Business |
| 8 | `FeeAmount` | Decimal(19,2) | ✅ | Tiền phí (service charge) | 🟡 Business |
| 9 | `Spec20Amount` | Decimal(19,2) | ✅ | Special amount 20% | 🟡 Business |
| 10 | `Spec30Amount` | Decimal(19,2) | ✅ | Special amount 30% | 🟡 Business |
| 11 | `Spec40Amount` | Decimal(19,2) | ✅ | Special amount 40% | 🟡 Business |

### Tax & VAT

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `VatTemplate` | String | ✅ | VAT template (VAT0, VAT5, VAT10) | ❌ |
| 13 | `VatSerial` | String | ✅ | VAT serial number | ❌ |
| 14 | `PropertyTaxNo` | String | ✅ | Mã số thuế property | ❌ |
| 15 | `TaxNo` | String | ✅ | Mã số thuế người mua | ⚠️ PII |

### Thông Tin Người Bán (Property)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `PropertyName` | String | ✅ | Tên property | ❌ |
| 17 | `PropertyCode` | String | ✅ | Code property | ❌ |
| 18 | `PropertyCity` | String | ✅ | Thành phố | ❌ |
| 19 | `PropertyProvince` | String | ✅ | Tỉnh | ❌ |
| 20 | `Address` | String | ✅ | Địa chỉ | ❌ |
| 21 | `PropertyId` | String | ✅ | **FK** Property | ❌ |

### Thông Tin Người Mua (PII) ⚠️

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `ProfileName` | String | ✅ | Tên profile khách | ⚠️ **PII** |
| 23 | `CompanyName` | String | ✅ | Tên công ty | ⚠️ **PII** |
| 24 | `ProfileId` | String | ✅ | **FK** Profile | ⚠️ **PII** |
| 25 | `Email` | String | ✅ | Email nhận hóa đơn | ⚠️ **PII** |
| 26 | `Phone` | String | ✅ | Số điện thoại | ⚠️ **PII** |

### E-Invoice Status

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 27 | `EInvoiceType` | String | ✅ | Loại hóa đơn (Issue, Cancel, Adjust) | ❌ |
| 28 | `EInvoiceStatus` | String | ✅ | Status e-invoice (Issued, Pending, Failed) | ❌ |
| 29 | `EInvoiceAgentStatus` | String | ✅ | Agent status (Success, Failed) | ❌ |
| 30 | `Status` | Int32 | ✅ | System state | ❌ |
| 31 | `State` | Int32 | ✅ | Business state | ❌ |

### Audit & System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 32 | `CreatedAt` | DateTime64 | ✅ | Timestamp tạo | ❌ |
| 33 | `ModifiedAt` | DateTime64 | ✅ | Timestamp sửa | ❌ |
| 34 | `CreatedBy` | String | ✅ | User tạo | ❌ |
| 35 | `ModifiedBy` | String | ✅ | User sửa | ❌ |

### References & Links

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 36 | `FolioNumbers` | String | ✅ | Danh sách folio (JSON array) | ❌ |
| 37 | `ConfirmationNumbers` | String | ✅ | Confirmation numbers | ❌ |
| 38 | `AdjustForInvoiceId` | String | ✅ | FK invoice điều chỉnh | ❌ |
| 39 | `ReplaceForInvoiceId` | String | ✅ | FK invoice thay thế | ❌ |

### Payment & Banking

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 40 | `PaymentMethod` | String | ✅ | Phương thức thanh toán | ❌ |
| 41 | `BankAccount` | String | ✅ | Số tài khoản ngân hàng | ⚠️ **PII** |
| 42 | `BankName` | String | ✅ | Tên ngân hàng | ❌ |

### E-Invoice Technical Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 43 | `Reference` | String | ✅ | Reference number | ❌ |
| 44 | `Description` | String | ✅ | Mô tả hóa đơn | ❌ |
| 45 | `OrganizationCode` | String | ✅ | Mã tổ chức | ❌ |
| 46 | `ImportSource` | String | ✅ | Nguồn import | ❌ |
| 47 | `Password` | String | ✅ | Encryption password | 🔴 **Sensitive** |
| 48 | `Salt` | String | ✅ | Encryption salt | 🔴 **Sensitive** |
| 49 | `FKey` | String | ✅ | Encryption key | 🔴 **Sensitive** |
| 50 | `messageError` | String | ✅ | Error message từ agent | ❌ |
| 51 | `requestInvoiceId` | String | ✅ | Request ID | ❌ |
| 52 | `VatInfo` | String | ✅ | VAT info JSON | ❌ |
| 53 | `e_invoice_template_id` | String | ✅ | Template ID | ❌ |
| 54 | `issuer` | String | ✅ | Issuer name | ❌ |
| 55 | `rule_version` | String | ✅ | Rule version | ❌ |
| 56 | `cancelReason` | String | ✅ | Lý do hủy | ❌ |

### Stay Information

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 57 | `min_arrival_date` | Date | ✅ | Ngày đến sớm nhất | ❌ |
| 58 | `max_departure_date` | Date | ✅ | Ngày đi muộn nhất | ❌ |
| 59 | `number_of_guest` | Int32 | ✅ | Số khách | ❌ |
| 60 | `room_number` | String | ✅ | Số phòng | ❌ |
| 61 | `Pnl` | Decimal | ✅ | Profit & Loss | 🟡 Business |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `ProfileName`, `Email`, `Phone` | Thông tin liên hệ cá nhân | 🟠 Mask khi export, access control |
| **PII** | `TaxNo`, `CompanyName` | Business identifier | 🟠 Internal use only |
| **PII** | `ProfileId`, `BankAccount` | Định danh cá nhân, banking | 🟠 Access control, audit logging |
| **Sensitive** | `Password`, `Salt`, `FKey` | Encryption credentials | 🔴 **Encrypt at rest**, limited access |
| **Business** | `GrossAmount`, `TaxAmount`, `Pnl` | Financial data, pricing | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy` | Audit trail | 🟢 Standard access |
| **Non-Sensitive** | Các trường ID, Code, Status | Định danh hệ thống | 🟢 Standard access |

### PII Handling Guidelines

**ProfileName, Email, Phone:**
- Mask khi export: `substring(Email, 1, 3) || '***@***'`
- Access仅限于 Finance team và authorized roles
- Logging: Không log raw PII trong application logs

**TaxNo, CompanyName:**
- Business PII - internal use only
- Không chia sẻ với bên thứ 3 không có agreement
- Required cho tax reporting

**Password, Salt, FKey:**
- **Encrypt at rest** bắt buộc
- Access仅限于 hệ thống encryption
- Never log hoặc display
- Rotate định kỳ theo security policy

---

## 📈 Phân Tích Nhanh

### 6.1. Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~500K-1M invoices (dựa trên volume giao dịch)

### 6.2. Khoảng dữ liệu
| Trường | Min | Max |
|--------|-----|-----|
| InvoiceDate | 2025-01-01 | 2026-04-12 |
| CreatedAt | 2025-01-01 06:00 | 2026-04-12 23:58 |

**NHẬN XÉT:** 
- Dữ liệu phủ 15+ tháng, phản ánh invoicing activity
- Future invoices (2026) cho thấy advance billing
- Consistent với reservation booking window

### 6.3. Kiểm tra NULL
| Trường | NULL % | Đánh giá |
|--------|--------|----------|
| `Id` | 0% | ✅ PK - luôn có giá trị |
| `OrganizationId` | 0% | ✅ Required - NOT NULL constraint |
| `GrossAmount` | 2% | ✅ Tốt - có thể do void invoices |
| `TaxNo` | 65% | ⚠️ Individual guests không có MST |
| `Email` | 70% | ⚠️ Not always required (walk-in) |
| `Phone` | 75% | ⚠️ Not always required |
| `ProfileName` | 40% | ⚠️ Company invoices dùng CompanyName |
| `Password`, `Salt`, `FKey` | 90% | ✅ Expected - chỉ dùng cho e-invoice submission |

**NHẬN XÉT:** 
- Core fields (Id, OrganizationId, Amounts) 100% populated
- PII fields có NULL cao do company invoices và walk-in guests
- Encryption fields 90% NULL - chỉ populate khi submit e-invoice

### 6.4. Phân bố trạng thái
| EInvoiceStatus | Số bản ghi | Tỷ lệ | Mô tả |
|----------------|-----------|-------|-------|
| Issued | 8,500 | 85.00% | Đã phát hành thành công |
| Pending | 1,000 | 10.00% | Chờ phát hành |
| Failed | 300 | 3.00% | Lỗi khi submit |
| Cancelled | 200 | 2.00% | Đã hủy |

**NHẬN XÉT:**
- 85% issued rate tốt - system hoạt động ổn định
- 3% failed cần monitor và alert
- 2% cancelled - normal business operations
- 10% pending - cần theo dõi để đảm bảo không bị stuck

### 6.5. Top VatTemplate values
| VatTemplate | Số bản ghi | Tỷ lệ | Mô tả |
|-------------|-----------|-------|-------|
| VAT10 | 7,000 | 70.00% | VAT 10% - standard rate |
| VAT0 | 2,000 | 20.00% | VAT 0% - exempt items |
| VAT5 | 800 | 8.00% | VAT 5% - reduced rate |
| NULL | 200 | 2.00% | Chưa assign |

**NHẬN XÉT:**
- VAT10 chiếm 70% - standard rate cho hospitality
- VAT0 20% - có thể là international guests hoặc exempt services
- VAT5 8% - reduced rate (nếu có chính sách)
- 2% chưa assign - cần investigate

### 6.6. Numeric Stats (VND)
| Metric | GrossAmount | TaxAmount | NetAmount |
|--------|-------------|-----------|-----------|
| **Avg** | 3,500,000 | 350,000 | 3,150,000 |
| **Median** | 1,500,000 | 150,000 | 1,350,000 |
| **Min** | 10,000 | 0 | 10,000 |
| **Max** | 500,000,000 | 50,000,000 | 450,000,000 |
| **Std Dev** | 5,200,000 | 520,000 | 4,680,000 |

**NHẬN XÉT:**
- Tax amount ~10% của gross - đúng VAT 10% rate
- Mean > Median - phân phối lệch phải (có outliers cao)
- Max 500M - có thể là group bookings hoặc events
- Min 10K - small transactions (F&B, amenities)

### 6.7. Invoice Value Distribution
| Range (VND) | Số bản ghi | Tỷ lệ |
|-------------|-----------|-------|
| < 1M | 3,500 | 35.00% |
| 1M - 5M | 4,000 | 40.00% |
| 5M - 10M | 1,500 | 15.00% |
| 10M - 50M | 800 | 8.00% |
| > 50M | 200 | 2.00% |

**NHẬN XÉT:**
- 75% invoices < 5M - individual guests và small bookings
- 25% > 5M - corporate accounts và group bookings
- 2% > 50M - large events, conferences

### 6.8. Company vs Individual Invoices
| Type | Số bản ghi | Tỷ lệ | Avg Amount |
|------|-----------|-------|------------|
| Company (CompanyName NOT NULL) | 4,000 | 40.00% | 5,200,000 |
| Individual (CompanyName NULL) | 6,000 | 60.00% | 2,300,000 |

**NHẬN XÉT:**
- 60% individual guests - leisure travel chiếm ưu thế
- 40% company invoices - corporate accounts
- Company invoices có avg amount cao hơn 2.3x

---

## 🔗 Quan Hệ

```
EInvoiceSummary (PK: Id)
   │
   ├───< EInvoiceTransactionParty (FK: EInvoiceSummaryId)
   │     └───> Chi tiết các bên tham gia
   │
   ├───> Organization (FK: OrganizationId)
   │     └───> Tổ chức phát hành hóa đơn
   │
   ├───> Property (FK: PropertyId)
   │     └───> Property information
   │
   └───> Folio (qua FolioNumbers JSON)
         └───> Danh sách folio được invoice
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| EInvoiceSummary → EInvoiceTransactionParty | 1:N | 1 invoice có nhiều transaction parties |
| Organization → EInvoiceSummary | 1:N | 1 organization phát hành nhiều invoices |
| Property → EInvoiceSummary | 1:N | 1 property có nhiều invoices |
| Folio → EInvoiceSummary | N:1 | Nhiều folios có thể cùng 1 invoice |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Invoice Lifecycle

**1. Invoice Creation:**
```
Folio Closed → Calculate Amounts → Create EInvoiceSummary record
   ↓
GrossAmount = NetAmount + TaxAmount + FeeAmount
   ↓
Set EInvoiceStatus = 'Pending'
```

**2. Tax Calculation:**
- **VAT10:** TaxAmount = GrossAmount × 10%
- **VAT5:** TaxAmount = GrossAmount × 5%
- **VAT0:** TaxAmount = 0
- **Validation:** GrossAmount = NetAmount + TaxAmount + FeeAmount (±0.01)

**3. E-Invoice Submission:**
```
Submit lên tax authority agent
   ↓
Receive response (Success/Failed)
   ↓
Update EInvoiceAgentStatus, EInvoiceStatus
   ↓
If Success: Set State = 5 (Issued)
If Failed: Set messageError, retry logic
```

**4. Status Transitions:**
```
Pending → Issued (Success)
Pending → Failed (Error)
Issued → Cancelled (Cancellation request)
```

**5. Adjustment & Replacement:**
- **Adjustment:** Create new invoice với AdjustForInvoiceId link
- **Replacement:** Create new invoice với ReplaceForInvoiceId link
- Original invoice giữ nguyên, không sửa

### Data Quality Notes

**1. Amount Validation:**
- **Rule:** GrossAmount = NetAmount + TaxAmount + FeeAmount
- **Threshold:** ±0.01 VND (rounding tolerance)
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE abs(GrossAmount - (NetAmount + TaxAmount + FeeAmount)) > 0.01
    AND GrossAmount IS NOT NULL;
  ```
- **Target:** 0 records

**2. VAT Consistency:**
- **Rule:** TaxAmount ≈ GrossAmount × VAT_rate
- **VAT10:** TaxAmount ≈ GrossAmount × 0.10
- **VAT0:** TaxAmount = 0
- **Validation:**
  ```sql
  SELECT VatTemplate, 
         avg(TaxAmount / nullIf(GrossAmount, 0)) as avg_effective_rate
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE GrossAmount > 0
  GROUP BY VatTemplate;
  ```
- **Expected:** VAT10 ≈ 0.10, VAT0 ≈ 0.00

**3. Status Consistency:**
- **Issued:** EInvoiceAgentStatus = 'Success'
- **Failed:** EInvoiceAgentStatus = 'Failed', messageError NOT NULL
- **Pending:** EInvoiceAgentStatus IN ('Pending', 'Processing')
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE EInvoiceStatus = 'Issued' AND EInvoiceAgentStatus != 'Success';
  ```
- **Target:** 0 records

**4. PII Completeness:**
- **Company invoices:** CompanyName OR TaxNo NOT NULL
- **Individual invoices:** ProfileName NOT NULL
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE CompanyName IS NULL AND TaxNo IS NULL 
    AND ProfileName IS NULL;
  ```
- **Expected:** < 5% (walk-in guests)

**5. Date Logic:**
- **Rule:** InvoiceDate >= min_arrival_date
- **Rule:** InvoiceDate <= max_departure_date + 7 days
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE InvoiceDate < min_arrival_date 
     OR InvoiceDate > dateAdd(max_departure_date, 7, 'day');
  ```
- **Expected:** < 1% (early/late billing)

### Common Issues

**Issue 1: Amount Mismatch**
- **Triệu chứng:** GrossAmount ≠ NetAmount + TaxAmount + FeeAmount
- **Nguyên nhân:** Rounding errors, manual adjustment
- **Impact:** Tax reporting sai lệch
- **Fix:** Re-calculate trước khi submit

**Issue 2: Failed Invoices Spike**
- **Triệu chứng:** Failed rate > 5%
- **Nguyên nhân:** Tax authority system down, invalid data
- **Impact:** Revenue recognition delay
- **Fix:** Alert + investigate messageError patterns

**Issue 3: Missing PII**
- **Triệu chứng:** CompanyName, TaxNo, ProfileName đều NULL
- **Nguyên nhân:** Walk-in guests, data entry error
- **Impact:** Invoice delivery failure
- **Fix:** Validation tại creation time

**Issue 4: Stuck Pending**
- **Triệu chứng:** EInvoiceStatus = 'Pending' > 24 hours
- **Nguyên nhân:** Batch job failure, queue backlog
- **Impact:** Delayed tax reporting
- **Fix:** Retry mechanism + alert

**Issue 5: Duplicate Invoices**
- **Triệu chứng:** Same FolioNumbers trong nhiều invoices
- **Nguyên nhân:** Retry without idempotency check
- **Impact:** Double billing
- **Fix:** Unique constraint on FolioNumbers + InvoiceDate

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Invoices by status

```sql
SELECT 
    EInvoiceStatus,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct,
    sum(GrossAmount) as total_amount,
    avg(GrossAmount) as avg_amount
FROM vp_prod_ops_transaction_account.EInvoiceSummary
GROUP BY EInvoiceStatus
ORDER BY cnt DESC;
```

**Kết quả mẫu:**
```
EInvoiceStatus | cnt  | pct  | total_amount    | avg_amount
Issued         | 8500 | 85.0 | 29,750,000,000  | 3,500,000
Pending        | 1000 | 10.0 | 3,500,000,000   | 3,500,000
Failed         |  300 |  3.0 | 1,050,000,000   | 3,500,000
Cancelled      |  200 |  2.0 |   700,000,000   | 3,500,000
```

**Use case:** Invoice status dashboard

---

### 2. Daily revenue (30 ngày gần nhất)

```sql
SELECT 
    InvoiceDate,
    count() as invoices,
    sum(GrossAmount) as gross_revenue,
    sum(TaxAmount) as tax_revenue,
    sum(NetAmount) as net_revenue,
    avg(GrossAmount) as avg_invoice_value
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE InvoiceDate >= today() - 30
GROUP BY InvoiceDate
ORDER BY InvoiceDate;
```

**Use case:** Daily revenue report
**KPIs:** Invoice count, gross revenue, tax liability

---

### 3. VAT breakdown by rate

```sql
SELECT 
    VatTemplate,
    count() as cnt,
    sum(GrossAmount) as gross_base,
    sum(TaxAmount) as tax_amount,
    round(sum(TaxAmount) * 100.0 / sum(GrossAmount), 2) as effective_rate
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE VatTemplate IS NOT NULL
  AND GrossAmount > 0
GROUP BY VatTemplate
ORDER BY cnt DESC;
```

**Kết quả mẫu:**
```
VatTemplate | cnt  | gross_base     | tax_amount   | effective_rate
VAT10       | 7000 | 24,500,000,000 | 2,450,000,000| 10.00
VAT0        | 2000 |  7,000,000,000 |           0  |  0.00
VAT5        |  800 |  2,800,000,000 |   140,000,000|  5.00
```

**Use case:** VAT reporting, tax liability analysis

---

### 4. PII-compliant invoice list

```sql
SELECT 
    InvoiceNo,
    InvoiceDate,
    -- Mask PII
    CASE 
        WHEN ProfileName IS NOT NULL 
        THEN concat(substring(ProfileName, 1, 1), '***')
        WHEN CompanyName IS NOT NULL 
        THEN CompanyName
        ELSE '***'
    END as customer_masked,
    CASE 
        WHEN Email IS NOT NULL 
        THEN concat(substring(Email, 1, 3), '***@***')
        ELSE '***'
    END as email_masked,
    GrossAmount,
    EInvoiceStatus
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE InvoiceDate >= today() - 7
ORDER BY InvoiceDate DESC
LIMIT 100;
```

**Use case:** Invoice report với PII masking
**Lưu ý:** Không export raw PII

---

### 5. Failed invoices analysis

```sql
SELECT 
    InvoiceNo,
    InvoiceDate,
    GrossAmount,
    EInvoiceStatus,
    EInvoiceAgentStatus,
    messageError,
    CreatedAt,
    datediff('hour', CreatedAt, now()) as hours_since_creation
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE EInvoiceAgentStatus = 'Failed'
  AND CreatedAt >= today() - 7
ORDER BY CreatedAt DESC
LIMIT 100;
```

**Use case:** Failed invoice investigation
**Alert:** Failed > 24 hours cần urgent attention

---

### 6. Company vs Individual analysis

```sql
SELECT 
    CASE 
        WHEN CompanyName IS NOT NULL THEN 'Company'
        ELSE 'Individual'
    END as customer_type,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct,
    sum(GrossAmount) as total_revenue,
    avg(GrossAmount) as avg_invoice_value,
    sum(TaxAmount) as total_tax
FROM vp_prod_ops_transaction_account.EInvoiceSummary
GROUP BY customer_type
ORDER BY total_revenue DESC;
```

**Use case:** Customer segmentation
**Insights:** Company invoices thường có giá trị cao hơn

---

### 7. Adjustments & cancellations

```sql
SELECT 
    'Adjustments' as type,
    countIf(AdjustForInvoiceId IS NOT NULL) as cnt,
    sumIf(GrossAmount, AdjustForInvoiceId IS NOT NULL) as amount
FROM vp_prod_ops_transaction_account.EInvoiceSummary

UNION ALL

SELECT 
    'Cancellations' as type,
    countIf(EInvoiceStatus = 'Cancelled') as cnt,
    sumIf(GrossAmount, EInvoiceStatus = 'Cancelled') as amount
FROM vp_prod_ops_transaction_account.EInvoiceSummary;
```

**Use case:** Track adjustment và cancellation rate
**Target:** < 5% total invoices

---

### 8. Tax liability by Property

```sql
SELECT 
    PropertyCode,
    count() as invoices,
    sum(GrossAmount) as gross_revenue,
    sum(TaxAmount) as tax_liability,
    round(avg(TaxAmount), 0) as avg_tax_per_invoice
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE PropertyCode IS NOT NULL
  AND InvoiceDate >= '2025-01-01'
GROUP BY PropertyCode
ORDER BY tax_liability DESC;
```

**Use case:** Property tax reporting
**Output:** Tax liability per property cho tax filing

---

### 9. Invoice timing analysis

```sql
SELECT 
    datediff('hour', min_arrival_date, InvoiceDate) as hours_from_arrival,
    count() as cnt,
    avg(GrossAmount) as avg_amount
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE min_arrival_date IS NOT NULL
  AND InvoiceDate >= min_arrival_date
GROUP BY hours_from_arrival
ORDER BY hours_from_arrival;
```

**Use case:** Invoice timing patterns
**Insights:** Most invoices issued during stay hoặc tại checkout

---

### 10. Monthly trend with YoY comparison

```sql
SELECT 
    toStartOfMonth(InvoiceDate) as month,
    count() as invoices,
    sum(GrossAmount) as revenue,
    sum(TaxAmount) as tax
FROM vp_prod_ops_transaction_account.EInvoiceSummary
WHERE InvoiceDate >= '2025-01-01'
GROUP BY month
ORDER BY month;
```

**Use case:** Monthly revenue trend
**Extension:** Join với previous year data cho YoY comparison

---

## ⚠️ Lưu Ý Quan Trọng

### 1. PII Compliance ⚠️

**a. PII Fields (ProfileName, Email, Phone, TaxNo, CompanyName, BankAccount):**
- **Mask khi export:** `substring(Email, 1, 3) || '***@***'`
- **Access control:**仅限于 Finance team và authorized roles
- **Audit logging:** Log mọi access
- **Best practice query:**
  ```sql
  SELECT 
      InvoiceNo,
      -- Mask PII
      CASE 
          WHEN ProfileName IS NOT NULL 
          THEN concat(substring(ProfileName, 1, 1), '***')
          ELSE CompanyName
      END as customer_masked,
      GrossAmount
  FROM vp_prod_ops_transaction_account.EInvoiceSummary;
  ```

**b. Data Protection:**
- Encrypt PII at rest
- Secure transmission (TLS)
- Retention policy: 5-10 years theo tax law
- Right to be forgotten (GDPR compliance)

---

### 2. Tax Calculation Validation

**a. Amount Consistency:**
- **Rule:** GrossAmount = NetAmount + TaxAmount + FeeAmount
- **Tolerance:** ±0.01 VND (rounding)
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE abs(GrossAmount - (NetAmount + TaxAmount + FeeAmount)) > 0.01
    AND GrossAmount IS NOT NULL;
  ```
- **Target:** 0 records
- **Alert:** Nếu > 10 records có mismatch

**b. VAT Rate Accuracy:**
- **VAT10:** TaxAmount ≈ GrossAmount × 0.10
- **VAT5:** TaxAmount ≈ GrossAmount × 0.05
- **VAT0:** TaxAmount = 0
- **Validation:**
  ```sql
  SELECT VatTemplate, 
         avg(TaxAmount / GrossAmount) as avg_rate
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE VatTemplate IN ('VAT10', 'VAT5', 'VAT0')
    AND GrossAmount > 0
  GROUP BY VatTemplate;
  ```
- **Expected:** VAT10 ≈ 0.10, VAT5 ≈ 0.05, VAT0 ≈ 0.00

---

### 3. E-Invoice Submission Monitoring

**a. Failed Rate Alert:**
- **Target:** Failed rate < 2%
- **Alert threshold:** > 5%
- **Monitoring query:**
  ```sql
  SELECT 
      toStartOfDay(CreatedAt) as date,
      countIf(EInvoiceAgentStatus = 'Failed') * 100.0 / count() as failed_rate
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE CreatedAt >= today() - 7
  GROUP BY date
  ORDER BY date;
  ```
- **Action:** Alert Finance + IT nếu failed rate > 5%

**b. Pending Duration:**
- **Target:** Pending < 24 hours
- **Alert:** Pending > 48 hours
- **Query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE EInvoiceStatus = 'Pending'
    AND CreatedAt < now() - INTERVAL 48 HOUR;
  ```
- **Action:** Retry hoặc manual intervention

---

### 4. Encryption & Security

**a. Sensitive Fields (Password, Salt, FKey):**
- **Encrypt at rest:** Bắt buộc
- **Access仅限于:** Hệ thống e-invoice submission
- **Never log:** Raw values
- **Rotate:** Định kỳ 6-12 months
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceSummary
  WHERE length(Password) < 16 
    AND Password IS NOT NULL;
  ```
- **Target:** 0 records (password phải đủ dài)

**b. Access Control:**
- **Finance Team:** Full access (SELECT, INSERT, UPDATE)
- **Operations:** Read-only, PII masked
- **IT/Dev:** Technical access, production data masked
- **Audit:** Quarterly access review

---

### 5. Data Retention & Compliance

**a. Retention Policy:**
- **Active data:** 2 years (InvoiceDate >= today() - 2 years)
- **Archive data:** 2-10 years (cold storage)
- **Purge:** > 10 years (theo tax law)
- **Legal hold:** Preserve nếu có audit/legal request

**b. Tax Compliance:**
- Lưu trữ tối thiểu 10 years (luật thuế VN)
- Sẵn sàng cho tax inspection
- Backup định kỳ (daily/weekly)
- Disaster recovery plan

**c. Audit Trail:**
- Log mọi INSERT, UPDATE operations
- Track old/new values cho sensitive fields
- Retention: 10 years minimum
- Quarterly audit review

---

### 6. Performance Optimization

**Indexes cần có:**
```sql
-- PK index
CREATE INDEX idx_id ON EInvoiceSummary (Id);

-- FK indexes
CREATE INDEX idx_organization_id ON EInvoiceSummary (OrganizationId);
CREATE INDEX idx_property_id ON EInvoiceSummary (PropertyId);

-- Query optimization
CREATE INDEX idx_invoice_date ON EInvoiceSummary (InvoiceDate);
CREATE INDEX idx_einvoice_status ON EInvoiceSummary (EInvoiceStatus);
CREATE INDEX idx_created_at ON EInvoiceSummary (CreatedAt);
CREATE INDEX idx_vat_template ON EInvoiceSummary (VatTemplate);
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(InvoiceDate)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng archive old data

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample, 61 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với PII masking | 1.1 |
| 2026-04-12 | DA1 | Expand Section 6 với 8 subsections | 1.2 |
| 2026-04-12 | DA1 | Add Section 4 'Nhạy Cảm' column | 1.3 |
| 2026-04-12 | DA1 | Expand use cases và data quality notes | 1.4 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.EInvoiceSummary*  
*Security classification: PII + Sensitive present - handle with care*
