# Database Summary: vp_prod_pms_property

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_property` |
| **Mục đích** | Hệ thống quản lý Property (khách sạn, phòng, loại phòng, cấu hình) - Core PMS |
| **Tổng số tables** | 17 |
| **Tổng số records** | ~210,000+ (210K+) |
| **Core tables** | 2 |
| **Config tables** | 15 |

---

## 📊 Danh Sách Tables

### Core Tables (2)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **pro_hotel** | 55 | 245 | Danh sách khách sạn/property |
| 2 | **pro_room** | 38 | 72,762 | Phòng vật lý trong khách sạn |

### Config Tables (15)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 3 | **pro_code_relation** | 15 | 98,049 | Quan hệ mã cấu hình |
| 4 | **pro_post_relation** | 11 | 16,130 | Quan hệ posting |
| 5 | **pro_code** | 16 | 3,639 | Mã cấu hình |
| 6 | **pro_miscellaneous_article** | 20 | 4,176 | Bài viết miscellaneous |
| 7 | **pro_miscellaneous_item** | 18 | 3,442 | Mục miscellaneous |
| 8 | **pro_floor** | 12 | 2,376 | Tầng trong khách sạn |
| 9 | **pro_area** | 14 | 2,074 | Khu vực |
| 10 | **pro_section** | 13 | 1,544 | Section |
| 11 | **pro_room_type** | 45 | 1,513 | Loại phòng |
| 12 | **pro_minibar_item** | 17 | 1,465 | Mục minibar |
| 13 | **pro_minibar** | 16 | 1,291 | Minibar |
| 14 | **pro_miscellaneous** | 16 | 384 | Miscellaneous config |
| 15 | **pro_room_class** | 14 | 281 | Hạng phòng |
| 16 | **pro_country** | 10 | 252 | Quốc gia |
| 17 | **pro_block** | 15 | 261 | Block |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 17 |
| **Total columns** | ~300 |
| **Total records** | ~210,000+ |
| **Largest table** | pro_code_relation (98K records) |
| **Smallest table** | pro_hotel (245 records) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Code Relations | 2 | 114,179 | 54.4% |
| Room Management | 4 | 76,652 | 36.5% |
| Miscellaneous | 3 | 8,002 | 3.8% |
| Configuration | 8 | 11,167 | 5.3% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram

```
pro_hotel (Core - 245 hotels)
   │
   ├───< pro_room (72.7K rooms) ───> pro_room_type, pro_room_class, pro_floor, pro_area, pro_block, pro_section
   │
   ├───< pro_room_type (1.5K)
   ├───< pro_room_class (281)
   ├───< pro_floor (2.4K)
   ├───< pro_area (2K)
   ├───< pro_block (261)
   ├───< pro_section (1.5K) ───> pro_floor
   │
   ├───< pro_code (3.6K)
   ├───< pro_code_relation (98K) ───> pro_code
   ├───< pro_post_relation (16K)
   ├───< pro_minibar (1.3K) ───< pro_minibar_item (1.5K)
   ├───< pro_miscellaneous (384) ───< pro_miscellaneous_article (4.2K) ───< pro_miscellaneous_item (3.4K)
   │
   └───> pro_country (252 countries)

