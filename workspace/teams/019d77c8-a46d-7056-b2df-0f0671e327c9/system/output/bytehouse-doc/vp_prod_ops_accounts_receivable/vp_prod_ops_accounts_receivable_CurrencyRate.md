# vp_prod_ops_accounts_receivable.CurrencyRate

## 1. Tổng quan + Mục đích

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | vp_prod_ops_accounts_receivable |
| **Table** | CurrencyRate |
| **Mục đích** | Lưu trữ tỷ giá hối đoái theo thời gian |
| **Phân loại** | Reference Data |
| **Số records** | ~10,000+ |
| **Số cột** | 16 |
| **Ngày tạo** | Không rõ |

### Mô tả mục đích

Bảng **CurrencyRate** lưu trữ lịch sử tỷ giá hối đoái được sử dụng trong hệ thống Accounts Receivable để quy đổi giữa các loại tiền tệ. Mỗi record đại diện cho một tỷ giá có hiệu lực từ một thời điểm cụ thể.

**Chức năng chính:**
- Cung cấp tỷ giá cho multi-currency transactions
- Lưu lịch sử tỷ giá theo thời gian
- Hỗ trợ báo cáo tài chính multi-currency
- Link với ARInvoice, AccountsReceivable khi cần quy đổi

---

## 2. Cấu trúc bảng chi tiết

| STT | Cột | Kiểu dữ liệu | Nullable | Mô tả |
|-----|-----|--------------|----------|-------|
| 1 | id | String | No | Primary Key - UUID |
| 2 | propertyId | String | Yes | ID property |
| 3 | organizationId | String | Yes | ID tổ chức |
| 4 | code | String | Yes | Mã currency (USD, EUR, ...) |
| 5 | description | String | Yes | Mô tả currency |
| 6 | begin | DateTime64(3) | Yes | Thời điểm bắt đầu hiệu lực |
| 7 | rate | Decimal(20, 9) | Yes | Tỷ giá (9 chữ số thập phân) |
| 8 | createdAt | DateTime64(3) | Yes | Ngày tạo record |
| 9 | updateAt | DateTime64(3) | Yes | Ngày cập nhật |
| 10 | createdBy | String | Yes | User tạo |
| 11 | currencyId | String | Yes | ID currency |
| 12 | nextBegin | DateTime64(3) | Yes | Thời điểm kết thúc hiệu lực |
| 13 | fromCode | String | Yes | Currency nguồn |
| 14 | toCode | String | Yes | Currency đích |
| 15 | fromRateAmount | Decimal(20, 9) | Yes | Số tiền nguồn |
| 16 | toRateAmount | Decimal(20, 9) | Yes | Số tiền đích |

---

## 3. Constraints & Indexes

### Primary Key
```sql
id -- UUID unique
```

### Index Recommendations
```sql
CREATE INDEX idx_cr_code ON CurrencyRate (code)
CREATE INDEX idx_cr_begin ON CurrencyRate (begin)
CREATE INDEX idx_cr_property ON CurrencyRate (propertyId)
CREATE INDEX idx_cr_org ON CurrencyRate (organizationId)
CREATE INDEX idx_cr_from_to ON CurrencyRate (fromCode, toCode, begin)
```

---

## 4. Phân tích dữ liệu thực tế

### Thống kê (sample 10,000 records)

| Metric | Giá trị |
|--------|---------|
| Tổng records | 10,000 |
| NULL trung bình | 0.01% |
| Số cột | 16 |

### Quality Assessment

✅ **EXCELLENT** - Hầu như không có NULL (0.01%)

### Organization Distribution

| OrganizationId | Count | % |
|----------------|-------|---|
| 00000001-0000-0000-0000-000000000000 | 7,226 | 72.3% |
| 206e6567-5056-452e-b791-b0da17a28441 | 2,768 | 27.7% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 6 | 0.0% |

### Currency Distribution

- **code**: 72 unique values (72 currencies supported)
- **fromCode**: 72 unique values
- **toCode**: 1 unique value (100% VND)

