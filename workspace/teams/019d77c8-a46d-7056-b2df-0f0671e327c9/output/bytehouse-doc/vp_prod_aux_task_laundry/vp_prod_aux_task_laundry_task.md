# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task` |
| **Mục đích** | Lưu trữ thông tin task laundry/dịch vụ khách hàng trong khách sạn |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 48  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | Nullable(String) | ❌ | **PK** - Định danh duy nhất task | ❌ |
| 2 | `code` | Int32 | ❌ | Mã task (numeric) | ❌ |
| 3 | `serialNumber` | Nullable(String) | ✅ | Số sê-ri task | ❌ |

### Nhóm 2: Thông Tin Khách Hàng (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `guestId` | Nullable(String) | ✅ | FK - Guest ID | ⚠️ PII |
| 5 | `guestName` | Nullable(String) | ✅ | Tên khách | ⚠️ PII |
| 6 | `reservationId` | Nullable(String) | ✅ | FK - Reservation ID | ❌ |
| 7 | `confirmationNumber` | Nullable(String) | ✅ | Mã đặt phòng | ❌ |
| 8 | `itineraryNumber` | Nullable(String) | ✅ | Số itinerary | ❌ |

### Nhóm 3: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `name` | Nullable(String) | ✅ | Tên task | ❌ |
| 10 | `note` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 11 | `specialRequest` | Nullable(String) | ✅ | Yêu cầu đặc biệt | ❌ |
| 12 | `comment` | Nullable(String) | ✅ | Bình luận | ❌ |
| 13 | `totalPrice` | Nullable(Float64) | ❌ | Tổng tiền | ❌ |
| 14 | `totalSLA` | Nullable(Int32) | ✅ | Tổng thời gian SLA | ❌ |
| 15 | `allowCharge` | Int8 | ❌ | Cho phép tính phí (1: Có) | ❌ |

### Nhóm 4: Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `startTime` | Nullable(DateTime64(3)) | ✅ | Thời gian bắt đầu | ❌ |
| 17 | `endTime` | Nullable(DateTime64(3)) | ✅ | Thời gian kết thúc | ❌ |
| 18 | `dueDate` | Nullable(DateTime64(3)) | ✅ | Hạn chót | ❌ |
| 19 | `order` | Nullable(Float32) | ❌ | Thứ tự ưu tiên | ❌ |

### Nhóm 5: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `state` | Enum8 | ❌ | Trạng thái (NEW, INPROGRESS, ONHOLD, DONE, COMPLETE, CANCEL) | ❌ |
| 21 | `group` | Enum8 | ❌ | Nhóm (CUSTOMER, HOTEL, RESTAURANT) | ❌ |
| 22 | `priority` | Nullable(Enum8) | ❌ | Mức độ ưu tiên (high, medium, low) | ❌ |
| 23 | `status` | Nullable(Int8) | ❌ | Status code | ❌ |
| 24 | `taskLevel` | Nullable(Enum8) | ❌ | Cấp độ (default, subtask) | ❌ |

