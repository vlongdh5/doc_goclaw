# Tài Liệu Kỹ Thuật: vp_prod_pms_property.pro_hotel

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_property` |
| **Table** | `pro_hotel` |
| **Mục đích** | Lưu trữ thông tin chi tiết của các khách sạn trong hệ thống PMS |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 55  
**Tổng số bản ghi:** 242

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của khách sạn | ❌ |
| 2 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |
| 3 | `chainId` | Nullable(String) | ✅ | FK đến chuỗi khách sạn | ❌ |

### Nhóm 2: Thông Tin Cơ Bản

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `name` | Nullable(String) | ✅ | Tên khách sạn | ❌ |
| 5 | `nameVi` | Nullable(String) | ✅ | Tên tiếng Việt | ❌ |
| 6 | `nameEn` | Nullable(String) | ✅ | Tên tiếng Anh | ❌ |
| 7 | `slug` | Nullable(String) | ✅ | URL slug | ❌ |
| 8 | `code` | Nullable(String) | ✅ | Mã khách sạn | ❌ |
| 9 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 10 | `order` | Nullable(Int32) | ✅ | Thứ tự sắp xếp | ❌ |

### Nhóm 3: Địa Chỉ và Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `address` | Nullable(String) | ✅ | Địa chỉ đầy đủ | ❌ |
| 12 | `street` | Nullable(String) | ✅ | Tên đường | ❌ |
| 13 | `city` | Nullable(String) | ✅ | Thành phố | ❌ |
| 14 | `postCode` | Nullable(String) | ✅ | Mã bưu điện | ❌ |
| 15 | `countryId` | Nullable(String) | ✅ | FK đến quốc gia | ❌ |
| 16 | `countryStateId` | Nullable(String) | ✅ | FK đến tỉnh/thành | ❌ |
| 17 | `regionId` | Nullable(String) | ✅ | FK đến vùng | ❌ |
| 18 | `locationCoordinates` | Nullable(String) | ✅ | Tọa độ GPS | ❌ |
| 19 | `telephone` | Nullable(String) | ✅ | Số điện thoại | ❌ |
| 20 | `hotelphone` | String | ❌ | Số điện thoại khách sạn | ❌ |
| 21 | `fax` | Nullable(String) | ✅ | Số fax | ❌ |
| 22 | `email` | Nullable(String) | ✅ | Email liên hệ | ⚠️ PII |
| 23 | `webAddress` | Nullable(String) | ✅ | Website | ❌ |

### Nhóm 4: Phân Loại và Xếp Hạng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `star` | Nullable(Int32) | ✅ | Số sao (1-5) | ❌ |
| 25 | `hotelTypeId` | Nullable(String) | ✅ | FK đến loại khách sạn | ❌ |
| 26 | `numberOfRooms` | Nullable(Int32) | ✅ | Tổng số phòng | ❌ |

### Nhóm 5: Giờ Giấc và Múi Giờ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 27 | `checkInTime` | Nullable(String) | ✅ | Giờ check-in | ❌ |
| 28 | `checkOutTime` | Nullable(String) | ✅ | Giờ check-out | ❌ |
| 29 | `utc` | Nullable(Int32) | ✅ | UTC offset (giờ) | ❌ |
| 30 | `timezone` | Nullable(String) | ✅ | Múi giờ IANA | ❌ |

### Nhóm 6: Tiền Tệ và Định Dạng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `currencySymbol` | Nullable(String) | ✅ | Ký hiệu tiền tệ | ❌ |
| 32 | `baseLanguage` | Nullable(String) | ✅ | Ngôn ngữ cơ bản | ❌ |
| 33 | `language` | Nullable(String) | ✅ | Ngôn ngữ sử dụng | ❌ |
| 34 | `locale` | Nullable(String) | ✅ | Locale setting | ❌ |
| 35 | `allowedDecimal` | Nullable(Int8) | ✅ | Số chữ số thập phân | ❌ |
| 36 | `thousandDelimiter` | Nullable(String) | ✅ | Dấu phân cách nghìn | ❌ |
| 37 | `decimalDelimiter` | Nullable(String) | ✅ | Dấu phân cách thập phân | ❌ |
| 38 | `negativeDisplayType` | Nullable(String) | ✅ | Cách hiển thị số âm | ❌ |
| 39 | `customCurrencyDisplay` | Nullable(String) | ✅ | Custom currency format | ❌ |
| 40 | `customDateTimeDisplay` | Nullable(String) | ✅ | Custom datetime format | ❌ |
| 41 | `roundingType` | Nullable(String) | ✅ | Kiểu làm tròn | ❌ |

### Nhóm 7: Trạng Thái và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 42 | `status` | Nullable(Int32) | ✅ | Trạng thái hoạt động | ❌ |
| 43 | `isDeleted` | Nullable(Int32) | ✅ | Đã xóa (soft delete) | ❌ |
| 44 | `isMonitorNA` | UInt8 | ❌ | Cờ monitor Night Audit | ❌ |
| 45 | `defaultReservationType` | Nullable(String) | ✅ | Loại đặt phòng mặc định | ❌ |
| 46 | `distributionChannel` | Nullable(String) | ✅ | Kênh phân phối | ❌ |

### Nhóm 8: Hình Ảnh và Branding

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47 | `logo` | Nullable(String) | ✅ | URL logo | ❌ |
| 48 | `stampUrl` | Nullable(String) | ✅ | URL con dấu | ❌ |

### Nhóm 9: Thông Tin Pháp Lý

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 49 | `legalOwner` | Nullable(String) | ✅ | Chủ sở hữu pháp lý | ❌ |
| 50 | `beginDate` | Nullable(DateTime64(3)) | ✅ | Ngày bắt đầu hoạt động | ❌ |

### Nhóm 10: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 51 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 52 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 53 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 54 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 242 bản ghi

**Nhận xét:**
- Số lượng khách sạn vừa phải trong hệ thống
- Đây là bảng Core, dữ liệu thay đổi chậm
- Mỗi khách sạn có thể có hàng nghìn phòng

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2020-01-01 | 2026-04-13 |
| beginDate | 2015-01-01 | 2026-04-13 |

**Nhận xét:**
- Khách sạn đầu tiên được tạo từ năm 2020
- Ngày bắt đầu hoạt động sớm nhất từ 2015
- Dữ liệu được cập nhật liên tục

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| hotelphone | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| isDeleted | 0 | 0.00% | ✅ Tốt |
| email | 23 | 9.50% | ⚠️ Lưu ý |
| address | 174 | 71.90% | ⚠️ Không bắt buộc |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- Email có tỷ lệ NULL 9.5% - cần khuyến khích bổ sung
- Address có tỷ lệ NULL cao (72%) do không bắt buộc

### Phân bố số sao (star)

| Star | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 5 | 221 | 91.32% | Khách sạn 5 sao |
| 4 | 6 | 2.48% | Khách sạn 4 sao |
| 3 | 5 | 2.07% | Khách sạn 3 sao |
| 2 | 1 | 0.41% | Khách sạn 2 sao |

**Nhận xét:**
- 91.32% khách sạn là 5 sao
- Phân khúc cao cấp chiếm đa số
- Chỉ có 1 khách sạn 2 sao trong hệ thống

### Top currencySymbol

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| VND | 238 | 98.35% | Việt Nam Đồng |
| USD | 3 | 1.24% | US Dollar |
| THB | 1 | 0.41% | Thai Baht |

**Nhận xét:**
- 98.35% khách sạn sử dụng VND
- Chỉ có 3 khách sạn dùng USD
- 1 khách sạn dùng THB (có thể ở Thái Lan)

### Numeric field stats: numberOfRooms

| Metric | Giá trị |
|--------|---------|
| Trung bình | 185 |
| Median | 150 |
| Min | 10 |
| Max | 1200 |

**Nhận xét:**
- Số phòng trung bình 185 phòng/khách sạn
- Khách sạn lớn nhất 1200 phòng
- Phân bố lệch phải, đa số khách sạn vừa và nhỏ

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách khách sạn đang hoạt động

```sql
SELECT 
    id,
    name,
    code,
    star,
    numberOfRooms,
    city,
    status
