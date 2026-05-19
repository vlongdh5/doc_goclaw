# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.vehicle

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `vehicle` |
| **Mục đích** | Lưu trữ thông tin phương tiện vận chuyển (xe, tàu) trong hệ thống |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 17  
**Tổng số bản ghi:** 1,120

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh vehicle | ❌ |
| 2 | `licensePlate` | String | ❌ | Biển số xe | ❌ |

### Nhóm 2: Thông Tin Phương Tiện

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `name` | Nullable(String) | ❌ | Tên vehicle | ❌ |
| 4 | `typeId` | Nullable(String) | ✅ | FK - Vehicle Type ID | ❌ |
| 5 | `brand` | Nullable(String) | ✅ | Hãng xe | ❌ |
| 6 | `color` | Nullable(String) | ✅ | Màu sắc | ❌ |
| 7 | `model` | Nullable(String) | ✅ | Model | ❌ |
| 8 | `manufactureDate` | Nullable(Date32) | ✅ | Ngày sản xuất | ❌ |
| 9 | `expiredDate` | Nullable(Date32) | ✅ | Ngày hết hạn | ❌ |

### Nhóm 3: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `status` | Nullable(Int32) | ❌ | Status code (0: Inactive) | ❌ |

### Nhóm 4: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `propertyId` | Nullable(String) | ❌ | FK - Property ID | ❌ |
| 12 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 5: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 14 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |
| 15 | `createdBy` | Nullable(String) | ✅ | User tạo | ❌ |
| 16 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 17 | `isDeleted` | Nullable(Int32) | ❌ | Soft delete flag (0: Active) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 1,120 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| licensePlate | 1 | 0.09% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| typeId | 114 | 10.18% | ⚠️ 10% không có type |
| brand | 910 | 81.25% | ⚠️ 81% không có brand |
| color | 1,058 | 94.46% | ⚠️ 94% không có color |
| model | 1,049 | 93.66% | ⚠️ 94% không có model |
| manufactureDate | 1,056 | 94.29% | ⚠️ 94% không có ngày SX |
| expiredDate | 1,056 | 94.29% | ⚠️ 94% không có hạn |

**Nhận xét:**
- Các trường chính (id, licensePlate, name) 100% đầy đủ
- brand, color, model >93% NULL - thông tin chi tiết không đầy đủ
- manufactureDate, expiredDate >94% NULL - không quản lý hạn sử dụng

### Status distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,120 | 100% |

**Nhận xét:**
- 100% vehicles có status = 0 (Inactive)
- Có thể do data sample hoặc không active

### isDeleted distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,078 | 96.25% |
| 1 | 42 | 3.75% |

**Nhận xét:**
- 96.3% vehicles đang active (isDeleted=0)
- 3.8% đã soft delete

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 916 | 81.79% |
| 206e6567-5056-452e-b791-b0da17a28441 | 146 | 13.04% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 55 | 4.91% |

**Nhận xét:**
- 3 organizations chiếm 99.7% vehicles
- Organization chính (0x01) chiếm 82%

### licensePlate stats

| Metric | Giá trị |
|--------|---------|
| Unique values | 117 |
| Total records | 1,120 |

**Nhận xét:**
- 117 biển số khác nhau cho 1,120 records
- Ratio: ~9.6 records/plate (có thể do duplicate hoặc history)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách vehicles active

```sql
SELECT id, licensePlate, name, typeId, status
FROM vp_prod_aux_transportation.vehicle
WHERE propertyId = {property_id}
  AND isDeleted = 0
ORDER BY name ASC;
```

### 2. Đếm vehicles theo organization

```sql
SELECT organizationId, count() as vehicle_count, sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_transportation.vehicle
GROUP BY organizationId
ORDER BY vehicle_count DESC;
```

### 3. Vehicles không có type

```sql
SELECT id, licensePlate, name
FROM vp_prod_aux_transportation.vehicle
WHERE typeId IS NULL
  AND isDeleted = 0;
```

### 4. Vehicles theo property

```sql
SELECT propertyId, count() as vehicle_count
FROM vp_prod_aux_transportation.vehicle
WHERE isDeleted = 0
GROUP BY propertyId
ORDER BY vehicle_count DESC
LIMIT 20;
```

### 5. Top vehicles theo số tasks sử dụng

```sql
SELECT v.id, v.licensePlate, v.name, count(t.id) as task_count
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_aux_transportation.task t ON v.id = t.vehicleId
WHERE v.isDeleted = 0
GROUP BY v.id, v.licensePlate, v.name
ORDER BY task_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:36:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_transportation.vehicle*
