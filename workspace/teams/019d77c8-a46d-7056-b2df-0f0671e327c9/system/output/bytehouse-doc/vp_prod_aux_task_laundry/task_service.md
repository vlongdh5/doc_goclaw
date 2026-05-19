# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task_service

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task_service` |
| **Mục đích** | Cấu hình các dịch vụ laundry chính |
| **Phân loại** | Bảng cấu hình (Configuration/Service Catalog) |
| **Số bản ghi** | 169 |
| **Số cột** | 17 |
| **Tỷ lệ NULL trung bình** | 13.85% |

---

## 🎯 Mục Đích Bảng

Bảng `task_service` định nghĩa các dịch vụ laundry chính:
- Giặt sấy (Laundry)
- Giặt khô (Dry Cleaning)
- Là ủi (Ironing)
- Và các dịch vụ khác

Mỗi service có cost, costType (percent/cost), và SLA mặc định.

---

## 📊 Cấu Trúc Bảng

| STT | Trường | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|--------|-------------|----------|-------|
| 1 | `id` | String | ❌ | ID duy nhất (PK) |
| 2 | `name` | String | ❌ | Tên service (19 unique) |
| 3 | `code` | String | ❌ | Mã service (16 unique) |
| 4 | `description` | String | ✅ | Mô tả (46 unique, 7.7% NULL) |
| 5 | `order` | Int8 | ✅ | Thứ tự hiển thị (4 unique, 78.7% NULL) |
| 6 | `hotelId` | String | ❌ | ID khách sạn (71 unique) |
| 7 | `classType` | String | ✅ | Loại class (92.9% NULL) |
| 8 | `organizationId` | String | ❌ | ID tổ chức (6 unique) |
| 9 | `status` | Int8 | ❌ | Trạng thái (100% = 1) |
| 10 | `createdAt` | DateTime64(3) | ✅ | Thời gian tạo |
| 11 | `updatedAt` | DateTime64(3) | ✅ | Thời gian cập nhật |
| 12 | `createdBy` | String | ❌ | ID người tạo (31 unique) |
| 13 | `updatedBy` | String | ✅ | ID người cập nhật (53.3% NULL) |
| 14 | `isDeleted` | Int8 | ❌ | Cờ xóa logic |
| 15 | `cost` | Int32 | ✅ | Chi phí (9 unique, 3% NULL) |
| 16 | `costType` | Enum8 | ❌ | Loại chi phí: percent/cost |
| 17 | `sla` | Int32 | ✅ | SLA mặc định (phút) (9 unique) |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê costType
| CostType | Số lượng | Tỷ lệ |
|----------|----------|-------|
| percent | 169 | 100% |

### Thống kê isDeleted
| Giá trị | Số lượng | Tỷ lệ |
|---------|----------|-------|
| 0 | 146 | 86.4% |
| 1 | 23 | 13.6% |

### Thống kê cost (9 giá trị duy nhất)
| Cost | Số lượng | Ý nghĩa |
|------|----------|---------|
| 200 | 78 | 200% hoặc 200 đơn vị |
| 100 | 75 | 100% hoặc 100 đơn vị |
| 150 | 5 | 150% |
| 500 | 1 | 500% |

### Thống kê sla (9 giá trị duy nhất)
| SLA (phút) | Số lượng | Ý nghĩa |
|------------|----------|---------|
| 12 | 128 | 12 giờ (75.7%) |
| 4 | 20 | 4 giờ (11.8%) |
| 24 | 5 | 24 giờ |
| 0 | 5 | Không có SLA |
| 3 | 4 | 3 giờ |

### Top organizationId
| OrganizationId | Số lượng | Tỷ lệ |
|----------------|----------|-------|
| 00000001-0000-0000-0000-000000000000 | 96 | 56.8% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 38 | 22.5% |
| 206e6567-5056-452e-b791-b0da17a28441 | 29 | 17.2% |

### Chất lượng dữ liệu
| Trường | % NULL | Đánh giá |
|--------|--------|----------|
| id, name, code, hotelId | 0% | ✅ Tốt |
| organizationId, status, costType | 0% | ✅ Tốt |
| createdBy, createdAt, updatedAt | 0% | ✅ Tốt |
| sla, cost | 0% | ✅ Tốt |
| description | 7.7% | ✅ Tốt |
| updatedBy | 53.3% | ⚠️ Cao |
| order | 78.7% | ❌ Rất cao |
| classType | 92.9% | ❌ Rất cao |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do |
|--------|--------|-------|
| **PII** | createdBy, updatedBy | Thông tin nhân viên |
| **Business** | cost, costType, sla | Chính sách giá và SLA |
| **Business** | hotelId, organizationId | Định danh nội bộ |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
task_service (1) ──< task_job (N)
   │
   └── Service chứa các Jobs

task_service (1) ──< task (N)
   │
   └── serviceId (FK)

task_service (1) ──< task_discount (N)
   │
   └── Áp dụng discount cho service

User (1) ──< task_service (N)
   │
   └── createdBy, updatedBy (FK logic)
```

---

## 🛠️ Query Mẫu

### 1. Danh sách service đang active

```sql
SELECT 
    id,
    code,
    name,
    cost,
    costType,
    sla,
    hotelId
FROM vp_prod_aux_task_laundry.task_service
WHERE isDeleted = 0
ORDER BY sla, code;
```

### 2. Service theo SLA

```sql
SELECT 
    sla,
    count() as service_count,
    avg(cost) as avg_cost,
    sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_task_laundry.task_service
GROUP BY sla
ORDER BY sla;
```

### 3. Service theo hotel

```sql
SELECT 
    hotelId,
    count() as service_count,
    avg(sla) as avg_sla,
    avg(cost) as avg_cost,
    sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_task_laundry.task_service
GROUP BY hotelId
ORDER BY service_count DESC
LIMIT 20;
```

### 4. Service có SLA nhanh (≤ 4 giờ)

```sql
SELECT 
    code,
    name,
    sla,
    cost,
    hotelId,
    organizationId
FROM vp_prod_aux_task_laundry.task_service
WHERE sla <= 4
  AND isDeleted = 0
ORDER BY sla, cost;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **costType 100% = percent**: Tất cả service dùng percent, không có fixed cost
2. **sla 0% NULL**: 100% service có SLA - tốt cho tracking
3. **cost 97% có giá trị**: Hầu hết service có cost định nghĩa
4. **order 78.7% NULL**: Thứ tự hiển thị không được sử dụng
5. **classType 92.9% NULL**: Không được sử dụng
6. **updatedBy 53.3% NULL**: Nhiều bản ghi không track người sửa
7. **Multi-tenancy**: Hỗ trợ hotelId (71 hotels) và organizationId (6 orgs)
8. **Soft Delete**: Sử dụng isDeleted flag
9. **SLA Distribution**: 75.7% service có SLA 12 giờ, 11.8% có SLA 4 giờ

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (169 records analyzed)*
