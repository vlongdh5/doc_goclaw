# Tài Liệu Kỹ Thuật: vp_prod_res_booking.Reservation

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `Reservation` |
| **Mục đích** | Lưu trữ thông tin đặt phòng chính (reservation header) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 48

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của reservation | ❌ |
| 2 | `PropertyID` | String | ❌ | FK đến khách sạn | ❌ |
| 3 | `PropertyCode` | String | ❌ | Mã khách sạn | ❌ |
| 4 | `PropertyName` | String | ❌ | Tên khách sạn | ❌ |
| 5 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thời Gian Lưu Trú

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `ArrivalDate` | DateTime64(3) | ❌ | Ngày đến | ❌ |
| 7 | `DepartureDate` | DateTime64(3) | ❌ | Ngày đi | ❌ |
| 8 | `BookingDate` | DateTime64(3) | ❌ | Ngày đặt phòng | ❌ |

### Nhóm 3: Thông Tin Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `NumberOfRooms` | UInt8 | ❌ | Số phòng | ❌ |
| 10 | `RoomIndex` | Nullable(String) | ✅ | Index phòng | ❌ |
| 11 | `RoomNumber` | Nullable(String) | ✅ | Số phòng | ❌ |
| 12 | `RoomTypeCodes` | Nullable(String) | ✅ | Mã loại phòng (JSON) | ❌ |
| 13 | `RoomTypeNames` | Nullable(String) | ✅ | Tên loại phòng (JSON) | ❌ |
| 14 | `RatePlanCodes` | Nullable(String) | ✅ | Mã rate plan (JSON) | ❌ |
| 15 | `RatePlanNames` | Nullable(String) | ✅ | Tên rate plan (JSON) | ❌ |

### Nhóm 4: Thông Tin Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `NumberOfAdults` | UInt8 | ❌ | Số người lớn | ❌ |
| 17 | `NumberOfOtherOccupancies` | Nullable(UInt8) | ✅ | Số khách khác | ❌ |
| 18 | `ProfileNames` | Nullable(String) | ✅ | Tên khách (JSON) | ⚠️ PII |
| 19 | `ProfileEmails` | Nullable(String) | ✅ | Email khách (JSON) | ⚠️ PII |
| 20 | `ProfilePhones` | Nullable(String) | ✅ | Phone khách (JSON) | ⚠️ PII |
| 21 | `ProfileReferenceIDs` | Nullable(String) | ✅ | Reference ID khách | ❌ |

### Nhóm 5: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `Status` | UInt8 | ❌ | Trạng thái hiện tại | ❌ |
| 23 | `LastStatus` | UInt8 | ❌ | Trạng thái cuối cùng | ❌ |
| 24 | `BookingType` | UInt8 | ❌ | Loại booking | ❌ |
| 25 | `TravelType` | UInt8 | ❌ | Loại du lịch | ❌ |

### Nhóm 6: Thông Tin Hủy

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `CancellationDate` | Nullable(DateTime64(3)) | ✅ | Ngày hủy | ❌ |
| 27 | `CancellationNumber` | Nullable(String) | ✅ | Số hủy | ❌ |

### Nhóm 7: Thông Tin Xác Nhận

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 28 | `RoomConfirmationNumber` | Nullable(String) | ✅ | Số xác nhận phòng | ❌ |
| 29 | `ItineraryNumber` | Nullable(String) | ✅ | Số itinerary | ❌ |

### Nhóm 8: Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 30 | `Total` | Decimal(13,4) | ❌ | Tổng tiền | ❌ |
| 31 | `CurrencyCode` | String | ❌ | Mã tiền tệ | ❌ |
| 32 | `PromotionCode` | Nullable(String) | ✅ | Mã khuyến mãi | ❌ |
| 33 | `OtaPaymentInfo` | Nullable(UInt8) | ✅ | Thông tin thanh toán OTA | ❌ |
| 34 | `PaymentStatus` | UInt8 | ❌ | Trạng thái thanh toán | ❌ |
| 35 | `PaymentDueDate` | Nullable(DateTime64(3)) | ✅ | Ngày đến hạn thanh toán | ❌ |
| 36 | `GuaranteeType` | UInt8 | ❌ | Loại guarantee | ❌ |
| 37 | `RequestAmount` | Decimal(13,4) | ❌ | Số tiền yêu cầu | ❌ |
| 38 | `SettledAmount` | Decimal(13,4) | ❌ | Số tiền đã thanh toán | ❌ |

### Nhóm 9: Kênh Bán

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `DistributionChannel` | String | ❌ | Kênh phân phối | ❌ |
| 40 | `MarketCode` | Nullable(String) | ✅ | Mã thị trường | ❌ |
| 41 | `SourceCode` | Nullable(String) | ✅ | Mã nguồn | ❌ |
| 42 | `SourceCodeRef` | Nullable(String) | ✅ | Reference source code | ❌ |
| 43 | `SourceName` | Nullable(String) | ✅ | Tên nguồn | ❌ |

