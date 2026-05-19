# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task_job

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task_job` |
| **Mục đích** | Lưu trữ danh mục jobs (công việc) có thể giao trong hệ thống laundry |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 19  
**Tổng số bản ghi:** 1,408

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh job | ❌ |
| 2 | `code` | String | ❌ | Mã job | ❌ |
| 3 | `name` | String | ❌ | Tên job | ❌ |

### Nhóm 2: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 5 | `order` | Nullable(Int8) | ✅ | Thứ tự hiển thị | ❌ |
| 6 | `defaultPrice` | Nullable(Int32) | ✅ | Giá mặc định | ❌ |
| 7 | `defaultSLA` | Nullable(Int32) | ✅ | Thời gian SLA mặc định (phút) | ❌ |
| 8 | `transactionCode` | Nullable(String) | ✅ | Mã giao dịch liên kết | ❌ |
| 9 | `type` | Enum8 | ❌ | Loại (JOB, EXTRA) | ❌ |

### Nhóm 3: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `hotelId` | Nullable(String) | ❌ | FK - Hotel ID | ❌ |
| 11 | `classType` | Nullable(String) | ✅ | Loại phân hạng | ❌ |
| 12 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |
| 13 | `source` | Nullable(String) | ❌ | Nguồn gốc (internal, pms-configuration) | ❌ |

### Nhóm 4: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `status` | Nullable(Int8) | ❌ | Status code (1: Active) | ❌ |

### Nhóm 5: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 16 | `updatedAt` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 17 | `createdBy` | String | ❌ | User tạo | ❌ |
| 18 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 19 | `isDeleted` | Nullable(Int8) | ❌ | Soft delete flag (0: Active) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 1,408 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| type | 0 | 0.00% | ✅ Tốt |
| description | 722 | 51.28% | ⚠️ 51% không có mô tả |
| defaultPrice | 1,388 | 98.58% | ⚠️ Hầu hết không có giá |
| defaultSLA | 1,246 | 88.49% | ⚠️ 88% không có SLA |
| order | 1,336 | 94.89% | ⚠️ 95% không có thứ tự |

**Nhận xét:**
- Các trường chính (id, code, name, type) 100% đầy đủ
- defaultPrice 98.6% NULL - giá được set ở level khác
- defaultSLA 88.5% NULL - SLA được set ở level service

### Type distribution

| Type | Count | Tỷ lệ |
|------|-------|-------|
| JOB | 1,178 | 83.66% |
| EXTRA | 230 | 16.34% |

**Nhận xét:**
- 83.7% là JOB chính
- 16.3% là EXTRA services

### Source distribution

| Source | Count | Tỷ lệ |
|--------|-------|-------|
| internal | 1,088 | 77.27% |
| pms-configuration | 320 | 22.73% |

**Nhận xét:**
- 77.3% jobs từ nguồn internal
- 22.7% từ pms-configuration

### isDeleted distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,170 | 83.10% |
| 1 | 238 | 16.90% |

**Nhận xét:**
- 83.1% jobs đang active
- 16.9% đã soft delete

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 766 | 54.40% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 372 | 26.42% |
| 62e47208-d46d-4e89-af2c-8fe0e8311349 | 137 | 9.73% |

**Nhận xét:**
- 3 organizations chiếm 90.5% jobs
- Organization chính (0x01) chiếm 54.4%

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách jobs active theo hotel

```sql
SELECT id, code, name, type, defaultPrice, defaultSLA
FROM vp_prod_aux_task_laundry.task_job
WHERE hotelId = {hotel_id}
  AND isDeleted = 0
ORDER BY name ASC;
```

### 2. Đếm jobs theo type

```sql
SELECT type, count() as job_count, sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_task_laundry.task_job
GROUP BY type;
```

### 3. Jobs không có default SLA

```sql
SELECT id, code, name, type, defaultPrice
FROM vp_prod_aux_task_laundry.task_job
WHERE defaultSLA IS NULL
  AND isDeleted = 0;
```

### 4. Jobs theo source

```sql
SELECT source, type, count() as cnt
FROM vp_prod_aux_task_laundry.task_job
GROUP BY source, type
ORDER BY source, cnt DESC;
```

### 5. Top hotels theo số jobs

```sql
SELECT hotelId, count() as job_count, sumIf(1, isDeleted = 0) as active_jobs
FROM vp_prod_aux_task_laundry.task_job
GROUP BY hotelId
ORDER BY job_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:01:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_task_laundry.task_job*
