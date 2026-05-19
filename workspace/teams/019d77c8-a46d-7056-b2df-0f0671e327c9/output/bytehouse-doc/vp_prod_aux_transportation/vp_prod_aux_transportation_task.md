# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.task

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `task` |
| **Mục đích** | Lưu trữ thông tin tasks vận chuyển (đưa đón khách, internal transfer) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 66  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh duy nhất task | ❌ |
| 2 | `code` | Int32 | ❌ | Mã task (numeric) | ❌ |
| 3 | `codeChar` | Nullable(String) | ❌ | Mã task (char) | ❌ |

### Nhóm 2: Thông Tin Khách Hàng (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `guestId` | Nullable(String) | ✅ | FK - Guest ID | ⚠️ PII |
| 5 | `guestName` | Nullable(String) | ✅ | Tên khách | ⚠️ PII |
| 6 | `guestPhoneNumber` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 7 | `guestNationality` | Nullable(String) | ✅ | Quốc tịch | ⚠️ PII |
| 8 | `confirmationNumber` | Nullable(String) | ✅ | Mã đặt phòng | ❌ |
| 9 | `reservationId` | Nullable(String) | ✅ | FK - Reservation ID | ❌ |
| 10 | `roomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 11 | `roomId` | Nullable(String) | ✅ | FK - Room ID | ❌ |

### Nhóm 3: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `name` | Nullable(String) | ✅ | Tên task | ❌ |
| 13 | `note` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 14 | `specialRequest` | Nullable(String) | ✅ | Yêu cầu đặc biệt | ❌ |
| 15 | `comment` | Nullable(String) | ✅ | Bình luận | ❌ |
| 16 | `state` | Enum8 | ❌ | Trạng thái (NEW, INPROGRESS, ONHOLD, DONE, COMPLETE, CANCEL) | ❌ |
| 17 | `priority` | Nullable(Enum8) | ❌ | Mức độ ưu tiên (high, medium, low) | ❌ |
| 18 | `totalSLA` | Nullable(Int32) | ✅ | Tổng thời gian SLA | ❌ |
| 19 | `extendPrice` | Nullable(Decimal(20, 9)) | ✅ | Giá mở rộng | ❌ |

### Nhóm 4: Thông Tin Vận Chuyển

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `transportType` | Enum8 | ❌ | Loại vận chuyển (arrival, departure, round-trip, internal_transfer) | ❌ |
| 21 | `routeId` | Nullable(String) | ✅ | FK - Route ID | ❌ |
| 22 | `vehicleId` | Nullable(String) | ✅ | FK - Vehicle ID | ❌ |
| 23 | `vehicleTypeId` | Nullable(String) | ✅ | FK - Vehicle Type ID | ❌ |
| 24 | `flightNumber` | Nullable(String) | ✅ | Số hiệu chuyến bay | ❌ |
| 25 | `transportDate` | Nullable(Date32) | ✅ | Ngày vận chuyển | ❌ |
| 26 | `transportTime` | Nullable(Time(3)) | ✅ | Thời gian vận chuyển | ❌ |
| 27 | `pickupTime` | Nullable(Time(3)) | ✅ | Thời gian đón | ❌ |
| 28 | `pickupLocationId` | Nullable(String) | ✅ | FK - Pickup location | ❌ |
| 29 | `pickupOtherLocation` | Nullable(String) | ✅ | Địa điểm đón khác | ❌ |
| 30 | `boatTime` | Nullable(Time(3)) | ✅ | Thời gian tàu | ❌ |
| 31 | `boatNumber` | Nullable(String) | ✅ | Số hiệu tàu | ❌ |
| 32 | `vehicleOtherType` | Nullable(String) | ✅ | Loại xe khác | ❌ |
| 33 | `vehicleOtherLicensePlate` | Nullable(String) | ✅ | Biển số xe khác | ❌ |

### Nhóm 5: Thông Tin Hành Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 34 | `numOfAdult` | Nullable(UInt8) | ❌ | Số người lớn | ❌ |
| 35 | `numOfChild` | Nullable(UInt8) | ❌ | Số trẻ em | ❌ |
| 36 | `numOfFOC` | Nullable(UInt8) | ❌ | Số FOC (Free of Charge) | ❌ |
| 37 | `numOfBaby` | Nullable(Int8) | ✅ | Số em bé | ❌ |
| 38 | `partyNumber` | Nullable(String) | ✅ | Số hiệu đoàn | ❌ |
| 39 | `numOfPassenger` | Nullable(String) | ✅ | Tổng số khách | ❌ |

### Nhóm 6: Thông Tin Nhóm

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 40 | `groupName` | Nullable(String) | ✅ | Tên nhóm | ❌ |
| 41 | `groupId` | Nullable(String) | ✅ | FK - Group ID | ❌ |

### Nhóm 7: Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 42 | `dueDate` | Nullable(DateTime64(3)) | ✅ | Hạn chót | ❌ |
| 43 | `startTime` | Nullable(DateTime64(3)) | ✅ | Thời gian bắt đầu | ❌ |
| 44 | `endTime` | Nullable(DateTime64(3)) | ✅ | Thời gian kết thúc | ❌ |

### Nhóm 8: Thông Tin Nhân Sự

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 45 | `assigneedId` | Nullable(String) | ✅ | FK - User được giao | ❌ |
| 46 | `assigneedName` | Nullable(String) | ✅ | Tên người được giao | ❌ |

### Nhóm 9: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47 | `hotelId` | String | ❌ | FK - Hotel ID | ❌ |
| 48 | `hotelName` | String | ❌ | Tên hotel | ❌ |
| 49 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 10: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 50 | `createdBy` | Nullable(String) | ❌ | User tạo | ❌ |
| 51 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 52 | `isDeleted` | Nullable(Int8) | ❌ | Soft delete flag (0: Active) | ❌ |
| 53 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 54 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

### Nhóm 11: Fields Khác

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 55-66 | `vip`, `cancelReason`, `isPseudo`, `metadata`, `departureLocation`, `arrivalLocation`, `carNumber`, `taskTemplateId`, `source`, `reminder`, `eta`, `etd` | Various | ✅ | Các fields phụ/trống | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| codeChar | 0 | 0.00% | ✅ Tốt |
| state | 0 | 0.00% | ✅ Tốt |
| transportType | 0 | 0.00% | ✅ Tốt |
| guestId | 110 | 1.10% | ✅ Tốt |
| guestName | 130 | 1.30% | ✅ Tốt |
| hotelId | 0 | 0.00% | ✅ Tốt |
| pickupOtherLocation | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| vehicleOtherType | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| vehicleOtherLicensePlate | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| departureLocation | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| arrivalLocation | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| carNumber | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| numOfPassenger | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| taskTemplateId | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| source | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| reminder | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| eta | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| etd | 10,000 | 100.00% | ⚠️ Tất cả NULL |

**Nhận xét:**
- 16 fields 100% NULL - có thể deprecated hoặc không sử dụng
- Các trường chính (id, code, state, transportType) 100% đầy đủ
- guestId, guestName >98% đầy đủ - rất tốt

### Phân bố state

| State | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| NEW | 8,732 | 87.32% | Mới tạo |
| CANCEL | 1,125 | 11.25% | Đã hủy |
| DONE | 80 | 0.80% | Đã xong |
| COMPLETE | 45 | 0.45% | Đã hoàn thành |
| INPROGRESS | 17 | 0.17% | Đang xử lý |
| ONHOLD | 1 | 0.01% | Tạm dừng |

**Nhận xét:**
- 87.3% tasks ở trạng thái NEW - tỷ lệ rất cao
- 11.3% đã CANCEL - tỷ lệ hủy đáng kể
- Chỉ 1.4% đã hoàn thành (DONE + COMPLETE)
- Có thể do data sample chủ yếu là tasks mới

### Phân bố transportType

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| arrival | 5,296 | 52.96% | Đón khách đến |
| departure | 4,704 | 47.04% | Tiễn khách đi |

**Nhận xét:**
- 53% arrival, 47% departure - cân đối
- Không có round-trip hoặc internal_transfer trong sample

### Phân bố priority

| Priority | Count | Tỷ lệ |
|----------|-------|-------|
| high | 8,851 | 88.51% |
| medium | 1,139 | 11.39% |
| low | 6 | 0.06% |

**Nhận xét:**
- 88.5% tasks ưu tiên cao - tỷ lệ rất cao
- Chỉ 0.06% low priority

### numOfChild distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 6,590 | 65.90% |
| 1 | 1,814 | 18.14% |
| 2 | 1,016 | 10.16% |
| 3 | 301 | 3.01% |
| 4 | 170 | 1.70% |

**Nhận xét:**
- 66% tasks không có trẻ em
- 34% có ít nhất 1 trẻ em

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 8,634 | 86.34% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 1,366 | 13.66% |

**Nhận xét:**
- 2 organizations chiếm 100% tasks
- Organization chính (0x01) chiếm 86%

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy tasks theo state và hotel

```sql
SELECT id, code, guestName, transportType, state, priority, createdAt
FROM vp_prod_aux_transportation.task
WHERE hotelId = {hotel_id}
  AND state IN ('NEW', 'INPROGRESS')
