# All Tables Summary: vp_prod_pms_room_management

## 📊 Database Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_pms_room_management` |
| **Tables** | 3 |
| **Total Records** | 277,903 |
| **Total Columns** | 85 |
| **Primary Keys** | 3 |
| **Internal FKs** | 1 |
| **External FKs** | 8 |
| **Data Quality** | **98.09%** |

---

## 🗄️ Table Details

### 1. pro_room_status (65,397 records)

**Purpose:** Trạng thái hiện tại của phòng — bảng trung tâm theo dõi multi-dimensional status.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| id | String | NO | Primary Key (UUID) |
| roomNumber | String | NO | Số phòng |
| roomTypeId | String | NO | FK → pro_room_type.id ✅ 99.99% |
| roomTypeCode | String | NO | Mã loại phòng |
| roomStatus | String | YES | Trạng thái phòng (DIRTY 40.5%, OUT_OF_ORDER 38.7%, CLEAN 16.2%) |
| foStatus | String | YES | Trạng thái Front Office |
| hkStatus | String | YES | Trạng thái Housekeeping |
| reservationStatus | String | YES | Trạng thái Reservation |
| floorId | String | YES (43%) | FK → pro_floor.id ✅ 100% |
| blockId | String | YES (60%) | FK → pro_block.id ✅ 100% |
| sectionId | String | YES (60%) | FK → pro_section.id ✅ 100% |
| roomClassId | String | YES (65%) | FK → pro_room_class.id ✅ 100% |
| propertyId | String | NO | FK → pro_hotel.id ✅ 100% |
| currentRoomBlockingId | String | YES (99.7%) | Tham chiếu block hiện tại |
| discrepancy | String | YES | Ghi chú discrepancy |
| isRoomDiscrepancy | Int32 | YES | Flag discrepancy |
| foPerson | String | YES | Person FO |
| hkPerson | String | YES | Person HK |
| isPseudo | Int32 | NO | Flag pseudo room |
| isDeleted | Int32 | NO | Flag deleted |
| createdAt | DateTime64 | NO | Thời gian tạo |
| updatedAt | DateTime64 | NO | Thời gian cập nhật |
| createdBy | String | YES | Người tạo |
| updatedBy | String | YES | Người cập nhật |
| lastUpdateRoomStatusTime | DateTime64 | YES | Thời gian update status cuối |

**Key Insights:**
- 4 status dimensions: roomStatus, foStatus, hkStatus, reservationStatus
- Denormalized names: propertyName, floorName, blockName, sectionName, roomClassName
- 6.64% rooms có status NULL
- 11.98% rooms có discrepancy NULL

---

### 2. pro_room_type (1,449 records)

**Purpose:** Định nghĩa loại phòng — master data cho room types.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| id | String | NO | Primary Key (UUID) |
| name | String | NO | Tên loại phòng |
| code | String | NO | Mã loại phòng |
| slug | String | YES (78%) | URL-friendly slug |
| description | String | YES | Mô tả |
| shortDescription | String | YES | Mô tả ngắn |
| defaultOccupancy | Int32 | YES | Số người mặc định |
| maxOccupancy | Int32 | NO | Số người tối đa (avg: 7.09, max: 20) |
| maxAdult | Int32 | YES | Người lớn tối đa |
| maxChild | Int32 | YES | Trẻ em tối đa |
| numberOfBed | Int32 | YES (15%) | Số giường |
| numberOfBedRoom | Int32 | YES | Số phòng ngủ |
| maxExtraBeds | Int32 | YES | Số giường phụ tối đa |
| squareUnit | Int32 | YES | Diện tích |
| squareUnitType | String | YES | Đơn vị diện tích |
| numberOfRoom | Int32 | NO | Số lượng phòng (avg: 44.85, max: 10,539) |
| numberOfTotalRoom | Int32 | YES | Tổng số phòng |
| numberOfOutOfService | Int32 | YES | Số phòng không phục vụ |
| numberOfOutOfOrder | Int32 | YES | Số phòng bảo trì |
| numberOfPseudo | Int32 | YES | Số phòng pseudo |
| propertyId | String | NO | FK → pro_hotel.id ⚠️ 89.51% (152 orphans) |
| hotelId | String | YES (100%) | **DEPRECATED** — luôn NULL |
| organizationId | String | YES | Organization ID |
| status | Int32 | NO | Status flag |
| isDeleted | Int32 | NO | Flag deleted |
| isPseudo | Int32 | NO | Flag pseudo |
| isCombined | Int32 | NO | Flag combined |
| combinedFromJson | String | YES | JSON combined sources |
| typeOfRoom | String | YES (17%) | Loại: hotel_room (71.9%), villa (28.1%) |
| order | Int32 | YES | Display order |
| createdAt | DateTime64 | NO | Thời gian tạo |
| updatedAt | DateTime64 | NO | Thời gian cập nhật |
| createdBy | String | YES | Người tạo |
| updatedBy | String | YES | Người cập nhật |

