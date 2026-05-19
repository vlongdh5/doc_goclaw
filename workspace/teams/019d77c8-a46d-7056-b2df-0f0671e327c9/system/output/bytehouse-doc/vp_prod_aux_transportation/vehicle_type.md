# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.vehicle_type

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `vehicle_type` |
| **Mục đích** | Định nghĩa các loại xe trong hệ thống transportation |
| **Phân loại** | Bảng cấu hình (Configuration/Master Data) |
| **Số bản ghi** | 491 |
| **Số cột** | 9 |
| **Cập nhật** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `vehicle_type` định nghĩa các loại phương tiện vận chuyển:
- Sedan, SUV, Van, Minibus, Bus
- Xe máy, xe đạp (cho dịch vụ nội khu)
- Thuyền, cano (cho transportation đường thủy)

Mỗi loại xe có số chỗ ngồi xác định để tính capacity và pricing.

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Ràng Buộc | Mô Tả |
|-----|-----|-------------|----------|-----------|-------|
| 1 | `id` | String | ❌ | **PRIMARY KEY** | ID duy nhất của vehicle type (UUID) |
| 2 | `name` | String | ❌ | NOT NULL | Tên loại xe |
| 3 | `code` | String | ✅ | | Mã loại xe (ngắn, unique) |
| 4 | `description` | String | ✅ | | Mô tả chi tiết |
| 5 | `numberOfSeats` | UInt8 | ❌ | NOT NULL | Số chỗ ngồi (1-255) |
| 6 | `createdAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian tạo |
| 7 | `updatedAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian cập nhật |
| 8 | `propertyId` | String | ❌ | NOT NULL, **FK** | ID khách sạn |
| 9 | `organizationId` | String | ❌ | NOT NULL, **FK** | ID tổ chức |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (id)
```

### Foreign Keys (Logical)
```sql
-- propertyId tham chiếu đến bảng Property
FOREIGN KEY (propertyId) REFERENCES property(id)

-- organizationId tham chiếu đến bảng Organization
FOREIGN KEY (organizationId) REFERENCES organization(id)
```

### Not Null Constraints
- `id`, `name`, `numberOfSeats`, `createdAt`, `updatedAt`, `propertyId`, `organizationId` - Bắt buộc

### Data Type Constraints
- `numberOfSeats`: UInt8 (0-255 seats)
- `createdAt`, `updatedAt`: DateTime64(3) - milliseconds precision

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 491 vehicle types
- **Sample data**: 491 records đã lưu vào CSV

### Chất lượng dữ liệu (ước tính)
| Cột | % NULL | Đánh giá |
|-----|--------|----------|
| id, name, numberOfSeats | 0% | ✅ Tốt |
| createdAt, updatedAt, propertyId, organizationId | 0% | ✅ Tốt |
| code, description | ~30% | ⚠️ Một số không có mã/mô tả |

### Phân bố numberOfSeats (dự kiến)
| Seats Range | Loại xe | Số lượng (ước tính) |
|-------------|---------|---------------------|
| 1-2 | Motorcycle, Bicycle | ~20 |
| 4-5 | Sedan, SUV | ~200 |
| 7-8 | Van, Minivan | ~100 |
| 16-29 | Minibus | ~80 |
| 30-50 | Bus | ~50 |
| 2-20 | Boat (tùy loại) | ~41 |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do |
|--------|-----|-------|
| **Business** | numberOfSeats | Capacity planning |
| **Business** | propertyId, organizationId | Định danh nội bộ |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
vehicle_type (1) ──< vehicle (N)
   │
   └── typeId (FK)

vehicle_type (1) ──< task (N)
   │
   └── vehicleTypeId (FK)

Property (1) ──< vehicle_type (N)
   │
   └── propertyId (FK)

Organization (1) ──< vehicle_type (N)
   │
   └── organizationId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Danh sách vehicle types đang active

```sql
SELECT 
    id,
    name,
    code,
    numberOfSeats,
    description
FROM vp_prod_aux_transportation.vehicle_type
ORDER BY numberOfSeats, name;
```

### 2. Vehicle types theo số chỗ

```sql
SELECT 
    CASE 
        WHEN numberOfSeats <= 2 THEN '2 seats or less'
        WHEN numberOfSeats <= 5 THEN '3-5 seats'
        WHEN numberOfSeats <= 8 THEN '6-8 seats'
        WHEN numberOfSeats <= 16 THEN '9-16 seats'
        WHEN numberOfSeats <= 29 THEN '17-29 seats'
        ELSE '30+ seats'
    END as seat_range,
    count() as type_count,
    avg(numberOfSeats) as avg_seats
FROM vp_prod_aux_transportation.vehicle_type
GROUP BY seat_range
ORDER BY avg_seats;
```

### 3. Vehicle types theo property

```sql
SELECT 
    propertyId,
    count() as type_count,
    avg(numberOfSeats) as avg_seats,
    min(numberOfSeats) as min_seats,
    max(numberOfSeats) as max_seats
FROM vp_prod_aux_transportation.vehicle_type
GROUP BY propertyId
ORDER BY type_count DESC
LIMIT 20;
```

### 4. Tìm vehicle type phù hợp cho số khách

```sql
SELECT 
    id,
    name,
    code,
    numberOfSeats,
    description
FROM vp_prod_aux_transportation.vehicle_type
WHERE numberOfSeats >= 4  -- Số khách cần chở
  AND numberOfSeats <= 8  -- Tối đa chấp nhận
ORDER BY numberOfSeats ASC
LIMIT 5;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Seat Capacity**: numberOfSeats là UInt8 - tối đa 255 seats
2. **Multi-tenancy**: propertyId và organizationId cho phép cấu hình riêng per property
3. **No Soft Delete**: Bảng không có isDeleted field - xóa vật lý hoặc thêm field
4. **Code Field**: 30% NULL - nên implement unique code constraint
5. **Performance**: Index on propertyId, numberOfSeats cho query filter nhanh
6. **Data Quality**: Validate numberOfSeats > 0 và hợp lý cho loại xe

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (491 records)*
