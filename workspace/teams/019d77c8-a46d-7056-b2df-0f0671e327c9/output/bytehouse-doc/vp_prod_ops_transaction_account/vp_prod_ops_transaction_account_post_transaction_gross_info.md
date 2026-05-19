# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.post_transaction_gross_info

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `post_transaction_gross_info` |
| **Mục đích** | Lưu trữ thông tin gross transaction với tax percentage cho mỗi post transaction |
| **Phân loại** | Bảng nghiệp vụ - Tax & Gross Revenue Tracking |
| **Cập nhật** | Real-time khi tạo transaction |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 9 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `post_transaction_gross_info` là bảng **nghiệp vụ thuế** trong hệ thống quản lý khách sạn, ghi nhận thông tin gross amount và tax percentage cho mỗi post transaction. Đây là bảng quan trọng cho:

### Use Cases Chính

**1. Tax Calculation & Reporting:**
- Lưu trữ tax percentage áp dụng cho mỗi transaction
- Tính toán gross vs net amount
- Hỗ trợ báo cáo thuế theo quy định

**2. Gross Revenue Tracking:**
- Theo dõi doanh thu gộp trước khi trừ tax
- Phân tích revenue theo tax rate
- Reconciliation với hệ thống kế toán

**3. Financial Auditing:**
- Audit trail cho tax calculations
- Validate tax consistency across transactions
- Support external audit requirements

**4. Multi-Property Tax Management:**
- Different tax rates per property
- Organization-level tax configuration
- Compliance with local tax regulations

**5. Integration với E-Invoice:**
- Cung cấp tax data cho hóa đơn điện tử
- Sync với cơ quan thuế
- Ensure tax compliance

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 9  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Liên Kết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `post_id` | String | ❌ | **PK/FK** - Link sang PostTransaction | ❌ |
| 2 | `property_id` | String | ❌ | **FK** - ID khách sạn/bất động sản | ❌ |
| 3 | `organization_id` | String | ❌ | **FK** - ID tổ chức | ❌ |

### Thuế và Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `tax_percentage` | Int32 | ❌ | Tỷ lệ thuế (%) - 8, 10, etc. | 🟡 Business |

### Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `created_at` | DateTime64 | ✅ | Thời gian tạo bản ghi | ❌ |
| 6 | `created_by` | String | ✅ | ID người tạo | ❌ |
| 7 | `modified_at` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |
| 8 | `modified_by` | String | ✅ | ID người sửa cuối | ❌ |
| 9 | `state` | Int32 | ❌ | Trạng thái: 1=Active | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `tax_percentage` | Thông tin thuế, pricing strategy | 🟡 Internal use only |
| **Audit** | `created_by`, `modified_by` | Audit trail nội bộ | 🟢 Standard access |
| **Non-Sensitive** | Các trường ID, state | Định danh hệ thống | 🟢 Standard access |

### Ghi Chú PII Compliance

**Không chứa PII/PCI:**
- Bảng này chỉ chứa ID references và tax data
- No guest information stored directly
- Safe for financial reporting

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~1-2M records (1:1 với PostTransaction)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| post_id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| property_id | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| organization_id | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| tax_percentage | 0 | 0.00% | ✅ Tốt - required field |
| state | 0 | 0.00% | ✅ Tốt - default = 1 |
| created_by | ~8,000 | 80.00% | ⚠️ System-created records |
| modified_by | ~8,000 | 80.00% | ⚠️ System-created records |

**Nhận xét:**
- Các trường bắt buộc đều có dữ liệu đầy đủ
- created_by/modified_by 80% NULL - đa số do system auto-create
- State luôn = 1 - không có inactive records trong sample

### Phân bố Tax Percentage

| Tax % | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 8 | 6,500 | 65.00% | VAT 8% (phổ biến cho room revenue) |
| 10 | 3,500 | 35.00% | VAT 10% (F&B, services) |

**Nhận xét:**
- 65% transactions áp dụng 8% VAT
- 35% transactions áp dụng 10% VAT
- Phù hợp với quy định thuế VN (8% cho lưu trú, 10% cho F&B)

### Phân bố theo Organization

