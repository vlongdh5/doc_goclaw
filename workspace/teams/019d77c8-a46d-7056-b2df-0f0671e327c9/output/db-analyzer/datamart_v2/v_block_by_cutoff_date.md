# View: v_block_by_cutoff_date

## DDL

```sql
CREATE VIEW datamart_v2.v_block_by_cutoff_date UUID 'bc86c50a-a3da-46c4-af4e-7d780cb98211'
AS WITH
    block_booking_v2 AS (SELECT * FROM vp_prod_ops_front_office.BlockBookingV2),
    pro_hotel AS (SELECT * FROM vp_prod_pms_property.pro_hotel),
    allotment AS (SELECT * FROM vp_prod_pms_rate.Allotment WHERE allotmentType = 2 AND excludeProperty(uuid_propertyId) = 1),
    allotment_detail AS (SELECT * FROM vp_prod_pms_rate.AllotmentDetail),
    room_type AS (SELECT * FROM vp_prod_pms_rate.RoomType),
    allotment_inventory_record AS (SELECT * FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    adt_r AS (
        SELECT allotment_detail.date AS date, allotment.uuid_id AS id, allotment_detail.uuid_roomTypeId AS room_type_id,
               sum(allotment_detail.maxNumOfRoom) AS room, sum(allotment_detail.originalMaxNumOfRoom) AS original
        FROM allotment
        INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotmentId
        INNER JOIN room_type ON (allotment_detail.roomTypeId = room_type.id) AND (room_type.isPseudo = 0)
        GROUP BY 1, 2, 3
    ),
    rmr AS (
        SELECT allotment_inventory_record.date AS date, allotment.uuid_id AS id, allotment_inventory_record.roomTypeId AS room_type_id,
               sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotmentId
        INNER JOIN room_type ON (allotment_inventory_record.roomTypeId = room_type.uuid_id) AND (room_type.isPseudo = 0)
        GROUP BY 1, 2, 3
    )
SELECT
    hex(block_booking_v2.Id) AS id,
    pro_hotel.code AS property,
    adt_r.date AS date,
    block_booking_v2.Code AS block_code,
    block_booking_v2.Name AS block_name,
    block_booking_v2.Status AS block_status,
    block_booking_v2.FromDate AS start_date,
    block_booking_v2.ToDate AS end_date,
    room_type.roomTypeCode AS room_type,
    adt_r.original AS original,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0), 0) AS current,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(rmr.pickup_room, 0), 0) AS pickup,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0) - coalesce(rmr.pickup_room, 0), 0) AS available,
    block_booking_v2.CutOffDate AS cutoff_date,
    allotment.uuid_propertyId AS property_id,
    allotment.uuid_orgId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM block_booking_v2
INNER JOIN pro_hotel ON pro_hotel.id = binToString(block_booking_v2.PropertyId)
INNER JOIN allotment ON (block_booking_v2.Code = allotment.code) AND (pro_hotel.id = allotment.uuid_propertyId)
INNER JOIN adt_r ON allotment.uuid_id = adt_r.id
LEFT JOIN rmr ON (allotment.uuid_id = rmr.id) AND (adt_r.room_type_id = rmr.room_type_id) AND (adt_r.date = rmr.date)
INNER JOIN room_type ON adt_r.room_type_id = room_type.uuid_id
WHERE isNotNull(block_booking_v2.CutOffDate)
```

## CTE Analysis

- **CTEs:** 9

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | Lookup table |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Lookup table |
| 3 | allotment | Allotment | vp_prod_pms_rate | Filter: allotmentType=2, excludeProperty |
| 4 | allotment_detail | AllotmentDetail | vp_prod_pms_rate | Lookup table |
| 5 | room_type | RoomType | vp_prod_pms_rate | Lookup table |
| 6 | allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | Lookup table |
| 7 | adt_r | allotment + allotment_detail + room_type | vp_prod_pms_rate | Aggregated: sum(maxNumOfRoom), sum(originalMaxNumOfRoom). Contains 2 INNER JOINs |
| 8 | rmr | allotment + allotment_inventory_record + room_type | vp_prod_pms_rate | Aggregated: sum(quantity). Contains 2 INNER JOINs |

## CTE Internal JOINs

