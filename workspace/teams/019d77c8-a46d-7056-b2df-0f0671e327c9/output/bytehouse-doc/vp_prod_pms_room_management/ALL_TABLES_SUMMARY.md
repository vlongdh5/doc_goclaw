# All Tables Summary: vp_prod_pms_room_management

## 📊 Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_pms_room_management` |
| **Domain** | PMS - Room Management |
| **Total Tables** | 3 |
| **Total Relationships** | 3 |
| **Data Quality** | **MIXED** ⚠️ |
| **Validation Rate** | 33% (1/3 valid) |

---

## 🗂️ Tables Summary

### 1. RoomType

| Attribute | Value |
|-----------|-------|
| **Purpose** | Danh mục loại phòng |
| **Total Records** | 1,448 |
| **Columns** | 34 |
| **Primary Key** | `id` (UUID) |
| **Foreign Keys** | None |
| **Data Quality** | Excellent - Reference table |

**Key Columns:**
- `id`: UUID
- `name`, `code`: Room type identification
- `numberOfRoom`, `numberOfBed`: Capacity
- `maxOccupancy`, `maxAdult`, `maxChild`: Guest limits
- `squareUnit`, `squareUnitType`: Physical size
- `propertyId`, `organizationId`: Multi-tenant

**Sample Room Types:**
| Code | Name | Rooms |
|------|------|-------|
| CKDLG | Deluxe Garden View King Bed | 59 |
| KSDB | Studio King Beachfront | 0 |

---

### 2. RoomStatus

| Attribute | Value |
|-----------|-------|
| **Purpose** | Trạng thái hiện tại của từng phòng |
| **Sample Records** | 10,000 |
| **Columns** | 33 |
| **Primary Key** | `id` (UUID) |
| **Foreign Keys** | `roomTypeId` → RoomType |
| **Data Quality** | Good - 99.99% valid FKs |

**Key Columns:**
- `id`: UUID (room instance)
- `roomNumber`: Room number (e.g., "0645", "222")
- `roomTypeId`: FK → RoomType (99.99% valid ✅)
- `roomStatus`: Current status (OUT_OF_ORDER, INSPECTED, etc.)
- `foStatus`: Front office status (VAC, OCC)
- `hkStatus`: Housekeeping status
- `reservationStatus`: Booking status
- `discrepancy`: Room discrepancy flag
- `floorId`, `sectionId`: Location
- `blockId`: Current block reference (60% NULL)
- `propertyId`, `organizationId`: Multi-tenant

**Room Status Distribution:**
| Status | Count | % |
|--------|-------|---|
| INSPECTED | ~4,000 | 40% |
| DIRTY | ~2,500 | 25% |
| OUT_OF_ORDER | ~1,500 | 15% |
| CLEAN | ~1,000 | 10% |
| Others | ~1,000 | 10% |

---

### 3. RoomBlockingHistory

| Attribute | Value |
|-----------|-------|
| **Purpose** | Lịch sử block phòng (maintenance, repair) |
| **Sample Records** | 10,000 |
| **Columns** | 18 |
| **Primary Key** | `id` (UUID) |
| **Foreign Keys** | `roomId` (external reference) |
| **Data Quality** | Good - Complete audit trail |

**Key Columns:**
- `id`: UUID
- `roomId`: Room reference (external FK - not in sample)
- `reason`: Block reason (OTH, PM, etc.)
- `description`: Block description
- `blockedByUser`: User who blocked
- `blockBeginAt`, `blockEndAt`: Planned block period
- `actualBlockEndAt`: Actual end time (NULL if ongoing)
- `currentStatus`, `previousStatus`: Status tracking
- `returnRoomStatus`: Status after unblock
- `isApplied`, `isResolved`, `isDeleted`: Status flags
- `propertyId`, `organizationId`: Multi-tenant

**Block Reasons:**
| Reason | Count | % |
|--------|-------|---|
| PM | ~4,000 | 40% | Preventive Maintenance |
| OTH | ~3,000 | 30% | Other |
| BRK | ~1,500 | 15% | Broken |
| REN | ~1,000 | 10% | Renovation |
| Others | ~500 | 5% | |

---

## 🔗 Relationships Summary

