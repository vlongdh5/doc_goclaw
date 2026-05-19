# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.Reservation

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `Reservation` |
| **Mục đích** | Bảng `Reservation` là bảng **nghiệp vụ cốt lõi** của hệ thống PMS, ghi nhận toàn bộ thông tin đặt phòng từ khi tạo booking đến khi hoàn tất lưu trú hoặc hủy |
| **Phân loại** | Bảng nghiệp vụ Front Office (PMS) - Core |


## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 79  
**Tổng số bản ghi:** 5,583,931

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ReservationId` | FixedString(16) | ❌ | **PK** - ID duy nhất của reservation | ❌ |
| 2 | `Id` | FixedString(16) | ❌ | ID nội bộ, có thể trùng với ReservationId | ❌ |
| 3 | `ConfirmationNumber` | String | ❌ | Mã xác nhận đặt phòng (ví dụ: VPCOBFNT5856574) | ❌ |
| 4 | `ItineraryNumber` | String | ❌ | Số hiệu lịch trình | ❌ |

### Thông Tin Phòng và Loại Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `RoomTypeId` | FixedString(16) | ❌ | FK - ID loại phòng | ❌ |
| 6 | `RoomTypeCode` | String | ❌ | Mã loại phòng (ví dụ: DEL, SUI) | ❌ |
| 7 | `OriginalRoomTypeCode` | String | ❌ | Mã loại phòng ban đầu (trước khi thay đổi) | ❌ |
| 8 | `OriginalRoomTypeId` | FixedString(16) | ❌ | ID loại phòng ban đầu | ❌ |
| 9 | `RoomClassId` | Nullable(FixedString(16)) | ✅ | ID hạng phòng | ❌ |
| 10 | `RoomClassCode` | Nullable(String) | ✅ | Mã hạng phòng | ❌ |
| 11 | `AssignedRoomNumber` | Nullable(String) | ✅ | Số phòng được assign | ❌ |
| 12 | `AssignedRoomId` | Nullable(FixedString(16)) | ✅ | ID phòng được assign | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `ArrivalDate` | Date | ❌ | Ngày đến dự kiến | ❌ |
| 14 | `DepartureDate` | Date | ❌ | Ngày đi dự kiến | ❌ |
| 15 | `PlanDepartureDate` | Nullable(Date32) | ✅ | Ngày đi theo kế hoạch (có thể khác) | ❌ |
| 16 | `BookingDate` | DateTime64(3) | ❌ | Thời điểm tạo booking | ❌ |
| 17 | `Eta` | Nullable(String) | ✅ | Giờ đến dự kiến (Estimated Time of Arrival) | ❌ |
| 18 | `Etd` | Nullable(String) | ✅ | Giờ đi dự kiến (Estimated Time of Departure) | ❌ |
| 19 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo bản ghi | ❌ |
| 20 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 21 | `BizDateCreated` | Nullable(Date32) | ✅ | Ngày nghiệp vụ tạo | ❌ |

### Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `Status` | String | ❌ | Trạng thái hiện tại | ❌ |
| 23 | `PrevStatus` | Nullable(String) | ✅ | Trạng thái trước đó | ❌ |

### Định Danh Tổ Chức và Khách Hàng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `PropertyId` | FixedString(16) | ❌ | FK - ID khách sạn/bất động sản | ❌ |
| 25 | `mainGuestProfileId` | FixedString(16) | ❌ | FK - ID hồ sơ khách chính | ⚠️ PII |
| 26 | `MainGuestProfile` | Nullable(String) | ✅ | Thông tin khách chính (deprecated) | ⚠️ PII |
| 27 | `FirstName` | Nullable(String) | ✅ | Tên khách (luôn NULL - dùng Profile) | ⚠️ PII |
| 28 | `LastName` | Nullable(String) | ✅ | Họ khách (luôn NULL - dùng Profile) | ⚠️ PII |
| 29 | `TravelAgentProfileId` | Nullable(FixedString(16)) | ✅ | FK - ID đại lý du lịch | ❌ |
| 30 | `CompanyProfileId` | Nullable(FixedString(16)) | ✅ | FK - ID công ty | ❌ |
| 31 | `GroupProfileId` | Nullable(FixedString(16)) | ✅ | FK - ID nhóm khách | ❌ |
| 32 | `SourceProfileId` | Nullable(FixedString(16)) | ✅ | FK - ID nguồn | ❌ |
| 33 | `BookerProfileId` | Nullable(FixedString(16)) | ✅ | FK - ID người đặt | ❌ |
| 34 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | FK - ID tổ chức | ❌ |
| 35 | `OrganizationCode` | Nullable(String) | ✅ | Mã tổ chức | ❌ |

### Kênh Bán và Phân Khúc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 36 | `SourceCode` | Nullable(String) | ✅ | Mã kênh đặt phòng (DR, OT, etc.) | ❌ |
| 37 | `MarketCode` | Nullable(String) | ✅ | Mã phân khúc thị trường | ❌ |
| 38 | `RateCode` | Nullable(String) | ✅ | Mã giá áp dụng | ❌ |
| 39 | `RatePlanId` | Nullable(FixedString(16)) | ✅ | FK - ID gói giá | ❌ |
| 40 | `OriginId` | Nullable(FixedString(16)) | ✅ | ID nguồn gốc | ❌ |
| 41 | `AffiliatedSource` | Nullable(String) | ✅ | Nguồn liên kết | ❌ |

### Số Lượng Khách

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 42 | `numberOfAdult` | Nullable(Int32) | ✅ | Số người lớn | ❌ |
| 43 | `numberOfChild` | Nullable(Int32) | ✅ | Số trẻ em | ❌ |
| 44 | `numberOfInfant` | Nullable(Int32) | ✅ | Số trẻ sơ sinh | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 45 | `Total` | Nullable(Decimal(19,4)) | ✅ | Tổng giá trị booking | ❌ |
| 46 | `Balance` | Nullable(Decimal(19,5)) | ✅ | Số dư cần thanh toán | ❌ |
| 47 | `CurrencyCode` | Nullable(String) | ✅ | Mã tiền tệ (VND, USD, etc.) | ❌ |
| 48 | `total_payment` | Decimal(19,5) | ❌ | Tổng đã thanh toán | ❌ |
| 49 | `total_charge` | Decimal(19,5) | ❌ | Tổng phí | ❌ |
| 50 | `IsPrintRate` | Nullable(Int8) | ✅ | Flag: In giá hay không | ❌ |
| 51 | `IsNoPost` | Nullable(Int8) | ✅ | Flag: Không cho post charge | ❌ |
| 52 | `IsClosedBill` | Nullable(Int8) | ✅ | Flag: Bill đã đóng | ❌ |

### Block Booking và Group

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 53 | `BlockBookingId` | Nullable(FixedString(16)) | ✅ | FK - ID block booking | ❌ |
| 54 | `BlockBookingCode` | Nullable(String) | ✅ | Mã block booking | ❌ |
| 55 | `BlockBookingV2Id` | Nullable(FixedString(16)) | ✅ | FK - ID block booking v2 | ❌ |
| 56 | `BlockBookingV2Code` | Nullable(String) | ✅ | Mã block booking v2 | ❌ |

### Audit và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 57 | `CreatedBy` | Nullable(FixedString(16)) | ✅ | ID người tạo | ❌ |
| 58 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | ID người sửa | ❌ |
| 59 | `CreatedByName` | Nullable(String) | ✅ | Tên người tạo | ❌ |
| 60 | `ModifiedByName` | Nullable(String) | ✅ | Tên người sửa | ❌ |
| 61 | `SysDateReinstateNoShowAt` | Nullable(DateTime64(3)) | ✅ | Thời gian system khôi phục NoShow | ❌ |
| 62 | `BizDateReinstateNoShowAt` | Nullable(DateTime64(3)) | ✅ | Thời gian biz date khôi phục NoShow | ❌ |
| 63 | `SysDateReinstateCancelAt` | Nullable(DateTime64(3)) | ✅ | Thời gian system khôi phục Cancel | ❌ |
| 64 | `BizDateReinstateCancelAt` | Nullable(DateTime64(3)) | ✅ | Thời gian biz date khôi phục Cancel | ❌ |
| 65 | `lastUpdateToOpensearch` | Nullable(DateTime) | ✅ | Thời gian sync lên Opensearch | ❌ |

### Thông Tin Khác

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 66 | `Comment` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 67 | `internalComment` | Nullable(String) | ✅ | Ghi chú nội bộ | ❌ |
| 68 | `PurposeOfStayId` | Nullable(FixedString(16)) | ✅ | FK - ID mục đích lưu trú | ❌ |
| 69 | `RefNumber` | Nullable(String) | ✅ | Số tham chiếu | ❌ |
| 70 | `OperaConfirmationNumber` | Nullable(String) | ✅ | Số xác nhận từ Opera PMS | ❌ |
| 71 | `TaRecLoc` | Nullable(String) | ✅ | Mã định vị đại lý | ❌ |
| 72 | `SrcConfirmationNumber` | Nullable(String) | ✅ | Số xác nhận nguồn | ❌ |
| 73 | `SrcReservationId` | Nullable(FixedString(16)) | ✅ | ID reservation nguồn | ❌ |
| 74 | `OriginalReservationId` | Nullable(FixedString(16)) | ✅ | ID reservation gốc | ❌ |
| 75 | `OriginalItineraryNumber` | Nullable(String) | ✅ | Số lịch trình gốc | ❌ |
| 76 | `IsNoMove` | Nullable(Int8) | ✅ | Flag: Không di chuyển phòng | ❌ |
| 77 | `IsDayUse` | Nullable(Int8) | ✅ | Flag: Sử dụng trong ngày | ❌ |
| 78 | `IsDoNotDisturb` | Nullable(Int8) | ✅ | Flag: Không làm phiền | ❌ |
| 79 | `promotionCode` | Nullable(String) | ✅ | Mã khuyến mãi | ❌ |
| 80 | `license_plate` | Nullable(String) | ✅ | Biển số xe | ⚠️ PII |

---

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 5,583,931 bản ghi

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| ArrivalDate | 2019-12-31 | 2027-12-27 |
| DepartureDate | 2020-01-01 | 2028-01-01 |
| BookingDate | 2019-10-12 13:50:01 | 2026-04-10 15:55:10 |

**Nhận xét:** Dữ liệu booking có từ trước ngày arrival sớm nhất ~2.5 tháng (lead time)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ReservationId | 0 | 0.00% | ✅ Tốt |
| Id | 0 | 0.00% | ✅ Tốt |
| ArrivalDate | 0 | 0.00% | ✅ Tốt |
| DepartureDate | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| PropertyId | 0 | 0.00% | ✅ Tốt |
| RoomTypeId | 0 | 0.00% | ✅ Tốt |
| mainGuestProfileId | 0 | 0.00% | ✅ Tốt |
| Total | 0 | 0.00% | ✅ Tốt |
| CurrencyCode | 0 | 0.00% | ✅ Tốt |
| FirstName | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| LastName | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| MainGuestProfile | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| CompanyProfileId | 3,634,070 | 65.08% | ⚠️ Cá nhân đặt nhiều hơn công ty |
| Balance | 2,454,912 | 43.96% | ⚠️ Đã thanh toán hết |
| TravelAgentProfileId | 2,000,957 | 35.83% | ⚠️ Không qua đại lý |
| SourceCode | 13,288 | 0.24% | ✅ Tốt |
| MarketCode | 24,314 | 0.44% | ✅ Tốt |
| RateCode | 46 | 0.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa và tài chính quan trọng đều có dữ liệu đầy đủ
- `FirstName`, `LastName`, `MainGuestProfile` luôn NULL - hệ thống dùng `mainGuestProfileId` để link sang bảng Profile
- 65% không có CompanyProfileId - đa số là khách lẻ
- 44% Balance NULL - có thể đã thanh toán hết hoặc chưa phát sinh balance

### Phân bố trạng thái

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| Checkout | 4,376,760 | 78.38% | Đã hoàn tất lưu trú |
| Canceled | 1,028,388 | 18.42% | Đã hủy |
| Reserved | 131,025 | 2.35% | Đặt trước, chưa đến |
| Noshow | 36,215 | 0.65% | Không đến |
| Inhouse | 11,519 | 0.21% | Đang lưu trú |
| Precheckin | 24 | 0.00% | Sắp check-in |

**Nhận xét:**
- 78.38% đã checkout - dữ liệu lịch sử
- 18.42% hủy - **tỷ lệ hủy cao**, cần phân tích nguyên nhân theo kênh, market code
- 2.35% reserved - booking tương lai
- 0.21% inhouse - ~11.5k booking đang active

### Top kênh đặt phòng (SourceCode)

| SourceCode | Số bản ghi | Tỷ lệ | Mô tả |
|------------|-----------|-------|-------|
| DR | 3,167,592 | 56.73% | Direct - đặt trực tiếp |
| OT | 781,139 | 13.99% | Online Travel Agency |
| 74 | 638,776 | 11.44% | OTA cụ thể (cần mapping) |
| 60-OTA | 498,923 | 8.93% | OTA khác |
| 80 | 261,487 | 4.68% | Channel khác |
| 44 | 149,054 | 2.67% | Channel khác |
| 45 | 37,483 | 0.67% | Channel khác |

**Nhận xét:**
- 56.73% đặt trực tiếp (DR) - tốt, giảm commission
- ~23% qua OTA (OT + 74 + 60-OTA) - cần kiểm tra hoa hồng
- Nhiều kênh mã số (74, 80, 44, 45) - cần documentation mapping

### Top phân khúc thị trường (MarketCode)

| MarketCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|------------|-----------|-------|-----------------|
| ZZ | 564,171 | 10.10% | Unknown/Unassigned |
| DIU | 452,026 | 8.10% | Domestic Individual Upscale? |
| DVCOR | 406,091 | 7.27% | Domestic Corporate |
| BARR | 387,759 | 6.94% | Barter/Exchange |
| WVIE | 382,398 | 6.85% | Wholesale VIP? |
| T1 | 360,897 | 6.46% | Travel Agent 1 |
| HVIE | 301,180 | 5.39% | Wholesale VIP? |
| DIQ | 294,585 | 5.28% | Domestic Individual |
| E1, E2 | 268,125+ | ~4.8% | Enterprise? |

**Nhận xét:** Cần documentation chính xác cho các market code

### Số đêm lưu trú

| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.19 đêm |
| Median | 1.0 đêm |
| Min | 1 đêm |
| Max | 1,251 đêm (~3.4 năm) |

**Nhận xét:**
- Median = 1 đêm - đa số booking 1 đêm (day use hoặc transit)
- Max 1,251 đêm - có thể là dữ liệu lỗi hoặc long-stay đặc biệt
- Cần filter outlier khi phân tích

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách booking chưa đến (Reserved)

```sql
SELECT 
    ReservationId,
    ConfirmationNumber,
    ArrivalDate,
    DepartureDate,
    SourceCode,
    MarketCode,
    Total,
    numberOfAdult
