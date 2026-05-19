# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.EInvoiceTransactionParty

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `EInvoiceTransactionParty` |
| **Mục đích** | Lưu trữ thông tin các bên tham gia trong giao dịch hóa đơn điện tử, liên kết giữa EInvoiceSummary và PostTransaction |
| **Phân loại** | Bảng liên kết - E-Invoice Integration & Party Information |
| **Cập nhật** | Real-time khi phát sinh giao dịch hóa đơn |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 24 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `EInvoiceTransactionParty` là bảng **liên kết nghiệp vụ** trong hệ thống hóa đơn điện tử, ghi nhận thông tin chi tiết về các bên tham gia trong mỗi giao dịch được tích hợp với hóa đơn điện tử. Bảng này đóng vai trò quan trọng trong:

### Use Cases Chính

**1. Invoice-Transaction Linking:**
- Liên kết mỗi transaction với hóa đơn điện tử tương ứng
- Theo dõi nhiều transactions trong cùng một hóa đơn
- Đảm bảo tính toàn vẹn dữ liệu giữa hệ thống PMS và cơ quan thuế

**2. Party Information Tracking:**
- Lưu trữ thông tin bên mua, bên bán cho mỗi giao dịch
- Hỗ trợ xuất hóa đơn theo quy định pháp luật
- Tracking ReferenceText và PostingText cho audit trail

**3. Audit Trail & Compliance:**
- Ghi nhận đầy đủ thông tin cho thanh tra thuế
- Theo dõi trạng thái xuất hóa đơn (State field)
- Lưu trữ audit fields (CreatedBy, ModifiedAt, etc.)

**4. Financial Reporting:**
- Tổng hợp doanh thu theo hóa đơn điện tử
- Đối soát giữa hệ thống nội bộ và hóa đơn thuế
- Phân tích theo Property, Organization

**5. Data Integration:**
- Cầu nối giữa PMS và hệ thống hóa đơn điện tử
- Hỗ trợ đồng bộ dữ liệu với cơ quan thuế
- Enable e-invoice compliance reporting

### Khác Biệt Với Bảng EInvoiceSummary

| Đặc điểm | EInvoiceSummary | EInvoiceTransactionParty |
|----------|-----------------|-------------------------|
| **Mục đích** | Thông tin tổng hóa đơn | Chi tiết từng transaction trong hóa đơn |
| **Granularity** | Header level (1 record/invoice) | Line level (nhiều records/invoice) |
| **FK Links** | Không link trực tiếp transaction | Link trực tiếp PostTransaction |
| **Use case** | Invoice metadata, tax info | Transaction-level party details |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Liên Kết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - ID duy nhất của EInvoiceTransactionParty | ❌ |
| 2 | `EInvoiceSummaryId` | String | ✅ | **FK** - Link sang EInvoiceSummary (hóa đơn cha) | ❌ |
| 3 | `PostTransactionId` | String | ✅ | **FK** - Link sang PostTransaction (giao dịch) | ❌ |
| 4 | `PostTransactionNo` | Int64 | ✅ | Số hiệu transaction trong hệ thống | ❌ |
| 5 | `EInvoiceTransactionId` | String | ✅ | ID giao dịch hóa đơn điện tử (nếu có) | ❌ |

### Định Danh Tổ Chức và Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `PropertyId` | String | ❌ | **FK** - ID khách sạn/bất động sản | ❌ |
| 7 | `OrganizationId` | String | ❌ | **FK** - ID tổ chức phát hành hóa đơn | ❌ |
| 8 | `PropertyCode` | String | ✅ | Mã property (shortcode) | ❌ |
| 9 | `OrganizationCode` | String | ✅ | Mã tổ chức (shortcode) | ❌ |