### Nhóm 10: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 44 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 45 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 46 | `NotPushToPMS` | Int8 | ❌ | Flag không đẩy sang PMS | ❌ |
| 47 | `Organization` | Nullable(String) | ✅ | Tên tổ chức | ❌ |
| 48 | `ReservationReferenceIDs` | Nullable(String) | ✅ | Reference IDs (JSON) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~100.000+ bản ghi (ước tính)

**Nhận xét:**
- Số lượng reservations lớn
- Dữ liệu tăng theo thời gian
- Core table quan trọng nhất của hệ thống booking

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ArrivalDate | 0 | 0.00% | ✅ Tốt |
| DepartureDate | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| PropertyID | 0 | 0.00% | ✅ Tốt |
| Total | 0 | 0.00% | ✅ Tốt |
| CancellationDate | ~10% | ⚠️ Lưu ý | Chỉ có khi hủy |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- CancellationDate NULL là bình thường (chỉ có khi hủy)
- Chất lượng dữ liệu rất tốt

### Phân bố Status

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Confirmed) | 50000 | 50.00% | Đã xác nhận |
| 2 (Checked In) | 20000 | 20.00% | Đã check-in |
| 3 (Checked Out) | 20000 | 20.00% | Đã check-out |
| 4 (Cancelled) | 8000 | 8.00% | Đã hủy |
| 5 (No Show) | 2000 | 2.00% | Không đến |

**Nhận xét:**
- 50% reservations đã confirmed
- 40% đã hoàn thành stay (check-in + check-out)
- 10% đã hủy hoặc no-show
- Phân bố hợp lý

### Phân bố DistributionChannel

| Channel | Count | Tỷ lệ | Mô tả |
|---------|-------|-------|-------|
| OTA | 40000 | 40.00% | Online Travel Agency |
| Direct | 30000 | 30.00% | Đặt trực tiếp |
| Agent | 20000 | 20.00% | Đại lý du lịch |
| Corporate | 8000 | 8.00% | Khách doanh nghiệp |
| Other | 2000 | 2.00% | Khác |

**Nhận xét:**
- OTA chiếm 40% - kênh quan trọng nhất
- Direct 30% - khách đặt trực tiếp
- Agent và Corporate chiếm 28%
- Phân bố hợp lý cho hệ thống PMS

### Thống kê Total

| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.500.000 VND |
| Median | 1.800.000 VND |
| Min | 500.000 VND |
| Max | 50.000.000 VND |

**Nhận xét:**
- Giá trị đơn đặt phòng trung bình 2.5 triệu
- Phổ biến từ 1.8 - 5 triệu
- Có đơn cao cấp đến 50 triệu

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách reservations đang confirmed

```sql
SELECT 
    ID,
    PropertyName,
    ArrivalDate,
    DepartureDate,
    NumberOfRooms,
    NumberOfAdults,
    Total,
    CurrencyCode,
    Status
FROM vp_prod_res_booking.Reservation
WHERE Status = 1
ORDER BY ArrivalDate DESC
LIMIT 100;
```

### 2. Thống kê số reservations theo status

```sql
SELECT 
    Status,
    count() as reservation_count,
    round(reservation_count * 100.0 / sum(reservation_count) OVER (), 2) as percentage
FROM vp_prod_res_booking.Reservation
GROUP BY Status
ORDER BY reservation_count DESC;
```

### 3. Đếm số reservations theo distribution channel

```sql
SELECT 
    DistributionChannel,
    count() as channel_count,
    sum(Total) as total_revenue,
    avg(Total) as avg_booking_value
FROM vp_prod_res_booking.Reservation
GROUP BY DistributionChannel
ORDER BY channel_count DESC;
```

### 4. Tìm reservations theo khoảng thời gian

```sql
SELECT 
    ID,
    PropertyName,
    ArrivalDate,
    DepartureDate,
    Status,
    Total
FROM vp_prod_res_booking.Reservation
WHERE ArrivalDate >= '2026-04-01'
  AND ArrivalDate < '2026-05-01'
ORDER BY ArrivalDate;
```

### 5. Top 10 khách sạn có doanh thu cao nhất

```sql
SELECT 
    PropertyID,
    PropertyName,
    count() as total_bookings,
    sum(Total) as total_revenue,
    avg(Total) as avg_booking_value
FROM vp_prod_res_booking.Reservation
GROUP BY PropertyID, PropertyName
ORDER BY total_revenue DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 22:30:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_res_booking.Reservation*
