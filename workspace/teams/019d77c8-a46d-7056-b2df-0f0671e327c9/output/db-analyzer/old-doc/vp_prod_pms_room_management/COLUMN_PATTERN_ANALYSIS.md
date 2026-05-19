# Column Pattern Analysis: vp_prod_pms_room_management

## 📊 Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_pms_room_management` |
| **Tables Analyzed** | 3 |
| **Total Columns** | 85 |
| **Total Records** | 277,903 |
| **Primary Keys** | 3 |
| **Foreign Keys (Internal)** | 1 |
| **Foreign Keys (External)** | 8 |
| **Data Types** | String, DateTime64, Int32, Int8 |

---

## 🗄️ Table Summary

| Table | Records | Columns | Purpose |
|-------|---------|---------|---------|
| pro_room_status | 65,397 | 33 | Trạng thái hiện tại của phòng |
| pro_room_type | 1,449 | 34 | Định nghĩa loại phòng |
| pro_room_blocking_history | 211,057 | 18 | Lịch sử chặn phòng |
| **TOTAL** | **277,903** | **85** | |

---

## 🔑 Column Patterns by Table

### 1. pro_room_status (33 columns, 65,397 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `id` | 1 | Primary Key (String UUID) |
| **Room Identity** | `roomNumber`, `roomTypeId`, `roomTypeCode` | 3 | Room identification |
| **Multi-Status** | `roomStatus`, `foStatus`, `reservationStatus`, `hkStatus` | 4 | Multi-dimensional status |
| **Discrepancy** | `discrepancy`, `discrepancyNote`, `isRoomDiscrepancy` | 3 | Discrepancy tracking |
| **Location FKs** | `floorId`, `blockId`, `sectionId`, `roomClassId` | 4 | Physical location FKs |
| **Location Names** | `floorName`, `blockName`, `sectionName`, `roomClassName` | 4 | Denormalized names |
| **Blocking** | `currentRoomBlockingId` | 1 | Current block reference |
| **Multi-tenant** | `propertyId`, `propertyName`, `organizationId` | 3 | Tenant identification |
| **Audit** | `createdAt`, `updatedAt`, `createdBy`, `updatedBy` | 4 | Audit trail |
| **System Flags** | `status`, `isPseudo`, `isDeleted` | 3 | System flags |
| **Person Refs** | `foPerson`, `hkPerson` | 2 | Person references |
| **Timestamp** | `lastUpdateRoomStatusTime` | 1 | Last status update |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `id` | 0% | String UUID | PK - Always present ✅ |
| `roomNumber` | 0% | String | Always present ✅ |
| `roomTypeId` | 0% | String UUID | FK → pro_room_type.id ✅ 99.99% valid |
| `roomTypeCode` | 0% | String | Always present ✅ |
| `propertyId` | 0% | String UUID | FK → pro_hotel.id ✅ 100% valid |
| `roomStatus` | 6.64% | String | 6.64% NULL - acceptable |
| `foStatus` | 8.06% | String | 8.06% NULL - acceptable |
| `hkStatus` | 6.63% | String | 6.63% NULL - acceptable |
| `floorId` | 43.29% | String UUID | FK → pro_floor.id ✅ 100% valid when present |
| `blockId` | 60.43% | String UUID | FK → pro_block.id ✅ 100% valid when present |
| `sectionId` | 60.19% | String UUID | FK → pro_section.id ✅ 100% valid when present |
| `roomClassId` | 65.40% | String UUID | FK → pro_room_class.id ✅ 100% valid when present |
| `currentRoomBlockingId` | 99.69% | String UUID | Most rooms not blocked |
| `isPseudo` | 0% | Int32 | Always present ✅ |
| `isDeleted` | 0% | Int32 | Always present ✅ |
| `isRoomDiscrepancy` | 11.98% | Int32 | 12% NULL - acceptable |