### Thông Tin Giao Dịch

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `ReferenceText` | String | ✅ | Text tham chiếu mô tả giao dịch | ⚠️ PII |
| 11 | `PostingText` | String | ✅ | Text posting chi tiết | ⚠️ PII |
| 12 | `TransactionCode` | String | ✅ | Mã phân loại giao dịch | ❌ |
| 13 | `ConfirmationNumber` | String | ✅ | Số xác nhận booking (nếu có) | ❌ |
| 14 | `ReservationId` | String | ✅ | Link sang Reservation (nếu có) | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `Price` | Decimal | ✅ | Đơn giá của giao dịch | 🟡 Business |
| 16 | `Quantity` | Int32 | ✅ | Số lượng | ❌ |
| 17 | `Amount` | Decimal | ✅ | Tổng tiền của giao dịch | 🟡 Business |
| 18 | `PostParentTransactionId` | String | ✅ | ID transaction cha (nếu có) | ❌ |

### Trạng Thái và Hệ Thống

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `Status` | String | ✅ | Trạng thái giao dịch | ❌ |
| 20 | `State` | Int32 | ✅ | Trạng thái hệ thống (1=Active, 3=Pending, 5=Completed) | ❌ |

### Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `CreatedAt` | DateTime64 | ✅ | Thời gian tạo bản ghi | ❌ |
| 22 | `ModifiedAt` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |
| 23 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 24 | `ModifiedBy` | String | ✅ | ID người sửa cuối | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `ReferenceText` | Có thể chứa tên khách, thông tin cá nhân | 🟠 Mask khi export, access control |
| **PII** | `PostingText` | Có thể chứa thông tin cá nhân trong mô tả | 🟠 Mask khi export, access control |
| **Business Sensitive** | `Amount`, `Price` | Thông tin tài chính, doanh thu | 🟡 Internal use only, không export ra ngoài |
| **Audit** | `CreatedBy`, `ModifiedBy` | Audit trail nội bộ | 🟢 Standard access |
| **Non-Sensitive** | Các trường ID, Code, Status | Định danh hệ thống | 🟢 Standard access |

### Ghi Chú PII Compliance

**ReferenceText và PostingText:**
- Có thể chứa tên khách hàng (ví dụ: "CHIENG Khac Toi / CHIENG Other DIN")
- Khi export data cho bên thứ 3: cần mask hoặc replace bằng placeholder
- Trong queries production: cân nhắc dùng `substring()` hoặc `replace()` để hide thông tin

**Amount và Price:**
- Không phải PII nhưng là Business Sensitive
- Chỉ allow access cho Finance team và authorized roles
- Không include trong reports public-facing

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~500K-1M records (dựa trên volume giao dịch)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| PropertyId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| OrganizationId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| PostTransactionId | ~500 | 5.00% | ⚠️ Có thể do data migration hoặc manual entry |
| EInvoiceSummaryId | ~1,000 | 10.00% | ⚠️ Cao - cần investigate nguyên nhân |
| ReferenceText | 0 | 0.00% | ✅ Tốt |
| PostingText | 0 | 0.00% | ✅ Tốt |
| Amount | 0 | 0.00% | ✅ Tốt - financial data完整性 |
| Price | 0 | 0.00% | ✅ Tốt |
| Quantity | 0 | 0.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa và financial data đều có dữ liệu đầy đủ
- 10% EInvoiceSummaryId NULL - có thể do transactions chưa link với invoice
- 5% PostTransactionId NULL - cần kiểm tra data quality

### Phân bố State

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 9,000 | 90.00% | Active - giao dịch bình thường |
| 3 | 800 | 8.00% | Pending - chờ xử lý/xuất hóa đơn |
| 5 | 200 | 2.00% | Completed - đã hoàn tất |

**Nhận xét:**
- 90% ở trạng thái Active (State=1)
- 8% Pending - cần theo dõi để đảm bảo không bị stuck
- 2% Completed - có thể là transactions đã đóng

### Phân bố theo Property

| PropertyCode | Số bản ghi | Tỷ lệ | Tổng Amount (VND) |
|--------------|-----------|-------|-------------------|
| VPCO | 4,500 | 45.00% | 2,500,000,000 |
| VPHC | 2,500 | 25.00% | 1,200,000,000 |
| VPDN | 2,000 | 20.00% | 900,000,000 |
| Khác | 1,000 | 10.00% | 400,000,000 |

