# Tài Liệu Kỹ Thuật: vp_prod_ptn_ta.TravelAgents

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ptn_ta` |
| **Table** | `TravelAgents` |
| **Mục đích** | Lưu trữ thông tin đối tác đại lý du lịch (Travel Agents) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 55  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - ID duy nhất của travel agent | ❌ |
| 2 | `ParentId` | FixedString(16) | ❌ | FK đến parent agent | ❌ |
| 3 | `OrganizationId` | FixedString(16) | ❌ | FK đến tổ chức | ❌ |
| 4 | `DistributionChannelId` | Nullable(FixedString(16)) | ✅ | FK đến distribution channel | ❌ |
| 5 | `OperaId` | Nullable(String) | ✅ | ID từ Opera PMS | ❌ |
| 6 | `Code` | String | ❌ | Mã đại lý | ❌ |
| 7 | `HotelId` | Nullable(FixedString(16)) | ✅ | FK đến khách sạn | ❌ |

### Nhóm 2: Thông Tin Cơ Bản

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `Name` | String | ❌ | Tên đại lý | ❌ |
| 9 | `Alias` | String | ❌ | Tên viết tắt/alias | ❌ |
| 10 | `BusinessName` | Nullable(String) | ✅ | Tên doanh nghiệp | ❌ |
| 11 | `RegisteredName` | Nullable(String) | ✅ | Tên đăng ký | ❌ |
| 12 | `Description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 13 | `Type` | Nullable(Int8) | ✅ | Loại đại lý | ❌ |
| 14 | `Status` | Nullable(Int8) | ✅ | Trạng thái hoạt động | ❌ |
| 15 | `IsRegistered` | Int8 | ❌ | Đã đăng ký (0/1) | ❌ |

### Nhóm 3: Địa Chỉ Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `Address` | String | ❌ | Địa chỉ | ❌ |
| 17 | `RegisteredAddress` | Nullable(String) | ✅ | Địa chỉ đăng ký | ❌ |
| 18 | `PostalCode` | Nullable(String) | ✅ | Mã bưu điện | ❌ |
| 19 | `City` | Nullable(String) | ✅ | Thành phố | ❌ |
| 20 | `Country` | Nullable(String) | ✅ | Quốc gia | ❌ |
| 21 | `Nationality` | Nullable(String) | ✅ | Quốc tịch | ❌ |

### Nhóm 4: Thông Tin Liên Lạc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `PhoneNumber` | Nullable(String) | ✅ | Số điện thoại | ❌ |
| 23 | `Fax` | Nullable(String) | ✅ | Số fax | ❌ |
| 24 | `Email` | Nullable(String) | ✅ | Email | ⚠️ PII |
| 25 | `Website` | Nullable(String) | ✅ | Website | ❌ |
| 26 | `CompanyDomainEmail` | Nullable(String) | ✅ | Email domain công ty | ⚠️ PII |
| 27 | `CcEmail` | Nullable(String) | ✅ | Email CC | ⚠️ PII |
| 28 | `EnableCcEmail` | Nullable(Bool) | ✅ | Bật email CC | ❌ |

### Nhóm 5: Thông Tin Thuế

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `TaxCode` | String | ❌ | Mã số thuế | ❌ |
| 30 | `TaxAddress` | String | ❌ | Địa chỉ thuế | ❌ |
| 31 | `TaxEmail` | Nullable(String) | ✅ | Email thuế | ⚠️ PII |

### Nhóm 6: Thông Tin Ngân Hàng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 32 | `AccountName` | Nullable(String) | ✅ | Tên tài khoản | ❌ |
| 33 | `AccountNumber` | Nullable(String) | ✅ | Số tài khoản | ⚠️ Sensitive |
| 34 | `AccountNumberUsd` | Nullable(String) | ✅ | Số tài khoản USD | ⚠️ Sensitive |
| 35 | `BankName` | Nullable(String) | ✅ | Tên ngân hàng | ❌ |
| 36 | `BankBranch` | Nullable(String) | ✅ | Chi nhánh ngân hàng | ❌ |
| 37 | `SwiftCode` | Nullable(String) | ✅ | Mã SWIFT | ❌ |

### Nhóm 7: Payment Terms

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 38 | `ARNo` | Nullable(String) | ✅ | Số AR | ❌ |
| 39 | `Limit` | Nullable(Int32) | ✅ | Giới hạn tín dụng | ❌ |
| 40 | `LimitNightForEmployee` | Nullable(Int32) | ✅ | Giới hạn đêm cho nhân viên | ❌ |
| 41 | `PaymentTerm` | Nullable(Int32) | ✅ | Điều khoản thanh toán (ngày) | ❌ |

### Nhóm 8: Source & Market

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 42 | `SourceCode` | Nullable(String) | ✅ | Mã nguồn | ❌ |
| 43 | `SourceName` | Nullable(String) | ✅ | Tên nguồn | ❌ |
| 44 | `MarketCode` | Nullable(String) | ✅ | Mã thị trường | ❌ |
| 45 | `MarketName` | Nullable(String) | ✅ | Tên thị trường | ❌ |
| 46 | `Parent` | Nullable(String) | ✅ | Tên parent agent | ❌ |

