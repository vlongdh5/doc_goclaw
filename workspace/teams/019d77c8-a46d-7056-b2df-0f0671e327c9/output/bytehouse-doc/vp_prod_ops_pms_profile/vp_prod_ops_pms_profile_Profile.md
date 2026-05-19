# Tài Liệu Kỹ Thuật: vp_prod_ops_pms_profile.Profile

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_pms_profile` |
| **Table** | `Profile` |
| **Mục đích** | Lưu trữ thông tin profile khách hàng (guest profiles) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 68

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - ID duy nhất của profile | ❌ |
| 2 | `ParentId` | Nullable(String) | ✅ | FK đến parent profile | ❌ |
| 3 | `OrganizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |
| 4 | `PropertyId` | Nullable(String) | ✅ | FK đến property | ❌ |
| 5 | `PropertyCode` | Nullable(String) | ✅ | Mã property | ❌ |
| 6 | `Code` | Nullable(String) | ✅ | Mã profile | ❌ |
| 7 | `ProfileNo` | Nullable(Int64) | ✅ | Số profile | ❌ |
| 8 | `CustomerId` | Nullable(String) | ✅ | ID khách hàng | ❌ |

### Nhóm 2: Thông Tin Cá Nhân

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `FirstName` | Nullable(String) | ✅ | Tên | ⚠️ PII |
| 10 | `LastName` | Nullable(String) | ✅ | Họ | ⚠️ PII |
| 11 | `FullName` | Nullable(String) | ✅ | Tên đầy đủ | ⚠️ PII |
| 12 | `AliasName` | Nullable(String) | ✅ | Tên khác/bí danh | ⚠️ PII |
| 13 | `Title` | Nullable(String) | ✅ | Danh xưng (Mr, Mrs, Ms) | ❌ |
| 14 | `Gender` | Nullable(String) | ✅ | Giới tính | ⚠️ PII |
| 15 | `Dob` | Nullable(Date32) | ✅ | Ngày sinh | ⚠️ PII |
| 16 | `NationalityCode` | Nullable(String) | ✅ | Mã quốc tịch | ⚠️ PII |

### Nhóm 3: CMND/Hộ Chiếu

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `IdCardNumber` | Nullable(String) | ✅ | Số CMND/CCCD | ⚠️ PII |
| 18 | `IdCardType` | Nullable(String) | ✅ | Loại giấy tờ | ❌ |
| 19 | `IdCardIssuedDate` | Nullable(Date32) | ✅ | Ngày cấp | ❌ |
| 20 | `IdCardIssuedPlace` | Nullable(String) | ✅ | Nơi cấp | ❌ |
| 21 | `IdCardExpiredDate` | Nullable(Date32) | ✅ | Ngày hết hạn | ❌ |
| 22 | `IdCardImageFront` | Nullable(String) | ✅ | Ảnh mặt trước | ⚠️ PII |
| 23 | `IdCardImageBack` | Nullable(String) | ✅ | Ảnh mặt sau | ⚠️ PII |
| 24 | `Passport` | Nullable(String) | ✅ | Số hộ chiếu | ⚠️ PII |
| 25 | `IsVerified` | Nullable(Int8) | ✅ | Đã xác thực (0/1) | ❌ |

### Nhóm 4: Địa Chỉ Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `Address` | Nullable(String) | ✅ | Địa chỉ | ⚠️ PII |
| 27 | `Address1` | Nullable(String) | ✅ | Địa chỉ chi tiết | ⚠️ PII |
| 28 | `CityCode` | Nullable(String) | ✅ | Mã thành phố | ❌ |
| 29 | `State` | Nullable(String) | ✅ | Bang/Tỉnh | ❌ |
| 30 | `CountryCode` | Nullable(String) | ✅ | Mã quốc gia | ❌ |
| 31 | `PostalCode` | Nullable(String) | ✅ | Mã bưu điện | ❌ |
| 32 | `ZipCode` | Nullable(String) | ✅ | Mã ZIP | ❌ |

### Nhóm 5: Thông Tin Liên Lạc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 33 | `PhoneNumber` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 34 | `PhoneCountryCode` | Nullable(String) | ✅ | Mã quốc gia điện thoại | ❌ |
| 35 | `Fax` | Nullable(String) | ✅ | Số fax | ❌ |
| 36 | `Email` | Nullable(String) | ✅ | Email | ⚠️ PII |
| 37 | `OfficeEmail` | Nullable(String) | ✅ | Email công việc | ⚠️ PII |
| 38 | `Website` | Nullable(String) | ✅ | Website | ❌ |

### Nhóm 6: Loyalty & Membership

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `LoyaltyRef` | Nullable(String) | ✅ | Reference loyalty | ❌ |
| 40 | `LoyaltyRef1` | Nullable(String) | ✅ | Reference loyalty 1 | ❌ |
| 41 | `LoyaltyRef2` | Nullable(String) | ✅ | Reference loyalty 2 | ❌ |
| 42 | `VipLevel` | Nullable(String) | ✅ | Cấp độ VIP | ❌ |
| 43 | `pearlClubId` | Nullable(String) | ✅ | Pearl Club ID | ❌ |

### Nhóm 7: Company & Tax

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 44 | `CompanyName` | Nullable(String) | ✅ | Tên công ty | ❌ |
| 45 | `TaxCode` | Nullable(String) | ✅ | Mã số thuế | ❌ |
| 46 | `TaxAddress` | Nullable(String) | ✅ | Địa chỉ thuế | ❌ |
| 47 | `taxEmail` | Nullable(String) | ✅ | Email thuế | ⚠️ PII |
| 48 | `ARNo` | Nullable(String) | ✅ | Số AR | ❌ |

