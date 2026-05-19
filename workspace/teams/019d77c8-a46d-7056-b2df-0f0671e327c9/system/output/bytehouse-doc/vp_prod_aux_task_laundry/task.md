# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task` |
| **Mục đích** | Lưu trữ thông tin task (công việc) trong hệ thống Laundry |
| **Phân loại** | Bảng nghiệp vụ chính (Core Transaction) |
| **Số bản ghi mẫu** | 10,000 |
| **Số cột** | 48 |
| **Tỷ lệ NULL trung bình** | 28.19% |

---

## 🎯 Mục Đích Bảng

Bảng `task` là bảng chính trong hệ thống Laundry, lưu trữ thông tin chi tiết về các công việc giặt là:
- Task cho khách (customer) hoặc khách sạn (hotel)
- Theo dõi trạng thái từ NEW → INPROGRESS → DONE → COMPLETE
- Quản lý priority, service, assignee
- Hỗ trợ subtask và operation types (pickup, laundry, packaging, delivery)

---

## 📊 Cấu Trúc Bảng

| STT | Trường | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|--------|-------------|----------|-------|
| 1 | `id` | String | ✅ | ID duy nhất của task (PK) |
| 2 | `code` | Int32 | ❌ | Mã task (10,000 unique) |
| 3 | `name` | String | ✅ | Tên task (126 unique, 90.9% NULL) |
| 4 | `guestId` | String | ✅ | ID khách hàng (2,075 unique, 16.4% NULL) |
| 5 | `guestName` | String | ✅ | Tên khách (2,580 unique, 2.5% NULL) |
| 6 | `note` | String | ✅ | Ghi chú (1,269 unique, 78.1% NULL) |
| 7 | `totalPrice` | Float64 | ❌ | Tổng giá trị task |
| 8 | `totalSLA` | Int32 | ✅ | Tổng thời gian SLA (phút) |
| 9 | `allowCharge` | Int8 | ❌ | Cho phép tính phí (100% = 1) |
| 10 | `startTime` | DateTime64(3) | ✅ | Thời gian bắt đầu (1.2% NULL) |
| 11 | `endTime` | DateTime64(3) | ✅ | Thời gian kết thúc (3.7% NULL) |
| 12 | `dueDate` | DateTime64(3) | ✅ | Hạn hoàn thành (2% NULL, 211 unique) |
| 13 | `order` | Float32 | ❌ | Thứ tự task |
| 14 | `state` | Enum8 | ❌ | Trạng thái task |
| 15 | `group` | Enum8 | ❌ | Nhóm task (100% = CUSTOMER) |
| 16 | `priority` | Enum8 | ❌ | Độ ưu tiên (high/medium/low) |
| 17 | `serviceId` | String | ✅ | ID dịch vụ (50 unique, 3.6% NULL) |
| 18 | `assigneedId` | String | ✅ | ID người thực hiện (147 unique, 31.4% NULL) |
| 19 | `assigneedName` | String | ✅ | Tên người thực hiện (172 unique, 35% NULL) |
| 20 | `reporterId` | String | ✅ | ID người báo cáo (100% NULL) |
| 21 | `roomId` | String | ✅ | ID phòng |
| 22 | `roomNumber` | String | ✅ | Số phòng |
| 23 | `areaId` | String | ✅ | ID khu vực |
| 24 | `areaName` | String | ✅ | Tên khu vực |
| 25 | `areaType` | Enum8 | ❌ | Loại khu vực (room/area) |
| 26 | `hotelId` | String | ❌ | ID khách sạn |
| 27 | `classType` | String | ❌ | Loại class |
| 28 | `organizationId` | String | ✅ | ID tổ chức |
| 29 | `cancelReasonId` | String | ✅ | ID lý do hủy |
| 30 | `reservationId` | String | ✅ | ID đặt phòng |
| 31 | `confirmationNumber` | String | ✅ | Số xác nhận |
| 32 | `itineraryNumber` | String | ✅ | Số itinerary |
| 33 | `serialNumber` | String | ✅ | Số serial |
| 34 | `taskLevel` | Enum8 | ✅ | Cấp độ task (default/subtask) |
| 35 | `status` | Int8 | ✅ | Trạng thái số |
| 36 | `createdAt` | DateTime64(3) | ✅ | Thời gian tạo |
| 37 | `updatedAt` | DateTime64(3) | ✅ | Thời gian cập nhật |
| 38 | `createdBy` | String | ❌ | ID người tạo |
| 39 | `updatedBy` | String | ✅ | ID người cập nhật |
| 40 | `isDeleted` | Int8 | ✅ | Cờ xóa logic |
| 41 | `tmType` | String | ✅ | Loại TM |
| 42 | `tmCode` | Int32 | ✅ | Mã TM |
| 43 | `parentTaskId` | String | ✅ | ID task cha (cho subtask) |
| 44 | `specialRequest` | String | ✅ | Yêu cầu đặc biệt |
| 45 | `comment` | String | ✅ | Bình luận |
| 46 | `operationType` | Enum8 | ✅ | Loại thao tác (pickup/laundry/packaging/delivery) |
| 47 | `source` | String | ✅ | Nguồn task |
| 48 | `reminder` | Int32 | ✅ | Thời gian nhắc (phút) |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê state (10,000 records)
| State | Số lượng | Tỷ lệ |
|-------|----------|-------|
| COMPLETE | 8,115 | 81.15% |
| DONE | 1,207 | 12.07% |
| CANCEL | 398 | 3.98% |
| NEW | 263 | 2.63% |
| INPROGRESS | 11 | 0.11% |

