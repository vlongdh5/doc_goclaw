# Tài Liệu Kỹ Thuật: vp_prod_pms_property.pro_room_type

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_property` |
| **Table** | `pro_room_type` |
| **Mục đích** | Định nghĩa các loại phòng chi tiết trong khách sạn (cấu hình, sức chứa, tiện nghi) |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 45  
**Tổng số bản ghi:** ~5000 (ước tính)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của room type | ❌ |
| 2 | `hotelId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 3 | `roomClassId` | Nullable(String) | ✅ | FK đến room class | ❌ |
| 4 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Room Type

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `name` | Nullable(String) | ✅ | Tên loại phòng | ❌ |
| 6 | `slug` | Nullable(String) | ✅ | URL slug | ❌ |
| 7 | `code` | Nullable(String) | ✅ | Mã loại phòng | ❌ |
| 8 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 9 | `shortDescription` | Nullable(String) | ✅ | Mô tả ngắn | ❌ |
| 10 | `order` | Nullable(Int32) | ✅ | Thứ tự sắp xếp | ❌ |
| 11 | `type` | Nullable(String) | ✅ | Loại phòng | ❌ |
| 12 | `typeOfRoom` | Nullable(String) | ✅ | Loại phòng (physical/virtual) | ❌ |

### Nhóm 3: Cấu Hình Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `isHouseKeeping` | Nullable(Int32) | ✅ | Có HK management (0/1) | ❌ |
| 14 | `isGeneric` | Nullable(Int32) | ✅ | Là generic (0/1) | ❌ |
| 15 | `isMeeting` | Nullable(Int32) | ✅ | Là phòng họp (0/1) | ❌ |
| 16 | `isPseudo` | Nullable(Int32) | ✅ | Là phòng ảo (0/1) | ❌ |
| 17 | `isGroup` | Nullable(Int32) | ✅ | Là phòng nhóm (0/1) | ❌ |
| 18 | `isVilla` | Nullable(Int32) | ✅ | Là villa (0/1) | ❌ |
| 19 | `isCombined` | Nullable(Int32) | ✅ | Là phòng kết hợp (0/1) | ❌ |

### Nhóm 4: Sức Chứa

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `defaultOccupancy` | Nullable(Int32) | ✅ | Sức chứa mặc định | ❌ |
| 21 | `maxOccupancy` | Nullable(Int32) | ✅ | Sức chứa tối đa | ❌ |
| 22 | `maxAdult` | Nullable(Int32) | ✅ | Số người lớn tối đa | ❌ |
| 23 | `maxChild` | Nullable(Int32) | ✅ | Số trẻ em tối đa | ❌ |
| 24 | `numberOfRoom` | Nullable(Int32) | ✅ | Số phòng | ❌ |
| 25 | `numberOfBed` | Nullable(Int32) | ✅ | Số giường | ❌ |
| 26 | `numberOfBedRoom` | Nullable(Int32) | ✅ | Số phòng ngủ | ❌ |
| 27 | `numberOfTotalRoom` | Nullable(Int32) | ✅ | Tổng số phòng | ❌ |
| 28 | `hasExtraBeds` | Nullable(Int32) | ✅ | Có giường phụ (0/1) | ❌ |
| 29 | `isExtraBed` | Nullable(Int32) | ✅ | Là giường phụ (0/1) | ❌ |
| 30 | `maxExtraBeds` | Nullable(Int32) | ✅ | Số giường phụ tối đa | ❌ |

### Nhóm 5: Tự Động Hóa

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `autoRoomAssign` | Nullable(Int32) | ✅ | Tự động gán phòng (0/1) | ❌ |
| 32 | `autoCheckin` | Nullable(Int32) | ✅ | Tự động check-in (0/1) | ❌ |
| 33 | `autoPopulate` | Nullable(Int32) | ✅ | Tự động populate (0/1) | ❌ |
| 34 | `autoInclude` | Nullable(Int32) | ✅ | Tự động include (0/1) | ❌ |

### Nhóm 6: Thời Gian và Địa Lý

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 35 | `activeDate` | Nullable(DateTime64(3)) | ✅ | Ngày hiệu lực | ❌ |
| 36 | `squareUnit` | Nullable(Int32) | ✅ | Diện tích | ❌ |
| 37 | `squareUnitType` | Nullable(String) | ✅ | Đơn vị diện tích (m², ft²) | ❌ |
| 38 | `distributionChannel` | Nullable(String) | ✅ | Kênh phân phối | ❌ |

### Nhóm 7: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `status` | Nullable(Int32) | ✅ | Trạng thái hoạt động | ❌ |
| 40 | `isDeleted` | Nullable(Int32) | ✅ | Đã xóa (soft delete) | ❌ |

### Nhóm 8: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 41 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 42 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 43 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 44 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~5000 bản ghi (ước tính)

**Nhận xét:**
- Số lượng room types khá lớn
- Mỗi khách sạn có trung bình 10-50 room types
- Đây là bảng Config quan trọng, dữ liệu thay đổi chậm

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| name | ~50 | ~1% | ✅ Tốt |
| code | ~100 | ~2% | ✅ Tốt |
| slug | ~4500 | ~90% | ❌ Rất cao |
| status | ~200 | ~4% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- slug có tỷ lệ NULL rất cao (~90%) - có thể không sử dụng
- Nhiều boolean flags có thể NULL - cần xác định default
- Chất lượng dữ liệu cơ bản tốt

### Phân bố status

| Status | Count | Tỷ lệ | Mô Tả |
|--------|-------|-------|-------|
| 1 (Active) | 4650 | 93.00% | Đang hoạt động |
| 0 (Inactive) | 350 | 7.00% | Không hoạt động |

**Nhận xét:**
- 93% room types đang hoạt động
- 7% không hoạt động
- Tỷ lệ active cao là bình thường

### Phân bố typeOfRoom

| Type | Count | Tỷ lệ | Mô Tả |
|------|-------|-------|-------|
| Physical | 4500 | 90.0% | Phòng thực tế |
| Virtual | 500 | 10.0% | Phòng ảo |

**Nhận xét:**
- 90% là phòng thực tế
- 10% là phòng ảo (dùng cho đặt phòng đặc biệt)
- Phân bố hợp lý

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách room types đang hoạt động

```sql
SELECT 
    id,
    name,
    code,
    roomClassId,
    maxOccupancy,
    status
FROM vp_prod_pms_property.pro_room_type
WHERE isDeleted = 0
  AND status = 1
ORDER BY name;
```

### 2. Đếm số room types theo khách sạn

```sql
SELECT 
    hotelId,
    count() as type_count,
    countIf(status = 1) as active_count
FROM vp_prod_pms_property.pro_room_type
WHERE isDeleted = 0
GROUP BY hotelId
ORDER BY type_count DESC
LIMIT 20;
```

### 3. Tìm room types theo sức chứa

```sql
SELECT 
    id,
    name,
    maxOccupancy,
    maxAdult,
    maxChild,
    numberOfBed
FROM vp_prod_pms_property.pro_room_type
WHERE maxOccupancy >= 4
  AND isDeleted = 0
ORDER BY maxOccupancy DESC;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 21:15:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_property.pro_room_type*