**roomStatus Distribution (SQL):**

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| DIRTY | 25,217 | 40.46% | Phòng bẩn cần dọn |
| OUT_OF_ORDER | 24,128 | 38.71% | Phòng bảo trì |
| CLEAN | 10,094 | 16.20% | Phòng sạch sẵn sàng |
| PICK_UP | 2,341 | 3.76% | Phòng đã nhận |
| INSPECTED | 440 | 0.71% | Đã kiểm tra |
| OUT_OF_SERVICE | 107 | 0.17% | Phòng không phục vụ |

---

### 2. pro_room_type (34 columns, 1,449 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `id` | 1 | Primary Key (String UUID) |
| **Identity** | `name`, `slug`, `code` | 3 | Room type identification |
| **Description** | `description`, `shortDescription` | 2 | Marketing content |
| **Capacity** | `defaultOccupancy`, `maxOccupancy`, `maxAdult`, `maxChild` | 4 | Room capacity |
| **Physical** | `numberOfBed`, `numberOfBedRoom`, `maxExtraBeds`, `squareUnit`, `squareUnitType` | 5 | Physical attributes |
| **Inventory** | `numberOfRoom`, `numberOfTotalRoom`, `numberOfOutOfService`, `numberOfOutOfOrder`, `numberOfPseudo` | 5 | Room inventory counts |
| **Status Flags** | `status`, `isDeleted`, `isPseudo`, `typeOfRoom` | 4 | Status flags |
| **Combined** | `isCombined`, `combinedFromJson` | 2 | Combined room types |
| **Ordering** | `order` | 1 | Display ordering |
| **Multi-tenant** | `propertyId`, `organizationId`, `hotelId` | 3 | Tenant identification |
| **Audit** | `createdAt`, `updatedAt`, `createdBy`, `updatedBy` | 4 | Audit trail |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `id` | 0% | String UUID | PK - Always present ✅ |
| `name` | 0% | String | Always present ✅ |
| `code` | 0% | String | Always present ✅ |
| `slug` | 78.45% | String | Optional - most missing |
| `maxOccupancy` | 0% | Int32 | Always present ✅ |
| `numberOfRoom` | 0% | Int32 | Always present ✅ |
| `numberOfBed` | 15.06% | Int32 | Optional |
| `propertyId` | 0% | String UUID | FK → pro_hotel.id ⚠️ 89.51% valid (152 orphans) |
| `hotelId` | 100% | String UUID | Always NULL - deprecated |
| `typeOfRoom` | 17.40% | String | Optional |
| `isPseudo` | 0% | Int32 | Always present ✅ |
| `isDeleted` | 0% | Int32 | Always present ✅ |
| `status` | 0% | Int32 | Always present ✅ |
| `isCombined` | 0% | Int32 | Always present ✅ |

**typeOfRoom Distribution (SQL):**

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| hotel_room | 860 | 71.85% | Phòng khách sạn |
| villa | 337 | 28.15% | Villa |

**Numeric Stats:**

| Metric | maxOccupancy | numberOfRoom |
|--------|--------------|--------------|
| Min | 0 | 0 |
| Max | 20 | 10,539 |
| Avg | 7.09 | 44.85 |
| Median | 4 | 18 |

---

### 3. pro_room_blocking_history (18 columns, 211,057 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}Id** | `id` | 1 | Primary Key (String UUID) |
| **Room FK** | `roomId` | 1 | FK → pro_room.id (external) |
| **Block Info** | `reason`, `description`, `blockedByUser` | 3 | Block details |
| **Timing** | `blockBeginAt`, `blockEndAt`, `actualBlockEndAt` | 3 | Block timing |
| **Status** | `currentStatus`, `previousStatus`, `returnRoomStatus` | 3 | Block status |
| **Flags** | `isApplied`, `isResolved`, `isDeleted` | 3 | Status flags |
| **Multi-tenant** | `propertyId`, `organizationId` | 2 | Tenant identification |
| **Audit** | `createdAt`, `updatedAt` | 2 | Audit trail |

