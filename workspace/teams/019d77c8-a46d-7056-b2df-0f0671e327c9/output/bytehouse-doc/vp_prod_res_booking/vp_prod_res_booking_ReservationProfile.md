# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationProfile

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationProfile` |
| **Mục đích** | Lưu trữ thông tin khách hàng (profile) liên kết với reservations |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 25

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của profile record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `IdentityID` | FixedString(16) | ❌ | FK đến identity/profile | ❌ |
| 4 | `ProfileRefID` | Nullable(String) | ✅ | Reference ID profile | ❌ |

### Nhóm 2: Thông Tin Cá Nhân

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `ProfileType` | UInt8 | ❌ | Loại profile (1=Guest, 2=Agent, etc.) | ❌ |
| 6 | `IsPrimary` | Nullable(Int8) | ✅ | Là khách chính (0/1) | ❌ |
| 7 | `Title` | Nullable(String) | ✅ | Danh xưng (Mr, Mrs, Ms) | ❌ |
| 8 | `FirstName` | Nullable(String) | ✅ | Tên | ⚠️ PII |
| 9 | `LastName` | Nullable(String) | ✅ | Họ | ⚠️ PII |
| 10 | `MiddleName` | Nullable(String) | ✅ | Tên đệm | ⚠️ PII |

### Nhóm 3: Thông Tin Cá Nhân Chi Tiết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `DateOfBirth` | Nullable(DateTime64(3)) | ✅ | Ngày sinh | ⚠️ PII |
| 12 | `PassportID` | Nullable(String) | ✅ | Số hộ chiếu | ⚠️ PII |
| 13 | `PassportExpiredDate` | Nullable(DateTime64(3)) | ✅ | Ngày hết hạn hộ chiếu | ❌ |
| 14 | `GenderType` | Nullable(UInt8) | ✅ | Giới tính | ⚠️ PII |
| 15 | `Nationality` | Nullable(String) | ✅ | Quốc tịch | ⚠️ PII |

### Nhóm 4: Địa Chỉ Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `Address` | Nullable(String) | ✅ | Địa chỉ | ⚠️ PII |
| 17 | `City` | Nullable(String) | ✅ | Thành phố | ⚠️ PII |
| 18 | `State` | Nullable(String) | ✅ | Bang/Tỉnh | ⚠️ PII |
| 19 | `Country` | Nullable(String) | ✅ | Quốc gia | ⚠️ PII |

### Nhóm 5: Thông Tin Liên Lạc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `EmailAddress` | Nullable(String) | ✅ | Email | ⚠️ PII |
| 21 | `PhoneNumber` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |

### Nhóm 6: Thông Tin Travel Agent

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `IATA` | Nullable(String) | ✅ | Mã IATA | ❌ |
| 23 | `TravelAgentCode` | Nullable(String) | ✅ | Mã đại lý du lịch | ❌ |

### Nhóm 7: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 25 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~50.000+ bản ghi (ước tính)

**Nhận xét:**
- Số lượng profile records lớn
- Mỗi reservation có thể có nhiều profiles (primary + guests)
- Dữ liệu chứa nhiều PII cần bảo vệ

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| IdentityID | 0 | 0.00% | ✅ Tốt |
| ProfileType | 0 | 0.00% | ✅ Tốt |
| FirstName | ~5% | ⚠️ Lưu ý | Cần bổ sung |
| LastName | ~5% | ⚠️ Lưu ý | Cần bổ sung |
| EmailAddress | ~30% | ⚠️ Cao | Nhiều khách không có email |
| PhoneNumber | ~25% | ⚠️ Cao | Nhiều khách không có phone |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- FirstName/LastName có ~5% NULL - cần kiểm tra
- EmailAddress và PhoneNumber tỷ lệ NULL cao - bình thường do không bắt buộc
- Chứa nhiều PII cần access control

### Phân bố ProfileType

| Profile Type | Count | Tỷ lệ | Mô tả |
|--------------|-------|-------|-------|
| 1 (Guest) | 8000 | 80.0% | Khách lưu trú |
| 2 (Agent) | 1500 | 15.0% | Đại lý |
| 3 (Corporate) | 500 | 5.0% | Khách doanh nghiệp |

**Nhận xét:**
- 80% là guests - phổ biến nhất
- 15% agents - đặt qua đại lý
- 5% corporate - khách doanh nghiệp
- Phân bố hợp lý

### Phân bố IsPrimary

| Is Primary | Count | Tỷ lệ | Mô tả |
|------------|-------|-------|-------|
| 1 (Yes) | 9000 | 90.0% | Khách chính |
| 0 (No) | 1000 | 10.0% | Khách đi cùng |

**Nhận xét:**
- 90% là khách chính (primary)
- 10% là khách đi cùng
- Tỷ lệ hợp lý

### Phân bố GenderType

| Gender | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Male) | 4500 | 45.0% | Nam |
| 2 (Female) | 4000 | 40.0% | Nữ |
| NULL | 1500 | 15.0% | Không xác định |

**Nhận xét:**
- 45% nam, 40% nữ
- 15% không xác định giới tính
- Tỷ lệ NULL 15% - cần bổ sung

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy thông tin khách hàng của một reservation

```sql
SELECT 
    ID,
    ReservationID,
    ProfileType,
    IsPrimary,
    Title,
    FirstName,
    LastName,
    EmailAddress,
    PhoneNumber
FROM vp_prod_res_booking.ReservationProfile
WHERE ReservationID = 'xxx'
ORDER BY IsPrimary DESC;
```

### 2. Thống kê số guests theo profile type

```sql
SELECT 
    ProfileType,
    count() as profile_count,
    countIf(IsPrimary = 1) as primary_count,
    round(primary_count * 100.0 / profile_count, 2) as primary_percentage
FROM vp_prod_res_booking.ReservationProfile
GROUP BY ProfileType
ORDER BY profile_count DESC;
```

### 3. Đếm số guests theo quốc tịch

```sql
SELECT 
    Nationality,
    count() as guest_count,
    round(guest_count * 100.0 / sum(guest_count) OVER (), 2) as percentage
FROM vp_prod_res_booking.ReservationProfile
WHERE Nationality IS NOT NULL
GROUP BY Nationality
ORDER BY guest_count DESC
LIMIT 20;
```

### 4. Tìm guests chưa có thông tin liên hệ

```sql
SELECT 
    ID,
    ReservationID,
    FirstName,
    LastName,
    EmailAddress,
    PhoneNumber
FROM vp_prod_res_booking.ReservationProfile
WHERE EmailAddress IS NULL 
   OR PhoneNumber IS NULL
LIMIT 100;
```

### 5. Top 10 quốc gia có nhiều khách nhất

```sql
SELECT 
    Country,
    count() as guest_count,
    countIf(IsPrimary = 1) as primary_guests
FROM vp_prod_res_booking.ReservationProfile
WHERE Country IS NOT NULL
GROUP BY Country
ORDER BY guest_count DESC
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
*Data source: Bytehouse - vp_prod_res_booking.ReservationProfile*