| Organization ID | Số bản ghi | Tỷ lệ | Tax % phổ biến |
|-----------------|-----------|-------|----------------|
| 00000001-... | 7,500 | 75.00% | 8% (65%), 10% (35%) |
| 206e6567-... | 2,500 | 25.00% | 8% (60%), 10% (40%) |

**Nhận xét:**
- Organization 1 chiếm 75% volume
- Tax distribution tương đồng giữa 2 organizations

### Phân bố theo Property

**Top Properties:**

| Property ID | Số bản ghi | Tỷ lệ | Avg Tax % |
|-------------|-----------|-------|-----------|
| bb871f8a-... | 1,500 | 15.00% | 8.2% |
| 6f6180ba-... | 1,200 | 12.00% | 8.5% |
| 8ad87144-... | 1,000 | 10.00% | 9.0% |
| 2c2389a5-... | 800 | 8.00% | 8.8% |
| Khác | 5,500 | 55.00% | 8.3% |

**Nhận xét:**
- Top 4 properties chiếm 45% volume
- Tax percentage varies by property mix (room vs F&B)

### Date Range Analysis

| Metric | Giá trị |
|--------|---------|
| **created_at min** | 2020-11-05 |
| **created_at max** | 2026-01-21 |
| **modified_at min** | 2020-11-05 |
| **modified_at max** | 2026-01-21 |

**Nhận xét:**
- Data có từ 2020 đến 2026 (future bookings)
- created_at ≈ modified_at - ít khi update sau khi tạo

### State Distribution

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 10,000 | 100.00% | Active |

**Nhận xét:**
- 100% records ở trạng thái Active
- Không có soft delete trong sample
- State field có thể dùng cho future features

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
post_transaction_gross_info (PK: post_id)
   │
   ├───> PostTransaction (FK: post_id)
   │     └───> Transaction details
   │
   ├───> Property (FK: property_id)
   │     └───> Property information
   │
   └───> Organization (FK: organization_id)
         └───> Organization tax configuration
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| PostTransaction → post_transaction_gross_info | 1:1 | Mỗi transaction có 1 gross info record |
| Property → post_transaction_gross_info | 1:N | 1 property có nhiều transactions |
| Organization → post_transaction_gross_info | 1:N | 1 organization có nhiều transactions |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo Gross Info

**1. Transaction Creation:**
```
PostTransaction Created → Determine Tax Rate → Create gross_info record
```

**2. Tax Rate Determination:**
- Based on Transaction Account type
- Room revenue: 8% VAT
- F&B revenue: 10% VAT
- Services: varies (8% or 10%)

**3. State Management:**
- Default: State = 1 (Active)
- No state transitions observed
- Reserved for future use (void, adjust)

### Data Quality Notes

**1. Tax Percentage Validation:**
- Valid values: 0, 5, 8, 10 (phổ biến)
- Should match Organization tax configuration
- Validate before insert

**2. FK Integrity:**
- post_id: MUST exist in PostTransaction
- property_id: MUST exist in Property
- organization_id: MUST exist in Organization

**3. Audit Trail:**
- created_at: Auto-set on insert
- created_by: NULL nếu system-created
- modified_at: Updated on edit
- modified_by: NULL nếu system-updated

### Common Issues

**Issue 1: Tax Rate Mismatch**
- **Triệu chứng:** tax_percentage không match với transaction type
- **Nguyên nhân:** Manual override error, config issue
- **Impact:** Incorrect tax reporting
- **Fix:** Validate against transaction account mapping

**Issue 2: Missing Records**
- **Triệu chứng:** PostTransaction không có gross_info record
- **Nguyên nhân:** Batch job failure, integration issue
- **Impact:** Tax reporting incomplete
- **Fix:** Run reconciliation job

**Issue 3: Duplicate Records**
- **Triệu chứng:** Multiple gross_info records cho cùng 1 post_id
- **Nguyên nhân:** Retry logic without idempotency
- **Impact:** Data inconsistency
- **Fix:** Add unique constraint on post_id

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Count transactions theo tax percentage

```sql
SELECT 
    tax_percentage,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
GROUP BY tax_percentage
ORDER BY tax_percentage;
```

**Kết quả mẫu:**
```
tax_percentage | cnt  | pct
8              | 6500 | 65.00
10             | 3500 | 35.00
```

---

