# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task_service

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task_service` |
| **Mục đích** | Lưu trữ danh mục services (dịch vụ laundry) với cấu hình giá và SLA |
| **Phân loại** | Secondary |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 17  
**Tổng số bản ghi:** 169

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh service | ❌ |
| 2 | `code` | String | ❌ | Mã service | ❌ |
| 3 | `name` | String | ❌ | Tên service | ❌ |

### Nhóm 2: Thông Tin Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 5 | `order` | Nullable(Int8) | ✅ | Thứ tự hiển thị | ❌ |
| 6 | `cost` | Nullable(Int32) | ✅ | Chi phí/giá | ❌ |
| 7 | `costType` | Enum8 | ❌ | Loại chi phí (percent, cost) | ❌ |
| 8 | `sla` | Nullable(Int32) | ❌ | Thời gian SLA (giờ) | ❌ |

### Nhóm 3: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `hotelId` | Nullable(String) | ❌ | FK - Hotel ID | ❌ |
| 10 | `classType` | Nullable(String) | ✅ | Loại phân hạng | ❌ |
| 11 | `organizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 4: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `status` | Nullable(Int8) | ❌ | Status code (1: Active) | ❌ |

### Nhóm 5: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 14 | `updatedAt` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 15 | `createdBy` | String | ❌ | User tạo | ❌ |
| 16 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 17 | `isDeleted` | Nullable(Int8) | ❌ | Soft delete flag (0: Active) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 169 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| code | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| sla | 0 | 0.00% | ✅ Tốt |
| costType | 0 | 0.00% | ✅ Tốt |
| description | 13 | 7.69% | ✅ 92% có mô tả |
| order | 133 | 78.70% | ⚠️ 79% không có thứ tự |
| cost | 5 | 2.96% | ✅ 97% có giá |

**Nhận xét:**
- Các trường chính 100% đầy đủ
- sla 100% đầy đủ - quan trọng cho service
- order 79% NULL - thứ tự không bắt buộc

### Cost distribution (top values)

| Cost | Count | Tỷ lệ |
|------|-------|-------|
| 200 | 78 | 46.15% |
| 100 | 75 | 44.38% |
| 150 | 5 | 2.96% |
| 500 | 1 | 0.59% |

**Nhận xét:**
- 2 mức giá phổ biến: 100 và 200 (chiếm 90.5%)
- 9 unique cost values

### SLA distribution (top values)

| SLA (hours) | Count | Tỷ lệ |
|-------------|-------|-------|
| 12 | 128 | 75.74% |
| 4 | 20 | 11.83% |
| 24 | 5 | 2.96% |
| 0 | 5 | 2.96% |
| 3 | 4 | 2.37% |

**Nhận xét:**
- 75.7% services có SLA 12 giờ
- 11.8% có SLA 4 giờ (express)
- 9 unique SLA values

### CostType distribution

| CostType | Count | Tỷ lệ |
|----------|-------|-------|
| percent | 169 | 100% |

**Nhận xét:**
- 100% dùng percent - cost type không đa dạng

### isDeleted distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 146 | 86.39% |
| 1 | 23 | 13.61% |

**Nhận xét:**
- 86.4% services đang active
- 13.6% đã soft delete

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy services active theo hotel

```sql
SELECT id, code, name, cost, costType, sla, description
FROM vp_prod_aux_task_laundry.task_service
WHERE hotelId = {hotel_id}
  AND isDeleted = 0
ORDER BY sla ASC, name ASC;
```

### 2. Đếm services theo SLA

```sql
SELECT sla, count() as service_count
FROM vp_prod_aux_task_laundry.task_service
WHERE isDeleted = 0
GROUP BY sla
ORDER BY sla ASC;
```

### 3. Express services (SLA < 12 hours)

```sql
SELECT id, code, name, sla, cost
FROM vp_prod_aux_task_laundry.task_service
WHERE sla < 12
  AND isDeleted = 0
ORDER BY sla ASC;
```

### 4. Services theo organization

```sql
SELECT organizationId, count() as svc_count, avg(sla) as avg_sla, avg(cost) as avg_cost
FROM vp_prod_aux_task_laundry.task_service
WHERE isDeleted = 0
GROUP BY organizationId
ORDER BY svc_count DESC;
```

### 5. Top services theo số tasks sử dụng

```sql
SELECT ts.id, ts.code, ts.name, count(t.id) as task_count
FROM vp_prod_aux_task_laundry.task_service ts
LEFT JOIN vp_prod_aux_task_laundry.task t ON ts.id = t.serviceId
WHERE ts.isDeleted = 0
GROUP BY ts.id, ts.code, ts.name
ORDER BY task_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:04:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_task_laundry.task_service*