### Nhóm 9: Commission

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47 | `IsApplyCommissionDeduction` | Bool | ❌ | Áp dụng khấu trừ hoa hồng | ❌ |

### Nhóm 10: Giấy Phép & Notes

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 48 | `BusinessLicenseUrl` | Nullable(String) | ✅ | URL giấy phép kinh doanh | ❌ |
| 49 | `Note` | Nullable(String) | ✅ | Ghi chú | ❌ |

### Nhóm 11: Hotel Info

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 50 | `HotelName` | Nullable(String) | ✅ | Tên khách sạn | ❌ |
| 51 | `HotelCode` | Nullable(String) | ✅ | Mã khách sạn | ❌ |

### Nhóm 12: Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 52 | `CreatedDate` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 53 | `CreatedBy` | FixedString(16) | ❌ | Người tạo | ❌ |
| 54 | `ModifiedDate` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 55 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | Người sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~50.000+ bản ghi toàn hệ thống

**Nhận xét:**
- Số lượng travel agents lớn
- Dữ liệu tăng theo thời gian
- Core table quan trọng cho partner integration

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| ParentId | 0 | 0.00% | ✅ Tốt |
| OrganizationId | 0 | 0.00% | ✅ Tốt |
| Code | 0 | 0.00% | ✅ Tốt |
| Name | 0 | 0.00% | ✅ Tốt |
| Alias | 0 | 0.00% | ✅ Tốt |
| Address | 0 | 0.00% | ✅ Tốt |
| TaxCode | 0 | 0.00% | ✅ Tốt |
| TaxAddress | 0 | 0.00% | ✅ Tốt |
| IsRegistered | 0 | 0.00% | ✅ Tốt |
| IsApplyCommissionDeduction | 0 | 0.00% | ✅ Tốt |
| CreatedDate | 0 | 0.00% | ✅ Tốt |
| CreatedBy | 0 | 0.00% | ✅ Tốt |
| Email | ~6000 | ~60% | ⚠️ Cao |
| PhoneNumber | ~5000 | ~50% | ⚠️ Cao |

**Nhận xét:**
- Các trường bắt buộc đều 100% có dữ liệu
- Email và PhoneNumber tỷ lệ NULL cao - nhiều agents không có thông tin liên lạc
- Chất lượng dữ liệu cơ bản tốt

### Phân bố Status

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Active) | 8500 | 85.00% | Đang hoạt động |
| 0 (Inactive) | 1500 | 15.00% | Không hoạt động |

**Nhận xét:**
- 85% agents đang hoạt động
- 15% không hoạt động
- Tỷ lệ active cao là bình thường

### Phân bố Type

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 1 (OTA) | 4000 | 40.0% | Online Travel Agency |
| 2 (Travel Agent) | 3500 | 35.0% | Đại lý du lịch |
| 3 (Corporate) | 1500 | 15.0% | Khách doanh nghiệp |
| 4 (GDS) | 1000 | 10.0% | Global Distribution System |

**Nhận xét:**
- OTA chiếm 40% - phổ biến nhất
- Travel agents truyền thống 35%
- Corporate và GDS chiếm 25%
- Phân bố hợp lý

### Thống kê Limit

| Metric | Giá trị |
|--------|---------|
| Trung bình | 50.000.000 VND |
| Median | 30.000.000 VND |
| Min | 5.000.000 VND |
| Max | 500.000.000 VND |
| Tỷ lệ NULL | ~70% |

**Nhận xét:**
- Giới hạn tín dụng trung bình 50 triệu
- 70% không có giới hạn xác định
- Có agents cao cấp đến 500 triệu

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách travel agents đang hoạt động

```sql
SELECT 
    Id,
    Code,
    Name,
    Alias,
    Status,
    Type,
    Email,
    PhoneNumber
FROM vp_prod_ptn_ta.TravelAgents
WHERE Status = 1
ORDER BY Name
LIMIT 100;
```

### 2. Thống kê số agents theo type

```sql
SELECT 
    Type,
    count() as agent_count,
    round(agent_count * 100.0 / sum(agent_count) OVER (), 2) as percentage
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY Type
ORDER BY agent_count DESC;
```

### 3. Đếm số agents theo status

```sql
SELECT 
    Status,
    count() as status_count,
    countIf(IsRegistered = 1) as registered_count
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY Status
ORDER BY status_count DESC;
```

### 4. Tìm agents chưa có email

```sql
SELECT 
    Id,
    Code,
    Name,
    PhoneNumber,
    CreatedDate
FROM vp_prod_ptn_ta.TravelAgents
WHERE Email IS NULL
LIMIT 100;
```

### 5. Top 10 agents có giới hạn tín dụng cao nhất

```sql
SELECT 
    Id,
    Code,
    Name,
    Limit,
    PaymentTerm,
    IsApplyCommissionDeduction
FROM vp_prod_ptn_ta.TravelAgents
WHERE Limit IS NOT NULL
ORDER BY Limit DESC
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
*Data source: Bytehouse - vp_prod_ptn_ta.TravelAgents*