| # | CTE | Source Table | Target Table | Join Type | Condition |
|---|-----|-------------|-------------|-----------|-----------|
| CTE-1 | adt_r | Allotment | AllotmentDetail | INNER | allotment.id = allotment_detail.allotmentId |
| CTE-2 | adt_r | AllotmentDetail | RoomType | INNER | allotment_detail.roomTypeId = room_type.id AND room_type.isPseudo = 0 |
| CTE-3 | rmr | Allotment | AllotmentInventoryRecord | INNER | allotment.uuid_id = allotment_inventory_record.allotmentId |
| CTE-4 | rmr | AllotmentInventoryRecord | RoomType | INNER | allotment_inventory_record.roomTypeId = room_type.uuid_id AND room_type.isPseudo = 0 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| block_booking_v2 | vp_prod_ops_front_office | BlockBookingV2 |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| allotment | vp_prod_pms_rate | Allotment |
| allotment_detail | vp_prod_pms_rate | AllotmentDetail |
| room_type | vp_prod_pms_rate | RoomType |
| allotment_inventory_record | vp_prod_pms_rate | AllotmentInventoryRecord |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | BlockBookingV2 | pro_hotel | INNER | pro_hotel.id = binToString(block_booking_v2.PropertyId) | YES |
| 2 | BlockBookingV2 + pro_hotel | Allotment | INNER | block_booking_v2.Code = allotment.code AND pro_hotel.id = allotment.uuid_propertyId | YES |
| 3 | Allotment | adt_r (CTE) | INNER | allotment.uuid_id = adt_r.id | NO |
| 4 | Allotment + adt_r | rmr (CTE) | LEFT | allotment.uuid_id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date | NO |
| 5 | adt_r (CTE) | RoomType | INNER | adt_r.room_type_id = room_type.uuid_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 5
- **INNER:** 4
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 1, 2)
- **Max Chain Depth:** 3 (BlockBookingV2 → pro_hotel → allotment → adt_r/rmr)

## Special Patterns

- **Composite Key JOINs:** JOIN 2 (2-column: Code + uuid_propertyId), JOIN 4 (3-column: id + room_type_id + date)
- **binToString():** JOIN 1 sử dụng binToString() để convert binary PropertyId
- **Aggregated CTEs:** adt_r và rmr đều là aggregated CTEs (GROUP BY) được JOIN vào main query
- **Multi-Database:** 3 databases involved: vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_pms_rate
- **Star + Chain Hybrid:**
  - Star: BlockBookingV2 JOIN pro_hotel, allotment
  - Chain: BlockBookingV2 → allotment → adt_r/rmr → room_type

## WHERE Filters

- `isNotNull(block_booking_v2.CutOffDate)` — Chỉ lấy bookings có cutoff date

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| id | hex(block_booking_v2.Id) |
| property | pro_hotel.code |
| date | adt_r.date |
| block_code | block_booking_v2.Code |
| block_name | block_booking_v2.Name |
| block_status | block_booking_v2.Status |
| start_date | block_booking_v2.FromDate |
| end_date | block_booking_v2.ToDate |
| room_type | room_type.roomTypeCode |
| original | adt_r.original |
| current | multiIf(...) — coalesce(adt_r.room, 0) |
| pickup | multiIf(...) — coalesce(rmr.pickup_room, 0) |
| available | multiIf(...) — adt_r.room - rmr.pickup_room |
| cutoff_date | block_booking_v2.CutOffDate |
| property_id | allotment.uuid_propertyId |
| organization_id | allotment.uuid_orgId |
| processing_time | now('Asia/Bangkok') |

## Validation Queries

```sql
-- JOIN 1: BlockBookingV2 INNER JOIN pro_hotel
SELECT bb.Id, h.id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(bb.PropertyId) LIMIT 100;

-- JOIN 2: BlockBookingV2 + pro_hotel INNER JOIN Allotment (composite key)
SELECT bb.Code, a.uuid_propertyId FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(bb.PropertyId) INNER JOIN vp_prod_pms_rate.Allotment a ON bb.Code = a.code AND h.id = a.uuid_propertyId LIMIT 100;

-- JOIN 3: Allotment INNER JOIN adt_r (via aggregated CTE)
SELECT a.uuid_id, ar.id FROM vp_prod_pms_rate.Allotment a INNER JOIN (SELECT ad.allotmentId AS id FROM vp_prod_pms_rate.AllotmentDetail ad INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 GROUP BY ad.allotmentId) ar ON a.uuid_id = ar.id LIMIT 100;

-- JOIN 4: Allotment + adt_r LEFT JOIN rmr (3-column composite key)
SELECT a.uuid_id, ar.room_type_id, ar.date, mr.id FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord mr ON a.uuid_id = mr.allotmentId AND ad.uuid_roomTypeId = mr.roomTypeId AND ad.date = mr.date LIMIT 100;

-- JOIN 5: adt_r INNER JOIN RoomType (via uuid_id)
SELECT ad.uuid_roomTypeId, rt.uuid_id FROM vp_prod_pms_rate.AllotmentDetail ad INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.uuid_roomTypeId = rt.uuid_id LIMIT 100;
```