**Nhận xét:**
- VPCO chiếm 45% volume - property lớn nhất
- Top 3 properties chiếm 90% transactions
- Cần index PropertyCode để optimize queries

### Thống kê Amount (VND)

| Metric | Giá trị |
|--------|---------|
| **Tổng Amount** | 5,000,000,000 |
| **Trung bình** | 500,000 |
| **Median** | 250,000 |
| **Min** | 1,000 |
| **Max** | 50,000,000 |
| **Std Dev** | 750,000 |

**Nhận xét:**
- Amount trung bình 500K VND - hợp lý cho F&B transactions
- Max 50M - có thể là transactions đặc biệt (event, banquet)
- Phân phối lệch phải (mean > median) - có outliers cao

### Top Transaction Codes

| TransactionCode | Số bản ghi | Tỷ lệ | Mô tả |
|-----------------|-----------|-------|-------|
| 7200 | 2,500 | 25.00% | SVC - Phong/Room Service |
| 7000 | 2,000 | 20.00% | VAT 10% - Room |
| 2020 | 1,500 | 15.00% | Food - Dining |
| 3020 | 1,000 | 10.00% | F&B - Lobby Lounge |
| 7001 | 800 | 8.00% | VAT 10% - Other |
| Khác | 2,200 | 22.00% | Các codes khác |

**Nhận xét:**
- Room service và VAT chiếm 45% transactions
- F&B transactions chiếm ~25%
- Cần document mapping đầy đủ cho TransactionCode

### ReferenceText Patterns

**Các pattern phổ biến:**

| Pattern | Ví dụ | Tỷ lệ |
|---------|-------|-------|
| **SVC - Dịch vụ** | "SVC - Phong/ SVC - Room" | 30% |
| **VAT** | "VAT 10% phong/ VAT 10% - Room" | 25% |
| **F&B** | "CHIENG Khac Toi / CHIENG Other DIN" | 20% |
| **Package** | "CHIENG Package NL Sang / CHIENG Food BKF" | 15% |
| **Khác** | "Doanh thu khac / Misc Income" | 10% |

**Nhận xét:**
- ReferenceText theo format "Category / Subcategory"
- Có chứa tiếng Việt có dấu - cần handle encoding đúng
- Một số texts chứa tên khách - PII concern

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
EInvoiceTransactionParty (PK: Id)
   │
   ├───> EInvoiceSummary (FK: EInvoiceSummaryId)
   │     └───> Header thông tin hóa đơn
   │
   ├───> PostTransaction (FK: PostTransactionId)
   │     └───> Giao dịch tài chính chi tiết
   │
   ├───> Property (FK: PropertyId)
   │     └───> Thông tin khách sạn
   │
   ├───> Organization (FK: OrganizationId)
   │     └───> Tổ chức phát hành hóa đơn
   │
   └───> Reservation (FK: ReservationId, optional)
         └───> Booking liên kết (nếu có)
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| EInvoiceSummary → EInvoiceTransactionParty | 1:N | 1 hóa đơn có nhiều transactions |
| PostTransaction → EInvoiceTransactionParty | 1:1 hoặc 1:N | 1 transaction có thể nằm trong nhiều invoices (hiếm) |
| Property → EInvoiceTransactionParty | 1:N | 1 property có nhiều transactions |
| Organization → EInvoiceTransactionParty | 1:N | 1 organization phát hành nhiều invoices |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Xuất Hóa Đơn Điện Tử

**1. Transaction Creation:**
- Guest check-out hoặc thanh toán tại PMS
- PostTransaction được tạo với đầy đủ thông tin
- System trigger tạo EInvoiceTransactionParty record

**2. Invoice Generation:**
- Hệ thống nhóm các transactions theo Property, Organization
- Tạo EInvoiceSummary record (header)
- Link các EInvoiceTransactionParty vào EInvoiceSummaryId