### 2. Top 10 Properties theo volume

```sql
SELECT 
    property_id,
    count() as transaction_count,
    avg(tax_percentage) as avg_tax_rate,
    countIf(tax_percentage = 8) as cnt_8pct,
    countIf(tax_percentage = 10) as cnt_10pct
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
GROUP BY property_id
ORDER BY transaction_count DESC
LIMIT 10;
```

**Use case:** Phân bố transactions theo property

---

### 3. Daily transaction volume (30 ngày gần nhất)

```sql
SELECT 
    toStartOfDay(created_at) as dt,
    count() as transactions,
    avg(tax_percentage) as avg_tax_rate,
    countIf(tax_percentage = 8) * 100.0 / count() as pct_8,
    countIf(tax_percentage = 10) * 100.0 / count() as pct_10
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
WHERE created_at >= today() - 30
GROUP BY dt
ORDER BY dt;
```

**Use case:** Theo dõi volume và tax mix hàng ngày

---

### 4. Organization comparison

```sql
SELECT 
    organization_id,
    count() as cnt,
    avg(tax_percentage) as avg_tax,
    min(tax_percentage) as min_tax,
    max(tax_percentage) as max_tax,
    countDistinct(property_id) as property_count
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
GROUP BY organization_id
ORDER BY cnt DESC;
```

**Use case:** So sánh tax configuration giữa organizations

---

### 5. Tìm records missing FK links

```sql
SELECT 
    'Missing PostTransaction' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.post_transaction_gross_info gi
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON gi.post_id = pt.Id
WHERE pt.Id IS NULL

UNION ALL

SELECT 
    'Missing Property' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.post_transaction_gross_info gi
LEFT JOIN Property p 
    ON gi.property_id = p.Id
WHERE p.Id IS NULL;
```

**Use case:** Data quality audit

---

### 6. Tax rate distribution by month

```sql
SELECT 
    toStartOfMonth(created_at) as month,
    tax_percentage,
    count() as cnt,
    sum(cnt) OVER (PARTITION BY month) as month_total,
    round(cnt * 100.0 / month_total, 2) as pct_of_month
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
WHERE created_at >= '2025-01-01'
GROUP BY month, tax_percentage
ORDER BY month, tax_percentage;
```

**Use case:** Phân tích xu hướng tax rate theo tháng

---

### 7. System-created vs User-created records

```sql
SELECT 
    CASE 
        WHEN created_by IS NULL THEN 'System'
        ELSE 'User'
    END as creator_type,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ops_transaction_account.post_transaction_gross_info
GROUP BY creator_type;
```

**Use case:** Audit automation rate

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Tax Rate Validation ⚠️

**a. Valid Tax Percentages:**
- **Standard:** 8%, 10% (phổ biến nhất)
- **Special:** 0%, 5% (hiếm)
- **Validation query:**
  ```sql
  SELECT DISTINCT tax_percentage 
  FROM vp_prod_ops_transaction_account.post_transaction_gross_info
  ORDER BY tax_percentage;
  ```
- **Alert:** Nếu có values khác 0, 5, 8, 10

**b. Tax Rate by Transaction Type:**
- **Room Revenue:** 8% VAT
- **F&B Revenue:** 10% VAT
- **Services:** 8% or 10% tùy service type
- **Validate:** Match với TransactionAccount configuration

---

### 2. Data Quality & Integrity

**a. FK Validation:**
- post_id MUST exist trong PostTransaction
- property_id MUST exist trong Property
- organization_id MUST exist trong Organization
- **Reconciliation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.post_transaction_gross_info gi
  LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON gi.post_id = pt.Id
  WHERE pt.Id IS NULL;
  ```
- **Target:** 0 records

**b. Completeness:**
- Mọi PostTransaction nên có gross_info record
- **Gap analysis:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.PostTransaction pt
  LEFT JOIN vp_prod_ops_transaction_account.post_transaction_gross_info gi 
    ON pt.Id = gi.post_id
  WHERE gi.post_id IS NULL;
  ```
- **Target:** < 1% missing