ORDER BY createdAt DESC
LIMIT 100;
```

### 2. Đếm tasks theo transportType

```sql
SELECT transportType, state, count() as task_count
FROM vp_prod_aux_transportation.task
WHERE hotelId = {hotel_id}
GROUP BY transportType, state
ORDER BY transportType, task_count DESC;
```

### 3. Tìm tasks chưa hoàn thành (overdue)

```sql
SELECT id, code, guestName, transportType, dueDate, TIMESTAMPDIFF('hour', dueDate, now()) as hours_overdue
FROM vp_prod_aux_transportation.task
WHERE state NOT IN ('COMPLETE', 'CANCEL')
  AND dueDate < now()
ORDER BY dueDate ASC;
```

### 4. Tasks theo guest/reservation

```sql
SELECT reservationId, confirmationNumber, count() as task_count, transportType
FROM vp_prod_aux_transportation.task
WHERE reservationId = {reservation_id}
GROUP BY reservationId, confirmationNumber, transportType;
```

### 5. Top vehicles được giao tasks

```sql
SELECT vehicleId, count() as assigned_count, 
       sumIf(1, state = 'COMPLETE') as completed_count
FROM vp_prod_aux_transportation.task
WHERE vehicleId IS NOT NULL
GROUP BY vehicleId
ORDER BY assigned_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:35:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_transportation.task*