### Thống kê priority
| Priority | Số lượng | Tỷ lệ |
|----------|----------|-------|
| medium | 5,357 | 53.57% |
| high | 4,632 | 46.32% |
| low | 11 | 0.11% |

### Thống kê group
| Group | Số lượng | Tỷ lệ |
|-------|----------|-------|
| CUSTOMER | 10,000 | 100% |

### Thống kê allowCharge
| Giá trị | Số lượng | Tỷ lệ |
|---------|----------|-------|
| 1 | 10,000 | 100% |

### Chất lượng dữ liệu
| Trường | % NULL | Đánh giá |
|--------|--------|----------|
| id, code, totalPrice, order | 0% | ✅ Tốt |
| allowCharge, state, group, priority | 0% | ✅ Tốt |
| guestName, startTime, endTime, dueDate | < 4% | ✅ Tốt |
| guestId, serviceId | 3-16% | ⚠️ Trung bình |
| assigneedId, assigneedName | 31-35% | ⚠️ Cao |
| name, note | 78-91% | ❌ Rất cao |
| reporterId | 100% | ❌ Không có dữ liệu |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do |
|--------|--------|-------|
| **PII** | guestId, guestName | Thông tin khách hàng |
| **PII** | assigneedId, assigneedName, createdBy, updatedBy | Thông tin nhân viên |
| **Business** | totalPrice, totalSLA | Thông tin giá |
| **Business** | hotelId, organizationId, roomId | Định danh nội bộ |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
task_service (1) ──< task (N)
   │
   └── serviceId (FK)

task_group (1) ──< task (N)
   │
   └── group (FK logic)

task (1) ──< task (N) [parentTaskId]
   │
   └── Self-referencing FK

task_cancel_reason (1) ──< task (N)
   │
   └── cancelReasonId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Task đang trong trạng thái NEW hoặc INPROGRESS

```sql
SELECT 
    id,
    code,
    guestName,
    roomNumber,
    state,
    priority,
    dueDate
FROM vp_prod_aux_task_laundry.task
WHERE state IN ('NEW', 'INPROGRESS')
  AND isDeleted = 0
ORDER BY dueDate ASC;
```

### 2. Thống kê task theo state

```sql
SELECT 
    state,
    count() as task_count,
    avg(totalPrice) as avg_price
FROM vp_prod_aux_task_laundry.task
WHERE isDeleted = 0
GROUP BY state
ORDER BY task_count DESC;
```

### 3. Task theo priority và dueDate

```sql
SELECT 
    priority,
    toDate(dueDate) as due_date,
    count() as task_count,
    sumIf(1, state = 'COMPLETE') as completed_count
FROM vp_prod_aux_task_laundry.task
WHERE dueDate IS NOT NULL
GROUP BY priority, due_date
ORDER BY due_date DESC, priority
LIMIT 100;
```

### 4. Task chưa assign người thực hiện

```sql
SELECT 
    id,
    code,
    guestName,
    state,
    priority,
    dueDate
FROM vp_prod_aux_task_laundry.task
WHERE assigneedId IS NULL
  AND state IN ('NEW', 'INPROGRESS')
  AND isDeleted = 0
ORDER BY priority, dueDate;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **reporterId 100% NULL**: Trường không được sử dụng - xem xét loại bỏ
2. **name 90.9% NULL**: Hầu hết task không có tên - có thể không cần thiết
3. **assigneedId/assigneedName 31-35% NULL**: Nhiều task chưa được assign
4. **Multi-tenancy**: Hỗ trợ hotelId, organizationId, classType
5. **Soft Delete**: Sử dụng isDeleted flag
6. **State Machine**: NEW → INPROGRESS → DONE → COMPLETE hoặc CANCEL
7. **Performance**: Index các trường state, priority, dueDate, hotelId, isDeleted

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (10,000 records analyzed)*
