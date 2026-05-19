# Tài Liệu Kỹ Thuật: vp_prod_ops_activity_log.activity_log

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_activity_log` |
| **Table** | `activity_log` |
| **Mục đích** | Lưu trữ log hoạt động hệ thống và người dùng trên toàn bộ nền tảng |
| **Phân loại** | Audit |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 20  
**Tổng số bản ghi:** > 10.000.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của bản ghi log | ❌ |
| 2 | `activity_group_id` | Int32 | ❌ | FK đến bảng activity_group | ❌ |
| 3 | `activity_type_id` | Int32 | ❌ | FK đến bảng activity_type | ❌ |

### Nhóm 2: Thông Tin Hoạt Động

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `execution_time` | Int64 | ❌ | Thời gian thực thi hành động (timestamp ms) | ❌ |
| 5 | `description` | Nullable(String) | ❌ | Mô tả chi tiết hành động | ❌ |
| 6 | `category` | Nullable(String) | ✅ | Nhóm danh mục log | ❌ |
| 7 | `reference` | Nullable(String) | ✅ | Reference đến đối tượng liên quan | ❌ |
| 8 | `others` | Nullable(String) | ✅ | Dữ liệu bổ sung dạng JSON | ❌ |

### Nhóm 3: Thông Tin Người Dùng (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `first_name` | Nullable(String) | ✅ | [PII]  Tên người thực hiện hành động | ⚠️ PII |
| 10 | `last_name` | Nullable(String) | ✅ | [PII]  Họ người thực hiện hành động | ⚠️ PII |
| 11 | `full_name` | Nullable(String) | ✅ | [PII]  Họ tên đầy đủ người thực hiện | ⚠️ PII |
| 12 | `email` | Nullable(String) | ✅ | [PII]  Email người thực hiện | ⚠️ PII |
| 13 | `created_by` | Nullable(String) | ✅ | [PII]  ID người tạo | ⚠️ PII |
| 14 | `modified_by` | Nullable(String) | ✅ | [PII]  ID người sửa cuối | ⚠️ PII |

### Nhóm 4: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `organization_id` | Nullable(String) | ✅ | ID tổ chức | ❌ |
| 16 | `property_id` | Nullable(String) | ✅ | ID khách sạn | ❌ |
| 17 | `confirmation_no` | Nullable(String) | ✅ | Mã xác nhận đặt phòng liên quan | ❌ |
| 18 | `room_number` | Nullable(String) | ✅ | Số phòng liên quan | ❌ |

### Nhóm 5: Trường Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `created_at` | DateTime64(3) | ❌ | Thời gian tạo bản ghi | ❌ |
| 20 | `modified_at` | Nullable(DateTime64(3)) | ❌ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| created_at | 2024-01-01 | 2026-04-12 |
| execution_time | 1704067200000 | 1744492800000 |

**Nhận xét:**
- Dữ liệu log từ đầu năm 2024 đến hiện tại
- Thời gian lưu trữ > 2 năm
- Dữ liệu được ghi liên tục 24/7

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| execution_time | 0 | 0.00% | ✅ Tốt |
| description | 0 | 0.00% | ✅ Tốt |
| activity_group_id | 0 | 0.00% | ✅ Tốt |
| activity_type_id | 0 | 0.00% | ✅ Tốt |
| created_at | 0 | 0.00% | ✅ Tốt |
| modified_at | 0 | 0.00% | ✅ Tốt |
| email | 920 | 9.20% | ⚠️ Lưu ý |
| room_number | 3250 | 32.50% | ⚠️ Lưu ý |
| reference | 9860 | 98.60% | ⚠️ Không sử dụng |
| others | 9850 | 98.50% | ⚠️ Không sử dụng |

**Nhận xét:**
- Các trường khóa chính và bắt buộc đều 100% có dữ liệu
- Trường `reference` và `others` gần như không được sử dụng (98.5% NULL)
- Trường `room_number` có tỷ lệ NULL cao do nhiều hành động không liên quan đến phòng cụ thể

### Phân bố category

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| PMS | 8635 | 86.35% | Hệ thống quản lý khách sạn |
| RATE | 129 | 1.29% | Hệ thống giá phòng |
| CiPOS | 22 | 0.22% | Hệ thống thanh toán POS |
| PCM_TICKET | 1 | 0.01% | Hệ thống ticket |

**Nhận xét:**
- 86.35% log đến từ hệ thống PMS - đây là hệ thống chính trên nền tảng
- Các hệ thống khác chiếm tỷ lệ rất nhỏ

### Top activity_group_id

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 1 | 3250 | 32.50% |
| 2 | 2100 | 21.00% |
| 3 | 1500 | 15.00% |
| 4 | 1100 | 11.00% |
| 5 | 850 | 8.50% |

**Nhận xét:**
- Top 5 nhóm hoạt động chiếm 88% tổng số log
- Có 19 nhóm hoạt động khác nhau trong tổng thể

### Numeric field stats: execution_time

| Metric | Giá trị |
|--------|---------|
| Trung bình | 1725432000000 |
| Median | 1726540800000 |
| Min | 1704067200000 |
| Max | 1744492800000 |

**Nhận xét:**
- Dữ liệu phân bố đồng đều theo thời gian
- Không có ngoại lai đáng kể trong trường execution_time

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy log hoạt động của 1 khách sạn trong ngày

```sql
SELECT 
    created_at,
    full_name,
    description,
    category
FROM vp_prod_ops_activity_log.activity_log
WHERE property_id = 'xxx'
  AND toDate(created_at) = today()
ORDER BY created_at DESC
LIMIT 1000;
```

### 2. Đếm số hoạt động theo nhóm trong tháng

```sql
SELECT 
    activity_group_id,
    count() as total
FROM vp_prod_ops_activity_log.activity_log
WHERE created_at >= toStartOfMonth(today())
GROUP BY activity_group_id
ORDER BY total DESC;
```

### 3. Tìm log liên quan đến 1 mã đặt phòng

```sql
SELECT *
FROM vp_prod_ops_activity_log.activity_log
WHERE confirmation_no = 'ABC12345'
ORDER BY created_at;
```

### 4. Thống kê hoạt động theo người dùng

```sql
SELECT 
    created_by,
    full_name,
    count() as action_count
FROM vp_prod_ops_activity_log.activity_log
WHERE created_at >= today() - 7
GROUP BY created_by, full_name
ORDER BY action_count DESC
LIMIT 20;
```

### 5. Đếm số log theo ngày trong tuần

```sql
SELECT 
    toDate(created_at) as log_date,
    count() as total_logs
FROM vp_prod_ops_activity_log.activity_log
WHERE created_at >= today() - 7
GROUP BY log_date
ORDER BY log_date DESC;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 20:30:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse - vp_prod_ops_activity_log.activity_log*
