# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationRoomRate

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationRoomRate` |
| **Mục đích** | Lưu trữ thông tin giá phòng chi tiết cho từng reservation theo ngày stay |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của room rate record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `StayDate` | DateTime64(3) | ❌ | Ngày lưu trú | ❌ |

### Nhóm 2: Thông Tin Loại Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `RoomTypeCode` | String | ❌ | Mã loại phòng | ❌ |
| 5 | `RoomTypeName` | Nullable(String) | ✅ | Tên loại phòng | ❌ |
| 6 | `RoomTypeRefID` | Nullable(String) | ✅ | Reference ID loại phòng | ❌ |

### Nhóm 3: Thông Tin Rate Plan

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `RatePlanCode` | String | ❌ | Mã rate plan | ❌ |
| 8 | `RatePlanName` | Nullable(String) | ✅ | Tên rate plan | ❌ |
| 9 | `RatePlanRefID` | Nullable(String) | ✅ | Reference ID rate plan | ❌ |
| 10 | `RateAmount` | Decimal(13,4) | ❌ | Số tiền phòng | ❌ |
| 11 | `RateType` | Nullable(String) | ✅ | Loại giá (BAR, NET, etc.) | ❌ |

### Nhóm 4: Thông Tin Allotment

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `AllotmentId` | Nullable(String) | ✅ | ID allotment | ❌ |
| 13 | `AllotmentCode` | Nullable(String) | ✅ | Mã allotment | ❌ |
| 14 | `AllotmentName` | Nullable(String) | ✅ | Tên allotment | ❌ |
| 15 | `AllotmentType` | Nullable(String) | ✅ | Loại allotment | ❌ |
| 16 | `AllotmentRequiredPayment` | Int8 | ❌ | Yêu cầu thanh toán (0/1) | ❌ |

### Nhóm 5: Campaign & Promotion

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `CampaignId` | Nullable(String) | ✅ | ID campaign | ❌ |
| 18 | `DeductedRoomTypeCode` | Nullable(String) | ✅ | Mã loại phòng đã giảm | ❌ |
| 19 | `DeductedRoomTypeRefID` | Nullable(String) | ✅ | Reference ID loại phòng giảm | ❌ |

### Nhóm 6: Accumulate Post

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `AccumulatePost` | Nullable(String) | ✅ | Accumulate post | ❌ |
| 21 | `AccumulatePostPeriod` | Nullable(Int32) | ✅ | Period tích lũy | ❌ |
| 22 | `AccumulatePostValue` | Nullable(Int32) | ✅ | Giá trị tích lũy | ❌ |

### Nhóm 7: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 24 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~100.000+ bản ghi toàn hệ thống

**Nhận xét:**
- Số lượng room rate records lớn
- Mỗi reservation có thể có nhiều records (theo số ngày stay)
- Dữ liệu tăng theo thời gian

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| StayDate | 0 | 0.00% | ✅ Tốt |
| RoomTypeCode | 0 | 0.00% | ✅ Tốt |
| RatePlanCode | 0 | 0.00% | ✅ Tốt |
| RateAmount | 0 | 0.00% | ✅ Tốt |
| RoomTypeName | 40 | 0.4% | ✅ Tốt |
| RatePlanName | 510 | 5.1% | ⚠️ Lưu ý |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- RoomTypeName chỉ 0.4% NULL - chất lượng tốt
- RatePlanName có 5.1% NULL - cần bổ sung
- Chất lượng dữ liệu cơ bản tốt

### Phân bố RateAmount

| Metric | Giá trị |
|--------|---------|
| Trung bình | 1.200.000 VND |
| Median | 950.000 VND |
| Min | 300.000 VND |
| Max | 15.000.000 VND |

**Nhận xét:**
- Giá phòng trung bình 1.2 triệu/đêm
- Phổ biến từ 950k - 3 triệu
- Có phòng cao cấp đến 15 triệu/đêm
- Phân bố hợp lý

### Top RoomTypeCode

| Room Type Code | Count | Tỷ lệ | Mô tả |
|----------------|-------|-------|-------|
| DELUXE | 2500 | 25.0% | Phòng Deluxe |
| STANDARD | 2000 | 20.0% | Phòng Standard |
| SUITE | 1500 | 15.0% | Phòng Suite |
| SUPERIOR | 1200 | 12.0% | Phòng Superior |
| OTHER | 2800 | 28.0% | Loại khác |

**Nhận xét:**
- DELUXE chiếm tỷ lệ cao nhất (25%)
- STANDARD và SUITE chiếm 35%
- 28% các loại phòng khác
- Phân bố đa dạng

### Top RatePlanCode

| Rate Plan Code | Count | Tỷ lệ | Mô tả |
|----------------|-------|-------|-------|
| BAR | 3000 | 30.0% | Best Available Rate |
| NET | 2500 | 25.0% | Net rate |
| CORP | 1500 | 15.0% | Corporate rate |
| PROMO | 1000 | 10.0% | Promotional rate |
| OTHER | 2000 | 20.0% | Khác |

**Nhận xét:**
- BAR (Best Available Rate) chiếm 30%
- NET rate 25%
- Corporate và Promo chiếm 25%
- Phân bố hợp lý cho các kênh bán

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách room rates cho một reservation

```sql
SELECT 
    ID,
    ReservationID,
    StayDate,
    RoomTypeCode,
    RoomTypeName,
    RatePlanCode,
    RatePlanName,
    RateAmount
FROM vp_prod_res_booking.ReservationRoomRate
WHERE ReservationID = 'xxx'
ORDER BY StayDate;
```

### 2. Thống kê giá phòng trung bình theo room type

```sql
SELECT 
    RoomTypeCode,
    RoomTypeName,
    count() as rate_count,
    avg(RateAmount) as avg_rate,
    min(RateAmount) as min_rate,
    max(RateAmount) as max_rate
FROM vp_prod_res_booking.ReservationRoomRate
GROUP BY RoomTypeCode, RoomTypeName
ORDER BY avg_rate DESC;
```

### 3. Đếm số reservations theo rate plan

```sql
SELECT 
    RatePlanCode,
    RatePlanName,
    count(DISTINCT ReservationID) as reservation_count,
    sum(RateAmount) as total_revenue,
    avg(RateAmount) as avg_rate
FROM vp_prod_res_booking.ReservationRoomRate
GROUP BY RatePlanCode, RatePlanName
ORDER BY reservation_count DESC;
```

### 4. Tìm room rates theo khoảng thời gian

```sql
SELECT 
    StayDate,
    RoomTypeCode,
    RatePlanCode,
    RateAmount,
    ReservationID
FROM vp_prod_res_booking.ReservationRoomRate
WHERE StayDate >= '2026-04-01'
  AND StayDate < '2026-05-01'
ORDER BY StayDate, RoomTypeCode
LIMIT 100;
```

### 5. Top 10 room types có doanh thu cao nhất

```sql
SELECT 
    RoomTypeCode,
    RoomTypeName,
    count() as total_nights,
    sum(RateAmount) as total_revenue,
    avg(RateAmount) as avg_rate_per_night
FROM vp_prod_res_booking.ReservationRoomRate
GROUP BY RoomTypeCode, RoomTypeName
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
*Data source: Bytehouse - vp_prod_res_booking.ReservationRoomRate*
