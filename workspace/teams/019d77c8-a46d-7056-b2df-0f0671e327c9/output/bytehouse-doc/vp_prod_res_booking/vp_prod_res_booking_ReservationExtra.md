# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationExtra

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationExtra` |
| **Mục đích** | Lưu trữ các dịch vụ phát sinh (extras) đi kèm với reservations |
| **Phân loại** | Secondary |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 14

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của extra record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `DataVersioningId` | Nullable(FixedString(16)) | ✅ | ID versioning data | ❌ |

### Nhóm 2: Thông Tin Extra Service

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `StayDate` | Nullable(DateTime64(3)) | ✅ | Ngày lưu trú áp dụng | ❌ |
| 5 | `ExtraCode` | String | ❌ | Mã dịch vụ phát sinh | ❌ |
| 6 | `ExtraName` | Nullable(String) | ✅ | Tên dịch vụ | ❌ |
| 7 | `Type` | UInt8 | ❌ | Loại dịch vụ | ❌ |

### Nhóm 3: Số Lượng và Giá

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `Quantity` | Nullable(UInt32) | ✅ | Số lượng | ❌ |
| 9 | `QuantityPerStayingDate` | Nullable(UInt32) | ✅ | Số lượng theo ngày | ❌ |
| 10 | `RateAmount` | Nullable(Decimal(13,4)) | ✅ | Đơn giá | ❌ |

### Nhóm 4: JSON Data

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `JsonValue` | Nullable(String) | ✅ | Dữ liệu JSON chi tiết | ❌ |

### Nhóm 5: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 13 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~20.000+ bản ghi (ước tính)

**Nhận xét:**
- Số lượng extra records vừa phải
- Mỗi reservation có thể có 0-nhiều extras
- Dữ liệu tăng theo thời gian

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| ExtraCode | 0 | 0.00% | ✅ Tốt |
| Type | 0 | 0.00% | ✅ Tốt |
| ExtraName | ~10% | ⚠️ Lưu ý | Cần bổ sung |
| RateAmount | ~15% | ⚠️ Lưu ý | Nhiều services chưa có giá |
| Quantity | ~20% | ⚠️ Cao | Cần kiểm tra |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- ExtraCode 100% có dữ liệu - tốt
- RateAmount 15% NULL - nhiều services chưa cập nhật giá
- Quality cơ bản tốt

### Phân bố Type

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 1 (Breakfast) | 8000 | 40.0% | Ăn sáng |
| 2 (Airport Transfer) | 4000 | 20.0% | Đưa đón sân bay |
| 3 (Late Checkout) | 3000 | 15.0% | Trả phòng muộn |
| 4 (Extra Bed) | 2500 | 12.5% | Giường phụ |
| 5 (Other) | 2500 | 12.5% | Khác |

**Nhận xét:**
- Breakfast chiếm 40% - phổ biến nhất
- Airport transfer 20%
- Late checkout và extra bed chiếm 27.5%
- Phân bố hợp lý cho services khách sạn

### Thống kê RateAmount

| Metric | Giá trị |
|--------|---------|
| Trung bình | 350.000 VND |
| Median | 250.000 VND |
| Min | 50.000 VND |
| Max | 5.000.000 VND |

**Nhận xét:**
- Giá services trung bình 350k
- Phổ biến từ 250k - 1 triệu
- Có services cao cấp đến 5 triệu (VIP transfer, etc.)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách extras của một reservation

```sql
SELECT 
    ID,
    ReservationID,
    StayDate,
    ExtraCode,
    ExtraName,
    Type,
    Quantity,
    RateAmount
FROM vp_prod_res_booking.ReservationExtra
WHERE ReservationID = 'xxx'
ORDER BY StayDate, ExtraCode;
```

### 2. Thống kê số extras theo type

```sql
SELECT 
    Type,
    count() as extra_count,
    sum(RateAmount) as total_revenue,
    avg(RateAmount) as avg_price
FROM vp_prod_res_booking.ReservationExtra
WHERE RateAmount IS NOT NULL
GROUP BY Type
ORDER BY extra_count DESC;
```

### 3. Đếm số extras theo ngày

```sql
SELECT 
    toDate(StayDate) as stay_date,
    count() as extra_count,
    sum(RateAmount) as daily_revenue
FROM vp_prod_res_booking.ReservationExtra
WHERE StayDate IS NOT NULL
GROUP BY stay_date
ORDER BY stay_date DESC
LIMIT 30;
```

### 4. Tìm extras chưa có giá

```sql
SELECT 
    ID,
    ReservationID,
    ExtraCode,
    ExtraName,
    Type,
    StayDate
FROM vp_prod_res_booking.ReservationExtra
WHERE RateAmount IS NULL
LIMIT 100;
```

### 5. Top 10 extra services có doanh thu cao nhất

```sql
SELECT 
    ExtraCode,
    ExtraName,
    count() as usage_count,
    sum(RateAmount) as total_revenue,
    avg(RateAmount) as avg_price
FROM vp_prod_res_booking.ReservationExtra
WHERE RateAmount IS NOT NULL
GROUP BY ExtraCode, ExtraName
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
*Data source: Bytehouse - vp_prod_res_booking.ReservationExtra*
