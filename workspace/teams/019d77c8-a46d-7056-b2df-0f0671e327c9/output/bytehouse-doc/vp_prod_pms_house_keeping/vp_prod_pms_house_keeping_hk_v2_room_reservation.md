# Tài Liệu Kỹ Thuật: vp_prod_pms_house_keeping.hk_v2_room_reservation

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Table** | `hk_v2_room_reservation` |
| **Mục đích** | Lưu trữ thông tin đặt phòng liên quan đến Housekeeping để theo dõi trạng thái phòng theo reservation |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của room reservation HK | ❌ |
| 2 | `propertyId` | String | ❌ | FK đến khách sạn | ❌ |
| 3 | `organizationId` | String | ❌ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Reservation

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `reservationId` | Nullable(String) | ✅ | FK đến reservation | ❌ |
| 5 | `reservationStatus` | Nullable(String) | ✅ | Trạng thái đặt phòng | ❌ |
| 6 | `roomReservationStatus` | Nullable(String) | ✅ | Trạng thái đặt phòng theo phòng | ❌ |
| 7 | `confirmationNumber` | Nullable(String) | ✅ | Số xác nhận đặt phòng | ❌ |
| 8 | `confirmationStatus` | Nullable(String) | ✅ | Trạng thái xác nhận | ❌ |

### Nhóm 3: Thời Gian Lưu Trú

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tá Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `arrivalDate` | Nullable(Date32) | ✅ | Ngày đến | ❌ |
| 10 | `departureDate` | Nullable(Date32) | ✅ | Ngày đi | ❌ |

### Nhóm 4: Thông Tin Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `guestName` | Nullable(String) | ✅ | Tên khách | ⚠️ PII |
| 12 | `guestNationality` | Nullable(String) | ✅ | Quốc tịch khách | ⚠️ PII |
| 13 | `guestGender` | Nullable(String) | ✅ | Giới tính khách | ⚠️ PII |
| 14 | `guestVip` | Nullable(Int8) | ✅ | Là khách VIP (0/1) | ❌ |
| 15 | `guestVipLevel` | Nullable(String) | ✅ | Cấp độ VIP | ❌ |

### Nhóm 5: Thông Tin Phòng và Yêu Cầu

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `roomId` | Nullable(String) | ✅ | FK đến phòng | ❌ |
| 17 | `actionType` | Nullable(String) | ✅ | Loại hành động | ❌ |
| 18 | `comment` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 19 | `specialRequests` | Nullable(String) | ✅ | Yêu cầu đặc biệt (JSON) | ❌ |

### Nhóm 6: Số Lượng Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `numOfAdult` | Nullable(Int8) | ✅ | Số người lớn | ❌ |
| 21 | `numOfChild` | Nullable(Int8) | ✅ | Số trẻ em | ❌ |
| 22 | `numOfInfant` | Nullable(Int8) | ✅ | Số trẻ sơ sinh | ❌ |

### Nhóm 7: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 24 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~50.000+ bản ghi (ước tính từ dữ liệu mẫu)

**Nhận xét:**
- Bảng ghi nhận thông tin reservation cho mục đích HK
- Số lượng bản ghi lớn do lưu trữ lịch sử
- Dữ liệu được cập nhật khi có thay đổi reservation

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| propertyId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| reservationId | 6520 | 65.20% | ⚠️ Cao |
| arrivalDate | 6400 | 64.00% | ⚠️ Cao |
| departureDate | 6400 | 64.00% | ⚠️ Cao |
| roomId | 500 | 5.00% | ✅ Tốt |
| reservationStatus | 10 | 0.10% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- reservationId, arrivalDate, departureDate có tỷ lệ NULL cao (~65%)
- Điều này cho thấy nhiều bản ghi không gắn với reservation cụ thể
- Có thể là dữ liệu dự phòng hoặc lịch sử đã xóa

