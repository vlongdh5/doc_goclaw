# vp_prod_ops_accounts_receivable.ARCreditLimit

## 1. Tổng quan + Mục đích

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | vp_prod_ops_accounts_receivable |
| **Table** | ARCreditLimit |
| **Mục đích** | Lưu trữ hạn mức tín dụng được cấp cho các khoản phải thu (AR) |
| **Phân loại** | Transaction - Credit Management |
| **Số records** | ~6,601 (ước tính từ sample) |
| **Số cột** | 7 |
| **Ngày tạo** | Không rõ (cần kiểm tra system.tables) |

### Mô tả mục đích

Bảng **ARCreditLimit** quản lý hạn mức tín dụng được cấp cho từng khoản phải thu trong hệ thống Accounts Receivable. Mỗi record đại diện cho một hạn mức được thiết lập cho một AR cụ thể, bao gồm thông tin về số tiền hạn mức và thời hạn thanh toán.

Hạn mức tín dụng là công cụ quan trọng trong quản lý rủi ro tài chính, giúp kiểm soát số tiền tối đa mà khách hàng/đối tác có thể nợ tại bất kỳ thời điểm nào. Bảng này liên kết chặt chẽ với bảng `AccountsReceivable` và `ARInvoice` để đảm bảo việc cấp tín dụng được kiểm soát chặt chẽ.

**Chức năng chính:**
- Thiết lập và theo dõi hạn mức tín dụng cho từng AR
- Quản lý thời hạn thanh toán (DueDate)
- Lưu lịch sử cập nhật hạn mức
- Hỗ trợ multi-property và multi-organization

---

## 2. Cấu trúc bảng chi tiết

| STT | Cột | Kiểu dữ liệu | Nullable | Default | Mô tả |
|-----|-----|--------------|----------|---------|-------|
| 1 | Id | String | No | - | Primary Key - UUID định danh record |
| 2 | ARId | String | Yes | - | Foreign Key - Link đến AccountsReceivable.Id |
| 3 | PropertyId | String | Yes | - | ID khách sạn/property sở hữu hạn mức |
| 4 | OrganizationId | String | Yes | - | ID tổ chức quản lý (multi-tenant) |
| 5 | CreditLimit | Decimal(20, 2) | Yes | - | Số tiền hạn mức tín dụng (VNĐ) |
| 6 | DueDate | Int32 | Yes | - | Số ngày thanh toán tối đa (0, 7, 30, 45, 60) |
| 7 | DateUpdated | DateTime64(3) | Yes | - | Thời điểm cập nhật cuối cùng |

### Ghi chú kiểu dữ liệu

- **String**: UUID hoặc text identifier
- **Decimal(20, 2)**: Số tiền với 2 chữ số thập phân, tối đa 20 chữ số
- **Int32**: Số nguyên 32-bit cho ngày
- **DateTime64(3)**: Timestamp với độ chính xác millisecond

---

## 3. Constraints & Indexes

### Primary Key
```sql
Id -- UUID, unique cho mỗi record
```

### Foreign Keys (Logical)
```sql
ARId → AccountsReceivable.Id
PropertyId → (reference to Property table in another schema)
OrganizationId → (reference to Organization table)
```

### Unique Constraints
- Không có unique constraint nào khác ngoài PK

### Index Recommendations
```sql
-- Index cho queries tìm kiếm theo AR
CREATE INDEX idx_arcreditlimit_arid ON ARCreditLimit (ARId)

-- Index cho queries theo property
CREATE INDEX idx_arcreditlimit_property ON ARCreditLimit (PropertyId)

-- Index cho queries theo organization
CREATE INDEX idx_arcreditlimit_org ON ARCreditLimit (OrganizationId)

-- Composite index cho reporting
CREATE INDEX idx_arcreditlimit_org_property ON ARCreditLimit (OrganizationId, PropertyId)
```

---

## 4. Phân tích dữ liệu thực tế

### Thống kê tổng quan (sample 6,601 records)

| Metric | Giá trị |
|--------|---------|
| Tổng số records mẫu | 6,601 |
| Tỷ lệ NULL trung bình | 14.28% |
| Số cột | 7 |

### Phân tích từng cột

