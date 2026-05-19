# INDEX: vp_prod_aux_task_laundry Database

## 📋 Tổng Quan Database

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Mục đích** | Hệ thống quản lý task Laundry (giặt là) |
| **Số bảng** | 7 |
| **Tổng số bản ghi** | ~16,856 |
| **Ngày phân tích** | 2026-04-11 |
| **Người tạo** | DA1 - Data Analysis Agent |

---

## 📊 Danh Sách Bảng

| STT | Bảng | Số bản ghi | Số cột | % NULL | Mô tả ngắn |
|-----|------|-----------|--------|--------|------------|
| 1 | [`task`](task.md) | 10,000+ | 48 | 28.19% | Bảng chính lưu trữ task laundry |
| 2 | [`task_cancel_reason`](task_cancel_reason.md) | 281 | 14 | 19.34% | Cấu hình lý do hủy task |
| 3 | [`task_discount`](task_discount.md) | 352 | 16 | 23.12% | Cấu hình chương trình giảm giá |
| 4 | [`task_group`](task_group.md) | 485 | 15 | 15.89% | Cấu hình nhóm task (GROUP/DEPARTMENT) |
| 5 | [`task_item`](task_item.md) | 3,960 | 17 | 19.87% | Cấu hình item/dịch vụ chi tiết |
| 6 | [`task_job`](task_job.md) | 1,408 | 19 | 27.26% | Cấu hình job (JOB/EXTRA) |
| 7 | [`task_service`](task_service.md) | 169 | 17 | 13.85% | Cấu hình dịch vụ laundry chính |

---

## 🏗️ Sơ Đồ Quan Hệ

```
┌─────────────────────────────────────────────────────────────────┐
│                        LAUNDRY DATABASE                          │
└─────────────────────────────────────────────────────────────────┘

                    ┌──────────────────┐
                    │  task_service    │ (169 records)
                    │  - Services      │
                    │  - cost, sla     │
                    └────────┬─────────┘
                             │ (1)
                             │
                    ┌────────▼─────────┐
                    │   task_job       │ (1,408 records)
                    │   - JOB/EXTRA    │
                    │   - defaultPrice │
                    └────────┬─────────┘
                             │ (1)
                             │
                    ┌────────▼─────────┐
                    │   task_item      │ (3,960 records)
                    │   - Items        │
                    │   - weight, unit │
                    └──────────────────┘

┌──────────────────────────────────────────────────────────────────┐
│                           CORE TABLES                             │
├──────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────────┐      ┌──────────────────┐                 │
│  │  task_group      │      │ task_cancel_     │                 │
│  │  - GROUP/DEPT    │      │ reason           │                 │
│  │  - hierarchy     │      │ - Cancel reasons │                 │
│  └────────┬─────────┘      └────────┬─────────┘                 │
│           │                         │                            │
│           │ (1)                     │ (1)                        │
│           │                         │                            │
│           ▼                         ▼                            │
│  ┌──────────────────────────────────────────────┐               │
│  │              task (10,000+ records)          │               │
│  │              - Core transaction table        │               │
│  │              - State: NEW→INPROGRESS→DONE   │               │
│  │              - Priority: high/medium/low     │               │
│  │              - guestId, roomId, serviceId    │               │
│  └──────────────────────────────────────────────┘               │
│           │                                                       │
│           │ (N)                                                   │
│           │                                                       │
│  ┌────────▼─────────┐                                            │
│  │ task_discount    │ (352 records)                              │
│  │ - percent/price  │                                            │
│  │ - expiredAt      │                                            │
│  └──────────────────┘                                            │
│                                                                   │
└──────────────────────────────────────────────────────────────────┘
```

---

## 📈 Thống Kê Tổng Hợp

### Số bản ghi theo bảng
| Bảng | Records | Tỷ lệ |
|------|---------|-------|
| task | 10,000+ | 59.3% |
| task_item | 3,960 | 23.5% |
| task_job | 1,408 | 8.4% |
| task_group | 485 | 2.9% |
| task_discount | 352 | 2.1% |
| task_cancel_reason | 281 | 1.7% |
| task_service | 169 | 1.0% |
| **TOTAL** | **16,655** | **100%** |

### Chất lượng dữ liệu
| Bảng | % NULL | Đánh giá |
|------|--------|----------|
| task_service | 13.85% | ✅ Tốt nhất |
| task_group | 15.89% | ✅ Tốt |
| task_cancel_reason | 19.34% | ✅ Tốt |
| task_item | 19.87% | ✅ Tốt |
| task_discount | 23.12% | ⚠️ Trung bình |
| task_job | 27.26% | ⚠️ Trung bình |
| task | 28.19% | ⚠️ Trung bình |

---

## 🔍 Vấn Đề Chất Lượng Dữ Liệu Chung