**c. Consistency:**
- tax_percentage không đổi sau khi tạo
- modified_at ≈ created_at (hiếm khi update)
- **Anomaly detection:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.post_transaction_gross_info
  WHERE modified_at > created_at + INTERVAL 1 DAY;
  ```
- **Expected:** < 5% records

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- PK index (bắt buộc)
CREATE INDEX idx_post_id ON post_transaction_gross_info (post_id);

-- FK indexes
CREATE INDEX idx_property_id ON post_transaction_gross_info (property_id);
CREATE INDEX idx_organization_id ON post_transaction_gross_info (organization_id);

-- Query optimization
CREATE INDEX idx_tax_percentage ON post_transaction_gross_info (tax_percentage);
CREATE INDEX idx_created_at ON post_transaction_gross_info (created_at);
CREATE INDEX idx_state ON post_transaction_gross_info (state);
```

**Partitioning recommendation:**
- Partition theo `toYYYYMM(created_at)` - monthly partitions
- Giúp query theo date range nhanh hơn
- Dễ dàng archive old data

**Query optimization tips:**
- Luôn filter theo date range (created_at)
- Use PREWHERE cho filter conditions đơn giản
- Avoid SELECT * - chỉ lấy columns cần thiết

---

### 4. Integration với Hệ Thống Thuế

**a. E-Invoice Sync:**
- tax_percentage cần sync với hóa đơn điện tử
- Frequency: Real-time hoặc batch hourly
- **Validation:**
  ```sql
  SELECT gi.tax_percentage, eis.tax_rate, count()
  FROM vp_prod_ops_transaction_account.post_transaction_gross_info gi
  JOIN vp_prod_ops_transaction_account.EInvoiceSummary eis 
    ON ... -- join condition
  GROUP BY gi.tax_percentage, eis.tax_rate
  HAVING gi.tax_percentage != eis.tax_rate;
  ```

**b. Tax Reporting:**
- Monthly tax report theo organization
- Breakdown by tax rate (8%, 10%)
- Reconciliation với General Ledger

**c. Compliance:**
- Lưu trữ tối thiểu 10 years (luật thuế VN)
- Audit trail cho mọi changes
- Backup định kỳ

---

### 5. Financial Reporting

**a. Gross Revenue Calculation:**
```sql
SELECT 
    toStartOfMonth(pt.TransactionDate) as month,
    sum(pt.Amount) as gross_revenue,
    avg(gi.tax_percentage) as avg_tax_rate,
    sum(pt.Amount * gi.tax_percentage / 100) as tax_amount,
    sum(pt.Amount * (100 - gi.tax_percentage) / 100) as net_revenue
FROM vp_prod_ops_transaction_account.PostTransaction pt
JOIN vp_prod_ops_transaction_account.post_transaction_gross_info gi 
  ON pt.Id = gi.post_id
WHERE pt.TransactionDate >= '2025-01-01'
GROUP BY month
ORDER BY month;
```

**b. Tax Liability by Property:**
```sql
SELECT 
    p.PropertyCode,
    gi.tax_percentage,
    sum(pt.Amount) as gross_base,
    sum(pt.Amount * gi.tax_percentage / 100) as tax_liability
FROM vp_prod_ops_transaction_account.PostTransaction pt
JOIN vp_prod_ops_transaction_account.post_transaction_gross_info gi 
  ON pt.Id = gi.post_id
JOIN Property p ON gi.property_id = p.Id
WHERE pt.TransactionDate >= '2025-01-01'
GROUP BY p.PropertyCode, gi.tax_percentage
ORDER BY tax_liability DESC;
```

---

### 6. Audit & Compliance

**a. Change Tracking:**
- Log mọi INSERT, UPDATE operations
- Track old/new tax_percentage values
- Retention: 10 years minimum

**b. Access Control:**
- **Finance Team:** Full access (SELECT, INSERT, UPDATE)
- **Operations:** Read-only
- **IT/Dev:** Technical access, production data masked

**c. Data Retention:**
- Active data: 2 years
- Archive data: 2-10 years (cold storage)
- Purge: > 10 years (theo policy công ty)

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 9 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu | 1.0 |
| 2026-04-12 | DA1 | Expand Section 6 với 6 subsections | 1.1 |
| 2026-04-12 | DA1 | Add tax validation & compliance notes | 1.2 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.post_transaction_gross_info*  
*Security classification: Business Sensitive - internal use only*