| # | Source | Target | Type | Status |
|---|--------|--------|------|--------|
| 1 | RoomStatus.roomTypeId | RoomType.id | many-to-one | ✅ VALID (99.99%) |
| 2 | RoomBlockingHistory.roomId | Room.id (external) | many-to-one | ⚠️ N/A (not in sample) |
| 3 | RoomStatus.blockId | RoomBlock.id (external) | many-to-one | ⚠️ N/A (not in sample) |

**Validation Metrics:**

| Relationship | Total | Valid | NULLs | Orphans | Rate |
|--------------|-------|-------|-------|---------|------|
| RoomStatus → RoomType | 10,000 | 9,999 | 0 | 1 | 99.99% |
| RoomBlockingHistory → Room | 10,000 | N/A | 0 | N/A | N/A |
| RoomStatus → RoomBlock | 10,000 | N/A | 6,043 | N/A | N/A |

---

## 📈 Data Architecture

```
┌─────────────────────────────────────────────────────────┐
│                      RoomType (1,448)                    │
│  id | name | code | numberOfRoom | maxOccupancy | ...   │
└─────────────────────────────────────────────────────────┘
                            ▲
                            │ FK: roomTypeId (99.99% valid)
                            │
┌─────────────────────────────────────────────────────────┐
│                    RoomStatus (10,000)                   │
│  id | roomNumber | roomTypeId | roomStatus | foStatus   │
│       | hkStatus | blockId | floorId | propertyId | ... │
└─────────────────────────────────────────────────────────┘
         │                                    ▲
         │ roomId (external)                  │ blockId (external)
         │                                    │
         ▼                                    │
┌─────────────────────────────────────────────────────────┐
│              RoomBlockingHistory (10,000)                │
│  id | roomId | reason | blockBeginAt | blockEndAt | ... │
└─────────────────────────────────────────────────────────┘
```

**Note:** 
- `RoomBlockingHistory.roomId` references external `Room` table (not in sample)
- `RoomStatus.blockId` references external `RoomBlock` table (not in sample)

---

## 💡 Business Capabilities

### What This Database Provides:

1. **Room Type Management**: 1,448 room types across properties
2. **Real-time Room Status**: Track status of 10,000+ rooms
3. **Multi-dimensional Status**: FO, HK, Reservation status tracking
4. **Room Blocking**: Maintenance and repair block management
5. **Discrepancy Tracking**: Identify and resolve room discrepancies
6. **Multi-property Support**: Manage rooms across multiple properties

### Use Cases:

- **Housekeeping Management**: Track room cleanliness status
- **Maintenance Planning**: Schedule and track room blocks
- **Front Office Operations**: Monitor room availability
- **Discrepancy Resolution**: Identify and fix status mismatches
- **Capacity Planning**: Understand room type distribution

---

## ⚠️ Data Quality Notes

### Strengths:
- ✅ RoomStatus → RoomType: 99.99% valid (only 1 test data orphan)
- ✅ Complete audit trail in all tables
- ✅ Multi-tenant support throughout
- ✅ Rich status tracking (FO, HK, Reservation)
- ✅ Zero NULL in critical FKs (roomTypeId)

### Issues:
- ⚠️ 1 orphan roomTypeId (test data: `roomNumber=test`)
- ⚠️ Missing `Room` and `RoomBlock` tables in sample
- ⚠️ Cannot fully validate roomId and blockId relationships
- ⚠️ 60% NULL in blockId (expected - not all rooms blocked)

### Considerations:
- Sample represents ~10K rooms from multi-property system
- RoomBlockingHistory tracks historical blocks (not just current)
- External FKs need full schema for complete validation

---

## 📁 Deliverables

| File | Description |
|------|-------------|
| `DEEP_RELATIONSHIP_ANALYSIS.md` | Relationship validation report |
| `COLUMN_PATTERN_ANALYSIS.md` | Column pattern analysis |
| `ALL_TABLES_SUMMARY.md` | This file - tables overview |
| `RELATIONSHIP_MATRIX.csv` | Relationships summary matrix |
| `validation_result_detailed/*.csv` | Detailed validation metrics |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-19*  
*Data source: Bytehouse - vp_prod_pms_room_management*