### Các trường có tỷ lệ NULL cao (>90%)
| Trường | Bảng | % NULL | Khuyến nghị |
|--------|------|--------|-------------|
| reporterId | task | 100% | ❌ Loại bỏ |
| expiredAt | task_discount | 100% | ⚠️ Implement hoặc loại bỏ |
| cancelReasonId | task_cancel_reason | 100% | ❌ Loại bỏ |
| classType | task, task_group, task_discount, task_item, task_job, task_service | 92-98% | ❌ Loại bỏ |
| price | task_discount | 98.3% | ⚠️ Chỉ dùng percent |
| defaultPrice | task_job | 98.6% | ⚠️ Price tính từ service/item |
| order | task_job, task_service | 78-95% | ⚠️ Không dùng |
| description | task_item | 93.9% | ⚠️ Không dùng |
| unit | task_item | 77.1% | ⚠️ Bắt buộc hoặc loại bỏ |

### Nhận xét
- **classType**: 92-98% NULL ở TẤT CẢ bảng - nên loại bỏ khỏi schema
- **reporterId, cancelReasonId**: 100% NULL - không được sử dụng
- **expiredAt**: 100% NULL - discount không có hạn - rủi ro business
- **updatedBy**: 33-72% NULL - tracking không đầy đủ

---

## 🔐 Dữ Liệu Nhạy Cảm

| Loại | Trường | Bảng |
|------|--------|------|
| **PII** | guestId, guestName | task |
| **PII** | assigneedId, assigneedName, createdBy, updatedBy | Tất cả |
| **Business** | totalPrice, cost, percent, defaultPrice | task, task_service, task_discount, task_job |
| **Business** | hotelId, organizationId, roomId | Tất cả |

---

## 🛠️ Query Mẫu Tổng Hợp

### 1. Dashboard task theo state

```sql
SELECT 
    state,
    count() as task_count,
    avg(totalPrice) as avg_price,
    avg(totalSLA) as avg_sla
FROM vp_prod_aux_task_laundry.task
WHERE isDeleted = 0
GROUP BY state
ORDER BY task_count DESC;
```

### 2. Service usage统计

```sql
SELECT 
    ts.code,
    ts.name,
    ts.sla,
    ts.cost,
    count(t.id) as usage_count,
    sum(t.totalPrice) as total_revenue
FROM vp_prod_aux_task_laundry.task t
JOIN vp_prod_aux_task_laundry.task_service ts 
  ON t.serviceId = ts.id
WHERE t.isDeleted = 0 
  AND ts.isDeleted = 0
GROUP BY ts.code, ts.name, ts.sla, ts.cost
ORDER BY usage_count DESC
LIMIT 20;
```

### 3. Hotel performance

```sql
SELECT 
    t.hotelId,
    count(t.id) as total_tasks,
    sumIf(1, t.state = 'COMPLETE') as completed,
    sumIf(1, t.state = 'CANCEL') as cancelled,
    avg(t.totalPrice) as avg_price,
    avg(t.totalSLA) as avg_sla_minutes
FROM vp_prod_aux_task_laundry.task t
WHERE t.isDeleted = 0
GROUP BY t.hotelId
ORDER BY total_tasks DESC
LIMIT 20;
```

---

## ⚠️ Khuyến Nghị

### Ưu tiên cao (🔴)
1. **Loại bỏ classType** khỏi tất cả 7 bảng - 92-98% NULL, không dùng
2. **Loại bỏ reporterId** khỏi task - 100% NULL
3. **Loại bỏ cancelReasonId** khỏi task_cancel_reason - 100% NULL (self-reference không dùng)
4. **Implement expiredAt** cho task_discount hoặc loại bỏ - 100% NULL, rủi ro business

### Ưu tiên trung bình (🟡)
5. **Review updatedBy tracking** - 33-72% NULL, không đầy đủ
6. **Review description** ở task_item - 93.9% NULL, có cần không?
7. **Review unit** ở task_item - 77.1% NULL, ảnh hưởng tính weight-based

### Ưu tiên thấp (🟢)
8. **Review defaultPrice** ở task_job - 98.6% NULL, price nên tính từ service/item
9. **Review order** fields - 78-95% NULL, có dùng sorting không?

---

## 📁 Cấu Trúc Thư Mục

```
output/bytehouse-doc/vp_prod_aux_task_laundry/
├── INDEX.md (file này)
├── task.md
├── task_cancel_reason.md
├── task_discount.md
├── task_group.md
├── task_item.md
├── task_job.md
├── task_service.md
└── tmp/
    ├── vp_prod_aux_task_laundry_task_sample.csv
    ├── vp_prod_aux_task_laundry_task_cancel_reason_sample.csv
    ├── vp_prod_aux_task_laundry_task_discount_sample.csv
    ├── vp_prod_aux_task_laundry_task_group_sample.csv
    ├── vp_prod_aux_task_laundry_task_item_sample.csv
    ├── vp_prod_aux_task_laundry_task_job_sample.csv
    └── vp_prod_aux_task_laundry_task_service_sample.csv
```

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-11 | DA1 | Tạo tài liệu cho 7 bảng từ Bytehouse production |

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (~16,655 total records analyzed)*
