# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.route

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `route` |
| **Mục đích** | Lưu trữ các tuyến đường vận chuyển với cấu hình giá và khoảng cách |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 18  
**Tổng số bản ghi:** 1,103

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh route | ❌ |
| 2 | `code` | Nullable(String) | ❌ | Mã route | ❌ |
| 3 | `name` | String | ❌ | Tên route | ❌ |

### Nhóm 2: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 5 | `price` | Nullable(Float32) | ❌ | Giá mặc định | ❌ |
| 6 | `distance` | Nullable(Float64) | ❌ | Khoảng cách | ❌ |
| 7 | `unitDistance` | Nullable(String) | ✅ | Đơn vị khoảng cách (km) | ❌ |
| 8 | `order` | Nullable(Int8) | ✅ | Thứ tự hiển thị | ❌ |
| 9 | `isRouteTrip` | Nullable(Int8) | ❌ | Flag route trip (0: No, 1: Yes) | ❌ |
| 10 | `transactionCode` | Nullable(Int32) | ✅ | Mã giao dịch liên kết | ❌ |

### Nhóm 3: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `status` | Nullable(Int32) | ❌ | Status code (0: Inactive, 1: Active) | ❌ |

### Nhóm 4: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `propertyId` | String | ❌ | FK - Property ID | ❌ |
| 13 | `organizationId` | String | ❌ | FK - Organization ID | ❌ |

### Nhóm 5: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 15 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |
| 16 | `createdBy` | Nullable(String) | ✅ | User tạo | ❌ |
| 17 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 18 | `isDeleted` | Nullable(Int32) | ❌ | Soft delete flag (0: Active) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 1,103 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| name | 3 | 0.27% | ✅ Tốt |
| price | 0 | 0.00% | ✅ Tốt |
| distance | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| description | 1,017 | 91.57% | ⚠️ 92% không có mô tả |
| unitDistance | 1,008 | 91.39% | ⚠️ 91% không có unit |
| order | 1,045 | 94.74% | ⚠️ 95% không có thứ tự |

**Nhận xét:**
- Các trường chính (id, code, name, price, distance) 100% đầy đủ
- description 92% NULL - ít routes có mô tả chi tiết
- unitDistance 91% NULL - có thể mặc định là "km"

### Status distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 1 | 625 | 56.66% |
| 0 | 478 | 43.34% |

**Nhận xét:**
- 56.7% routes đang active
- 43.3% inactive

### isRouteTrip distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,083 | 98.19% |
| 1 | 20 | 1.81% |

**Nhận xét:**
- 98.2% không phải route trip
- Chỉ 1.8% là route trip

### Price distribution (top values)

| Price | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,096 | 99.37% |
| 500,000 | 1 | 0.09% |
| 600,000 | 1 | 0.09% |
| 1,000,000 | 1 | 0.09% |

**Nhận xét:**
- 99.4% routes có price = 0
- Chỉ 4 routes có giá > 0

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 764 | 69.27% |
| 206e6567-5056-452e-b791-b0da17a28441 | 268 | 24.30% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 69 | 6.26% |

**Nhận xét:**
- 3 organizations chiếm 99.8% routes
- Organization chính (0x01) chiếm 69%

### isDeleted distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,004 | 91.02% |
| 1 | 99 | 8.98% |

**Nhận xét:**
- 91% routes đang active
- 9% đã soft delete

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách routes active

```sql
SELECT id, code, name, price, distance, unitDistance
FROM vp_prod_aux_transportation.route
WHERE propertyId = {property_id}
  AND isDeleted = 0
  AND status = 1
ORDER BY name ASC;
```

### 2. Đếm routes theo organization

```sql
SELECT organizationId, count() as route_count, sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_transportation.route
GROUP BY organizationId
ORDER BY route_count DESC;
```

### 3. Routes có giá > 0

```sql
SELECT id, code, name, price, distance
FROM vp_prod_aux_transportation.route
WHERE price > 0
  AND isDeleted = 0;
```

### 4. Routes theo property

```sql
SELECT propertyId, count() as route_count, avg(distance) as avg_distance
FROM vp_prod_aux_transportation.route
WHERE isDeleted = 0
GROUP BY propertyId
ORDER BY route_count DESC
LIMIT 20;
```

### 5. Top routes theo số tasks sử dụng

```sql
SELECT r.id, r.code, r.name, count(t.id) as task_count
FROM vp_prod_aux_transportation.route r
LEFT JOIN vp_prod_aux_transportation.task t ON r.id = t.routeId
WHERE r.isDeleted = 0
GROUP BY r.id, r.code, r.name
ORDER BY task_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:37:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_transportation.route*
