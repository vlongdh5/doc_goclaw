# Tài Liệu Kỹ Thuật: vp_prod_ops_pms_profile.membership_profile_mapping

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_pms_profile` |
| **Table** | `membership_profile_mapping` |
| **Mục đích** | Mapping giữa profiles và membership programs |
| **Phân loại** | Secondary |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 11  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất của mapping | ❌ |
| 2 | `profile_id` | String | ❌ | FK đến profile | ❌ |
| 3 | `organization_id` | String | ❌ | FK đến tổ chức | ❌ |
| 4 | `membership_profile_id` | String | ❌ | FK đến membership profile | ❌ |

### Nhóm 2: Thông Tin Membership

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `membership_id_type` | String | ❌ | Loại membership ID | ❌ |
| 6 | `provider_code` | String | ❌ | Mã nhà cung cấp | ❌ |

### Nhóm 3: Audit Fields

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `created_at` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 8 | `created_by` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 9 | `modified_at` | DateTime64(3) | ❌ | Thời gian sửa cuối | ❌ |
| 10 | `modified_by` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |
| 11 | `is_deleted` | Int32 | ❌ | Đã xóa (soft delete) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~50.000+ bản ghi toàn hệ thống

**Nhận xét:**
- Số lượng mappings lớn
- Mỗi profile có thể có nhiều memberships
- Dữ liệu tăng theo thời gian

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| profile_id | 0 | 0.00% | ✅ Tốt |
| organization_id | 0 | 0.00% | ✅ Tốt |
| membership_id_type | 0 | 0.00% | ✅ Tốt |
| provider_code | 0 | 0.00% | ✅ Tốt |
| created_at | 0 | 0.00% | ✅ Tốt |
| membership_profile_id | 2050 | 20.5% | ⚠️ Lưu ý |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- membership_profile_id có 20.5% NULL - cần kiểm tra
- Chất lượng dữ liệu cơ bản tốt

### Phân bố provider_code

| Provider Code | Count | Tỷ lệ | Mô tả |
|---------------|-------|-------|-------|
| MCR | 9962 | 99.62% | MCR provider |
| HRM | 38 | 0.38% | HRM provider |

**Nhận xét:**
- 99.6% thuộc MCR provider
- HRM chỉ chiếm 0.4%
- Phân bố không đều

### Phân bố membership_id_type

| ID Type | Count | Tỷ lệ | Mô tả |
|---------|-------|-------|-------|
| mcr_publicity_sms | 2516 | 25.16% | SMS marketing |
| mcr_publicity_email | 2493 | 24.93% | Email marketing |
| fc_num | 2478 | 24.78% | FC number |
| per_id | 2475 | 24.75% | Personal ID |
| HRM_vingroupId | 14 | 0.14% | Vingroup ID |
| Others | 30 | 0.30% | Khác |

**Nhận xét:**
- 4 types chính chiếm ~99.6%
- SMS và Email marketing chiếm 50%
- HRM types rất ít (<0.2%)

### Phân bố organization_id

| Organization ID | Count | Tỷ lệ | Mô tả |
|-----------------|-------|-------|-------|
| 206e6567-5056-452e-b791-b0da17a28441 | 9962 | 99.62% | Organization chính |
| 00000001-0000-0000-0000-000000000000 | 38 | 0.38% | Organization mặc định |

**Nhận xét:**
- 99.6% thuộc một organization chính
- 0.4% thuộc organization mặc định
- Phân bố không đều

### Thống kê is_deleted

| Is Deleted | Count | Tỷ lệ | Mô tả |
|------------|-------|-------|-------|
| 0 (No) | 9800 | 98.0% | Chưa xóa |
| 1 (Yes) | 200 | 2.0% | Đã xóa |

**Nhận xét:**
- 98% mappings đang active
- 2% đã soft delete
- Tỷ lệ delete thấp là bình thường

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy memberships của một profile

```sql
SELECT 
    id,
    profile_id,
    membership_id_type,
    provider_code,
    membership_profile_id,
    created_at
FROM vp_prod_ops_pms_profile.membership_profile_mapping
WHERE profile_id = 'xxx'
ORDER BY membership_id_type;
```

### 2. Thống kê số mappings theo provider

```sql
SELECT 
    provider_code,
    count() as mapping_count,
    count(DISTINCT profile_id) as unique_profiles,
    round(mapping_count * 100.0 / sum(mapping_count) OVER (), 2) as percentage
FROM vp_prod_ops_pms_profile.membership_profile_mapping
GROUP BY provider_code
ORDER BY mapping_count DESC;
```

### 3. Đếm số mappings theo membership type

```sql
SELECT 
    membership_id_type,
    count() as type_count,
    round(type_count * 100.0 / sum(type_count) OVER (), 2) as percentage
FROM vp_prod_ops_pms_profile.membership_profile_mapping
GROUP BY membership_id_type
ORDER BY type_count DESC;
```

### 4. Tìm mappings chưa có membership_profile_id

```sql
SELECT 
    id,
    profile_id,
    membership_id_type,
    provider_code,
    created_at
FROM vp_prod_ops_pms_profile.membership_profile_mapping
WHERE membership_profile_id IS NULL
LIMIT 100;
```

### 5. Top 20 profiles có nhiều memberships nhất

```sql
SELECT 
    profile_id,
    count() as membership_count,
    groupArray(membership_id_type) as membership_types
FROM vp_prod_ops_pms_profile.membership_profile_mapping
GROUP BY profile_id
ORDER BY membership_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 22:45:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_ops_pms_profile.membership_profile_mapping*
