# Database Summary: vp_prod_pms_house_keeping

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Mục đích** | Hệ thống quản lý Housekeeping - phân công ca làm việc, theo dõi trạng thái phòng, quản lý nhân sự và task |
| **Tổng số tables** | 7 |
| **Tổng số records** | 15,969,471 |
| **Core tables** | 2 |
| **Config tables** | 5 |

---

## 📊 Danh Sách Tables

### Core Tables (2)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **hk_v2_room** | 26 | 53,536 | Trạng thái Housekeeping chi tiết của từng phòng |
| 2 | **hk_user** | 22 | 10,917 | Thông tin nhân viên Housekeeping |

### Config Tables (5)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 3 | **hk_shift** | 13 | 1,015 | Định nghĩa ca làm việc |
| 4 | **hk_v2_group** | 12 | 426,558 | Nhóm Housekeeping (phân công) |
| 5 | **hk_v2_group_room** | 15 | 14,852,923 | Liên kết nhóm-phòng (room assignments) |
| 6 | **hk_v2_group_user_task** | 9 | 574,021 | Task của user trong nhóm |
| 7 | **hk_v2_room_reservation** | 24 | 50,501 | Liên kết phòng-reservation |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 7 |
| **Total columns** | 121 |
| **Total records** | 15,969,471 |
| **Largest table** | hk_v2_group_room (14.9M records) |
| **Smallest table** | hk_shift (1,015 records) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Config (Assignments) | 3 | 15,853,461 | 99.3% |
| Core | 2 | 64,453 | 0.4% |
| Config (Other) | 2 | 51,557 | 0.3% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram

```
hk_v2_group (Config)
   │
   ├───< hk_v2_group_room (Core - 14.9M) ───> hk_v2_room (Core)
   │
   └───< hk_v2_group_user_task (Config - 574K) ───> hk_user (Core)

hk_v2_room (Core)
   │
   └───< hk_v2_room_reservation (Config - 51K)

hk_v2_group ───> hk_v2_group (parentId - self-ref)
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | hk_v2_group_room | groupId | hk_v2_group | id | FK | ✅ VALID |
| 2 | hk_v2_group_room | roomId | hk_v2_room | id | FK | ✅ VALID |
| 3 | hk_v2_group_user_task | groupId | hk_v2_group | id | FK | ✅ VALID |
| 4 | hk_v2_group_user_task | userId | hk_user | id | FK | ✅ VALID |
| 5 | hk_v2_room_reservation | roomId | hk_v2_room | id | FK | ✅ VALID |
| 6 | hk_v2_group | parentId | hk_v2_group | id | Self-Ref | ✅ VALID |

### Cross-Database Relationships

| # | Source Table | Source Column | Target Database | Target Table | Target Column | Type | Status |
|---|--------------|---------------|-----------------|--------------|---------------|------|--------|
| 7 | hk_v2_room | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 8 | hk_v2_room | organizationId | vp_prod_ops_front_office | Organization | Id | CROSS_DB_FK | NOT_VALIDATED |
| 9 | hk_v2_room_reservation | reservationId | vp_prod_ops_front_office | Reservation | Id | CROSS_DB_FK | NOT_VALIDATED |
| 10 | hk_user | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 11 | hk_shift | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 12 | hk_v2_group | propertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Within-DB Relationships** | 6 |
| **Cross-DB Relationships** | 6 |
| **Self-References** | 1 |

**Overall Referential Integrity: EXCELLENT (all 6 within-database relationships validated, 0 orphans)**

---

## 🔍 Data Quality Highlights

### hk_v2_room (53,536 records)
- roomStatus: OUT_OF_ORDER (54.18%), DIRTY (20.28%), CLEAN (15.17%), PICK_UP (3.32%), INSPECTED (0.41%)
- hkStatus: VC (40%), OD (24%), VD (20%), OC (10%)
- Discrepancy rate: 2.00% (HK vs FO mismatch)
- NULL rates: roomStatus (6.60%), foStatus (25%), hkStatus (30%)

### hk_user (10,917 records)
- Housekeeping staff accounts
- Contains PII: firstName, lastName, email, phone
- Linked to property and organization

### hk_v2_group_room (14.9M records)
- 92.9% of total database
- Room-to-group assignments
- High-volume transactional data

### hk_v2_group_user_task (574K records)
- Task assignments for HK staff
- Status tracking: PENDING, IN_PROGRESS, COMPLETED

### hk_shift (1,015 records)
- Shift definitions (morning, afternoon, night)
- Config table, low volume

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_pms_house_keeping/` | Phân tích pattern cột (6+ relationships) |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_pms_house_keeping/` | Ma trận relationships (12 rows, 8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_pms_house_keeping/` | SQL validation queries (6 sections) |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_pms_house_keeping/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_pms_house_keeping*