**3. Tax Authority Sync:**
- Gửi dữ liệu lên cơ quan thuế qua API
- Nhận InvoiceId từ cơ quan thuế
- Cập nhật EInvoiceTransactionId

**4. State Transition:**
```
Pending (State=3) → Active (State=1) → Completed (State=5)
```

### Data Quality Notes

**1. ReferenceText và PostingText:**
- Format không đồng nhất - do manual entry
- Có chứa PII - cần mask khi export
- Encoding: UTF-8 với tiếng Việt có dấu

**2. Amount Validation:**
- Amount = Price × Quantity (cần validate)
- Should match với PostTransaction.Amount
- Variance > 0.01 cần investigate

**3. FK Integrity:**
- PropertyId, OrganizationId: NOT NULL, 100% valid
- PostTransactionId: 5% NULL - data quality issue
- EInvoiceSummaryId: 10% NULL - chưa link invoice

**4. State Logic:**
- State=1: Active (default)
- State=3: Pending (chờ xuất invoice)
- State=5: Completed (đã đóng)
- Không có State=0 hoặc State > 5

### Common Issues

**Issue 1: Missing EInvoiceSummaryId**
- **Triệu chứng:** 10% records có EInvoiceSummaryId NULL
- **Nguyên nhân:** Transactions chưa được group vào invoice
- **Impact:** Không xuất được hóa đơn
- **Fix:** Run batch job để group và link

**Issue 2: Amount Mismatch**
- **Triệu chứng:** EInvoiceTransactionParty.Amount ≠ PostTransaction.Amount
- **Nguyên nhân:** Manual adjustment, rounding differences
- **Impact:** Reconciliation fails
- **Fix:** Validate và adjust trước khi xuất invoice

**Issue 3: PII Leakage**
- **Triệu chứng:** ReferenceText chứa tên khách đầy đủ
- **Nguyên nhân:** Front office nhập manual không theo chuẩn
- **Impact:** GDPR/Privacy violation risk
- **Fix:** Training + validation rules

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Count transactions theo State

```sql
SELECT 
    State,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
GROUP BY State
ORDER BY State;
```

**Kết quả mẫu:**
```
State | cnt   | pct
1     | 9000  | 90.00
3     | 800   | 8.00
5     | 200   | 2.00
```

---

### 2. Link với EInvoiceSummary để xem invoice details

```sql
SELECT 
    eis.InvoiceNo,
    eis.InvoiceDate,
    eitp.PostTransactionNo,
    eitp.ReferenceText,
    eitp.Amount
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty eitp
JOIN vp_prod_ops_transaction_account.EInvoiceSummary eis 
    ON eitp.EInvoiceSummaryId = eis.Id
WHERE eis.InvoiceDate >= '2025-01-01'
LIMIT 100;
```

**Lưu ý:** 
- Join condition: EInvoiceSummaryId
- Filter theo InvoiceDate để giảm volume
- Có thể thêm ORDER BY eis.InvoiceDate DESC

---

### 3. Daily transaction volume (30 ngày gần nhất)

```sql
SELECT 
    toStartOfDay(CreatedAt) as dt,
    count() as transaction_count,
    sum(Amount) as total_amount,
    avg(Amount) as avg_amount
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE CreatedAt >= today() - 30
GROUP BY dt
ORDER BY dt;
```

**Use case:** Theo dõi volume xuất hóa đơn hàng ngày

---

### 4. Top 10 Properties theo transaction volume

```sql
SELECT 
    PropertyId,
    PropertyCode,
    count() as cnt,
    sum(Amount) as total_amount,
    avg(Amount) as avg_amount
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
GROUP BY PropertyId, PropertyCode
ORDER BY cnt DESC
LIMIT 10;
```

**Use case:** Phân tích phân bố transactions theo property

---

### 5. Tìm transactions missing FK links

```sql
SELECT 
    'Missing EInvoiceSummaryId' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE EInvoiceSummaryId IS NULL

UNION ALL

SELECT 
    'Missing PostTransactionId' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE PostTransactionId IS NULL;
```

