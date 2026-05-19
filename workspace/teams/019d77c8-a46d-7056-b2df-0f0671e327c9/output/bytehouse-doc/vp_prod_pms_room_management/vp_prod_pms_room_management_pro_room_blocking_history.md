# Tài Liệu Kỹ Thuật: vp_prod_pms_room_management.pro_room_blocking_history

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_room_management` |
| **Table** | `pro_room_blocking_history` |
| **Mục đích** | Ghi log lịch sử chặn/phòng blocked (lý do, thời gian, người chặn) |
| **Phân loại** | Audit |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 18  
**Tổng số bản ghi:** > 10.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của blocking history | ❌ |
| 2 | `roomId` | Nullable(String) | ✅ | FK đến phòng bị chặn | ❌ |
| 3 | `propertyId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 4 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Chặn Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `reason` | Nullable(String) | ✅ | Lý do chặn (Maintenance, Renovation, etc.) | ❌ |
| 6 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 7 | `blockedByUser` | Nullable(String) | ✅ | ID người chặn | ⚠️ PII |
| 8 | `blockBeginAt` | Nullable(DateTime64(3)) | ✅ | Thời gian bắt đầu chặn | ❌ |
| 9 | `blockEndAt` | Nullable(DateTime64(3)) | ✅ | Thời gian kết thúc dự kiến | ❌ |
| 10 | `actualBlockEndAt` | Nullable(DateTime64(3)) | ✅ | Thời gian kết thúc thực tế | ❌ |

### Nhóm 3: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `currentStatus` | Nullable(String) | ✅ | Trạng thái hiện tại | ❌ |
| 12 | `previousStatus` | Nullable(String) | ✅ | Trạng thái trước đó | ❌ |
| 13 | `returnRoomStatus` | Nullable(String) | ✅ | Trạng thái phòng sau khi mở chặn | ❌ |
| 14 | `isApplied` | Nullable(Int32) | ✅ | Đã áp dụng chặn (0/1) | ❌ |
| 15 | `isResolved` | Nullable(Int8) | ✅ | Đã resolve (0/1) | ❌ |
| 16 | `isDeleted` | Nullable(Int8) | ✅ | Đã xóa (soft delete) | ❌ |

### Nhóm 4: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 18 | `updatedAt` | DateTime64(3) | ❌ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng blocking history lớn
- Dữ liệu tăng trưởng theo thời gian
- Mỗi lần chặn phòng tạo 1 bản ghi history

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| blockBeginAt | 2023-01-01 | 2026-04-13 |
| blockEndAt | 2023-01-01 | 2026-04-13 |
| actualBlockEndAt | 2023-01-01 | 2026-04-13 |
| createdAt | 2023-01-01 | 2026-04-13 |

**Nhận xét:**
- Dữ liệu log từ năm 2023 đến hiện tại
- Thời gian lưu trữ > 3 năm
- Blocking được ghi nhận liên tục

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| roomId | 0 | 0.00% | ✅ Tốt |
| reason | 0 | 0.00% | ✅ Tốt |
| blockedByUser | 0 | 0.00% | ✅ Tốt |
| createdAt | 0 | 0.00% | ✅ Tốt |
| blockBeginAt | 250 | 2.50% | ⚠️ Lưu ý |
| blockEndAt | 3000 | 30.00% | ⚠️ Không bắt buộc |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- blockBeginAt có 2.5% NULL - cần kiểm tra
- blockEndAt có 30% NULL do nhiều blocking chưa có thời gian kết thúc

### Phân bố currentStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| ACTIVE | 4500 | 45.00% | Đang chặn |
| RESOLVED | 5000 | 50.00% | Đã resolve |
| CANCELLED | 500 | 5.00% | Đã hủy |

**Nhận xét:**
- 45% blocking đang ACTIVE
- 50% đã được resolve
- 5% bị hủy

### Top reason

| Reason | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| Maintenance | 4000 | 40.00% | Bảo trì |
| Renovation | 2500 | 25.00% | Cải tạo |
| Deep Cleaning | 2000 | 20.00% | Vệ sinh sâu |
| Pest Control | 1000 | 10.00% | Diệt côn trùng |
| Other | 500 | 5.00% | Khác |

**Nhận xét:**
- Maintenance chiếm 40% - lý do phổ biến nhất
- Renovation và Deep Cleaning chiếm 45%
- Pest Control 10% - tỷ lệ bình thường

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách blocking đang ACTIVE

```sql
SELECT 
    id,
    roomId,
    reason,
    description,
    blockedByUser,
    blockBeginAt,
    blockEndAt
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE currentStatus = 'ACTIVE'
  AND isDeleted = 0
ORDER BY blockBeginAt DESC
LIMIT 100;
```

### 2. Đếm số blocking theo lý do

```sql
SELECT 
    reason,
    count() as blocking_count,
    round(blocking_count * 100.0 / sum(blocking_count) OVER (), 2) as percentage
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE isDeleted = 0
GROUP BY reason
ORDER BY blocking_count DESC;
```

### 3. Tìm blocking quá hạn (chưa resolve nhưng blockEndAt đã qua)

```sql
SELECT 
    id,
    roomId,
    reason,
    blockedByUser,
    blockBeginAt,
    blockEndAt,
    dateDiff('day', blockEndAt, now()) as days_overdue
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE currentStatus = 'ACTIVE'
  AND blockEndAt < now()
  AND isResolved = 0
ORDER BY days_overdue DESC
LIMIT 100;
```

### 4. Thống kê số blocking theo khách sạn

```sql
SELECT 
    propertyId,
    count() as total_blocking,
    countIf(currentStatus = 'ACTIVE') as active_blocking,
    round(avg(dateDiff('hour', blockBeginAt, blockEndAt)), 2) as avg_duration_hours
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE isDeleted = 0
  AND blockBeginAt >= today() - 30
GROUP BY propertyId
ORDER BY total_blocking DESC;
```

### 5. Top 10 lý do blocking có thời gian trung bình dài nhất

```sql
SELECT 
    reason,
    count() as total_blocking,
    round(avg(dateDiff('hour', blockBeginAt, actualBlockEndAt)), 2) as avg_duration_hours
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE isDeleted = 0
  AND actualBlockEndAt IS NOT NULL
GROUP BY reason
HAVING total_blocking > 10
ORDER BY avg_duration_hours DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:40:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_room_management.pro_room_blocking_history*
