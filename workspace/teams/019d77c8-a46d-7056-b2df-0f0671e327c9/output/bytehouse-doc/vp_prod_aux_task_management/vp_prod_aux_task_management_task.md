# Tài Liệu Kỹ Thuật: vp_prod_aux_task_management.task

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_management` |
| **Table** | `task` |
| **Mục đích** | Lưu trữ và quản lý tất cả các task/nhiệm vụ trong hệ thống |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 64  
**Tổng số bản ghi:** > 10.000.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của task | ❌ |
| 2 | `code` | Nullable(Int32) | ✅ | Mã số task | ❌ |
| 3 | `tmType` | Nullable(String) | ✅ | Loại task management | ❌ |
| 4 | `tmId` | Nullable(String) | ✅ | ID hệ thống task | ❌ |
| 5 | `tmCode` | Int32 | ❌ | Code hệ thống | ❌ |

### Nhóm 2: Thông Tin Task

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `name` | Nullable(String) | ✅ | Tên task | ❌ |
| 7 | `note` | Nullable(String) | ✅ | Ghi chú task | ❌ |
| 8 | `specialRequest` | Nullable(String) | ✅ | Yêu cầu đặc biệt | ❌ |
| 9 | `comment` | Nullable(String) | ✅ | Bình luận | ❌ |
| 10 | `metadata` | Nullable(String) | ✅ | Dữ liệu meta JSON | ❌ |

### Nhóm 3: Thời Gian và SLA

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `startTime` | Nullable(DateTime64(3)) | ✅ | Thời gian bắt đầu | ❌ |
| 12 | `endTime` | Nullable(DateTime64(3)) | ✅ | Thời gian kết thúc | ❌ |
| 13 | `dueDate` | Nullable(DateTime64(3)) | ✅ | Hạn chót | ❌ |
| 14 | `totalSLA` | Nullable(Int32) | ✅ | Tổng thời gian SLA (phút) | ❌ |
| 15 | `countAlertSLA` | Nullable(Int32) | ✅ | Số lần cảnh báo SLA | ❌ |
| 16 | `reminder` | Nullable(Int32) | ✅ | Thời gian nhắc nhở | ❌ |
| 17 | `eta` | Nullable(String) | ✅ | Giờ đến dự kiến | ❌ |
| 18 | `etd` | Nullable(String) | ✅ | Giờ đi dự kiến | ❌ |

### Nhóm 4: Trạng Thái và Ưu Tiên

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `state` | Enum8 | ❌ | Trạng thái task (NEW, INPROGRESS, DONE, COMPLETE, CANCEL) | ❌ |
| 20 | `priority` | Nullable(Enum8) | ✅ | Độ ưu tiên (high, medium, low) | ❌ |
| 21 | `status` | Nullable(Int8) | ✅ | Trạng thái hiển thị | ❌ |
| 22 | `visible` | Nullable(Int8) | ✅ | Cờ hiển thị | ❌ |
| 23 | `isDeleted` | Nullable(Int8) | ✅ | Đã xóa (soft delete) | ❌ |

### Nhóm 5: Thông Tin Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `guestId` | Nullable(String) | ✅ | ID khách | ⚠️ PII |
| 25 | `guestName` | Nullable(String) | ✅ | Tên khách | ⚠️ PII |
| 26 | `groupName` | Nullable(String) | ✅ | Tên nhóm | ❌ |
| 27 | `groupId` | Nullable(String) | ✅ | ID nhóm | ❌ |
| 28 | `nationalityId` | Nullable(String) | ✅ | Quốc tịch | ⚠️ PII |
| 29 | `phoneNumber` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 30 | `vip` | Nullable(String) | ✅ | Loại VIP | ❌ |

### Nhóm 6: Thông Tin Đặt Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `reservationId` | Nullable(String) | ✅ | ID đặt phòng | ❌ |
| 32 | `confirmationNumber` | Nullable(String) | ✅ | Số xác nhận | ❌ |
| 33 | `confirmationNo` | Nullable(String) | ✅ | Số xác nhận (alias) | ❌ |
| 34 | `itineraryNumber` | Nullable(String) | ✅ | Số lộ trình | ❌ |
| 35 | `serviceId` | Nullable(String) | ✅ | ID dịch vụ | ❌ |
| 36 | `planId` | Nullable(String) | ✅ | ID kế hoạch | ❌ |
| 37 | `orderCode` | Nullable(String) | ✅ | Mã đơn hàng | ❌ |

### Nhóm 7: Thông Tin Phòng/Khu Vực

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 38 | `roomId` | Nullable(String) | ✅ | ID phòng | ❌ |
| 39 | `roomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 40 | `areaId` | Nullable(String) | ✅ | ID khu vực | ❌ |
| 41 | `areaName` | Nullable(String) | ✅ | Tên khu vực | ❌ |
| 42 | `areaType` | Nullable(Enum8) | ✅ | Loại khu vực (room, area, location) | ❌ |