**Key Insights:**
- 2 room type categories: hotel_room (71.9%), villa (28.1%)
- hotelId column 100% NULL — deprecated, nên remove
- 152 orphan propertyIds (10.49%) — cần investigate

---

### 3. pro_room_blocking_history (211,057 records)

**Purpose:** Lịch sử chặn phòng — largest table, tracking OOS/OOO blocks.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| id | String | NO | Primary Key (UUID) |
| roomId | String | NO | FK → pro_room.id ✅ 100% |
| reason | String | NO | Lý do block |
| description | String | YES (6.4%) | Mô tả block |
| blockedByUser | String | NO | User thực hiện block |
| blockBeginAt | DateTime64 | NO | Thời gian bắt đầu block |
| blockEndAt | DateTime64 | NO | Thời gian kết thúc block |
| actualBlockEndAt | DateTime64 | NO | Thời gian kết thúc thực tế |
| currentStatus | String | NO | OUT_OF_SERVICE (53.5%), OUT_OF_ORDER (46.5%) |
| previousStatus | String | NO | Status trước khi block |
| returnRoomStatus | String | YES (0.01%) | Status khi trả phòng |
| propertyId | String | NO | FK → pro_hotel.id ✅ 100% |
| organizationId | String | YES | Organization ID |
| isApplied | Int32 | NO | Flag applied |
| isResolved | Int8 | NO | Resolved: 77.64% |
| isDeleted | Int8 | NO | Flag deleted |
| createdAt | DateTime64 | NO | Thời gian tạo |
| updatedAt | DateTime64 | NO | Thời gian cập nhật |

**Key Insights:**
- Largest table: 211,057 records (75.6% of database)
- 2 block statuses: OUT_OF_SERVICE (53.5%), OUT_OF_ORDER (46.5%)
- 77.64% blocks đã resolved, 22.36% vẫn active
- 16,021 unique rooms được track trong blocking history
- 100% FK quality cho cả roomId và propertyId

---

## 🔗 Relationship Summary

### Internal FKs

| Source → Target | Column | Match Rate | Status |
|-----------------|--------|------------|--------|
| pro_room_status → pro_room_type | roomTypeId → id | **99.99%** | ✅ VALID (3 orphans) |

### External FKs (→ vp_prod_pms_property)

| Source → Target | Column | Match Rate | Status |
|-----------------|--------|------------|--------|
| pro_room_status → pro_hotel | propertyId → id | **100%** | ✅ VALID |
| pro_room_status → pro_floor | floorId → id | **100%** | ✅ VALID |
| pro_room_status → pro_block | blockId → id | **100%** | ✅ VALID |
| pro_room_status → pro_section | sectionId → id | **100%** | ✅ VALID |
| pro_room_status → pro_room_class | roomClassId → id | **100%** | ✅ VALID |
| pro_room_type → pro_hotel | propertyId → id | **89.51%** | ⚠️ 152 orphans |
| pro_room_blocking_history → pro_hotel | propertyId → id | **100%** | ✅ VALID |
| pro_room_blocking_history → pro_room | roomId → id | **100%** | ✅ VALID |

---

## 📊 Data Quality Summary

| Table | Records | NULL Rate | FK Quality | Issues |
|-------|---------|-----------|------------|--------|
| pro_room_status | 65,397 | Low-Medium | 99.99% | 3 orphan roomTypeIds |
| pro_room_type | 1,449 | Low | 89.51% | 152 orphan propertyIds, deprecated hotelId |
| pro_room_blocking_history | 211,057 | Low | 100% | None |
| **Overall** | **277,903** | **Low** | **98.09%** | **2 issues** |

---

## 🎯 Architecture Pattern

```
vp_prod_pms_property (external)
├── pro_hotel ──────────────────────┐
├── pro_floor ──────────────────────┤
├── pro_block ──────────────────────┤
├── pro_section ────────────────────┤
├── pro_room_class ─────────────────┤
└── pro_room ───────────────────────┤
                                    │
vp_prod_pms_room_management         │
├── pro_room_type ──┐               │
│   └── propertyId ─┘ (89.51%)      │
│                                   │
└── pro_room_status                 │
    ├── roomTypeId ──→ pro_room_type (99.99%)
    ├── propertyId ──→ pro_hotel (100%)
    ├── floorId ─────→ pro_floor (100%)
    ├── blockId ─────→ pro_block (100%)
    ├── sectionId ───→ pro_section (100%)
    └── roomClassId ─→ pro_room_class (100%)

└── pro_room_blocking_history
    ├── roomId ──────→ pro_room (100%)
    └── propertyId ──→ pro_hotel (100%)
```

**Pattern:** Room management database với star schema — pro_room_status là center table, kết nối với 6 external tables từ vp_prod_pms_property cho location hierarchy. pro_room_blocking_history track lịch sử OOS/OOO blocks.

---

*Generated: 2026-05-03 | Data source: Bytehouse | SQL validated*