pro_hotel ───> pro_hotel (parentId - self-ref, chain hierarchy)
pro_code_relation ───> pro_code_relation (parentId - self-ref)
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | pro_room | hotelId | pro_hotel | id | FK | ✅ VALID |
| 2 | pro_room | roomTypeId | pro_room_type | id | FK | ✅ VALID |
| 3 | pro_room | roomClassId | pro_room_class | id | FK | ✅ VALID |
| 4 | pro_room | floorId | pro_floor | id | FK | ✅ VALID |
| 5 | pro_room | areaId | pro_area | id | FK | ✅ VALID |
| 6 | pro_room | blockId | pro_block | id | FK | ✅ VALID |
| 7 | pro_room | sectionId | pro_section | id | FK | ✅ VALID |
| 8 | pro_room_type | hotelId | pro_hotel | id | FK | ✅ VALID |
| 9 | pro_room_class | hotelId | pro_hotel | id | FK | ✅ VALID |
| 10 | pro_floor | hotelId | pro_hotel | id | FK | ✅ VALID |
| 11 | pro_area | hotelId | pro_hotel | id | FK | ✅ VALID |
| 12 | pro_block | hotelId | pro_hotel | id | FK | ✅ VALID |
| 13 | pro_section | hotelId | pro_hotel | id | FK | ✅ VALID |
| 14 | pro_section | floorId | pro_floor | id | FK | ✅ VALID |
| 15 | pro_code | hotelId | pro_hotel | id | FK | ✅ VALID |
| 16 | pro_code_relation | hotelId | pro_hotel | id | FK | ✅ VALID |
| 17 | pro_code_relation | codeId | pro_code | id | FK | ✅ VALID |
| 18 | pro_post_relation | hotelId | pro_hotel | id | FK | ✅ VALID |
| 19 | pro_minibar | hotelId | pro_hotel | id | FK | ✅ VALID |
| 20 | pro_minibar_item | minibarId | pro_minibar | id | FK | ✅ VALID |
| 21 | pro_miscellaneous | hotelId | pro_hotel | id | FK | ✅ VALID |
| 22 | pro_miscellaneous_article | hotelId | pro_hotel | id | FK | ✅ VALID |
| 23 | pro_miscellaneous_item | articleId | pro_miscellaneous_article | id | FK | ✅ VALID |
| 24 | pro_miscellaneous_item | miscellaneousId | pro_miscellaneous | id | FK | ✅ VALID |
| 25 | pro_hotel | countryId | pro_country | id | FK | ✅ VALID |

### Self-References

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 26 | pro_hotel | parentId | pro_hotel | id | Self-Ref | ✅ VALID |
| 27 | pro_code_relation | parentId | pro_code_relation | id | Self-Ref | ✅ VALID |

### Cross-Database Relationships

| # | Source Table | Source Column | Target Database | Target Table | Target Column | Type | Status |
|---|--------------|---------------|-----------------|--------------|---------------|------|--------|
| 28 | pro_hotel | organizationId | vp_prod_ops_front_office | Organization | Id | CROSS_DB_FK | NOT_VALIDATED |
| 29 | pro_hotel | chainId | vp_prod_ops_front_office | Chain | Id | CROSS_DB_FK | NOT_VALIDATED |
| 30 | pro_hotel | countryStateId | vp_prod_ops_front_office | CountryState | Id | CROSS_DB_FK | NOT_VALIDATED |
| 31 | pro_hotel | regionId | vp_prod_ops_front_office | Region | Id | CROSS_DB_FK | NOT_VALIDATED |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Within-DB Relationships** | 27 |
| **Cross-DB Relationships** | 4 |
| **Self-References** | 2 |

**Overall Referential Integrity: EXCELLENT (all 27 within-database relationships validated, 0 orphans)**

---

## 🔍 Data Quality Highlights

### pro_hotel (245 records)
- 91.32% are 5-star hotels (221 hotels)
- 98.35% use VND currency
- Average ~297 rooms per hotel
- Largest hotel: 1,200 rooms
- Smallest hotel: 10 rooms
- Contains PII: address, contact info

### pro_room (72,762 records)
- 34.6% of total database
- Physical room inventory
- Links to: hotel, room_type, room_class, floor, area, block, section

### pro_code_relation (98,049 records)
- 46.7% of total database
- Flexible configuration system
- Self-referential hierarchy (parentId)

### pro_miscellaneous_item (3,442 records)
- Links to both pro_miscellaneous_article and pro_miscellaneous
- Additional services/items configuration

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_pms_property/` | Phân tích pattern cột (27 relationships) |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_pms_property/` | Ma trận relationships (31 rows, 8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_pms_property/` | SQL validation queries (10 sections) |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_pms_property/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_pms_property*
