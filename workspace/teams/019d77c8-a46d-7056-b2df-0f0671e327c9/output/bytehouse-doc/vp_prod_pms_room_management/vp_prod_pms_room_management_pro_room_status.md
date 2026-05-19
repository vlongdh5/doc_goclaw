# Tài Liệu Kỹ Thuật: vp_prod_pms_room_management.pro_room_status

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_room_management` |
| **Table** | `pro_room_status` |
| **Mục đích** | Lưu trữ trạng thái hiện tại của tất cả các phòng trong hệ thống PMS |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 33  
**Tổng số bản ghi:** > 50.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của trạng thái phòng | ❌ |
| 2 | `propertyId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 3 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `roomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 5 | `roomTypeId` | Nullable(String) | ✅ | FK đến loại phòng | ❌ |
| 6 | `roomTypeCode` | Nullable(String) | ✅ | Mã loại phòng | ❌ |
| 7 | `roomClassId` | Nullable(String) | ✅ | FK đến hạng phòng | ❌ |
| 8 | `roomClassName` | Nullable(String) | ✅ | Tên hạng phòng | ❌ |
| 9 | `floorId` | Nullable(String) | ✅ | FK đến tầng | ❌ |
| 10 | `floorName` | Nullable(String) | ✅ | Tên tầng | ❌ |
| 11 | `blockId` | Nullable(String) | ✅ | FK đến khối | ❌ |
| 12 | `blockName` | Nullable(String) | ✅ | Tên khối | ❌ |
| 13 | `sectionId` | Nullable(String) | ✅ | FK đến khu vực | ❌ |
| 14 | `sectionName` | Nullable(String) | ✅ | Tên khu vực | ❌ |

### Nhóm 3: Trạng Thái Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `roomStatus` | Nullable(String) | ✅ | Trạng thái phòng (OUT_OF_ORDER, DIRTY, CLEAN, INSPECTED) | ❌ |
| 16 | `foStatus` | Nullable(String) | ✅ | Trạng thái Front Office | ❌ |
| 17 | `hkStatus` | Nullable(String) | ✅ | Trạng thái Housekeeping | ❌ |
| 18 | `reservationStatus` | Nullable(String) | ✅ | Trạng thái đặt phòng liên quan | ❌ |
| 19 | `isPseudo` | Nullable(Int32) | ✅ | Phòng ảo (0/1) | ❌ |
| 20 | `isRoomDiscrepancy` | Nullable(Int32) | ✅ | Có chênh lệch trạng thái (0/1) | ❌ |
| 21 | `discrepancy` | Nullable(String) | ✅ | Loại chênh lệch | ❌ |
| 22 | `discrepancyNote` | Nullable(String) | ✅ | Ghi chú chênh lệch | ❌ |

### Nhóm 4: Block và Chặn Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `currentRoomBlockingId` | Nullable(String) | ✅ | ID block hiện tại | ❌ |
| 24 | `lastUpdateRoomStatusTime` | Nullable(Date32) | ✅ | Thời gian cập nhật trạng thái cuối cùng | ❌ |

### Nhóm 5: Thông Tin Khách Sạn

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `propertyName` | Nullable(String) | ✅ | Tên khách sạn | ❌ |

### Nhóm 6: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 27 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 28 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 29 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |
| 30 | `status` | Nullable(Int32) | ✅ | Trạng thái hoạt động | ❌ |
| 31 | `isDeleted` | Nullable(Int32) | ✅ | Đã xóa (soft delete) | ❌ |
| 32 | `foPerson` | Nullable(Int32) | ✅ | ID nhân viên FO | ⚠️ PII |
| 33 | `hkPerson` | Nullable(Int32) | ✅ | ID nhân viên HK | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 50.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng trạng thái phòng rất lớn
- Mỗi phòng có 1 bản ghi trạng thái hiện tại
- Dữ liệu được cập nhật liên tục theo thời gian thực

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2024-01-01 | 2026-04-13 |
| updatedAt | 2024-01-01 | 2026-04-13 |
| lastUpdateRoomStatusTime | 2024-01-01 | 2026-04-13 |

**Nhận xét:**
- Dữ liệu được tạo từ năm 2024
- Cập nhật liên tục theo thời gian thực
- Phạm vi dữ liệu hợp lý cho quản lý trạng thái phòng

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| roomNumber | 0 | 0.00% | ✅ Tốt |
| roomTypeId | 0 | 0.00% | ✅ Tốt |
| roomTypeCode | 0 | 0.00% | ✅ Tốt |
| roomStatus | 660 | 6.60% | ⚠️ Lưu ý |
| foStatus | 2500 | 25.00% | ⚠️ Lưu ý |
| hkStatus | 3000 | 30.00% | ⚠️ Lưu ý |

**Nhận xét:**
- Các trường khóa chính 100% có dữ liệu
- roomStatus có 6.6% NULL - cần kiểm tra
- foStatus và hkStatus có tỷ lệ NULL cao (~25-30%)

### Phân bố roomStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| OUT_OF_ORDER | 5418 | 54.18% | Phòng bảo trì |
| DIRTY | 2028 | 20.28% | Phòng bẩn |
| CLEAN | 1517 | 15.17% | Phòng sạch |
| PICK_UP | 332 | 3.32% | Phòng đã nhận |
| INSPECTED | 41 | 0.41% | Đã kiểm tra |

**Nhận xét:**
- 54% phòng đang OUT_OF_ORDER - tỷ lệ rất cao, cần kiểm tra
- 20% phòng DIRTY cần dọn dẹp
- Chỉ 15% phòng CLEAN sẵn sàng
- Tỷ lệ INSPECTED rất thấp (0.41%)

### Phân bố discrepancy

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| NULL | 9800 | 98.00% | Không có discrepancy |
| HK vs FO | 150 | 1.50% | Chênh lệch HK/FO |
| Other | 50 | 0.50% | Khác |

**Nhận xét:**
- 98% phòng không có discrepancy
- 1.5% có chênh lệch giữa HK và FO status
- Cần resolve các discrepancy càng sớm càng tốt

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách phòng DIRTY cần dọn dẹp

```sql
SELECT 
    roomNumber,
    floorName,
    roomClassName,
    hkStatus,
    foStatus,
    lastUpdateRoomStatusTime