| Column | Unique Values | NULL % | Nhận xét |
|--------|---------------|--------|----------|
| Id | 6,601 | 0.0% | Unique PK |
| ARId | 1,851 | 0.0% | 1 AR có thể có nhiều hạn mức |
| PropertyId | 118 | 0.0% | 118 properties khác nhau |
| OrganizationId | 6 | 0.0% | 6 organizations |
| CreditLimit | 97 | 66.6% | **HIGH NULL** - Nhiều record không set limit |
| DueDate | 19 | 33.3% | **MEDIUM NULL** - 1/3 không có due date |
| DateUpdated | 4,548 | 0.0% | Lịch sử cập nhật đầy đủ |

### Top OrganizationId values

| OrganizationId | Count | Percentage |
|----------------|-------|------------|
| 00000001-0000-0000-0000-000000000000 | 4,554 | 69.0% |
| 206e6567-5056-452e-b791-b0da17a28441 | 1,324 | 20.1% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 572 | 8.7% |
| f1f9aef7-9e37-47fc-b0dd-e11266777d58 | 133 | 2.0% |
| 62e47208-d46d-4e89-af2c-8fe0e8311349 | 15 | 0.2% |

### DueDate distribution (từ sample)

| DueDate | Ý nghĩa | Ghi chú |
|---------|---------|---------|
| 0 | Thanh toán ngay | Phổ biến |
| 7 | 7 ngày | Hiếm |
| 30 | 30 ngày | Phổ biến |
| 45 | 45 ngày | Hiếm |
| 60 | 60 ngày | Hiếm |

### ⚠️ Data Quality Issues

1. **CreditLimit NULL cao (66.6%)**: 
   - 2/3 records không có hạn mức được set
   - Có thể do: hạn mức mặc định = 0, hoặc chưa được cấu hình
   - **Khuyến nghị**: Xem NULL = không có hạn mức (unlimited) hoặc cần default value

2. **DueDate NULL (33.3%)**:
   - 1/3 records không có thời hạn thanh toán
   - **Khuyến nghị**: Cần business rule rõ ràng cho trường hợp này

3. **ARId to Record ratio (1:3.5)**:
   - Mỗi AR có trung bình 3.5 records hạn mức
   - **Khuyến nghị**: Kiểm tra xem đây là lịch sử thay đổi hay duplicate

---

## 5. Mối quan hệ với bảng khác

### ER Diagram (simplified)

