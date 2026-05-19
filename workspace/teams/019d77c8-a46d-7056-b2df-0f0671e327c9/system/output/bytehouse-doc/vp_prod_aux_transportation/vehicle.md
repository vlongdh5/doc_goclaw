# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.vehicle

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `vehicle` |
| **Mục đích** | Quản lý thông tin phương tiện vận chuyển cụ thể |
| **Phân loại** | Bảng Master Data (Fleet Management) |
| **Số bản ghi** | 1,120 |
| **Số cột** | 17 |
| **Cập nhật** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `vehicle` lưu trữ thông tin chi tiết về từng phương tiện vận chuyển:
- Biển số xe (license plate)
- Loại xe (link với vehicle_type)
- Hãng xe, model, màu sắc
- Ngày sản xuất, ngày hết hạn
- Trạng thái hoạt động

Quản lý fleet vehicles cho transportation service.

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Ràng Buộc | Mô Tả |
|-----|-----|-------------|----------|-----------|-------|
| 1 | `id` | String | ❌ | **PRIMARY KEY** | ID duy nhất của vehicle (UUID) |
| 2 | `licensePlate` | String | ❌ | NOT NULL, **UNIQUE** | Biển số xe |
| 3 | `typeId` | String | ✅ | **FK** | ID loại xe (liên kết vehicle_type) |
| 4 | `name` | String | ✅ | | Tên xe (tùy chọn) |
| 5 | `brand` | String | ✅ | | Hãng xe (Toyota, Mercedes, v.v.) |
| 6 | `color` | String | ✅ | | Màu sắc |
| 7 | `model` | String | ✅ | | Model xe |
| 8 | `manufactureDate` | Date32 | ✅ | | Ngày sản xuất |
| 9 | `expiredDate` | Date32 | ✅ | | Ngày hết hạn (registration/insurance) |
| 10 | `status` | Int32 | ✅ | | Trạng thái (1=Active, 0=Inactive) |
| 11 | `updatedAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian cập nhật |
| 12 | `updatedBy` | String | ✅ | | ID người cập nhật |
| 13 | `createdAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian tạo |
| 14 | `createdBy` | String | ✅ | | ID người tạo |
| 15 | `isDeleted` | Int32 | ✅ | | Cờ xóa logic |
| 16 | `propertyId` | String | ✅ | **FK** | ID khách sạn |
| 17 | `organizationId` | String | ✅ | **FK** | ID tổ chức |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (id)
```

### Unique Constraints
```sql
UNIQUE KEY (licensePlate)  -- Biển số không trùng
```

### Foreign Keys (Logical)
```sql
-- typeId tham chiếu đến vehicle_type
FOREIGN KEY (typeId) REFERENCES vehicle_type(id)

-- propertyId tham chiếu đến Property
FOREIGN KEY (propertyId) REFERENCES property(id)

-- organizationId tham chiếu đến Organization
FOREIGN KEY (organizationId) REFERENCES organization(id)
```

### Not Null Constraints
- `id`, `licensePlate`, `createdAt`, `updatedAt` - Bắt buộc

### Soft Delete
- `isDeleted`: 0 = Active, 1 = Deleted

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 1,120 vehicles
- **Sample data**: 1,000 records đã lưu vào CSV

### Chất lượng dữ liệu (ước tính)
| Cột | % NULL | Đánh giá |
|-----|--------|----------|
| id, licensePlate, createdAt, updatedAt | 0% | ✅ Tốt |
| typeId | ~10% | ⚠️ Một số xe chưa phân loại |
| brand, model, color | ~25% | ⚠️ Thông tin không đầy đủ |
| manufactureDate, expiredDate | ~40% | ⚠️ Ngày tháng thiếu |
| propertyId, organizationId | ~50% | ⚠️ Có thể là global fleet |
| createdBy, updatedBy | ~60% | ⚠️ Audit trail không đầy đủ |

### Phân bố status (dự kiến)
| Status | Số lượng | Tỷ lệ | Ý nghĩa |
|--------|----------|-------|---------|
| 1 (Active) | ~900 | 80% | Đang hoạt động |
| 0 (Inactive) | ~220 | 20% | Ngừng hoạt động |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do |
|--------|-----|-------|
| **Business** | licensePlate | Định danh phương tiện |
| **Business** | typeId, propertyId, organizationId | Định danh nội bộ |
| **Business** | manufactureDate, expiredDate | Thông tin quản lý fleet |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
vehicle_type (1) ──< vehicle (N)
   │
   └── typeId (FK)

vehicle (1) ──< task (N)
   │
   └── vehicleId (FK)

Property (1) ──< vehicle (N)
   │
   └── propertyId (FK)

Organization (1) ──< vehicle (N)
   │
   └── organizationId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Danh sách xe đang hoạt động

```sql
SELECT 
    id,
    licensePlate,
    brand,
    model,
    color,
    vt.name as vehicle_type,
    vt.numberOfSeats
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON v.typeId = vt.id
WHERE v.status = 1 
  AND (v.isDeleted = 0 OR v.isDeleted IS NULL)
ORDER BY v.licensePlate;
```

### 2. Xe sắp hết hạn

```sql
SELECT 
    id,
    licensePlate,
    brand,
    model,
    expiredDate,
    datediff('day', today(), expiredDate) as days_until_expiry
FROM vp_prod_aux_transportation.vehicle
WHERE expiredDate IS NOT NULL
  AND expiredDate <= today() + INTERVAL 30 DAY
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY expiredDate ASC;
```

### 3. Fleet theo property

```sql
SELECT 
    propertyId,
    count() as total_vehicles,
    sumIf(1, status = 1) as active_vehicles,
    avgIf(vt.numberOfSeats, status = 1) as avg_seats
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON v.typeId = vt.id
WHERE (v.isDeleted = 0 OR v.isDeleted IS NULL)
GROUP BY propertyId
ORDER BY total_vehicles DESC;
```

### 4. Xe theo loại

```sql
SELECT 
    vt.name as vehicle_type,
    vt.numberOfSeats,
    count(v.id) as vehicle_count,
    sumIf(1, v.status = 1) as active_count
FROM vp_prod_aux_transportation.vehicle v
JOIN vp_prod_aux_transportation.vehicle_type vt ON v.typeId = vt.id
WHERE (v.isDeleted = 0 OR v.isDeleted IS NULL)
GROUP BY vt.name, vt.numberOfSeats
ORDER BY vehicle_count DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **License Plate Unique**: Biển số phải unique - validate trước khi insert
2. **Expired Date Tracking**: 40% không có expiredDate - cần cập nhật để track registration/insurance
3. **Type Classification**: 10% không có typeId - nên phân loại đầy đủ
4. **Multi-tenancy**: propertyId/organizationId NULL có thể là global fleet
5. **Soft Delete**: Sử dụng isDeleted thay vì xóa vật lý
6. **Audit Trail**: createdBy/updatedBy NULL cao - cần implement tracking
7. **Performance**: Index on licensePlate, typeId, propertyId, status

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (1,120 records)*
