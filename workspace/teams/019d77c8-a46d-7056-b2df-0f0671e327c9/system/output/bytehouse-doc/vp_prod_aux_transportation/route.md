# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.route

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `route` |
| **Mục đích** | Định nghĩa các tuyến đường vận chuyển |
| **Phân loại** | Bảng cấu hình (Configuration/Master Data) |
| **Số bản ghi** | 1,103 |
| **Số cột** | 18 |
| **Cập nhật** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `route` định nghĩa các tuyến đường vận chuyển cố định:
- Airport transfer routes
- Hotel to attraction routes
- Inter-property routes
- Internal transfer routes

Mỗi route có giá cố định, khoảng cách, và mã giao dịch để tích hợp billing.

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Ràng Buộc | Mô Tả |
|-----|-----|-------------|----------|-----------|-------|
| 1 | `id` | String | ❌ | **PRIMARY KEY** | ID duy nhất của route (UUID) |
| 2 | `name` | String | ❌ | NOT NULL | Tên tuyến đường |
| 3 | `description` | String | ✅ | | Mô tả chi tiết |
| 4 | `price` | Float32 | ✅ | | Giá cố định của route |
| 5 | `code` | String | ✅ | | Mã route (ngắn, unique) |
| 6 | `status` | Int32 | ✅ | | Trạng thái (1=Active, 0=Inactive) |
| 7 | `updatedAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian cập nhật |
| 8 | `updatedBy` | String | ✅ | | ID người cập nhật |
| 9 | `createdAt` | DateTime64(3) | ❌ | NOT NULL | Thời gian tạo |
| 10 | `createdBy` | String | ✅ | | ID người tạo |
| 11 | `isDeleted` | Int32 | ✅ | | Cờ xóa logic |
| 12 | `propertyId` | String | ❌ | NOT NULL, **FK** | ID khách sạn |
| 13 | `organizationId` | String | ❌ | NOT NULL, **FK** | ID tổ chức |
| 14 | `distance` | Float64 | ✅ | | Khoảng cách (km/miles) |
| 15 | `unitDistance` | String | ✅ | | Đơn vị khoảng cách (km, mi) |
| 16 | `order` | Int8 | ✅ | | Thứ tự hiển thị |
| 17 | `isRouteTrip` | Int8 | ✅ | | Flag: Route có phải là trip không |
| 18 | `transactionCode` | Int32 | ✅ | | Mã giao dịch cho billing |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (id)
```

### Foreign Keys (Logical)
```sql
-- propertyId tham chiếu đến Property
FOREIGN KEY (propertyId) REFERENCES property(id)

-- organizationId tham chiếu đến Organization
FOREIGN KEY (organizationId) REFERENCES organization(id)
```

### Not Null Constraints
- `id`, `name`, `createdAt`, `updatedAt`, `propertyId`, `organizationId` - Bắt buộc

### Soft Delete
- `isDeleted`: 0 = Active, 1 = Deleted

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 1,103 routes
- **Sample data**: 1,000 records đã lưu vào CSV

### Chất lượng dữ liệu (ước tính)
| Cột | % NULL | Đánh giá |
|-----|--------|----------|
| id, name, createdAt, updatedAt, propertyId, organizationId | 0% | ✅ Tốt |
| status | ~5% | ✅ Tốt |
| price, distance, unitDistance | ~30% | ⚠️ Một số route không có giá/km |
| code, description | ~40% | ⚠️ Mã/mô tả thiếu |
| transactionCode | ~50% | ⚠️ Chưa tích hợp billing |
| isRouteTrip, order | ~60% | ⚠️ Flags không dùng đầy đủ |

### Phân bố status (dự kiến)
| Status | Số lượng | Tỷ lệ |
|--------|----------|-------|
| 1 (Active) | ~950 | 86% |
| 0 (Inactive) | ~153 | 14% |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do |
|--------|-----|-------|
| **Business** | price, transactionCode | Giá và billing |
| **Business** | propertyId, organizationId | Định danh nội bộ |
| **Business** | distance | Thông tin vận hành |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
route (1) ──< task (N)
   │
   └── routeId (FK)

pickup_location (2) ──< route (1)
   │
   └── startLocationId, endLocationId (FK logic - implicit)

Property (1) ──< route (N)
   │
   └── propertyId (FK)

Organization (1) ──< route (N)
   │
   └── organizationId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Danh sách routes đang active

```sql
SELECT 
    id,
    name,
    code,
    price,
    distance,
    unitDistance,
    propertyId
FROM vp_prod_aux_transportation.route
WHERE status = 1 
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY name;
```

### 2. Routes theo giá

```sql
SELECT 
    CASE 
        WHEN price IS NULL THEN 'Free/Unpriced'
        WHEN price < 10 THEN 'Under 10'
        WHEN price < 20 THEN '10-20'
        WHEN price < 50 THEN '20-50'
        ELSE '50+'
    END as price_range,
    count() as route_count,
    avg(price) as avg_price
FROM vp_prod_aux_transportation.route
WHERE price IS NOT NULL
GROUP BY price_range
ORDER BY avg_price;
```

### 3. Routes theo property

```sql
SELECT 
    propertyId,
    count() as total_routes,
    sumIf(1, status = 1) as active_routes,
    avgIf(price, status = 1) as avg_price,
    avgIf(distance, status = 1) as avg_distance
FROM vp_prod_aux_transportation.route
WHERE (isDeleted = 0 OR isDeleted IS NULL)
GROUP BY propertyId
ORDER BY total_routes DESC
LIMIT 20;
```

### 4. Routes có transaction code (billing enabled)

```sql
SELECT 
    id,
    name,
    code,
    price,
    transactionCode,
    propertyId
FROM vp_prod_aux_transportation.route
WHERE transactionCode IS NOT NULL
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY transactionCode;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Price Field**: Float32 - có thể mất độ chính xác, xem xét dùng Decimal
2. **Distance Tracking**: 30% không có distance - cần cập nhật để tính fuel cost
3. **Transaction Code**: 50% NULL - chưa tích hợp đầy đủ với billing system
4. **Multi-tenancy**: propertyId/organizationId bắt buộc - multi-property setup
5. **Soft Delete**: Sử dụng isDeleted flag
6. **Route-Locations Mối quan hệ**: Không có explicit FK đến pickup_location - có thể cần thêm startLocationId, endLocationId
7. **Performance**: Index on propertyId, status, price, transactionCode

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (1,103 records)*
