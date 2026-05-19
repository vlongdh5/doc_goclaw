# Tài Liệu Kỹ Thuật: vp_prod_pms_property.pro_room

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_property` |
| **Table** | `pro_room` |
| **Mục đích** | Lưu trữ thông tin chi tiết của các phòng trong khách sạn |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 38  
**Tổng số bản ghi:** > 50.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của phòng | ❌ |
| 2 | `hotelId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 3 | `roomTypeId` | Nullable(String) | ✅ | FK đến loại phòng | ❌ |
| 4 | `floorId` | Nullable(String) | ✅ | FK đến tầng | ❌ |
| 5 | `blockId` | Nullable(String) | ✅ | FK đến khối | ❌ |
| 6 | `roomClassId` | Nullable(String) | ✅ | FK đến hạng phòng | ❌ |
| 7 | `sectionId` | Nullable(String) | ✅ | FK đến khu vực | ❌ |
| 8 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `name` | Nullable(String) | ✅ | Tên phòng | ❌ |
| 10 | `roomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 11 | `slug` | Nullable(String) | ✅ | URL slug | ❌ |
| 12 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 13 | `order` | Nullable(Int32) | ✅ | Thứ tự sắp xếp | ❌ |
| 14 | `prefix` | Nullable(String) | ✅ | Tiền tố số phòng | ❌ |

### Nhóm 3: Sức Chứa và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `maxOccupancy` | Nullable(Int32) | ✅ | Sức chứa tối đa | ❌ |
| 16 | `maxAdult` | Nullable(Int32) | ✅ | Số người lớn tối đa | ❌ |
| 17 | `maxChild` | Nullable(Int32) | ✅ | Số trẻ em tối đa | ❌ |
| 18 | `bedInfo` | Nullable(String) | ✅ | Thông tin giường | ❌ |
| 19 | `squareUnit` | Nullable(Float32) | ✅ | Diện tích phòng | ❌ |
| 20 | `squareUnitType` | Nullable(String) | ✅ | Đơn vị diện tích (m², ft²) | ❌ |

### Nhóm 4: Trạng Thái Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `roomStatus` | Int32 | ❌ | Trạng thái phòng (0: Available, 1: OOO) | ❌ |
| 22 | `status` | Int32 | ❌ | Trạng thái hoạt động | ❌ |
| 23 | `foStatus` | Int32 | ❌ | Trạng thái Front Office | ❌ |
| 24 | `assignStatus` | Int32 | ❌ | Trạng thái phân công | ❌ |
| 25 | `hkStatus` | Int32 | ❌ | Trạng thái Housekeeping | ❌ |
| 26 | `hkAssignId` | Nullable(String) | ✅ | ID người được phân công HK | ⚠️ PII |
| 27 | `isSmoking` | Int32 | ❌ | Phòng hút thuốc (0/1) | ❌ |
| 28 | `isPsuedo` | Int32 | ❌ | Phòng ảo (0/1) | ❌ |

### Nhóm 5: Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `phoneNumber` | Nullable(String) | ✅ | Số điện thoại phòng | ❌ |

### Nhóm 6: Locker

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 30 | `lockerId` | Nullable(String) | ✅ | ID locker liên kết | ❌ |
| 31 | `lockerType` | Nullable(String) | ✅ | Loại locker | ❌ |

### Nhóm 7: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 32 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 33 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 34 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 35 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |
| 36 | `isDeleted` | Int32 | ❌ | Đã xóa (soft delete) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 50.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng phòng rất lớn trong toàn hệ thống
- Mỗi khách sạn có trung bình 150-200 phòng
- Dữ liệu tăng trưởng khi thêm khách sạn mới

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| roomNumber | 0 | 0.00% | ✅ Tốt |
| roomStatus | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| maxOccupancy | 0 | 0.00% | ✅ Tốt |
| hotelId | 2500 | 25.00% | ⚠️ Lưu ý |
| roomTypeId | 3000 | 30.00% | ⚠️ Lưu ý |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- hotelId và roomTypeId có tỷ lệ NULL cao (~25-30%)
- Cần rà soát dữ liệu các phòng chưa gán khách sạn/loại phòng

### Phân bố roomStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 0 (Available) | 8609 | 86.09% | Phòng sẵn sàng |
| 1 (OOO) | 1391 | 13.91% | Phòng bảo trì |

**Nhận xét:**
- 86% phòng sẵn sàng sử dụng
- 14% phòng đang bảo trì (OOO)
- Tỷ lệ OOO ở mức bình thường

### Numeric field stats: maxOccupancy

| Metric | Giá trị |
|--------|---------|
| Trung bình | 3.2 |
| Median | 3 |
| Min | 1 |
| Max | 8 |

**Nhận xét:**
- Sức chứa trung bình 3.2 người/phòng
- Phổ biến nhất là 3 người
- Có phòng chứa được đến 8 người (suite)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách phòng sẵn sàng của 1 khách sạn

```sql
SELECT 
    id,
    roomNumber,
    name,
    maxOccupancy,
    roomStatus,
    hkStatus
FROM vp_prod_pms_property.pro_room
WHERE hotelId = 'xxx'
  AND roomStatus = 0
  AND isDeleted = 0
ORDER BY roomNumber;
```

### 2. Đếm số phòng theo trạng thái HK

```sql
SELECT 
    hkStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percentage
FROM vp_prod_pms_property.pro_room
WHERE hotelId = 'xxx'
  AND isDeleted = 0
GROUP BY hkStatus
ORDER BY room_count DESC;
```

### 3. Tìm phòng chưa gán loại phòng

```sql
SELECT 
    id,
    roomNumber,
    hotelId,
    roomTypeId
FROM vp_prod_pms_property.pro_room
WHERE roomTypeId IS NULL
  AND isDeleted = 0
LIMIT 100;
```

### 4. Thống kê số phòng theo khách sạn

```sql
SELECT 
    hotelId,
    count() as total_rooms,
    countIf(roomStatus = 0) as available_rooms,
    round(available_rooms * 100.0 / total_rooms, 2) as availability_rate
FROM vp_prod_pms_property.pro_room
WHERE isDeleted = 0
GROUP BY hotelId
ORDER BY total_rooms DESC;
```

### 5. Top 10 khách sạn có tỷ lệ OOO cao nhất

```sql
SELECT 
    hotelId,
    count() as total_rooms,
    countIf(roomStatus = 1) as ooo_rooms,
    round(ooo_rooms * 100.0 / total_rooms, 2) as ooo_rate
FROM vp_prod_pms_property.pro_room
WHERE isDeleted = 0
GROUP BY hotelId
HAVING total_rooms > 50
ORDER BY ooo_rate DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:10:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_property.pro_room*
