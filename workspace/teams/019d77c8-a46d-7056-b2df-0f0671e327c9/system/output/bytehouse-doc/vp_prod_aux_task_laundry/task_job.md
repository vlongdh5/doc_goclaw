# Tài Liệu Kỹ Thuật: vp_prod_aux_task_laundry.task_job

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Table** | `task_job` |
| **Mục đích** | Cấu hình các job (công việc) trong laundry |
| **Phân loại** | Bảng cấu hình (Configuration/Service Catalog) |
| **Số bản ghi** | 1,408 |
| **Số cột** | 19 |
| **Tỷ lệ NULL trung bình** | 27.26% |

---

## 🎯 Mục Đích Bảng

Bảng `task_job` định nghĩa các job/công việc trong hệ thống laundry:
- **JOB**: Công việc giặt là chính
- **EXTRA**: Dịch vụ bổ sung

Mỗi job có thể có defaultPrice, defaultSLA, và transactionCode để tích hợp với hệ thống khác.

---

## 📊 Cấu Trúc Bảng

| STT | Trường | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|--------|-------------|----------|-------|
| 1 | `id` | String | ❌ | ID duy nhất (PK) |
| 2 | `name` | String | ❌ | Tên job (93 unique) |
| 3 | `code` | String | ❌ | Mã job (78 unique) |
| 4 | `description` | String | ✅ | Mô tả (111 unique, 51.3% NULL) |
| 5 | `order` | Int8 | ✅ | Thứ tự hiển thị (6 unique, 94.9% NULL) |
| 6 | `defaultPrice` | Int32 | ✅ | Giá mặc định (98.6% NULL) |
| 7 | `defaultSLA` | Int32 | ✅ | SLA mặc định (phút) (88.5% NULL) |
| 8 | `transactionCode` | String | ✅ | Mã giao dịch (55.3% NULL) |
| 9 | `hotelId` | String | ❌ | ID khách sạn (148 unique) |
| 10 | `classType` | String | ✅ | Loại class (95.7% NULL) |
| 11 | `organizationId` | String | ❌ | ID tổ chức (7 unique) |
| 12 | `source` | String | ❌ | Nguồn: internal/pms-configuration |
| 13 | `status` | Int8 | ❌ | Trạng thái |
| 14 | `createdAt` | DateTime64(3) | ✅ | Thời gian tạo |
| 15 | `updatedAt` | DateTime64(3) | ✅ | Thời gian cập nhật |
| 16 | `createdBy` | String | ❌ | ID người tạo (53 unique) |
| 17 | `updatedBy` | String | ✅ | ID người cập nhật (33.7% NULL) |
| 18 | `isDeleted` | Int8 | ❌ | Cờ xóa logic |
| 19 | `type` | Enum8 | ❌ | Loại: JOB/EXTRA |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê type
| Type | Số lượng | Tỷ lệ |
|------|----------|-------|
| JOB | 1,178 | 83.7% |
| EXTRA | 230 | 16.3% |

### Thống kê isDeleted
| Giá trị | Số lượng | Tỷ lệ |
|---------|----------|-------|
| 0 | 1,170 | 83.1% |
| 1 | 238 | 16.9% |

### Thống kê source
| Source | Số lượng | Tỷ lệ |
|--------|----------|-------|
| internal | 1,088 | 77.3% |
| pms-configuration | 320 | 22.7% |

### Thống kê status
| Giá trị | Số lượng | Tỷ lệ |
|---------|----------|-------|
| 1 | 1,407 | 99.9% |
| 0 | 1 | 0.1% |

### Top organizationId
| OrganizationId | Số lượng | Tỷ lệ |
|----------------|----------|-------|
| 00000001-0000-0000-0000-000000000000 | 766 | 54.4% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 372 | 26.4% |
| 62e47208-d46d-4e89-af2c-8fe0e8311349 | 137 | 9.7% |
| 206e6567-5056-452e-b791-b0da17a28441 | 115 | 8.2% |

### Thống kê defaultSLA
| Giá trị | Số lượng | Ý nghĩa |
|---------|----------|---------|
| 0 | 159 | Không có SLA |
| 60 | 3 | 60 phút |

### Chất lượng dữ liệu
| Trường | % NULL | Đánh giá |
|--------|--------|----------|
| id, name, code, hotelId | 0% | ✅ Tốt |
| organizationId, source, status, type | 0% | ✅ Tốt |
| createdBy, createdAt, updatedAt | 0% | ✅ Tốt |
| description | 51.3% | ⚠️ Trung bình |
| transactionCode | 55.3% | ⚠️ Trung bình |
| updatedBy | 33.7% | ⚠️ Cao |
| defaultSLA | 88.5% | ❌ Rất cao |
| order | 94.9% | ❌ Rất cao |
| defaultPrice | 98.6% | ❌ Rất cao |
| classType | 95.7% | ❌ Rất cao |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do |
|--------|--------|-------|
| **PII** | createdBy, updatedBy | Thông tin nhân viên |
| **Business** | defaultPrice, transactionCode | Thông tin giá, giao dịch |
| **Business** | hotelId, organizationId | Định danh nội bộ |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
task_job (1) ──< task (N)
   │
   └── Áp dụng gián tiếp qua service

task_job (1) ──< task_item (N)
   │
   └── Jobs chứa các items

task_service (1) ──< task_job (N)
   │
   └── Service chứa các Jobs

User (1) ──< task_job (N)
   │
   └── createdBy, updatedBy (FK logic)
```

---

## 🛠️ Query Mẫu

### 1. Danh sách job đang active

```sql
SELECT 
    id,
    code,
    name,
    type,
    defaultPrice,
    defaultSLA,
    hotelId
FROM vp_prod_aux_task_laundry.task_job
WHERE isDeleted = 0
ORDER BY type, code
LIMIT 100;
```

### 2. Job theo type

```sql
SELECT 
    type,
    count() as job_count,
    sumIf(1, isDeleted = 0) as active_count,
    avg(defaultPrice) as avg_price,
    avg(defaultSLA) as avg_sla
FROM vp_prod_aux_task_laundry.task_job
GROUP BY type;
```

### 3. Job theo hotel

```sql
SELECT 
    hotelId,
    count() as job_count,
    sumIf(1, type = 'JOB') as job_type,
    sumIf(1, type = 'EXTRA') as extra_type,
    sumIf(1, isDeleted = 0) as active_count
FROM vp_prod_aux_task_laundry.task_job
GROUP BY hotelId
ORDER BY job_count DESC
LIMIT 20;
```

### 4. Job có transaction code

```sql
SELECT 
    code,
    name,
    type,
    transactionCode,
    hotelId
FROM vp_prod_aux_task_laundry.task_job
WHERE transactionCode IS NOT NULL
  AND isDeleted = 0
ORDER BY transactionCode;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **defaultPrice 98.6% NULL**: Hầu hết job không có giá mặc định - price có thể tính từ service hoặc item
2. **defaultSLA 88.5% NULL**: SLA không được định nghĩa ở level job
3. **order 94.9% NULL**: Thứ tự hiển thị không được sử dụng
4. **classType 95.7% NULL**: Không được sử dụng
5. **transactionCode 55.3% NULL**: Chỉ 44.7% job có mã giao dịch
6. **Multi-tenancy**: Hỗ trợ hotelId và organizationId (7 orgs)
7. **Soft Delete**: Sử dụng isDeleted flag
8. **Two Types**: JOB (83.7%) và EXTRA (16.3%)

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (1,408 records analyzed)*