→ Hệ thống quy đổi từ foreign currency → VND

### Rate Statistics (từ sample)

- **rate**: 7,369 unique values
- **fromRateAmount**: 66 unique values
- **toRateAmount**: 7,305 unique values

### Data Quality

✅ **Tốt**:
- Không có NULL
- Dữ liệu đầy đủ
- Lịch sử rate được lưu đầy đủ

---

## 5. Mối quan hệ với bảng khác

```
┌─────────────────────┐
│   CurrencyRate      │
│─────────────────────│
│ id (PK)             │
│ code                │
│ rate                │
│ begin               │
└──────────┬──────────┘
           │ Used by
           │
           ▼
┌─────────────────────┐
│    ARInvoice        │
│─────────────────────│
│ Currency            │
│ Amount              │
│ AmountBalance       │
└─────────────────────┘
```

---

## 6. PII & Bảo mật

| Mức độ | Column | Xử lý |
|--------|--------|-------|
| 🟢 LOW | Tất cả | Reference data, không PII |

**Mức độ rủi ro: THẤP** - Dữ liệu tỷ giá, không nhạy cảm

---

## 7. Query mẫu

### Query 1: Lấy tỷ giá hiện tại của một currency
```sql
SELECT 
    code,
    rate,
    begin,
    nextBegin
FROM CurrencyRate
WHERE code = 'USD'
  AND begin <= NOW()
  AND (nextBegin IS NULL OR nextBegin > NOW())
ORDER BY begin DESC
LIMIT 1;
```

### Query 2: Lịch sử tỷ giá USD trong 30 ngày qua
```sql
SELECT 
    toDate(begin) AS Date,
    rate AS Rate
FROM CurrencyRate
WHERE code = 'USD'
  AND begin >= NOW() - INTERVAL 30 DAY
ORDER BY begin DESC;
```

### Query 3: Tỷ giá trung bình theo tháng
```sql
SELECT 
    toYYYYMM(begin) AS Month,
    code,
    AVG(rate) AS AvgRate,
    MAX(rate) AS MaxRate,
    MIN(rate) AS MinRate
FROM CurrencyRate
WHERE code IN ('USD', 'EUR', 'JPY')
GROUP BY toYYYYMM(begin), code
ORDER BY Month DESC, code;
```

### Query 4: So sánh tỷ giá giữa các organizations
```sql
SELECT 
    organizationId,
    code,
    AVG(rate) AS AvgRate,
    COUNT(*) AS RateCount
FROM CurrencyRate
WHERE begin >= NOW() - INTERVAL 90 DAY
GROUP BY organizationId, code
ORDER BY organizationId, code;
```

### Query 5: Tìm tỷ giá mới nhất cho mỗi currency
```sql
SELECT 
    code,
    argMax(rate, begin) AS LatestRate,
    argMax(begin, begin) AS EffectiveDate
FROM CurrencyRate
GROUP BY code
ORDER BY code;
```

---

## 8. Business Rules & Lưu ý

### Business Rules

1. **Rate有效性**:
   - `begin`: Thời điểm bắt đầu áp dụng
   - `nextBegin`: Thời điểm kết thúc (nếu có)
   - Rate hiện tại = rate có `begin <= NOW() < nextBegin`

2. **Base Currency**:
   - toCode = 100% VND trong sample
   - Tất cả rates đều quy về VND

3. **Precision**:
   - rate: 9 chữ số thập phân (Decimal(20, 9))
   - Độ chính xác cao cho financial calculations

### Data Quality

✅ **Không có issues nghiêm trọng**

### Recommendations

1. **Archive old rates**:
   - Move rates > 2 years sang archive table
   - Keep recent rates in main table for performance

2. **Validation**:
   - Ensure rate > 0
   - Ensure begin < nextBegin (nếu có)

3. **Update frequency**:
   - Daily update recommended
   - Or real-time integration với forex API

---

**Tài liệu được tạo tự động** | **2026-04-11**