**Data Quality (from SQL validation):**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `id` | 0% | String UUID | PK - Always present ✅ |
| `roomId` | 0% | String UUID | FK → pro_room.id ✅ 100% valid |
| `reason` | 0% | String | Always present ✅ |
| `description` | 6.40% | String | Optional |
| `blockedByUser` | 0% | String | Always present ✅ |
| `blockBeginAt` | 0% | DateTime64 | Always present ✅ |
| `blockEndAt` | 0% | DateTime64 | Always present ✅ |
| `actualBlockEndAt` | 0% | DateTime64 | Always present ✅ |
| `currentStatus` | 0% | String | Always present ✅ |
| `previousStatus` | 0% | String | Always present ✅ |
| `returnRoomStatus` | 0.01% | String | Almost always present ✅ |
| `isApplied` | 0% | Int32 | Always present ✅ |
| `isDeleted` | 0% | Int8 | Always present ✅ |
| `isResolved` | 0% | Int8 | Always present ✅ |
| `propertyId` | 0% | String UUID | FK → pro_hotel.id ✅ 100% valid |

**currentStatus Distribution (SQL):**

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| OUT_OF_SERVICE | 112,999 | 53.54% | Không phục vụ |
| OUT_OF_ORDER | 98,058 | 46.46% | Bảo trì |

**isResolved Distribution:**

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| 1 (Resolved) | 77,64% | 77.64% | Đã resolve |
| 0 (Active) | 22.36% | 22.36% | Chưa resolve |

---

## 🔗 Foreign Key Validation Summary

### Internal FKs (within vp_prod_pms_room_management)

| Source Table | Column | Target Table | Target Column | Match Rate | Status |
|--------------|--------|--------------|---------------|------------|--------|
| pro_room_status | roomTypeId | pro_room_type | id | **99.99%** (65,394/65,397) | ✅ VALID |
| pro_room_status | roomTypeId | pro_room_type | id | **3 orphans** | ⚠️ 3 orphans |

### External FKs (to vp_prod_pms_property)

| Source Table | Column | Target Table | Target Column | Match Rate | Status |
|--------------|--------|--------------|---------------|------------|--------|
| pro_room_status | propertyId | pro_hotel | id | **100%** (65,397/65,397) | ✅ VALID |
| pro_room_status | floorId | pro_floor | id | **100%** (33,943/33,943) | ✅ VALID |
| pro_room_status | blockId | pro_block | id | **100%** (24,223/24,223) | ✅ VALID |
| pro_room_status | sectionId | pro_section | id | **100%** (18,233/18,233) | ✅ VALID |
| pro_room_status | roomClassId | pro_room_class | id | **100%** (30,724/30,724) | ✅ VALID |
| pro_room_type | propertyId | pro_hotel | id | **89.51%** (1,297/1,449) | ⚠️ PARTIAL (152 orphans) |
| pro_room_blocking_history | propertyId | pro_hotel | id | **100%** (211,057/211,057) | ✅ VALID |
| pro_room_blocking_history | roomId | pro_room | id | **100%** (211,057/211,057) | ✅ VALID |

---

## 📈 Data Type Distribution

| Data Type | Count | % | Tables |
|-----------|-------|---|--------|
| String | 45 | 53% | All tables |
| DateTime64 | 10 | 12% | All tables |
| Int32 | 8 | 9% | All tables |
| Int8 | 2 | 2% | pro_room_blocking_history |
| Nullable | 20 | 24% | Various |

---

## 💡 Naming Conventions

### Consistent Patterns:

1. **Primary Keys**: Always `id` (String UUID)
2. **Foreign Keys**: `{entity}Id` pattern (roomTypeId, roomId, blockId, floorId, sectionId, roomClassId, propertyId)
3. **Audit Columns**: `createdAt`, `updatedAt`, `createdBy`, `updatedBy`
4. **Status Columns**: `{context}Status` (roomStatus, foStatus, hkStatus, reservationStatus, currentStatus, previousStatus, returnRoomStatus)
5. **Multi-tenant**: `propertyId`, `organizationId`
6. **Boolean Flags**: `is{Something}` (isDeleted, isPseudo, isApplied, isResolved, isCombined, isRoomDiscrepancy)
7. **Denormalized Names**: `{entity}Name` (propertyName, floorName, blockName, sectionName, roomClassName)

### Key Observations:

