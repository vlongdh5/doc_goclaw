# Tài Liệu Kỹ Thuật: vp_prod_ops_accounts_receivable.ProfileLinkAR

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Table** | `ProfileLinkAR` |
| **Mục đích** | Bảng liên kết giữa Profiles và AR accounts |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 13  
**Tổng số bản ghi:** 3,258

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - Định danh link | ❌ |
| 2 | `ProfileId` | String | ❌ | FK - Profile ID | ❌ |
| 3 | `ARId` | String | ❌ | FK - AR account ID | ❌ |

### Nhóm 2: Thông Tin Cá Nhân (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `FirstName` | Nullable(String) | ✅ | Tên | ⚠️ PII |
| 5 | `LastName` | Nullable(String) | ✅ | Họ | ⚠️ PII |
| 6 | `Name` | Nullable(String) | ❌ | Tên đầy đủ | ⚠️ PII |

### Nhóm 3: Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `Type` | Nullable(String) | ❌ | Loại link (PROFILE, PAYMENT_METHOD) | ❌ |
| 8 | `code` | Nullable(String) | ✅ | Mã link | ❌ |

### Nhóm 4: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `PropertyId` | Nullable(String) | ❌ | FK - Property ID | ❌ |
| 10 | `OrganizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 5: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `Status` | Nullable(String) | ❌ | Trạng thái (ACTIVE) | ❌ |

### Nhóm 6: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `DateCreated` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 13 | `DateModified` | Nullable(DateTime64(3)) | ❌ | Thời gian sửa | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 3,258 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| ProfileId | 0 | 0.00% | ✅ Tốt |
| ARId | 0 | 0.00% | ✅ Tốt |
| Name | 0 | 0.00% | ✅ Tốt |
| Type | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| FirstName | 1,400 | 43.00% | ⚠️ 43% không có first name |
| LastName | 3,258 | 100.00% | ⚠️ Tất cả NULL |
| code | 2,271 | 69.70% | ⚠️ 70% không có code |

**Nhận xét:**
- Các trường khóa 100% đầy đủ
- LastName 100% NULL - không sử dụng field này
- FirstName 43% NULL - có thể lấy từ Name field
- code 70% NULL - không bắt buộc

### Type distribution

| Type | Count | Tỷ lệ |
|------|-------|-------|
| PROFILE | 1,856 | 56.97% |
| PAYMENT_METHOD | 1,402 | 43.03% |

**Nhận xét:**
- 57% links là PROFILE
- 43% là PAYMENT_METHOD

### Status distribution

| Status | Count | Tỷ lệ |
|--------|-------|-------|
| ACTIVE | 3,258 | 100% |

**Nhận xét:**
- 100% links đang active
- Không có inactive links

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 1,969 | 60.44% |
| 206e6567-5056-452e-b791-b0da17a28441 | 561 | 17.22% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 542 | 16.64% |

**Nhận xét:**
- 3 organizations chiếm 94.3% links
- Organization chính (0x01) chiếm 60%

### ARId stats

| Metric | Giá trị |
|--------|---------|
| Unique ARIds | 1,528 |
| Total records | 3,258 |
| Ratio | ~2.1 records/AR |

**Nhận xét:**
- 1,528 AR accounts có link
- Ratio 2.1 records/AR (có thể do multiple profiles hoặc payment methods)

### ProfileId stats

| Metric | Giá trị |
|--------|---------|
| Unique ProfileIds | 3,258 |
| Total records | 3,258 |
| Ratio | 1:1 |

**Nhận xét:**
- Mỗi ProfileId có 1 record duy nhất
- 1:1 mapping giữa records và profiles

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy links theo AR account

```sql
SELECT Id, ProfileId, Name, Type, Status
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
WHERE ARId = {ar_id}
  AND Status = 'ACTIVE'
ORDER BY Name ASC;
```

### 2. Đếm links theo type

```sql
SELECT Type, count() as link_count
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
GROUP BY Type
ORDER BY link_count DESC;
```

### 3. Tìm profiles linked với AR

```sql
SELECT pl.ARId, pl.ProfileId, pl.Name, pl.Type
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pl
WHERE pl.PropertyId = {property_id}
  AND pl.Status = 'ACTIVE'
ORDER BY pl.ARId, pl.Name;
```

### 4. Links theo organization

```sql
SELECT OrganizationId, Type, count() as link_count
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
GROUP BY OrganizationId, Type
ORDER BY OrganizationId, link_count DESC;
```

### 5. Top AR accounts theo số links

```sql
SELECT ARId, count() as link_count,
       groupArray(Name) as profile_names
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
WHERE Status = 'ACTIVE'
GROUP BY ARId
ORDER BY link_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 13:09:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_accounts_receivable.ProfileLinkAR*