### Phân bố reservationStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| NotReserved | 8704 | 87.04% | Chưa đặt |
| StayOver | 491 | 4.91% | Ở lại |
| DueOut | 395 | 3.95% | Đến hạn đi |
| Arrival | 209 | 2.09% | Đến |
| Arrived | 85 | 0.85% | Đã đến |
| Others | 116 | 1.16% | Trạng thái khác |

**Nhận xét:**
- 87% chưa có đặt phòng (NotReserved)
- 4.9% đang ở lại (StayOver)
- 3.95% đến hạn check-out (DueOut)
- 2.09% đang check-in (Arrival)
- Phân bố phản ánh trạng thái phòng thực tế

### Phân bố confirmationStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| Checkout | 1952 | 57.30% | Đã check-out |
| Inhouse | 898 | 26.33% | Đang ở |
| Reserved | 531 | 15.57% | Đã đặt |
| Canceled | 52 | 1.53% | Đã hủy |
| Noshow | 41 | 1.20% | Không đến |

**Nhận xét:**
- 57.3% đã check-out
- 26.3% đang ở trong khách sạn
- 15.6% đã đặt chưa đến
- 2.7% đã hủy hoặc không đến
- Tỷ lệ NULL cao (65.2%) cần lưu ý

### Thống kê numOfAdult

| Metric | Giá trị |
|--------|---------|
| Trung bình | 1.8 |
| Median | 2.0 |
| Min | 1 |
| Max | 9 |
| Tỷ lệ NULL | 84.9% |

**Nhận xét:**
- Trung bình 1.8 người lớn/phòng
- Phổ biến nhất là 2 người lớn
- Tỷ lệ NULL cao (84.9%) do nhiều reservation không có thông tin chi tiết

### Phân bố actionType

| Action Type | Count | Tỷ lệ | Mô tả |
|-------------|-------|-------|-------|
| ROOM_RESERVATION_UPDATE | 6085 | 86.2% | Cập nhật đặt phòng |
| NIGHT_AUDIT | 985 | 13.9% | Night audit process |
| RESERVATION_UPDATE | 9 | 0.1% | Cập nhật reservation |
| UNASSIGN_ROOM | 2 | <0.1% | Hủy gán phòng |

**Nhận xét:**
- 86.2% là cập nhật đặt phòng phòng
- 13.9% từ quá trình night audit
- Các action type khác chiếm tỷ lệ rất nhỏ

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách phòng đang có khách (Inhouse)

```sql
SELECT 
    roomId,
    reservationId,
    guestName,
    arrivalDate,
    departureDate,
    numOfAdult,
    numOfChild
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation
WHERE confirmationStatus = 'Inhouse'
  AND propertyId = 'xxx'
ORDER BY departureDate;
```

### 2. Thống kê số phòng theo trạng thái reservation

```sql
SELECT 
    reservationStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percentage
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation
WHERE propertyId = 'xxx'
GROUP BY reservationStatus
ORDER BY room_count DESC;
```

### 3. Tìm khách VIP đang lưu trú

```sql
SELECT 
    roomId,
    guestName,
    guestVipLevel,
    arrivalDate,
    departureDate,
    specialRequests
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation
WHERE guestVip = 1
  AND confirmationStatus = 'Inhouse'
  AND propertyId = 'xxx'
ORDER BY guestVipLevel DESC;
```

### 4. Đếm số khách theo số người lớn

```sql
SELECT 
    numOfAdult,
    count() as reservation_count
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation
WHERE numOfAdult IS NOT NULL
  AND propertyId = 'xxx'
GROUP BY numOfAdult
ORDER BY numOfAdult;
```

### 5. Lấy danh sách phòng đến hạn check-out hôm nay

```sql
SELECT 
    roomId,
    reservationId,
    guestName,
    departureDate,
    confirmationStatus
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation
WHERE departureDate = TODAY()
  AND confirmationStatus != 'Checkout'
  AND propertyId = 'xxx'
ORDER BY roomId;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:20:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_house_keeping.hk_v2_room_reservation*
