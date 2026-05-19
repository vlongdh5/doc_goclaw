# Tài Liệu Kỹ Thuật: vp_prod_ops_end_of_day.BizDate

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_end_of_day` |
| **Table** | `BizDate` |
| **Mục đích** | Quản lý ngày nghiệp vụ (business date) của các khách sạn |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 14  
**Tổng số bản ghi:** 224

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - ID duy nhất của bản ghi biz date | ❌ |
| 2 | `PropertyId` | FixedString(16) | ❌ | FK đến khách sạn | ❌ |
| 3 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Ngày Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `BizDate` | Nullable(Date32) | ✅ | Ngày nghiệp vụ hiện tại | ❌ |
| 5 | `State` | Nullable(String) | ✅ | Trạng thái biz date (ACTIVE, CLOSED) | ❌ |
| 6 | `status` | Nullable(String) | ✅ | Trạng thái chi tiết (NORMAL, EOD) | ❌ |
| 7 | `timeZone` | String | ❌ | Múi giờ (ví dụ: GMT+07:00) | ❌ |

### Nhóm 3: Thông Tin Khách Sạn

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `PropertyCode` | Nullable(String) | ✅ | Mã khách sạn | ❌ |
| 9 | `PropertyName` | Nullable(String) | ✅ | Tên khách sạn | ❌ |

### Nhóm 4: Cấu Hình Tự Động

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `IsAutoRoll` | Nullable(Int8) | ✅ | Tự động roll biz date | ❌ |

### Nhóm 5: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 12 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 13 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | Người sửa cuối | ⚠️ PII |
| 14 | `CreatedBy` | Nullable(FixedString(16)) | ✅ | Người tạo | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 224 bản ghi

**Nhận xét:**
- Số lượng biz date records khá nhỏ
- Mỗi khách sạn có 1 bản ghi biz date hiện tại
- Dữ liệu thay đổi khi roll sang ngày mới

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| BizDate | 2025-01-01 | 2026-04-13 |
| CreatedAt | 2024-06-01 | 2026-04-13 |

**Nhận xét:**
- BizDate từ đầu năm 2025 đến hiện tại
- Dữ liệu được tạo từ giữa năm 2024
- Phạm vi dữ liệu hợp lý cho quản lý ngày nghiệp vụ

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| PropertyId | 2 | 0.89% | ✅ Tốt |
| BizDate | 0 | 0.00% | ✅ Tốt |
| State | 0 | 0.00% | ✅ Tốt |
| timeZone | 0 | 0.00% | ✅ Tốt |
| OrganizationId | 129 | 57.59% | ⚠️ Không bắt buộc |
| CreatedBy | 224 | 100.00% | ⚠️ Không sử dụng |

**Nhận xét:**
- Các trường khóa chính 100% có dữ liệu
- OrganizationId có tỷ lệ NULL cao (57.6%)
- CreatedBy 100% NULL - có thể không được sử dụng

### Phân bố trạng thái State

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| ACTIVE | 224 | 100.00% | Đang hoạt động |

**Nhận xét:**
- 100% bản ghi ở trạng thái ACTIVE
- Không có bản ghi nào đã đóng (CLOSED)
- Chỉ giữ lại biz date hiện tại

### Top status

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| NORMAL | 205 | 91.52% | Trạng thái bình thường |
| EOD | 8 | 3.57% | Đang trong quá trình End of Day |
| NULL | 11 | 4.91% | Không xác định |

**Nhận xét:**
- 91.52% ở trạng thái NORMAL
- 3.57% đang trong quá trình EOD
- Tỷ lệ EOD thấp cho thấy quá trình EOD diễn ra nhanh

### Numeric field stats: IsAutoRoll

| Metric | Giá trị |
|--------|---------|
| Trung bình | 0.26 |
| Median | 0 |
| Min | 0 |
| Max | 1 |

**Nhận xét:**
- 26% khách sạn bật tính năng auto roll
- 74% khách sạn không dùng auto roll
- Đa số khách sạn roll biz date thủ công

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy biz date hiện tại của 1 khách sạn

```sql
SELECT 
    Id,
    PropertyId,
    PropertyName,
    BizDate,
    State,
    status,
    timeZone
FROM vp_prod_ops_end_of_day.BizDate
WHERE PropertyId = 'xxx'
  AND State = 'ACTIVE';
```

### 2. Đếm số khách sạn theo trạng thái EOD

```sql
SELECT 
    status,
    count() as property_count,
    round(property_count * 100.0 / sum(property_count) OVER (), 2) as percentage
FROM vp_prod_ops_end_of_day.BizDate
WHERE State = 'ACTIVE'
GROUP BY status
ORDER BY property_count DESC;
```

### 3. Tìm khách sạn đang trong quá trình EOD

```sql
SELECT 
    PropertyId,
    PropertyName,
    BizDate,
    status,
    ModifiedAt
FROM vp_prod_ops_end_of_day.BizDate
WHERE status = 'EOD'
ORDER BY ModifiedAt DESC;
```

### 4. Thống kê số khách sạn theo múi giờ

```sql
SELECT 
    timeZone,
    count() as property_count,
    countIf(IsAutoRoll = 1) as auto_roll_count
FROM vp_prod_ops_end_of_day.BizDate
WHERE State = 'ACTIVE'
GROUP BY timeZone
ORDER BY property_count DESC;
```

### 5. Top 10 khách sạn có biz date gần nhất

```sql
SELECT 
    PropertyName,
    BizDate,
    status,
    IsAutoRoll,
    ModifiedAt
FROM vp_prod_ops_end_of_day.BizDate
WHERE State = 'ACTIVE'
ORDER BY BizDate DESC, ModifiedAt DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 15:15:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_ops_end_of_day.BizDate*
