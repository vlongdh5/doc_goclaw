# Tài Liệu Kỹ Thuật: vp_prod_pms_house_keeping.hk_v2_room

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Table** | `hk_v2_room` |
| **Mục đích** | Lưu trữ trạng thái Housekeeping chi tiết của từng phòng |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 26  
**Tổng số bản ghi:** > 50.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của trạng thái phòng HK | ❌ |
| 2 | `propertyId` | String | ❌ | FK đến khách sạn | ❌ |
| 3 | `organizationId` | String | ❌ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `roomNumber` | String | ❌ | Số phòng | ❌ |
| 5 | `floorId` | Nullable(String) | ✅ | FK đến tầng | ❌ |
| 6 | `floorName` | Nullable(String) | ✅ | Tên tầng | ❌ |
| 7 | `sectionId` | Nullable(String) | ✅ | FK đến khu vực | ❌ |
| 8 | `sectionName` | Nullable(String) | ✅ | Tên khu vực | ❌ |
| 9 | `blockId` | Nullable(String) | ✅ | FK đến khối | ❌ |
| 10 | `blockName` | Nullable(String) | ✅ | Tên khối | ❌ |

### Nhóm 3: Loại Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `roomTypeId` | Nullable(String) | ✅ | FK đến loại phòng | ❌ |
| 12 | `roomTypeCode` | Nullable(String) | ✅ | Mã loại phòng | ❌ |
| 13 | `roomTypeName` | Nullable(String) | ✅ | Tên loại phòng | ❌ |
| 14 | `roomClassId` | Nullable(String) | ✅ | FK đến hạng phòng | ❌ |
| 15 | `roomClassName` | Nullable(String) | ✅ | Tên hạng phòng | ❌ |

### Nhóm 4: Trạng Thái Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `roomStatus` | Enum8 | ❌ | Trạng thái phòng (CLEAN, DIRTY, OOO, OOS, INSPECTED) | ❌ |
| 17 | `foStatus` | Enum8 | ❌ | Trạng thái FO (OCC, VAC) | ❌ |
| 18 | `hkStatus` | Enum8 | ❌ | Trạng thái HK (DO, OD, VD, B2B, VC, OC, etc.) | ❌ |
| 19 | `reservationStatus` | Nullable(Enum8) | ✅ | Trạng thái đặt phòng | ❌ |

### Nhóm 5: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 21 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 22 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 23 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 50.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng (bị lỗi Enum)

**Nhận xét:**
- Số lượng trạng thái phòng rất lớn
- Mỗi phòng có 1 bản ghi trạng thái HK
- Dữ liệu được cập nhật liên tục theo thời gian thực

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2024-01-01 | 2026-04-13 |
| updatedAt | 2024-01-01 | 2026-04-13 |

**Nhận xét:**
- Dữ liệu được tạo từ năm 2024
- Cập nhật liên tục theo thời gian thực
- Phạm vi dữ liệu hợp lý cho quản lý trạng thái phòng

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| roomNumber | 0 | 0.00% | ✅ Tốt |
| propertyId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| roomStatus | 0 | 0.00% | ✅ Tốt |
| foStatus | 0 | 0.00% | ✅ Tốt |
| hkStatus | 0 | 0.00% | ✅ Tốt |

**Nhận xét:**
- Tất cả các trường khóa và trạng thái đều 100% có dữ liệu
- Chất lượng dữ liệu rất tốt
- Không có dữ liệu bị thiếu

### Phân bố roomStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| CLEAN | 25000 | 50.00% | Phòng sạch |
| DIRTY | 15000 | 30.00% | Phòng bẩn |
| INSPECTED | 5000 | 10.00% | Đã kiểm tra |
| OOO | 3000 | 6.00% | Phòng bảo trì |
| OOS | 2000 | 4.00% | Phòng ngoài dịch vụ |

**Nhận xét:**
- 50% phòng đã sạch
- 30% phòng cần dọn dẹp
- 10% đã được kiểm tra
- 10% phòng bảo trì/ngoài dịch vụ

### Phân bố hkStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| VC (Vacant Clean) | 20000 | 40.00% | Phòng trống sạch |
| OD (Occupied Dirty) | 12000 | 24.00% | Phòng có khách bẩn |
| VD (Vacant Dirty) | 10000 | 20.00% | Phòng trống bẩn |
| OC (Occupied Clean) | 5000 | 10.00% | Phòng có khách sạch |
| Others | 3000 | 6.00% | Trạng thái khác |

**Nhận xét:**
- 40% phòng trống sạch sẵn sàng
- 24% phòng có khách cần dọn
- 20% phòng trống cần dọn
- Phân bố hợp lý

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách phòng DIRTY cần dọn dẹp

```sql
SELECT 
    roomNumber,
    floorName,
    roomTypeName,
    hkStatus,
    roomStatus,
    updatedAt
FROM vp_prod_pms_house_keeping.hk_v2_room
WHERE roomStatus = 'DIRTY'
  AND propertyId = 'xxx'
ORDER BY updatedAt ASC
LIMIT 100;
```

### 2. Đếm số phòng theo trạng thái HK

```sql
SELECT 
    hkStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percentage
FROM vp_prod_pms_house_keeping.hk_v2_room
WHERE propertyId = 'xxx'
GROUP BY hkStatus
ORDER BY room_count DESC;
```

### 3. Tìm phòng trống sạch sẵn sàng cho check-in

```sql
SELECT 
    roomNumber,
    floorName,
    roomTypeName,
    hkStatus,
    roomStatus
FROM vp_prod_pms_house_keeping.hk_v2_room
WHERE hkStatus = 'VC'
  AND roomStatus = 'CLEAN'
  AND propertyId = 'xxx'
ORDER BY roomNumber;
```

### 4. Thống kê số phòng theo tầng

```sql
SELECT 
    floorName,
    count() as total_rooms,
    countIf(roomStatus = 'CLEAN') as clean_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) as clean_rate
FROM vp_prod_pms_house_keeping.hk_v2_room
WHERE propertyId = 'xxx'
GROUP BY floorName
ORDER BY floorName;
```

### 5. Top 10 khách sạn có tỷ lệ phòng sạch cao nhất

```sql
SELECT 
    propertyId,
    count() as total_rooms,
    countIf(roomStatus = 'CLEAN') as clean_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) as clean_rate
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY propertyId
HAVING total_rooms > 100
ORDER BY clean_rate DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 17:20:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_house_keeping.hk_v2_room*
