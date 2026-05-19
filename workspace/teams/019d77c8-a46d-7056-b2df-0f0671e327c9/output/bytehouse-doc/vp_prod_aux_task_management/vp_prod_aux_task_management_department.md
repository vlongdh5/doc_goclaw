# Tài Liệu Kỹ Thuật: vp_prod_aux_task_management.department

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_management` |
| **Table** | `department` |
| **Mục đích** | Lưu trữ thông tin các phòng ban/department trong hệ thống task |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 20  
**Tổng số bản ghi:** 921

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - ID duy nhất department | ❌ |
| 2 | `code` | String | ❌ | Mã department | ❌ |
| 3 | `name` | String | ❌ | Tên department | ❌ |

### Nhóm 2: Thông Tin Mô Tả

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 5 | `color` | String | ❌ | Màu sắc hiển thị | ❌ |
| 6 | `scope` | Nullable(String) | ✅ | Phạm vi áp dụng | ❌ |

### Nhóm 3: Phân Công Mặc Định

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `defaultAssigneeId` | Nullable(String) | ✅ | ID người phụ trách mặc định | ⚠️ PII |
| 8 | `defaultAssigneeName` | Nullable(String) | ✅ | Tên người phụ trách mặc định | ⚠️ PII |
| 9 | `defaultCashierCode` | Nullable(String) | ✅ | Mã thu ngân mặc định | ❌ |
| 10 | `defaultCashierName` | Nullable(String) | ✅ | Tên thu ngân mặc định | ⚠️ PII |

### Nhóm 4: Tổ Chức và Khách Sạn

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `hotelId` | String | ❌ | ID khách sạn | ❌ |
| 12 | `organizationId` | String | ❌ | ID tổ chức | ❌ |
| 13 | `applicationCode` | Nullable(String) | ✅ | Mã ứng dụng (portal-*) | ❌ |

### Nhóm 5: Trạng Thái và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `status` | Nullable(Int8) | ✅ | Trạng thái hoạt động | ❌ |
| 15 | `isDeleted` | Nullable(Int8) | ✅ | Đã xóa (soft delete) | ❌ |
| 16 | `useTaskList` | Nullable(Int8) | ✅ | Sử dụng danh sách task | ❌ |

### Nhóm 6: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `createdAt` | Nullable(DateTime64(3)) | ✅ | Thời gian tạo | ❌ |
| 18 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |
| 19 | `createdBy` | String | ❌ | Người tạo | ⚠️ PII |
| 20 | `updatedBy` | Nullable(String) | ✅ | Người sửa cuối | ⚠️ PII |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 921 bản ghi

**Nhận xét:**
- Số lượng department vừa phải
- Đây là bảng cấu hình, dữ liệu thay đổi chậm
- Mỗi department có thể có hàng nghìn task

### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| createdAt | 2020-01-01 | 2026-04-13 |
| updatedAt | 2020-01-01 | 2026-04-13 |

**Nhận xét:**
- Department đầu tiên được tạo từ năm 2020
- Dữ liệu được cập nhật thường xuyên
- Khoảng thời gian hoạt động ~6 năm

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| hotelId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| defaultAssigneeId | 684 | 74.20% | ⚠️ Không bắt buộc |
| defaultCashierCode | 669 | 72.60% | ⚠️ Không bắt buộc |

**Nhận xét:**
- Các trường khóa và bắt buộc đều 100% có dữ liệu
- Trường phân công mặc định có tỷ lệ NULL cao (~74%)
- Không phải department nào cũng cần assignee/cashier mặc định

### Phân bố trạng thái status

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 1 (Active) | 883 | 95.87% | Đang hoạt động |
| 0 (Inactive) | 38 | 4.13% | Không hoạt động |

**Nhận xét:**
- 95.87% department đang hoạt động
- 4.13% department không hoạt động
- Tỷ lệ department active rất cao

### Top applicationCode

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| portal-task-management | 321 | 34.85% | Quản lý task |
| portal-house-keeping | 273 | 29.64% | Buồng phòng |
| portal-aux-laundry | 91 | 9.88% | Giặt là |
| portal-aux-transportation | 83 | 9.01% | Vận chuyển |
| portal-food-and-beverage | 76 | 8.25% | Ẩm thực |

**Nhận xét:**
- Task management và House keeping chiếm 64.5%
- Đa dạng ứng dụng: laundry, transportation, F&B
- Phân bố theo nhu cầu nghiệp vụ thực tế

### Numeric field stats: useTaskList

| Metric | Giá trị |
|--------|---------|
| Trung bình | 0.08 |
| Median | 0 |
| Min | 0 |
| Max | 1 |

**Nhận xét:**
- Chỉ 8% department sử dụng task list
- Đa số (92%) không dùng task list
- Tính năng task list chưa được áp dụng rộng rãi

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách department đang hoạt động của 1 khách sạn

```sql
SELECT 
    id,
    code,
    name,
    color,
    defaultAssigneeName
FROM vp_prod_aux_task_management.department
WHERE hotelId = 'xxx'
  AND status = 1
  AND isDeleted = 0
ORDER BY name;
```

### 2. Đếm số department theo application

```sql
SELECT 
    applicationCode,
    count() as dept_count,
    countIf(status = 1) as active_count
FROM vp_prod_aux_task_management.department
GROUP BY applicationCode
ORDER BY dept_count DESC;
```

### 3. Tìm department không có người phụ trách mặc định

```sql
SELECT 
    id,
    code,
    name,
    hotelId,
    applicationCode
FROM vp_prod_aux_task_management.department
WHERE defaultAssigneeId IS NULL
  AND status = 1
ORDER BY hotelId, name;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 14:50:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_aux_task_management.department*
