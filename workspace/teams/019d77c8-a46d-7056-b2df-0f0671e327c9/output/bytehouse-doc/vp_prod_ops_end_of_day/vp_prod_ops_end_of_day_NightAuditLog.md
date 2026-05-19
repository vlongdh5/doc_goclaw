# Tài Liệu Kỹ Thuật: vp_prod_ops_end_of_day.NightAuditLog

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_end_of_day` |
| **Table** | `NightAuditLog` |
| **Mục đích** | Ghi log các bước thực hiện Night Audit và End of Day |
| **Phân loại** | Audit |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 10  
**Tổng số bản ghi:** > 10.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của log entry | ❌ |

### Nhóm 2: Thông Tin Người Thực Hiện

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 2 | `userId` | Nullable(FixedString(16)) | ✅ | ID người thực hiện audit | ⚠️ PII |
| 3 | `email` | Nullable(String) | ✅ | Email người thực hiện | ⚠️ PII |
| 4 | `firstName` | Nullable(String) | ✅ | Tên người thực hiện | ⚠️ PII |
| 5 | `lastName` | Nullable(String) | ✅ | Họ người thực hiện | ⚠️ PII |

### Nhóm 3: Thông Tin Khách Sạn và Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `propertyId` | Nullable(String) | ✅ | ID khách sạn | ❌ |
| 7 | `organizationId` | Nullable(String) | ✅ | ID tổ chức | ❌ |

### Nhóm 4: Thông Tin Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `bizDate` | Nullable(Date32) | ✅ | Ngày nghiệp vụ được audit | ❌ |
| 9 | `step` | Nullable(String) | ✅ | Bước audit (Start, RollBizDate) | ❌ |

### Nhóm 5: Trường Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian thực hiện bước audit | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng log entries lớn, phản ánh hoạt động audit thường xuyên
- Dữ liệu tăng trưởng theo thời gian
- Mỗi lần audit tạo nhiều log entries

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| bizDate | 2020-01-01 | 2026-04-13 |
| createdAt | 2020-01-01 | 2026-04-13 |

**Nhận xét:**
- Dữ liệu log từ năm 2020 đến hiện tại
- Thời gian lưu trữ > 6 năm
- Audit được thực hiện liên tục hàng ngày

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| userId | 0 | 0.00% | ✅ Tốt |
| propertyId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| bizDate | 0 | 0.00% | ✅ Tốt |
| step | 0 | 0.00% | ✅ Tốt |
| createdAt | 0 | 0.00% | ✅ Tốt |
| email | 0 | 0.00% | ✅ Tốt |
| firstName | 130 | 1.30% | ⚠️ Lưu ý |
| lastName | 270 | 2.70% | ⚠️ Lưu ý |

**Nhận xét:**
- Tất cả các trường khóa và bắt buộc đều 100% có dữ liệu
- firstName và lastName có tỷ lệ NULL thấp (~1-3%)
- Chất lượng dữ liệu log rất tốt

### Phân bố bước audit step

| Step | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| RollBizDate | 5075 | 50.75% | Roll ngày nghiệp vụ |
| Start | 4925 | 49.25% | Bắt đầu audit |

**Nhận xét:**
- Phân bố gần như đồng đều giữa 2 bước
- Mỗi audit cycle có Start và RollBizDate
- Tỷ lệ 50.75% vs 49.25% là bình thường

### Top organizationId

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 6666 | 66.66% | Tổ chức mặc định |
| 206e6567-5056-452e-b791-b0da17a28441 | 2864 | 28.64% | Tổ chức khác |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 389 | 3.89% | Tổ chức nhỏ |

**Nhận xét:**
- 66.66% log thuộc tổ chức mặc định
- 28.64% thuộc tổ chức thứ 2
- Top 3 tổ chức chiếm 99.19% tổng log

### Numeric field stats: bizDate

| Metric | Giá trị |
|--------|---------|
| Số ngày duy nhất | 1891 |
| Ngày sớm nhất | 2020-01-01 |
| Ngày gần nhất | 2026-04-13 |
| Số năm | ~6.25 |

**Nhận xét:**
- 1891 ngày audit duy nhất được ghi nhận
- Dữ liệu trải dài hơn 6 năm
- Audit được thực hiện hàng ngày liên tục

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy log audit của 1 khách sạn trong 7 ngày qua

```sql
SELECT 
    id,
    userId,
    email,
    step,
    bizDate,
    createdAt
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE propertyId = 'xxx'
  AND createdAt >= now() - 7 * 24 * 3600
ORDER BY createdAt DESC
LIMIT 1000;
```

### 2. Đếm số lần audit theo ngày

```sql
SELECT 
    toDate(createdAt) as audit_date,
    count() as total_audits,
    countIf(step = 'Start') as start_count,
    countIf(step = 'RollBizDate') as roll_count
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE createdAt >= today() - 30
GROUP BY audit_date
ORDER BY audit_date DESC;
```

### 3. Tìm audit chưa hoàn thành (chỉ có Start, chưa có RollBizDate)

```sql
SELECT 
    propertyId,
    bizDate,
    countIf(step = 'Start') as starts,
    countIf(step = 'RollBizDate') as rolls
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE bizDate >= today() - 1
GROUP BY propertyId, bizDate
HAVING starts > rolls
ORDER BY bizDate DESC;
```

### 4. Thống kê số audit theo người thực hiện

```sql
SELECT 
    userId,
    email,
    count() as total_audits,
    round(avg(dateDiff('minute', createdAt, now())) / 60, 1) as hours_ago_avg
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE createdAt >= today() - 7
GROUP BY userId, email
ORDER BY total_audits DESC
LIMIT 20;
```

### 5. Top 10 khách sạn có nhiều audit nhất trong tháng

```sql
SELECT 
    propertyId,
    count(DISTINCT bizDate) as unique_biz_dates,
    count() as total_logs,
    round(total_logs * 1.0 / unique_biz_dates, 2) as logs_per_day_avg
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE bizDate >= toStartOfMonth(today())
GROUP BY propertyId
ORDER BY unique_biz_dates DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 15:20:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_ops_end_of_day.NightAuditLog*