### Nhóm 6: Liên Kết Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `serviceId` | Nullable(String) | ✅ | FK - Service ID | ❌ |
| 26 | `assigneedId` | Nullable(String) | ✅ | FK - User được giao | ❌ |
| 27 | `assigneedName` | Nullable(String) | ✅ | Tên người được giao | ❌ |
| 28 | `reporterId` | Nullable(String) | ✅ | FK - User báo cáo | ❌ |
| 29 | `roomId` | Nullable(String) | ✅ | FK - Room ID | ❌ |
| 30 | `roomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 31 | `areaId` | Nullable(String) | ❌ | FK - Area ID | ❌ |
| 32 | `areaName` | Nullable(String) | ❌ | Tên khu vực | ❌ |
| 33 | `areaType` | Enum8 | ❌ | Loại khu vực (room, area) | ❌ |
| 34 | `cancelReasonId` | Nullable(String) | ✅ | FK - Cancel reason | ❌ |
| 35 | `parentTaskId` | Nullable(String) | ✅ | FK - Parent task (subtask) | ❌ |

### Nhóm 7: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 36 | `hotelId` | String | ❌ | FK - Hotel ID | ❌ |
| 37 | `classType` | String | ❌ | Loại phân hạng | ❌ |
| 38 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 8: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 40 | `updatedAt` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 41 | `createdBy` | String | ❌ | User tạo | ❌ |
| 42 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 43 | `isDeleted` | Nullable(Int8) | ❌ | Soft delete flag (0: Active) | ❌ |

### Nhóm 9: Fields Khác

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 44 | `tmType` | Nullable(String) | ✅ | Type (deprecated) | ❌ |
| 45 | `tmCode` | Nullable(Int32) | ✅ | Code (deprecated) | ❌ |
| 46 | `operationType` | Nullable(Enum8) | ✅ | Loại operation (pickup, laundry, packaging, delivery) | ❌ |
| 47 | `source` | Nullable(String) | ❌ | Nguồn gốc (aux-task-laundry, guest) | ❌ |
| 48 | `reminder` | Nullable(Int32) | ✅ | Reminder setting | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| totalPrice | 0 | 0.00% | ✅ Tốt |
| state | 0 | 0.00% | ✅ Tốt |
| guestId | 1,640 | 16.40% | ⚠️ 16% không có guest |
| guestName | 250 | 2.50% | ✅ Tốt |
| roomId | 8,460 | 84.60% | ⚠️ Hầu hết không có room |
| reporterId | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| cancelReasonId | 10,000 | 100.00% | ⚠️ Tất cả NULL |

**Nhận xét:**
- reporterId, cancelReasonId 100% NULL - không sử dụng
- roomId 84.6% NULL - nhiều task không gắn với phòng cụ thể
- Các trường chính (id, code, totalPrice, state) 100% đầy đủ

### Phân bố state

| State | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| COMPLETE | 8,115 | 81.15% | Đã hoàn thành |
| DONE | 1,207 | 12.07% | Đã xong |
| CANCEL | 398 | 3.98% | Đã hủy |
| NEW | 263 | 2.63% | Mới tạo |
| INPROGRESS | 11 | 0.11% | Đang xử lý |
| ONHOLD | 6 | 0.06% | Tạm dừng |

**Nhận xét:**
- 81.2% tasks đã COMPLETE
- 12.1% DONE - chờ chuyển sang COMPLETE
- Tỷ lệ hủy 4% - acceptable
- Chỉ 0.17% đang active (NEW + INPROGRESS)

### Phân bố priority

| Priority | Count | Tỷ lệ |
|----------|-------|-------|
| medium | 5,357 | 53.57% |
| high | 4,632 | 46.32% |
| low | 11 | 0.11% |

**Nhận xét:**
- 53.6% medium priority - bình thường
- 46.3% high priority - tỷ lệ cao
- Chỉ 0.1% low priority

### Phân bố group

| Group | Count | Tỷ lệ |
|-------|-------|-------|
| CUSTOMER | 10,000 | 100% |

**Nhận xét:**
- 100% tasks thuộc nhóm CUSTOMER
- Không có tasks HOTEL hoặc RESTAURANT trong sample

### Area type distribution

| Type | Count | Tỷ lệ |
|------|-------|-------|
| room | 9,993 | 99.93% |
| area | 7 | 0.07% |

**Nhận xét:**
- 99.9% tasks tại room
- Chỉ 7 tasks tại area khác

### Source distribution

| Source | Count | Tỷ lệ |
|--------|-------|-------|
| aux-task-laundry | 9,995 | 99.95% |
| guest | 5 | 0.05% |

**Nhận xét:**
- 99.95% từ hệ thống aux-task-laundry
- Chỉ 5 tasks từ guest trực tiếp

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy tasks theo state và property

```sql
SELECT id, code, guestName, state, priority, createdAt
FROM vp_prod_aux_task_laundry.task
WHERE hotelId = {hotel_id}
  AND state IN ('NEW', 'INPROGRESS')
ORDER BY createdAt DESC
LIMIT 100;
```

### 2. Đếm tasks theo state

```sql
SELECT state, count() as task_count
FROM vp_prod_aux_task_laundry.task
WHERE hotelId = {hotel_id}
GROUP BY state
ORDER BY task_count DESC;
```

### 3. Tìm tasks chưa hoàn thành (overdue)

```sql
SELECT id, code, guestName, state, dueDate, TIMESTAMPDIFF('hour', dueDate, now()) as hours_overdue
FROM vp_prod_aux_task_laundry.task
WHERE state NOT IN ('COMPLETE', 'CANCEL')
  AND dueDate < now()
ORDER BY dueDate ASC;
```

### 4. Tasks theo guest/reservation

```sql
SELECT reservationId, confirmationNumber, count() as task_count, sum(totalPrice) as total_amount
FROM vp_prod_aux_task_laundry.task
WHERE reservationId = {reservation_id}
GROUP BY reservationId, confirmationNumber;
```

### 5. Top users được giao tasks

```sql
SELECT assigneedId, assigneedName, count() as assigned_count, 
       sumIf(1, state = 'COMPLETE') as completed_count
FROM vp_prod_aux_task_laundry.task
WHERE assigneedId IS NOT NULL
GROUP BY assigneedId, assigneedName
ORDER BY assigned_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 11:59:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_task_laundry.task*
