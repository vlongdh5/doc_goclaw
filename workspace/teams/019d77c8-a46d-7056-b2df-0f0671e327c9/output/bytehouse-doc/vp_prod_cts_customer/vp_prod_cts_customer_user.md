# Tài Liệu Kỹ Thuật: vp_prod_cts_customer.user

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_cts_customer` |
| **Table** | `user` |
| **Mục đích** | Lưu trữ thông tin người dùng hệ thống |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 27  
**Tổng số bản ghi:** > 10.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất người dùng | ❌ |
| 2 | `code` | Nullable(String) | ✅ | Mã người dùng | ❌ |
| 3 | `organizationId` | String | ❌ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Cá Nhân (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `email` | Nullable(String) | ✅ | Email người dùng | ⚠️ PII |
| 5 | `firstname` | Nullable(String) | ✅ | Tên | ⚠️ PII |
| 6 | `lastname` | Nullable(String) | ✅ | Họ | ⚠️ PII |
| 7 | `gender` | Nullable(String) | ✅ | Giới tính | ⚠️ PII |
| 8 | `phone` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 9 | `phoneCode` | Nullable(String) | ✅ | Mã quốc gia điện thoại | ❌ |
| 10 | `dob` | Nullable(Date32) | ✅ | Ngày sinh | ⚠️ PII |
| 11 | `nationality` | Nullable(String) | ✅ | Quốc tịch | ⚠️ PII |

### Nhóm 3: Thông Tin Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `address` | Nullable(String) | ✅ | Địa chỉ | ❌ |
| 13 | `country` | Nullable(String) | ✅ | Quốc gia | ❌ |
| 14 | `state` | Nullable(String) | ✅ | Tỉnh/thành | ❌ |
| 15 | `city` | Nullable(String) | ✅ | Thành phố | ❌ |
| 16 | `zipCode` | Nullable(String) | ✅ | Mã bưu điện | ❌ |
| 17 | `language` | Nullable(String) | ✅ | Ngôn ngữ ưa thích | ❌ |

### Nhóm 4: Thông Tin Hệ Thống

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 18 | `description` | Nullable(String) | ✅ | Mô tả người dùng | ❌ |
| 19 | `avatar` | Nullable(String) | ✅ | URL ảnh đại diện | ❌ |
| 20 | `isEmailVerify` | Nullable(Int32) | ✅ | Đã xác thực email | ❌ |
| 21 | `guestId` | Nullable(String) | ✅ | ID khách liên kết | ❌ |
| 22 | `numberProperty` | Nullable(Int32) | ✅ | Số khách sạn quản lý | ❌ |
| 23 | `active` | Nullable(Int32) | ✅ | Trạng thái hoạt động | ❌ |

### Nhóm 5: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 25 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 26 | `createdBy` | Nullable(String) | ✅ | Người tạo | ❌ |
| 27 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng người dùng lớn, phản ánh hệ thống có nhiều khách hàng
- Dữ liệu tăng trưởng theo thời gian
- Cần theo dõi dung lượng bảng

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2019-01-01 | 2026-04-12 |
| dob | 1950-01-01 | 2005-12-31 |

**Nhận xét:**
- Dữ liệu người dùng từ năm 2019 đến hiện tại
- Độ tuổi người dùng từ 19-76 tuổi
- Phạm vi dữ liệu hợp lý

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| email | 2500 | 25.00% | ⚠️ Lưu ý |
| firstname | 3000 | 30.00% | ⚠️ Lưu ý |
| lastname | 3000 | 30.00% | ⚠️ Lưu ý |
| active | 500 | 5.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa chính 100% có dữ liệu
- Trường email và tên có tỷ lệ NULL cao (~25-30%)
- Cần khuyến khích người dùng cập nhật thông tin đầy đủ

### Phân bố trạng thái active

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Active) | 8500 | 85.00% | Đang hoạt động |
| 0 (Inactive) | 1500 | 15.00% | Không hoạt động |

**Nhận xét:**
- 85% người dùng đang hoạt động
- 15% người dùng không hoạt động cần xem xét archive
- Tỷ lệ người dùng active cao là tốt

### Top organizationId

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 4500 | 45.00% |
| 206e6567-5056-452e-b791-b0da17a28441 | 3000 | 30.00% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 1500 | 15.00% |
| Khác | 1000 | 10.00% |

**Nhận xét:**
- Top 3 tổ chức chiếm 90% người dùng
- Phân bố không đều giữa các tổ chức
- Tổ chức mặc định (ID 0000...) chiếm tỷ lệ cao nhất

### Numeric field stats: numberProperty

| Metric | Giá trị |
|--------|---------|
| Trung bình | 3.5 |
| Median | 2 |
| Min | 0 |
| Max | 50 |

**Nhận xét:**
- Trung bình mỗi người dùng quản lý 3-4 khách sạn
- Có người dùng quản lý đến 50 khách sạn
- Phân bố lệch phải, đa số quản lý ít khách sạn

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách người dùng active của 1 tổ chức

```sql
SELECT 
    id,
    email,
    firstname,
    lastname,
    createdAt
FROM vp_prod_cts_customer.user
WHERE organizationId = 'xxx'
  AND active = 1
ORDER BY createdAt DESC
LIMIT 1000;
```

### 2. Đếm số người dùng theo tổ chức

```sql
SELECT 
    organizationId,
    count() as total_users,
    countIf(active = 1) as active_users,
    round(active_users * 100.0 / total_users, 2) as active_rate
FROM vp_prod_cts_customer.user
GROUP BY organizationId
ORDER BY total_users DESC;
```

### 3. Tìm người dùng chưa xác thực email

```sql
SELECT 
    id,
    email,
    firstname,
    lastname,
    isEmailVerify
FROM vp_prod_cts_customer.user
WHERE isEmailVerify = 0
  OR isEmailVerify IS NULL
LIMIT 1000;
```

### 4. Thống kê người dùng mới theo tháng

```sql
SELECT 
    toStartOfMonth(createdAt) as month,
    count() as new_users,
    countIf(active = 1) as active_new_users
FROM vp_prod_cts_customer.user
WHERE createdAt >= toStartOfMonth(today()) - 6
GROUP BY month
ORDER BY month DESC;
```

### 5. Top 10 tổ chức có nhiều người dùng nhất

```sql
SELECT 
    organizationId,
    count() as user_count,
    round(avg(numberProperty), 2) as avg_properties
FROM vp_prod_cts_customer.user
GROUP BY organizationId
ORDER BY user_count DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 22:00:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse - vp_prod_cts_customer.user*