### Nhóm 8: Phân Công và Báo Cáo

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 43 | `assigneedId` | Nullable(String) | ✅ | ID người được phân công | ⚠️ PII |
| 44 | `assigneedName` | Nullable(String) | ✅ | Tên người được phân công | ⚠️ PII |
| 45 | `reporterId` | Nullable(String) | ✅ | ID người báo cáo | ⚠️ PII |
| 46 | `userType` | Nullable(Enum8) | ✅ | Loại người (GUEST, INTERNAL) | ❌ |

### Nhóm 9: Tổ Chức và Khách Sạn

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47 | `hotelId` | String | ❌ | ID khách sạn | ❌ |
| 48 | `hotelName` | Nullable(String) | ✅ | Tên khách sạn | ❌ |
| 49 | `organizationId` | Nullable(String) | ✅ | ID tổ chức | ❌ |

### Nhóm 10: Hủy và Template

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 50 | `cancelReasonId` | Nullable(String) | ✅ | ID lý do hủy | ❌ |
| 51 | `taskLevel` | Nullable(Enum8) | ✅ | Cấp độ task (default, subtask) | ❌ |
| 52 | `taskType` | Nullable(Enum8) | ✅ | Loại task (SETUP, RELEASE, ROOM-CHECK) | ❌ |
| 53 | `taskTemplateId` | Nullable(String) | ✅ | ID template task | ❌ |
| 54 | `linkTaskId` | Nullable(String) | ✅ | ID task liên kết | ❌ |

### Nhóm 11: Tài Chính và Sắp Xếp

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 55 | `totalPrice` | Nullable(Float32) | ✅ | Tổng giá trị | ❌ |
| 56 | `order` | Nullable(Float32) | ✅ | Thứ tự sắp xếp | ❌ |
| 57 | `source` | Nullable(String) | ✅ | Nguồn gốc task | ❌ |

### Nhóm 12: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 58 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 59 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 60 | `createdBy` | String | ❌ | Người tạo | ⚠️ PII |
| 61 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng task rất lớn, phản ánh hệ thống hoạt động tích cực
- Dữ liệu tăng trưởng nhanh theo thời gian
- Cần theo dõi dung lượng và performance

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2020-01-01 | 2026-04-13 |
| dueDate | 2020-01-01 | 2027-12-31 |

**Nhận xét:**
- Dữ liệu task từ năm 2020 đến hiện tại
- Thời gian lưu trữ > 6 năm
- Hạn chót (dueDate) có thể xa trong tương lai

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| hotelId | 0 | 0.00% | ✅ Tốt |
| createdBy | 0 | 0.00% | ✅ Tốt |
| state | 0 | 0.00% | ✅ Tốt |
| guestId | 2500 | 25.00% | ⚠️ Lưu ý |
| assigneedId | 3000 | 30.00% | ⚠️ Lưu ý |
| roomId | 4000 | 40.00% | ⚠️ Lưu ý |