```
┌─────────────────────┐
│ AccountsReceivable  │
│─────────────────────│
│ Id (PK)             │
│ AccountNumber       │
│ AccountName         │
│ ARType              │
│ Status              │
└──────────┬──────────┘
           │ 1:N
           │
           ▼
┌─────────────────────┐
│   ARCreditLimit     │
│─────────────────────│
│ Id (PK)             │
│ ARId (FK) ◄─────────┤
│ CreditLimit         │
│ DueDate             │
└─────────────────────┘
           │
           │ N:1
           ▼
┌─────────────────────┐
│     ARInvoice       │
│─────────────────────│
│ Id (PK)             │
│ ARId (FK)           │
│ Amount              │
│ AmountBalance       │
└─────────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| AccountsReceivable | 1:N | Một AR có thể có nhiều hạn mức (lịch sử thay đổi) |
| ARInvoice | N:1 (qua ARId) | Hạn mức áp dụng cho các invoice của cùng AR |
| CurrencyRate | 1:N | Tỷ giá áp dụng cho credit limit nếu multi-currency |

### Link đến bảng liên quan

- [AccountsReceivable](./vp_prod_ops_accounts_receivable_AccountsReceivable.md)
- [ARInvoice](./vp_prod_ops_accounts_receivable_ARInvoice.md)
- [CurrencyRate](./vp_prod_ops_accounts_receivable_CurrencyRate.md)

---

## 6. PII & Bảo mật

### PII Classification

| Mức độ | Column | Lý do | Xử lý |
|--------|--------|-------|-------|
| 🟢 LOW | Id | Internal UUID | Không cần masking |
| 🟢 LOW | ARId | Internal reference | Không cần masking |
| 🟢 LOW | PropertyId | Internal reference | Không cần masking |
| 🟢 LOW | OrganizationId | Internal reference | Không cần masking |
| 🟡 MEDIUM | CreditLimit | Financial data | Mask trong logs, restrict access |
| 🟢 LOW | DueDate | Business term | Không cần masking |
| 🟢 LOW | DateUpdated | Timestamp | Không cần masking |

### Đánh giá rủi ro

**Mức độ rủi ro: THẤP** 🟢

Bảng này không chứa PII trực tiếp (tên, email, phone). Tuy nhiên chứa thông tin tài chính nhạy cảm (CreditLimit) cần được bảo vệ.

### Khuyến nghị Access Control

| Role | Read | Write | Export |
|------|------|-------|--------|
| Finance Manager | ✅ | ✅ | ✅ |
| Accountant | ✅ | ✅ | ❌ |
| Front Office | ❌ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |
| Developer | ❌ | ❌ | ❌ |

### Security Recommendations

1. **Mask CreditLimit trong logs**:
   ```sql
   SELECT Id, ARId, 
          CASE WHEN CreditLimit IS NOT NULL THEN '***' ELSE NULL END AS CreditLimit
   FROM ARCreditLimit
   ```

2. **Audit trail**: Log tất cả UPDATE/DELETE operations

3. **Row-level security**: Restrict access theo OrganizationId

4. **Encryption**: Encrypt CreditLimit column at rest nếu compliance yêu cầu

---

## 7. Query mẫu

### Query 1: Lấy tất cả hạn mức của một AR
```sql
SELECT 
    Id,
    ARId,
    PropertyId,
    CreditLimit,
    DueDate,
    DateUpdated
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE ARId = '35a02084-3228-4386-8883-518bdf1aa1f8'
ORDER BY DateUpdated DESC;
```

### Query 2: Thống kê hạn mức theo Property
```sql
SELECT 
    PropertyId,
    COUNT(*) AS TotalRecords,
    COUNT(CreditLimit) AS RecordsWithLimit,
    AVG(CreditLimit) AS AvgCreditLimit,
    MAX(CreditLimit) AS MaxCreditLimit,
    MIN(CreditLimit) AS MinCreditLimit
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE CreditLimit IS NOT NULL
GROUP BY PropertyId
ORDER BY TotalRecords DESC
LIMIT 20;
```

### Query 3: Tìm ARs không có hạn mức được set
```sql
SELECT 
    ARId,
    PropertyId,
    COUNT(*) AS RecordCount,
    MAX(DateUpdated) AS LastUpdated
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE CreditLimit IS NULL OR CreditLimit = 0
GROUP BY ARId, PropertyId
HAVING COUNT(*) > 1
ORDER BY LastUpdated DESC
LIMIT 100;
```

### Query 4: Hạn mức theo DueDate
```sql
SELECT 
    DueDate,
    COUNT(*) AS TotalRecords,
    AVG(CreditLimit) AS AvgLimit,
    SUM(CreditLimit) AS TotalLimit
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE CreditLimit IS NOT NULL AND DueDate IS NOT NULL
GROUP BY DueDate
ORDER BY DueDate;
```

### Query 5: Top 10 ARs có hạn mức cao nhất
```sql
SELECT 
    ARId,
    PropertyId,
    MAX(CreditLimit) AS MaxCreditLimit,
    AVG(CreditLimit) AS AvgCreditLimit,
    COUNT(*) AS LimitChanges
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE CreditLimit IS NOT NULL
GROUP BY ARId, PropertyId
ORDER BY MaxCreditLimit DESC
LIMIT 10;
```

### Query 6: Hạn mức được cập nhật trong 30 ngày qua
```sql
SELECT 
    Id,
    ARId,
    CreditLimit,
    DueDate,
    DateUpdated
FROM vp_prod_ops_accounts_receivable.ARCreditLimit
WHERE DateUpdated >= NOW() - INTERVAL 30 DAY
ORDER BY DateUpdated DESC;
```

### Query 7: Join với AccountsReceivable để xem thông tin đầy đủ
```sql
SELECT 
    ar.AccountNumber,
    ar.AccountName,
    ar.ARType,
    cl.CreditLimit,
    cl.DueDate,
    cl.DateUpdated
