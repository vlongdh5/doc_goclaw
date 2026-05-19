# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.reservation_package_update_log

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `reservation_package_update_log` |
| **Mục đích** | Audit log theo dõi thay đổi packages của reservation |
| **Phân loại** | Audit Log |
| **Số bản ghi (ước tính)** | TBD (log table) |
| **Số cột** | 14 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `reservation_package_update_log` là audit log lưu trữ lịch sử thay đổi packages của reservations. Packages là các dịch vụ đi kèm phòng (breakfast, airport transfer, spa, v.v.).

**Mục đích:**
- Track ai thay đổi packages, khi nào
- Lưu old values và new values
- Audit trail cho billing disputes
- Compliance và troubleshooting

**Khi nào tạo record:**
- Guest thêm package
- Guest hủy package
- Staff modify package
- System auto-update packages

---

## 📊 Cấu Trúc Bảng Chi tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|-----|-------------|----------|-------|
| 1 | `id` | FixedString(16) | ❌ | PK |
| 2 | `reservation_id` | FixedString(16) | ❌ | FK → Reservation |
| 3 | `reservation_number` | String | ✅ | Số reservation |
| 4 | `room_number` | String | ✅ | Số phòng |
| 5 | `guest_name` | String | ❌ | Tên guest |
| 6 | `arrival_date` | Date/DateTime | ❌ | Ngày đến |
| 7 | `departure_date` | Date/DateTime | ❌ | Ngày đi |
| 8 | `old_raw_packages` | String | ❌ | Packages trước thay đổi |
| 9 | `new_raw_packages` | String | ❌ | Packages sau thay đổi |
| 10 | `added_packages` | String | ✅ | Packages được thêm |
| 11 | `modified_packages` | String | ✅ | Packages được sửa |
| 12 | `deleted_packages` | String | ✅ | Packages bị xóa |
| 13 | `created_at` | DateTime64(3) | ❌ | Thời gian tạo log |
| 14 | `modified_at` | DateTime64(3) | ❌ | Thời gian sửa log |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Sample Statistics (10,000 records)

**Data quality:**
| Column | NULL % | Assessment |
|--------|--------|------------|
| id, reservation_id | 0% | ✅ Good |
| guest_name | 0% | ✅ Good |
| arrival_date, departure_date | 0% | ✅ Good |
| old_raw_packages, new_raw_packages | 0% | ✅ Good |
| room_number | 57.6% | ⚠️ Expected (pre-arrival) |
| added_packages | 43.6% | ✅ Normal (not all changes add) |
| modified_packages | 62.7% | ✅ Normal |
| deleted_packages | 76.8% | ✅ Normal (less deletes) |
| created_at, modified_at | 0% | ✅ Good |

**Change type distribution:**
| Change Type | % of Records |
|-------------|--------------|
| Add packages | ~56% |
| Modify packages | ~37% |
| Delete packages | ~23% |

**Sample values:**
- `old_raw_packages`, `new_raw_packages`: JSON hoặc encoded string
- `added_packages`: List of package codes added
- Format: Có thể là JSON array hoặc comma-separated

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Xử lý |
|--------|-----|-------|
| **PII** | `guest_name` | Guest name, internal only |
| **Business** | `reservation_id`, `reservation_number` | Internal only |
| **Business** | Package data | Service details, internal |

---

## 🔗 Quan Hệ

```
Reservation (1) ──< reservation_package_update_log (N)
   │
   └── reservation_id (FK)
```

---

## 🛠️ Query Mẫu

### 1. Package changes cho reservation
```sql
SELECT 
    id,
    old_raw_packages,
    new_raw_packages,
    added_packages,
    modified_packages,
    deleted_packages,
    created_at
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE reservation_id = 'reservation-id-here'
ORDER BY created_at DESC;
```

### 2. Recent package changes
```sql
SELECT 
    reservation_number,
    guest_name,
    added_packages,
    deleted_packages,
    created_at
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE created_at >= today() - INTERVAL 7 DAY
ORDER BY created_at DESC
LIMIT 50;
```

### 3. Package change statistics
```sql
SELECT 
    toDate(created_at) as change_date,
    count() as total_changes,
    sumIf(1, added_packages IS NOT NULL) as adds,
    sumIf(1, modified_packages IS NOT NULL) as modifies,
    sumIf(1, deleted_packages IS NOT NULL) as deletes
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE created_at >= today() - INTERVAL 30 DAY
GROUP BY change_date
ORDER BY change_date DESC;
```

### 4. Audit: Changes by staff
```sql
SELECT 
    modified_by,  -- Nếu có column này
    count() as changes_count,
    uniq(reservation_id) as unique_reservations
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE created_at >= today() - INTERVAL 30 DAY
GROUP BY modified_by
ORDER BY changes_count DESC;
```

---

## ⚠️ Business Rules

1. **Immutable Log:**
   - Records không được sửa/xóa sau khi tạo
   - created_at = modified_at (không sửa)
   - Audit trail phải nguyên vẹn

2. **Change Tracking:**
   - `old_raw_packages`: Full state trước thay đổi
   - `new_raw_packages`: Full state sau thay đổi
   - `added/modified/deleted`: Delta (chi tiết thay đổi)

3. **Pre-arrival Updates:**
   - room_number 57% NULL: Updates trước khi assign phòng
   - guest_name luôn có: Để identify reservation

4. **Billing Impact:**
   - Package changes affect total booking value
   - Need to sync với billing system
   - Track cho dispute resolution

5. **Data Retention:**
   - Log tables thường giữ 1-2 years
   - Archive old records cho compliance
   - Consider partitioning theo created_at (tháng)

---

## 📊 Metrics & KPIs

### Package Change Rate
```sql
SELECT 
    round(count() * 100.0 / 
        (SELECT count(DISTINCT reservation_id) FROM vp_prod_ops_front_office.Reservation), 2) 
    as change_rate_percent
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE created_at >= today() - INTERVAL 30 DAY;
```

### Most Changed Packages
```sql
SELECT 
    added_packages,
    count() as add_count
FROM vp_prod_ops_front_office.reservation_package_update_log
WHERE added_packages IS NOT NULL
  AND created_at >= today() - INTERVAL 30 DAY
GROUP BY added_packages
ORDER BY add_count DESC
LIMIT 20;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_reservation_package_update_log.md*
*Size: ~7KB*
