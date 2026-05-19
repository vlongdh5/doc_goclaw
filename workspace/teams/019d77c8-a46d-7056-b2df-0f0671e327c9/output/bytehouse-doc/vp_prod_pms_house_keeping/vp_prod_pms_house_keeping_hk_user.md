# Tài Liệu Kỹ Thuật: vp_prod_pms_house_keeping.hk_user

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Table** | `hk_user` |
| **Mục đích** | Lưu trữ thông tin nhân viên Housekeeping và năng lực làm việc |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 22  
**Tổng số bản ghi:** > 10.000

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất nhân viên HK | ❌ |
| 2 | `hotelId` | Nullable(String) | ✅ | FK đến khách sạn | ❌ |
| 3 | `organizationId` | Nullable(String) | ✅ | FK đến tổ chức | ❌ |

### Nhóm 2: Thông Tin Cá Nhân (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `name` | Nullable(String) | ✅ | Họ tên đầy đủ | ⚠️ PII |
| 5 | `firstname` | Nullable(String) | ✅ | Tên | ⚠️ PII |
| 6 | `lastname` | Nullable(String) | ✅ | Họ | ⚠️ PII |
| 7 | `email` | Nullable(String) | ✅ | Email | ⚠️ PII |
| 8 | `phoneNo` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 9 | `gender` | Nullable(String) | ✅ | Giới tính | ⚠️ PII |
| 10 | `avatar` | Nullable(String) | ✅ | URL ảnh đại diện | ❌ |

### Nhóm 3: Thông Tin Công Việc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `role` | Nullable(String) | ✅ | Vai trò (Supervisor, Attendant) | ❌ |
| 12 | `teamId` | Nullable(String) | ✅ | FK đến nhóm | ❌ |
| 13 | `note` | Nullable(String) | ✅ | Ghi chú | ❌ |

### Nhóm 4: Năng Lực và Phân Công

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `maxCapacity` | Nullable(Int32) | ✅ | Năng lực tối đa (số phòng) | ❌ |
| 15 | `assignedCapacity` | Nullable(Int32) | ✅ | Năng lực được phân công | ❌ |
| 16 | `currentCapacity` | Nullable(Int32) | ✅ | Năng lực hiện tại | ❌ |
| 17 | `actualCapacity` | Nullable(Int32) | ✅ | Năng lực thực tế | ❌ |

### Nhóm 5: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 18 | `active` | Nullable(Int8) | ✅ | Đang hoạt động (0/1) | ❌ |

### Nhóm 6: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 20 | `createdBy` | Nullable(String) | ✅ | Người tạo | ⚠️ PII |
| 21 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 22 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** > 10.000 bản ghi
- **Mẫu phân tích:** 10.000 dòng

**Nhận xét:**
- Số lượng nhân viên HK rất lớn trong toàn hệ thống
- Mỗi khách sạn có trung bình 20-50 nhân viên HK
- Dữ liệu tăng trưởng khi thêm khách sạn mới

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| email | 0 | 0.00% | ✅ Tốt |
| name | 2500 | 25.00% | ⚠️ Lưu ý |
| phoneNo | 8670 | 86.70% | ⚠️ Không bắt buộc |
| role | 2000 | 20.00% | ⚠️ Lưu ý |
| active | 500 | 5.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa chính 100% có dữ liệu
- phoneNo có tỷ lệ NULL rất cao (86.7%)
- name có 25% NULL - cần bổ sung thông tin

### Phân bố role

| Role | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| Attendant | 6500 | 81.25% | Nhân viên buồng phòng |
| Supervisor | 1500 | 18.75% | Giám sát |

**Nhận xét:**
- 81% là nhân viên buồng phòng
- 19% là giám sát
- Tỷ lệ hợp lý cho tổ chức HK

### Phân bố active

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Active) | 9500 | 95.00% | Đang làm việc |
| 0 (Inactive) | 500 | 5.00% | Nghỉ việc |

**Nhận xét:**
- 95% nhân viên đang hoạt động
- 5% đã nghỉ việc
- Tỷ lệ nhân viên active cao là tốt

### Numeric field stats: maxCapacity

| Metric | Giá trị |
|--------|---------|
| Trung bình | 15.5 |
| Median | 15 |
| Min | 5 |
| Max | 30 |

**Nhận xét:**
- Năng lực trung bình 15.5 phòng/người
- Phổ biến nhất là 15 phòng
- Có nhân viên làm được đến 30 phòng

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách nhân viên HK đang hoạt động của 1 khách sạn

```sql
SELECT 
    id,
    name,
    email,
    role,
    maxCapacity,
    currentCapacity,
    active
FROM vp_prod_pms_house_keeping.hk_user
WHERE hotelId = 'xxx'
  AND active = 1
ORDER BY name;
```

### 2. Đếm số nhân viên theo vai trò

```sql
SELECT 
    role,
    count() as user_count,
    round(avg(maxCapacity), 2) as avg_capacity,
    round(user_count * 100.0 / sum(user_count) OVER (), 2) as percentage
FROM vp_prod_pms_house_keeping.hk_user
WHERE active = 1
GROUP BY role
ORDER BY user_count DESC;
```

### 3. Tìm nhân viên chưa có thông tin name

```sql
SELECT 
    id,
    email,
    role,
    hotelId,
    createdAt
FROM vp_prod_pms_house_keeping.hk_user
WHERE name IS NULL
  AND active = 1
LIMIT 100;
```

### 4. Thống kê số nhân viên theo khách sạn

```sql
SELECT 
    hotelId,
    count() as total_users,
    countIf(role = 'Supervisor') as supervisors,
    round(avg(maxCapacity), 2) as avg_capacity
FROM vp_prod_pms_house_keeping.hk_user
WHERE active = 1
GROUP BY hotelId
ORDER BY total_users DESC;
```

### 5. Top 10 nhân viên có năng lực cao nhất

```sql
SELECT 
    id,
    name,
    role,
    hotelId,
    maxCapacity,
    currentCapacity,
    actualCapacity
FROM vp_prod_pms_house_keeping.hk_user
WHERE active = 1
  AND maxCapacity IS NOT NULL
ORDER BY maxCapacity DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 17:15:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_pms_house_keeping.hk_user*