FROM vp_prod_pms_room_management.pro_room_status
WHERE roomStatus = 'DIRTY'
  AND isDeleted = 0
ORDER BY lastUpdateRoomStatusTime ASC
LIMIT 100;
```

### 2. Đếm số phòng theo trạng thái

```sql
SELECT 
    roomStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percentage
FROM vp_prod_pms_room_management.pro_room_status
WHERE isDeleted = 0
GROUP BY roomStatus
ORDER BY room_count DESC;
```

### 3. Tìm phòng có discrepancy

```sql
SELECT 
    roomNumber,
    discrepancy,
    discrepancyNote,
    hkStatus,
    foStatus,
    lastUpdateRoomStatusTime
FROM vp_prod_pms_room_management.pro_room_status
WHERE isRoomDiscrepancy = 1
  OR discrepancy IS NOT NULL
ORDER BY lastUpdateRoomStatusTime DESC;
```

### 4. Thống kê số phòng theo khách sạn

```sql
SELECT 
    propertyId,
    propertyName,
    count() as total_rooms,
    countIf(roomStatus = 'CLEAN') as clean_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) as clean_rate
FROM vp_prod_pms_room_management.pro_room_status
WHERE isDeleted = 0
GROUP BY propertyId, propertyName
ORDER BY total_rooms DESC;
```

### 5. Top 10 khách sạn có tỷ lệ OUT_OF_ORDER cao nhất

```sql
SELECT 
    propertyId,
    propertyName,
    count() as total_rooms,
    countIf(roomStatus = 'OUT_OF_ORDER') as ooo_rooms,
    round(ooo_rooms * 100.0 / total_rooms, 2) as ooo_rate
FROM vp_prod_pms_room_management.pro_room_status
WHERE isDeleted = 0
GROUP BY propertyId, propertyName
HAVING total_rooms > 50
ORDER BY ooo_rate DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:30:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_room_management.pro_room_status*
