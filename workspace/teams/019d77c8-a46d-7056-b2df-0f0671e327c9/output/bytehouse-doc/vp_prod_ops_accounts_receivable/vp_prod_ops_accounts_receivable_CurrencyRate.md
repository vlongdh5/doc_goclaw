# Tài Liệu Kỹ Thuật: vp_prod_ops_accounts_receivable.CurrencyRate

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Table** | `CurrencyRate` |
| **Mục đích** | Lưu trữ tỷ giá hối đoái giữa các loại tiền tệ |
| **Phân loại** | Secondary |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 16  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh rate | ❌ |
| 2 | `code` | Nullable(String) | ❌ | Mã tỷ giá | ❌ |

### Nhóm 2: Thông Tin Tỷ Giá

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `description` | Nullable(String) | ❌ | Mô tả | ❌ |
| 4 | `begin` | Nullable(DateTime64(3)) | ❌ | Ngày bắt đầu áp dụng | ❌ |
| 5 | `rate` | Nullable(Decimal(20, 9)) | ❌ | Tỷ giá | ❌ |
| 6 | `nextBegin` | Nullable(DateTime64(3)) | ✅ | Ngày bắt đầu tiếp theo | ❌ |
| 7 | `fromCode` | Nullable(String) | ❌ | Mã tiền nguồn | ❌ |
| 8 | `toCode` | Nullable(String) | ❌ | Mã tiền đích (VND) | ❌ |
| 9 | `fromRateAmount` | Nullable(Decimal(20, 9)) | ❌ | Số tiền nguồn | ❌ |
| 10 | `toRateAmount` | Nullable(Decimal(20, 9)) | ❌ | Số tiền đích | ❌ |

### Nhóm 3: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `propertyId` | Nullable(String) | ❌ | FK - Property ID | ❌ |
| 12 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |
| 13 | `currencyId` | Nullable(String) | ❌ | FK - Currency ID | ❌ |

### Nhóm 4: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 15 | `updateAt` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 16 | `createdBy` | Nullable(String) | ❌ | User tạo | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| description | 0 | 0.00% | ✅ Tốt |
| begin | 0 | 0.00% | ✅ Tốt |
| rate | 0 | 0.00% | ✅ Tốt |
| fromCode | 0 | 0.00% | ✅ Tốt |
| toCode | 0 | 0.00% | ✅ Tốt |
| propertyId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| nextBegin | 20 | 0.20% | ✅ Tốt |

**Nhận xét:**
- 100% data completeness cho các trường chính
- nextBegin 0.2% NULL - có thể do rate hiện tại chưa có next

### toCode distribution

| Code | Count | Tỷ lệ |
|------|-------|-------|
| VND | 10,000 | 100% |

**Nhận xét:**
- 100% rates quy đổi về VND
- Không có cross-currency rates khác

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 7,226 | 72.26% |
| 206e6567-5056-452e-b791-b0da17a28441 | 2,768 | 27.68% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 6 | 0.06% |

**Nhận xét:**
- 2 organizations chiếm 99.9% rates
- Organization chính (0x01) chiếm 72%

### Unique codes

| Metric | Giá trị |
|--------|---------|
| Unique codes | 72 |
| Unique descriptions | 196 |
| Unique rates | 7,369 |

**Nhận xét:**
- 72 mã tỷ giá khác nhau
- 196 mô tả khác nhau
- 7,369 mức tỷ giá khác nhau

### rate stats

| Metric | Giá trị |
|--------|---------|
| Unique values | 7,369 |
| Total records | 10,000 |

**Nhận xét:**
- 7,369 tỷ giá khác nhau cho 10,000 records
- Ratio: ~1.36 records/rate (có thể do history)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy tỷ giá hiện tại theo currency

```sql
SELECT id, code, description, fromCode, toCode, rate, begin
FROM vp_prod_ops_accounts_receivable.CurrencyRate
WHERE propertyId = {property_id}
  AND fromCode = {currency_code}
  AND toCode = 'VND'
ORDER BY begin DESC
LIMIT 1;
```

### 2. Lịch sử tỷ giá theo currency

```sql
SELECT begin, rate, description
FROM vp_prod_ops_accounts_receivable.CurrencyRate
WHERE fromCode = 'USD'
  AND toCode = 'VND'
  AND propertyId = {property_id}
ORDER BY begin DESC
LIMIT 30;
```

### 3. Tỷ giá theo organization

```sql
SELECT organizationId, count() as rate_count, 
       uniq(fromCode) as currency_count
FROM vp_prod_ops_accounts_receivable.CurrencyRate
GROUP BY organizationId
ORDER BY rate_count DESC;
```

### 4. Tìm tỷ giá áp dụng tại ngày cụ thể

```sql
SELECT id, code, fromCode, toCode, rate, begin, nextBegin
FROM vp_prod_ops_accounts_receivable.CurrencyRate
WHERE fromCode = 'USD'
  AND toCode = 'VND'
  AND begin <= {target_date}
  AND (nextBegin IS NULL OR nextBegin > {target_date})
ORDER BY begin DESC
LIMIT 1;
```

### 5. Top currencies theo số rates

```sql
SELECT fromCode, count() as rate_count, 
       max(rate) as max_rate, 
       min(rate) as min_rate,
       avg(rate) as avg_rate
FROM vp_prod_ops_accounts_receivable.CurrencyRate
GROUP BY fromCode
ORDER BY rate_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 13:08:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_accounts_receivable.CurrencyRate*