FROM vp_prod_ops_front_office.Reservation
WHERE Status = 'Reserved'
  AND ArrivalDate >= today()
ORDER BY ArrivalDate;
```

### 2. Số booking theo ngày arrival (30 ngày tới)

```sql
SELECT 
    ArrivalDate,
    count() as cnt,
    countIf(Status = 'Canceled') * 100.0 / count() as cancel_rate
FROM vp_prod_ops_front_office.Reservation
WHERE ArrivalDate BETWEEN today() AND today() + 30
GROUP BY ArrivalDate
ORDER BY ArrivalDate;
```

### 3. Tỷ lệ hủy theo kênh

```sql
SELECT 
    SourceCode,
    count() as total,
    countIf(Status = 'Canceled') as canceled,
    canceled * 100.0 / total as cancel_rate
FROM vp_prod_ops_front_office.Reservation
WHERE ArrivalDate >= '2025-01-01'
GROUP BY SourceCode
HAVING total > 1000
ORDER BY cancel_rate DESC;
```

### 4. Lead time trung bình theo kênh

```sql
SELECT 
    SourceCode,
    avg(dateDiff('day', BookingDate, ArrivalDate)) as avg_lead_time,
    median(dateDiff('day', BookingDate, ArrivalDate)) as median_lead_time
FROM vp_prod_ops_front_office.Reservation
WHERE Status IN ('Checkout', 'Inhouse', 'Reserved')
  AND ArrivalDate >= '2025-01-01'
  AND BookingDate >= '2024-01-01'
GROUP BY SourceCode
ORDER BY avg_lead_time DESC;
```

### 5. Doanh thu forecast theo tháng

```sql
SELECT 
    toStartOfMonth(ArrivalDate) as month,
    count() as bookings,
    sum(Total) as total_revenue,
    avg(Total) as avg_booking_value
FROM vp_prod_ops_front_office.Reservation
WHERE Status IN ('Reserved', 'Inhouse')
  AND ArrivalDate >= '2026-04-01'
GROUP BY month
ORDER BY month;
```

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-10 10:00 | DA1 | Tạo tài liệu kỹ thuật đầy đủ |
| 2026-04-10 12:00 | DA1 | Phân tích 5.58M bản ghi, 79 trường |
| 2026-04-10 15:05 | DA1 | Bổ sung query mẫu và lưu ý nghiệp vụ |