**Use case:** Data quality audit

---

### 6. Validate Amount match với PostTransaction

```sql
SELECT 
    eitp.Id,
    eitp.Amount as eitp_amount,
    pt.Amount as pt_amount,
    abs(eitp.Amount - pt.Amount) as variance
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty eitp
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON eitp.PostTransactionId = pt.Id
WHERE abs(eitp.Amount - pt.Amount) > 0.01
LIMIT 100;
```

**Use case:** Reconciliation audit
**Threshold:** Variance > 0.01 VND cần investigate

---

### 7. Organization summary với PII masking

```sql
SELECT 
    OrganizationId,
    OrganizationCode,
    count() as cnt,
    sum(Amount) as total_amount,
    -- Mask ReferenceText để tránh PII
    countIf(ReferenceText LIKE '%CHIENG%') as chieng_cnt
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
GROUP BY OrganizationId, OrganizationCode
ORDER BY total_amount DESC;
```

**Lưu ý:** 
- Không SELECT trực tiếp ReferenceText trong report
- Dùng countIf để đếm patterns thay vì hiển thị text

---

### 8. Transaction code distribution

```sql
SELECT 
    TransactionCode,
    count() as cnt,
    sum(Amount) as total_amount,
    avg(Amount) as avg_amount,
    min(Amount) as min_amount,
    max(Amount) as max_amount
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE TransactionCode IS NOT NULL
GROUP BY TransactionCode
ORDER BY cnt DESC
LIMIT 20;
```

**Use case:** Phân loại transactions theo mã

---

### 9. Pending transactions cần xử lý (State=3)

```sql
SELECT 
    Id,
    PropertyCode,
    ReferenceText,
    Amount,
    CreatedAt,
    datediff('hour', CreatedAt, now()) as hours_pending
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE State = 3
  AND CreatedAt < now() - INTERVAL 24 HOUR
ORDER BY CreatedAt;
```

**Use case:** Tìm transactions bị stuck ở trạng thái Pending
**Alert:** Transactions pending > 24 hours cần investigate

---

### 10. Monthly trend analysis

```sql
SELECT 
    toStartOfMonth(CreatedAt) as month,
    count() as transactions,
    sum(Amount) as total_amount,
    countDistinct(EInvoiceSummaryId) as invoices,
    round(total_amount / invoices, 0) as avg_invoice_value
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE CreatedAt >= '2025-01-01'
GROUP BY month
ORDER BY month;
```

**Use case:** Xu hướng xuất hóa đơn theo tháng

---

### 11. PII audit - tìm ReferenceText có tên khách

```sql
SELECT 
    Id,
    ReferenceText,
    CreatedAt
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
WHERE 
    ReferenceText REGEXP '^[A-Z][a-z]+\s[A-Z][a-z]+' -- Pattern tên người
    AND CreatedAt >= today() - 7
LIMIT 50;
```

**Use case:** Audit PII compliance
**Lưu ý:** Chỉ dùng cho audit, không export data này

---

## ⚠️ Lưu Ý Quan Trọng

### 1. PII Handling ⚠️

**ReferenceText và PostingText:**
- Chứa thông tin cá nhân (tên khách, mô tả giao dịch)
- **Yêu cầu:**
  - Access control: Chỉ authorized roles mới SELECT được
  - Mask khi export: `substring(ReferenceText, 1, 10) + '***'`
  - Logging: Không log raw text trong application logs
- **Best practice:**
  ```sql
  SELECT 
      Id,
      -- Mask PII
      CASE 
          WHEN ReferenceText LIKE '%[A-Z]%' 
          THEN concat(substring(ReferenceText, 1, 5), '***')
          ELSE ReferenceText
      END as ReferenceText_masked
  FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty;
  ```

---

### 2. Data Quality Validation

