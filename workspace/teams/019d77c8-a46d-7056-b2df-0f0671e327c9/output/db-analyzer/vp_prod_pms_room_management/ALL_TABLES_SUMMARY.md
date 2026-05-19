# Database Summary: vp_prod_pms_room_management

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_room_management` |
| **Mục đích** | Quản lý trạng thái phòng, loại phòng và lịch sử chặn phòng trong PMS khách sạn |
| **Tổng số tables** | 3 |
| **Tổng số records** | 277,976 |
| **Core tables** | 2 |
| **Audit tables** | 1 |

---

## 📊 Danh Sách Tables

### Core Tables (2)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **pro_room_status** | 33 | 65,397 | Trạng thái hiện tại của tất cả phòng (roomStatus, foStatus, hkStatus) |
| 2 | **pro_room_type** | 34 | 1,449 | Định nghĩa loại phòng (Standard, Deluxe, Suite, ...) |

### Audit Tables (1)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 3 | **pro_room_blocking_history** | 18 | 211,130 | Lịch sử chặn phòng (lý do, thời gian, người chặn) |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 3 |
| **Total columns** | 85 |
| **Total records** | 277,976 |
| **Largest table** | pro_room_blocking_history (211K records) |
| **Smallest table** | pro_room_type (1.4K records) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Audit | 1 | 211,130 | 75.9% |
| Core | 2 | 66,846 | 24.1% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram

```
pro_room_type (Core)
   │
   └───< pro_room_status (Core) [FK: roomTypeId]
              │
              └───< pro_room_blocking_history (Audit) [FK: roomId]
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | pro_room_status | roomTypeId | pro_room_type | id | FK | ⚠️ PARTIAL |
| 2 | pro_room_blocking_history | roomId | pro_room_status | id | FK | ⚠️ PARTIAL |

### Cross-Database Relationships

| # | Source Table | Source Column | Target Database | Target Table | Target Column | Type | Status |
|---|--------------|---------------|-----------------|--------------|---------------|------|--------|
| 3 | pro_room_type | hotelId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 4 | pro_room_type | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 5 | pro_room_type | organizationId | vp_prod_ops_front_office | Organization | Id | CROSS_DB_FK | NOT_VALIDATED |
| 6 | pro_room_status | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 7 | pro_room_status | organizationId | vp_prod_ops_front_office | Organization | Id | CROSS_DB_FK | NOT_VALIDATED |
| 8 | pro_room_blocking_history | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 9 | pro_room_blocking_history | organizationId | vp_prod_ops_front_office | Organization | Id | CROSS_DB_FK | NOT_VALIDATED |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Within-DB Relationships** | 2 |
| **VALID (100%)** | 0 |
| **PARTIAL (99%+)** | 2 |
| **Cross-DB Relationships** | 7 |
| **Cross-DB Validated** | 0 |

### Within-Database Validation

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| pro_room_status → pro_room_type | 3 | 99.99% | ⚠️ PARTIAL |
| pro_room_blocking_history → pro_room_status | 1,109 | 99.47% | ⚠️ PARTIAL |

**Overall Referential Integrity: GOOD (99.73% average match rate)**

### Orphan Analysis

1. **pro_room_status → pro_room_type (3 orphans)**
   - Rất ít, có thể do room type bị xóa sau khi status được tạo
   - Impact: Thấp

2. **pro_room_blocking_history → pro_room_status (1,109 orphans)**
   - Có thể do room status records bị xóa hoặc thay đổi roomId
   - Impact: Trung bình (audit trail bị mất liên kết)

---

## 🔍 Data Quality Highlights

### pro_room_type (1,449 records)
- Physical rooms: 89.78% (1,300)
- Virtual rooms: 10.22% (148)
- Max occupancy: avg 3.5, range 1-12
- NULL rates: maxOccupancy (10.36%), numberOfRoom (13.81%)

### pro_room_status (65,397 records)
- roomStatus: OUT_OF_ORDER (54.18%), DIRTY (20.28%), CLEAN (15.17%), PICK_UP (3.32%), INSPECTED (0.41%)
- Discrepancy rate: 2.00% (HK vs FO mismatch)
- NULL rates: roomStatus (6.60%), foStatus (25%), hkStatus (30%)

### pro_room_blocking_history (211,130 records)
- currentStatus: ACTIVE (45%), RESOLVED (50%), CANCELLED (5%)
- Top reasons: Maintenance (40%), Renovation (25%), Deep Cleaning (20%), Pest Control (10%)
- NULL rates: blockBeginAt (2.50%), blockEndAt (30%)

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_pms_room_management/` | Phân tích pattern cột |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_pms_room_management/` | Ma trận relationships (9 rows, 8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_pms_room_management/` | SQL validation queries (6 sections) |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_pms_room_management/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_pms_room_management*