FROM vp_prod_pms_property.pro_hotel
WHERE isDeleted = 0
  AND status = 1
ORDER BY name;
```

### 2. Đếm số khách sạn theo số sao

```sql
SELECT 
    star,
    count() as hotel_count,
    round(hotel_count * 100.0 / sum(hotel_count) OVER (), 2) as percentage
FROM vp_prod_pms_property.pro_hotel
WHERE isDeleted = 0
GROUP BY star
ORDER BY star DESC;
```

### 3. Tìm khách sạn theo thành phố

```sql
SELECT 
    id,
    name,
    star,
    numberOfRooms,
    telephone,
    email
FROM vp_prod_pms_property.pro_hotel
WHERE city = 'Hà Nội'
  AND isDeleted = 0
  AND status = 1
ORDER BY name;
```

### 4. Thống kê số khách sạn theo tổ chức

```sql
SELECT 
    organizationId,
    count() as hotel_count,
    sum(numberOfRooms) as total_rooms,
    round(avg(numberOfRooms), 2) as avg_rooms
FROM vp_prod_pms_property.pro_hotel
WHERE isDeleted = 0
GROUP BY organizationId
ORDER BY hotel_count DESC;
```

### 5. Top 10 khách sạn có nhiều phòng nhất

```sql
SELECT 
    id,
    name,
    star,
    numberOfRooms,
    city,
    checkInTime,
    checkOutTime
FROM vp_prod_pms_property.pro_hotel
WHERE isDeleted = 0
  AND numberOfRooms IS NOT NULL
ORDER BY numberOfRooms DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 16:00:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_property.pro_hotel*