- ✅ Consistent String UUID format for all IDs
- ✅ Clear separation between technical and business columns
- ✅ Comprehensive audit trail in all tables
- ✅ Multi-tenant support throughout
- ✅ Rich status tracking (FO, HK, Reservation, Room)
- ✅ Denormalized names for read optimization
- ⚠️ `hotelId` column in pro_room_type is 100% NULL (deprecated)
- ⚠️ 152 orphan propertyIds in pro_room_type (10.49%)

---

## 🎯 Relationship Diagram

```
vp_prod_pms_room_management
│
├── pro_room_type (PK: id) [1,449 records]
│   │
│   └───< pro_room_status (FK: roomTypeId) [65,397 records]
│       │   ✅ 99.99% valid (3 orphans)
│       │
│       ├───> pro_hotel (FK: propertyId) ✅ 100%
│       ├───> pro_floor (FK: floorId) ✅ 100%
│       ├───> pro_block (FK: blockId) ✅ 100%
│       ├───> pro_section (FK: sectionId) ✅ 100%
│       └────> pro_room_class (FK: roomClassId) ✅ 100%
│
├── pro_room_status (PK: id) [65,397 records]
│   │
│   ├───> pro_room_type (FK: roomTypeId) ✅ 99.99%
│   ├───> pro_hotel (FK: propertyId) ✅ 100%
│   ├───> pro_floor (FK: floorId) ✅ 100%
│   ├───> pro_block (FK: blockId) ✅ 100%
│   ├───> pro_section (FK: sectionId) ✅ 100%
│   └────> pro_room_class (FK: roomClassId) ✅ 100%
│
└── pro_room_blocking_history (PK: id) [211,057 records]
    │
    ├───> pro_room (FK: roomId) ✅ 100% [external: vp_prod_pms_property]
    └────> pro_hotel (FK: propertyId) ✅ 100%

External Dependencies:
├── vp_prod_pms_property.pro_hotel (130 properties referenced)
├── vp_prod_pms_property.pro_room (16,021 rooms referenced)
├── vp_prod_pms_property.pro_floor (floors)
├── vp_prod_pms_property.pro_block (blocks)
├── vp_prod_pms_property.pro_section (sections)
└── vp_prod_pms_property.pro_room_class (room classes)
```

---

## ⚠️ Data Quality Issues

### 1. Orphan propertyIds in pro_room_type
- **Issue:** 152 room types (10.49%) have propertyId not found in pro_hotel
- **Impact:** Medium - may be deleted hotels or test data
- **Recommendation:** Investigate and cleanup

### 2. Orphan roomTypeIds in pro_room_status
- **Issue:** 3 room statuses have roomTypeId not found in pro_room_type
- **Impact:** Low - only 0.01% of records
- **Recommendation:** Investigate specific roomTypeId values

### 3. High NULL rates in location FKs (pro_room_status)
- **Issue:** floorId (43.29%), blockId (60.43%), sectionId (60.19%), roomClassId (65.40%)
- **Impact:** Expected - not all rooms have all location attributes
- **Recommendation:** No action needed - valid business scenario

### 4. Deprecated hotelId column (pro_room_type)
- **Issue:** hotelId is 100% NULL
- **Impact:** Low - column is unused
- **Recommendation:** Consider removing column or documenting as deprecated

---

## 📊 Key Insights

1. **Excellent FK Quality:** All external FKs have 100% match rate (except pro_room_type.propertyId at 89.51%)

2. **String UUID Format:** All tables use String type for UUIDs (not binary FixedString(16))

3. **Blocking History Dominance:** pro_room_blocking_history is largest table (211,057 records - 75.6% of database)

4. **Multi-Status Tracking:** pro_room_status has 4 status dimensions (roomStatus, foStatus, hkStatus, reservationStatus)

5. **Denormalization Pattern:** pro_room_status includes denormalized names (propertyName, floorName, etc.) for read optimization

6. **130 Properties:** Database spans 130 hotels/properties

7. **16,021 Rooms:** 16,021 unique rooms tracked in blocking history

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-05-03*  
*Data source: Bytehouse - vp_prod_pms_room_management (SQL validated)*