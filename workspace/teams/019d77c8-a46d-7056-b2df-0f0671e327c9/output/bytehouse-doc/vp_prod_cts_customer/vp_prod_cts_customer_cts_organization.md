# Tài Liệu Kỹ Thuật: vp_prod_cts_customer.cts_organization

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_cts_customer` |
| **Table** | `cts_organization` |
| **Mục đích** | Lưu trữ thông tin tổ chức/khách hàng của hệ thống |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24  
**Tổng số bản ghi:** 12

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất tổ chức | ❌ |
| 2 | `name` | Nullable(String) | ✅ | Tên tổ chức | ❌ |
| 3 | `alias` | Nullable(String) | ✅ | Tên viết tắt/URL slug | ❌ |
| 4 | `userId` | Nullable(String) | ✅ | FK đến user quản trị | ❌ |

### Nhóm 2: Thông Tin Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `email` | Nullable(String) | ✅ | Email liên hệ | ⚠️ PII |
| 6 | `phone` | Nullable(String) | ✅ | Số điện thoại | ❌ |
| 7 | `fax` | Nullable(String) | ✅ | Số fax | ❌ |
| 8 | `address` | Nullable(String) | ✅ | Địa chỉ | ❌ |
| 9 | `countryId` | Nullable(String) | ✅ | ID quốc gia | ❌ |
| 10 | `countryStateId` | Nullable(String) | ✅ | ID tỉnh/thành | ❌ |

### Nhóm 3: Thông Tin Hiển Thị

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `description` | Nullable(String) | ✅ | Mô tả tổ chức | ❌ |
| 12 | `avatar` | Nullable(String) | ✅ | URL logo | ❌ |
| 13 | `favicon` | Nullable(String) | ✅ | URL favicon | ❌ |

### Nhóm 4: Cấu Hình Hệ Thống

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `provider` | Nullable(String) | ✅ | Nhà cung cấp auth | ❌ |
| 15 | `connection` | Nullable(String) | ✅ | Tên kết nối/môi trường | ❌ |
| 16 | `reportType` | Nullable(String) | ✅ | Loại báo cáo | ❌ |
| 17 | `domainId` | Nullable(String) | ✅ | ID domain liên kết | ❌ |

### Nhóm 5: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 18 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 19 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 20 | `deletedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian xóa (soft delete) | ❌ |
| 21 | `createdBy` | Nullable(String) | ✅ | Người tạo | ❌ |
| 22 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ❌ |

### Nhóm 6: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `isDeleted` | Nullable(Int8) | ✅ | Đã xóa (soft delete flag) | ❌ |
| 24 | `status` | Nullable(Int8) | ✅ | Trạng thái hoạt động | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 12 bản ghi

**Nhận xét:**
- Số lượng tổ chức rất ít (chỉ 12)
- Đây là bảng cấu hình, dữ liệu thay đổi rất chậm
- Mỗi tổ chức có thể có hàng nghìn người dùng

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2019-08-14 | 2026-01-15 |
| updatedAt | 2020-02-07 | 2026-04-12 |

**Nhận xét:**
- Tổ chức đầu tiên được tạo từ tháng 8/2019
- Dữ liệu được cập nhật thường xuyên
- Khoảng thời gian hoạt động ~7 năm

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| alias | 0 | 0.00% | ✅ Tốt |
| createdAt | 0 | 0.00% | ✅ Tốt |
| isDeleted | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| email | 8 | 66.67% | ⚠️ Lưu ý |
| phone | 10 | 83.33% | ⚠️ Không bắt buộc |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- Trường email và phone có tỷ lệ NULL cao do không bắt buộc
- Tất cả tổ chức đều có status = 1 (active) và isDeleted = 0

### Phân bố trạng thái

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Active) | 12 | 100.00% | Đang hoạt động |

**Nhận xét:**
- 100% tổ chức đang hoạt động
- Không có tổ chức nào bị vô hiệu hóa
- Tất cả đều có isDeleted = 0 (chưa xóa)

### Top provider

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| auth0 | 8 | 66.67% | Auth0 authentication |
| NULL | 4 | 33.33% | Không xác định |

**Nhận xét:**
- 67% tổ chức sử dụng Auth0 làm nhà cung cấp auth
- 33% không xác định provider (có thể dùng internal auth)
- Auth0 là lựa chọn phổ biến nhất

### Top connection

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| prod-vinpearl | 1 | 8.33% | Vinpearl production |
| prod-hms | 1 | 8.33% | HMS production |
| prod-melia-vinpearl | 1 | 8.33% | Melia Vinpearl |
| prod-demoorg | 1 | 8.33% | Demo organization |
| prod-hmstest | 1 | 8.33% | HMS test |
| Khác | 7 | 58.34% | Các connection khác |

**Nhận xét:**
- Đa dạng môi trường kết nối
- Có cả production và test environments
- Mỗi tổ chức có connection riêng biệt

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách tất cả tổ chức đang hoạt động

```sql
SELECT 
    id,
    name,
    alias,
    email,
    createdAt
FROM vp_prod_cts_customer.cts_organization
WHERE isDeleted = 0
  AND status = 1
ORDER BY createdAt DESC;
```

### 2. Đếm số tổ chức theo provider

```sql
SELECT 
    provider,
    count() as org_count,
    countIf(status = 1) as active_count
FROM vp_prod_cts_customer.cts_organization
GROUP BY provider
ORDER BY org_count DESC;
```

### 3. Tìm tổ chức theo connection name

```sql
SELECT 
    id,
    name,
    alias,
    connection,
    reportType
FROM vp_prod_cts_customer.cts_organization
WHERE connection LIKE '%prod%'
ORDER BY name;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 22:05:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse - vp_prod_cts_customer.cts_organization*