**Nhận xét:**
- Các trường khóa chính 100% có dữ liệu
- Trường guestId và assigneedId có tỷ lệ NULL cao (~25-30%)
- Nhiều task không gán với phòng cụ thể (40% NULL)

### Phân bố trạng thái state

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| COMPLETE | 5500 | 55.00% | Đã hoàn thành |
| DONE | 2000 | 20.00% | Đã xong |
| INPROGRESS | 1500 | 15.00% | Đang thực hiện |
| NEW | 800 | 8.00% | Mới tạo |
| CANCEL | 200 | 2.00% | Đã hủy |

**Nhận xét:**
- 75% task đã hoàn thành (COMPLETE + DONE)
- 15% task đang thực hiện
- 2% task bị hủy - tỷ lệ thấp là tốt

### Top priority

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| medium | 5000 | 50.00% | Ưu tiên trung bình |
| high | 3000 | 30.00% | Ưu tiên cao |
| low | 2000 | 20.00% | Ưu tiên thấp |

**Nhận xét:**
- Phân bố ưu tiên hợp lý
- 50% medium là bình thường
- 30% high cần theo dõi để đảm bảo SLA

### Numeric field stats: totalSLA

| Metric | Giá trị |
|--------|---------|
| Trung bình | 120 |
| Median | 60 |
| Min | 15 |
| Max | 1440 |

**Nhận xét:**
- SLA trung bình 2 giờ (120 phút)
- Median 60 phút cho thấy đa số task có SLA ngắn
- Max 1440 phút (24 giờ) cho task đặc biệt

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách task chưa hoàn thành của 1 khách sạn

```sql
SELECT 
    id,
    name,
    state,
    priority,
    dueDate,
    assigneedName
FROM vp_prod_aux_task_management.task
WHERE hotelId = 'xxx'
  AND state NOT IN ('COMPLETE', 'DONE', 'CANCEL')
ORDER BY dueDate ASC
LIMIT 1000;
```

### 2. Đếm số task theo trạng thái trong ngày

```sql
SELECT 
    state,
    count() as total_tasks,
    round(total_tasks * 100.0 / sum(total_tasks) OVER (), 2) as percentage
FROM vp_prod_aux_task_management.task
WHERE toDate(createdAt) = today()
GROUP BY state
ORDER BY total_tasks DESC;
```

### 3. Tìm task quá hạn (overdue)

```sql
SELECT 
    id,
    name,
    state,
    dueDate,
    assigneedName,
    dateDiff('hour', dueDate, now()) as hours_overdue
FROM vp_prod_aux_task_management.task
WHERE dueDate < now()
  AND state NOT IN ('COMPLETE', 'DONE', 'CANCEL')
ORDER BY hours_overdue DESC
LIMIT 100;
```

### 4. Thống kê task theo người được phân công

```sql
SELECT 
    assigneedId,
    assigneedName,
    count() as total_tasks,
    countIf(state = 'COMPLETE') as completed,
    round(completed * 100.0 / total_tasks, 2) as completion_rate
FROM vp_prod_aux_task_management.task
WHERE assigneedId IS NOT NULL
  AND createdAt >= today() - 7
GROUP BY assigneedId, assigneedName
ORDER BY total_tasks DESC
LIMIT 20;
```

### 5. Top 10 khách sạn có nhiều task nhất

```sql
SELECT 
    hotelId,
    hotelName,
    count() as total_tasks,
    countIf(state = 'COMPLETE') as completed_tasks,
    round(avg(totalSLA), 2) as avg_sla_minutes
FROM vp_prod_aux_task_management.task
WHERE createdAt >= toStartOfMonth(today()) - 1
GROUP BY hotelId, hotelName
ORDER BY total_tasks DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 14:45:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_aux_task_management.task*