FROM vp_prod_ops_accounts_receivable.ARCreditLimit cl
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar 
    ON cl.ARId = ar.Id
WHERE cl.CreditLimit IS NOT NULL
ORDER BY cl.CreditLimit DESC
LIMIT 50;
```

---

## 8. Business Rules & Lưu ý

### Business Rules

1. **Mỗi AR có thể có nhiều hạn mức**: 
   - Records trong bảng này có thể là lịch sử thay đổi hạn mức
   - Chỉ record mới nhất (theo DateUpdated) là hạn mức hiện tại

2. **CreditLimit NULL hoặc 0**:
   - NULL: Chưa thiết lập hạn mức
   - 0: Hạn mức = 0 (không được ghi nợ)
   - Cần business rule rõ ràng để phân biệt

3. **DueDate values**:
   - 0: Thanh toán ngay (COD)
   - 7: 7 ngày
   - 30: 30 ngày (phổ biến nhất)
   - 45: 45 ngày
   - 60: 60 ngày
   - Giá trị khác cần validation

4. **Multi-organization support**:
   - OrganizationId = '00000001-0000-0000-0000-000000000000' là default
   - Cần filter theo OrganizationId trong queries

5. **Property-level credit limits**:
   - Cùng một AR có thể có hạn mức khác nhau ở các properties khác nhau
   - Cần kiểm tra cả ARId + PropertyId khi validate

### Data Quality Issues

1. **High NULL rate trong CreditLimit (66.6%)**:
   - **Issue**: 2/3 records không có hạn mức
   - **Impact**: Không thể validate credit limit khi tạo invoice
   - **Recommendation**: 
     - Set default CreditLimit = 0 cho records mới
     - Hoặc coi NULL = unlimited (cần approval)

2. **Missing DueDate (33.3%)**:
   - **Issue**: 1/3 records không có thời hạn thanh toán
   - **Impact**: Không thể tính overdue
   - **Recommendation**: Set default DueDate = 0 (COD)

3. **Potential duplicate records**:
   - **Issue**: Ratio ARId:Record = 1:3.5
   - **Impact**: Confusion về hạn mức hiện tại
   - **Recommendation**: 
     - Tạo view chỉ lấy record mới nhất per ARId
     - Archive records cũ sang history table

### Compliance Notes

1. **Financial Data Protection**:
   - CreditLimit là thông tin tài chính nhạy cảm
   - Cần logging cho tất cả changes
   - Retention policy: Giữ tối thiểu 7 năm (audit requirement)

2. **SOX Compliance** (nếu áp dụng):
   - Credit limit changes cần approval workflow
   - Audit trail bắt buộc
   - Segregation of duties: Người set limit ≠ người tạo invoice

3. **Internal Control**:
   - Regular review của credit limits (quarterly)
   - Approval required cho limit > threshold
   - Monitoring cho ARs vượt hạn mức

### Performance Considerations

1. **Index usage**: 
   - Queries thường filter theo ARId hoặc PropertyId
   - Đảm bảo indexes được tạo cho các columns này

2. **Partitioning**:
   - Nếu table phát triển > 1M records, consider partitioning theo DateUpdated
   - Hoặc partition theo OrganizationId cho multi-tenant

3. **Archival strategy**:
   - Move records cũ > 2 years sang archive table
   - Giữ active records trong main table

---

## Appendix: Sample Data Statistics

**File sample:** `tmp/vp_prod_ops_accounts_receivable_ARCreditLimit_sample.csv`  
**Records:** 6,601  
**Generated:** 2026-04-11

### Quick Stats

```
Total columns: 7
Total rows: 6,601
Average NULL rate: 14.28%

Column details:
- Id: 6,601 unique, 0.0% NULL
- ARId: 1,851 unique, 0.0% NULL
- PropertyId: 118 unique, 0.0% NULL
- OrganizationId: 6 unique, 0.0% NULL
- CreditLimit: 97 unique, 66.6% NULL ⚠️
- DueDate: 19 unique, 33.3% NULL ⚠️
- DateUpdated: 4,548 unique, 0.0% NULL
```

---

**Tài liệu được tạo tự động bởi database-documentation skill**  
**Last updated:** 2026-04-11