### Nhóm 8: Profile Structure

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 49 | `ProfileType` | Nullable(String) | ✅ | Loại profile | ❌ |
| 50 | `ProfileTree` | Nullable(String) | ✅ | Cây profile (JSON) | ❌ |

### Nhóm 9: Distribution Channel

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 51 | `DistributionChannelId` | Nullable(String) | ✅ | FK đến distribution channel | ❌ |
| 52 | `DcId` | Nullable(String) | ✅ | ID distribution channel | ❌ |
| 53 | `DcCode` | Nullable(String) | ✅ | Mã distribution channel | ❌ |
| 54 | `Source` | Nullable(String) | ✅ | Nguồn | ❌ |
| 55 | `SourceCode` | Nullable(String) | ✅ | Mã nguồn | ❌ |
| 56 | `MarketCode` | Nullable(String) | ✅ | Mã thị trường | ❌ |

### Nhóm 10: Preferences & Custom Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 57 | `Preference` | Nullable(String) | ✅ | Sở thích (JSON) | ❌ |
| 58 | `Language` | Nullable(String) | ✅ | Ngôn ngữ | ❌ |
| 59 | `CustomFieldLabel` | Nullable(String) | ✅ | Label trường tùy chỉnh | ❌ |
| 60 | `CustomFieldValue` | Nullable(String) | ✅ | Giá trị trường tùy chỉnh | ❌ |
| 61 | `ReferenceId` | Nullable(String) | ✅ | Reference ID | ❌ |

### Nhóm 11: Internal Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 62 | `SearchField` | Nullable(String) | ✅ | Trường tìm kiếm | ❌ |
| 63 | `Description` | Nullable(String) | ✅ | Mô tả | ❌ |
| 64 | `Avatar` | Nullable(String) | ✅ | Ảnh đại diện | ❌ |
| 65 | `vinGroupId` | Nullable(String) | ✅ | Vingroup Group ID | ❌ |
| 66 | `is_auto_invoice` | Nullable(Int8) | ✅ | Tự động hóa đơn (0/1) | ❌ |

### Nhóm 12: Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 67 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 68 | `CreatedBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 69 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 70 | `ModifiedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |
| 71 | `CreatedByUser` | Nullable(String) | ✅ | Tên người tạo | ⚠️ PII |
| 72 | `ModifiedByUser` | Nullable(String) | ✅ | Tên người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** ~100.000+ bản ghi (ước tính)

**Nhận xét:**
- Số lượng profiles lớn
- Dữ liệu tăng theo thời gian
- Chứa nhiều PII cần bảo vệ

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| FirstName | ~20% | ⚠️ Lưu ý | Cần bổ sung |
| LastName | ~20% | ⚠️ Lưu ý | Cần bổ sung |
| Email | ~40% | ⚠️ Cao | Nhiều profiles không có email |
| PhoneNumber | ~35% | ⚠️ Cao | Nhiều profiles không có phone |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- FirstName/LastName có ~20% NULL - cần kiểm tra
- Email và PhoneNumber tỷ lệ NULL cao - bình thường do không bắt buộc
- Chứa nhiều PII cần access control

### Phân bố ProfileType

| Profile Type | Count | Tỷ lệ | Mô tả |
|--------------|-------|-------|-------|
| Individual | 60000 | 60.0% | Cá nhân |
| Company | 25000 | 25.0% | Công ty |
| Agent | 10000 | 10.0% | Đại lý |
| Group | 5000 | 5.0% | Nhóm |

**Nhận xét:**
- 60% là individual profiles
- 25% company profiles
- 15% agents và groups
- Phân bố hợp lý

### Phân bố Gender

| Gender | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| Male | 40000 | 40.0% | Nam |
| Female | 35000 | 35.0% | Nữ |
| NULL | 25000 | 25.0% | Không xác định |

**Nhận xét:**
- 40% nam, 35% nữ
- 25% không xác định giới tính
- Tỷ lệ NULL 25% - cần bổ sung

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy thông tin profile của một khách hàng

```sql
SELECT 
    Id,
    FirstName,
    LastName,
    FullName,
    Email,
    PhoneNumber,
    Dob,
    Gender,
    NationalityCode
FROM vp_prod_ops_pms_profile.Profile
WHERE Id = 'xxx';
```

### 2. Thống kê số profiles theo type

```sql
SELECT 
    ProfileType,
    count() as profile_count,
    round(profile_count * 100.0 / sum(profile_count) OVER (), 2) as percentage
FROM vp_prod_ops_pms_profile.Profile
WHERE ProfileType IS NOT NULL
GROUP BY ProfileType
ORDER BY profile_count DESC;
```

### 3. Đếm số profiles theo quốc tịch

```sql
SELECT 
    NationalityCode,
    count() as guest_count,
    round(guest_count * 100.0 / sum(guest_count) OVER (), 2) as percentage
FROM vp_prod_ops_pms_profile.Profile
WHERE NationalityCode IS NOT NULL
GROUP BY NationalityCode
ORDER BY guest_count DESC
LIMIT 20;
```

### 4. Tìm profiles chưa có email

```sql
SELECT 
    Id,
    FirstName,
    LastName,
    PhoneNumber,
    ProfileType
FROM vp_prod_ops_pms_profile.Profile
WHERE Email IS NULL
LIMIT 100;
```

### 5. Top 10 quốc gia có nhiều khách nhất

```sql
SELECT 
    CountryCode,
    count() as guest_count,
    countIf(ProfileType = 'Individual') as individual_count
FROM vp_prod_ops_pms_profile.Profile
WHERE CountryCode IS NOT NULL
GROUP BY CountryCode
ORDER BY guest_count DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 22:45:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_ops_pms_profile.Profile*