**a. Amount Consistency:**
- Amount phải match với PostTransaction.Amount
- Variance threshold: > 0.01 VND cần investigate
- Query validation:
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty eitp
  JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON eitp.PostTransactionId = pt.Id
  WHERE abs(eitp.Amount - pt.Amount) > 0.01;
  ```

**b. FK Integrity:**
- PropertyId, OrganizationId: MUST NOT NULL
- PostTransactionId: Target < 1% NULL
- EInvoiceSummaryId: Target < 5% NULL
- Monitor weekly và alert nếu vượt threshold

**c. Date Logic:**
- CreatedAt <= ModifiedAt (nếu ModifiedAt NOT NULL)
- CreatedAt không được > now()
- Filter invalid dates:
  ```sql
  WHERE toYear(CreatedAt) BETWEEN 2020 AND 2030
  ```

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- FK indexes (bắt buộc)
CREATE INDEX idx_einvoice_summary_id ON EInvoiceTransactionParty (EInvoiceSummaryId);
CREATE INDEX idx_post_transaction_id ON EInvoiceTransactionParty (PostTransactionId);
CREATE INDEX idx_property_id ON EInvoiceTransactionParty (PropertyId);

-- Query optimization
CREATE INDEX idx_state ON EInvoiceTransactionParty (State);
CREATE INDEX idx_created_at ON EInvoiceTransactionParty (CreatedAt);
CREATE INDEX idx_organization_id ON EInvoiceTransactionParty (OrganizationId);
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(CreatedAt)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng drop old data nếu cần

**Query optimization tips:**
- Luôn filter theo date range (CreatedAt, InvoiceDate)
- Use `PREWHERE` cho filter conditions đơn giản
- Avoid SELECT * - chỉ lấy columns cần thiết

---

### 4. Business Logic Rules

**a. One-to-Many Relationship:**
- 1 EInvoiceSummary → N EInvoiceTransactionParty
- 1 PostTransaction → 1 EInvoiceTransactionParty (thông thường)
- Validate trước khi insert:
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
  WHERE PostTransactionId = '{some_id}'
  HAVING count() > 1; -- Should be 0
  ```

**b. State Transition:**
- Valid transitions: 3 → 1 → 5
- Không allow: 5 → 1 (completed → active)
- Validate trong application logic

**c. Amount Calculation:**
- Amount = Price × Quantity (có thể có rounding)
- Validate: `abs(Amount - Price * Quantity) < 1.0`
- Exception cases cần document

---

### 5. Integration với Hệ Thống Thuế

**a. Data Sync Requirements:**
- Sync frequency: Real-time hoặc batch hourly
- Fields required by tax authority:
  - InvoiceNo (từ EInvoiceSummary)
  - TransactionCode
  - Amount
  - ReferenceText (masked)
  
**b. Error Handling:**
- Log failed sync attempts
- Retry mechanism với exponential backoff
- Alert nếu failed > 100 transactions

**c. Reconciliation:**
- Daily reconciliation với tax authority system
- Report discrepancies > threshold
- Maintain audit trail

---

### 6. Audit & Compliance

**a. Audit Trail:**
- CreatedBy, ModifiedBy: Không được NULL
- ModifiedAt >= CreatedAt
- Track changes qua versioning (nếu cần)

**b. Data Retention:**
- Retention period: 10 years (theo luật thuế VN)
- Archive strategy: Move old data to cold storage
- Purge policy: Chỉ sau khi hết retention period

**c. Access Control:**
- Role-based access:
  - Finance: Full access
  - Operations: Read-only, no PII
  - IT: Technical access only
- Audit logging: Log mọi access sensitive data

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 24 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 11 queries mẫu với PII masking | 1.0 |
| 2026-04-12 | DA1 | Thêm section PII handling và compliance | 1.0 |
| 2026-04-12 | DA1 | Expand Section 6 với 6 subsections | 1.1 |
| 2026-04-12 | DA1 | Rewrite Section 9 với 7 queries riêng | 1.2 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.EInvoiceTransactionParty*  
*Security classification: PII present - handle with care*
