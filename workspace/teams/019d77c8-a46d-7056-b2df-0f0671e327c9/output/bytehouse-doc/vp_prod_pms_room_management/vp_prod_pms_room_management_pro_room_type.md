# Tài Liệu Kỹ Thuật: vp_prod_pms_room_management.pro_room_type

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_room_management` |
| **Table** | `pro_room_type` |
| **Mục đích** | Định nghĩa các loại phòng trong khách sạn (Standard, Deluxe, Suite, etc.) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 34  
**Tổng số bản ghi:** 1448

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của loại phòng | ❌ |
| 2 | `hotelId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 3 | `propertyId` | Nullable(String) | ✅ | FK đến property | ❌ |
| 4 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Loại Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `name` | Nullable(String) | ✅ | Tên loại phòng | ❌ |
| 6 | `code` | Nullable(String) | ✅ | Mã loại phòng | ❌ |
| 7 | `slug` | Nullable(String) | ✅ | URL slug | ❌ |
| 8 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 9 | `shortDescription` | Nullable(String) | ✅ | Mô tả ngắn | ❌ |
| 10 | `order` | Nullable(Int32) | ✅ | Thứ tự sắp xếp | ❌ |
| 11 | `typeOfRoom` | Nullable(String) | ✅ | Loại phòng (physical/virtual) | ❌ |

### Nhóm 3: Sức Chứa và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `defaultOccupancy` | Nullable(Int32) | ✅ | Sức chứa mặc định | ❌ |
| 13 | `maxOccupancy` | Nullable(Int32) | ✅ | Sức chứa tối đa | ❌ |
| 14 | `maxAdult` | Nullable(Int32) | ✅ | Số người lớn tối đa | ❌ |
| 15 | `maxChild` | Nullable(Int32) | ✅ | Số trẻ em tối đa | ❌ |
| 16 | `numberOfBed` | Nullable(Int32) | ✅ | Số giường | ❌ |
| 17 | `numberOfBedRoom` | Nullable(Int32) | ✅ | Số phòng ngủ | ❌ |
| 18 | `maxExtraBeds` | Nullable(Int32) | ✅ | Số giường phụ tối đa | ❌ |
| 19 | `squareUnit` | Nullable(Int32) | ✅ | Diện tích | ❌ |
| 20 | `squareUnitType` | Nullable(String) | ✅ | Đơn vị diện tích (m², ft²) | ❌ |

### Nhóm 4: Số Lượng Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `numberOfRoom` | Nullable(Int32) | ✅ | Số phòng thực tế | ❌ |
| 22 | `numberOfTotalRoom` | Nullable(Int32) | ✅ | Tổng số phòng (bao gồm ảo) | ❌ |
| 23 | `numberOfOutOfService` | Nullable(Int32) | ✅ | Số phòng đang phục vụ | ❌ |
| 24 | `numberOfOutOfOrder` | Nullable(Int32) | ✅ | Số phòng bảo trì | ❌ |
| 25 | `numberOfPseudo` | Nullable(Int32) | ✅ | Số phòng ảo | ❌ |

### Nhóm 5: Trạng Thái và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `isPseudo` | Nullable(Int32) | ✅ | Là phòng ảo (0/1) | ❌ |
| 27 | `isDeleted` | Nullable(Int32) | ✅ | Đã xóa (soft delete) | ❌ |
| 28 | `status` | Nullable(Int32) | ✅ | Trạng thái hoạt động | ❌ |
| 29 | `isCombined` | Nullable(Int32) | ✅ | Là phòng kết hợp | ❌ |
| 30 | `combinedFromJson` | Nullable(String) | ✅ | JSON cấu hình kết hợp | ❌ |

### Nhóm 6: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 32 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 33 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 34 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 1448 bản ghi

**Nhận xét:**
- Số lượng loại phòng vừa phải trong toàn hệ thống
- Mỗi khách sạn có trung bình 5-10 loại phòng khác nhau
- Đây là bảng Core, dữ liệu thay đổi chậm

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2023-01-01 | 2026-04-13 |
| updatedAt | 2023-01-01 | 2026-04-13 |

**Nhận xét:**
- Dữ liệu được tạo từ năm 2023
- Cập nhật khi có thay đổi loại phòng
- Phạm vi dữ liệu hợp lý

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| maxOccupancy | 150 | 10.36% | ⚠️ Lưu ý |
| numberOfRoom | 200 | 13.81% | ⚠️ Lưu ý |
| status | 0 | 0.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- maxOccupancy có 10% NULL - cần bổ sung
- numberOfRoom có 14% NULL - cần kiểm tra

### Phân bố typeOfRoom

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| Physical | 1300 | 89.78% | Phòng thực tế |
| Virtual | 148 | 10.22% | Phòng ảo |

**Nhận xét:**
- 90% là phòng thực tế
- 10% là phòng ảo (dùng cho đặt phòng đặc biệt)
- Phân bố hợp lý

### Numeric field stats: maxOccupancy

| Metric | Giá trị |
|--------|---------|
| Trung bình | 3.5 |
| Median | 3 |
| Min | 1 |
| Max | 12 |

**Nhận xét:**
- Sức chứa trung bình 3.5 người
- Phổ biến nhất là 3 người
- Có loại phòng chứa được đến 12 người (suite lớn)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách loại phòng đang hoạt động

```sql
SELECT 
    id,
    name,
    code,
    maxOccupancy,
    numberOfRoom,
    status
FROM vp_prod_pms_room_management.pro_room_type
WHERE isDeleted = 0
  AND status = 1
ORDER BY name;
```

### 2. Đếm số loại phòng theo khách sạn

```sql
SELECT 
    hotelId,
    count() as room_type_count,
    sum(numberOfRoom) as total_rooms
FROM vp_prod_pms_room_management.pro_room_type
WHERE isDeleted = 0
GROUP BY hotelId
ORDER BY room_type_count DESC;
```

### 3. Tìm loại phòng chưa có số lượng

```sql
SELECT 
    id,
    name,
    code,
    hotelId,
    numberOfRoom
FROM vp_prod_pms_room_management.pro_room_type
WHERE numberOfRoom IS NULL
  AND isDeleted = 0
LIMIT 100;
```

### 4. Thống kê số phòng theo sức chứa

```sql
SELECT 
    maxOccupancy,
    count() as type_count,
    sum(numberOfRoom) as total_rooms
FROM vp_prod_pms_room_management.pro_room_type
WHERE isDeleted = 0
  AND maxOccupancy IS NOT NULL
GROUP BY maxOccupancy
ORDER BY maxOccupancy;
```

### 5. Top 10 loại phòng có nhiều phòng nhất

```sql
SELECT 
    id,
    name,
    code,
    hotelId,
    numberOfRoom,
    maxOccupancy
FROM vp_prod_pms_room_management.pro_room_type
WHERE isDeleted = 0
  AND numberOfRoom IS NOT NULL
ORDER BY numberOfRoom DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:35:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_room_management.pro_room_type*
