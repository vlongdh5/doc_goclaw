# View: v_block_by_cutoff_date

## DDL

```sql
CREATE VIEW datamart_v2.v_block_by_cutoff_date UUID 'bc86c50a-a3da-46c4-af4e-7d780cb98211'
(
    `id` String,
    `property` Nullable(String),
    `date` Nullable(Date32),
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `room_type` String,
    `original` Nullable(Int64),
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `cutoff_date` Nullable(Date32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    block_booking_v2 AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.BlockBookingV2
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    allotment AS
    (
        SELECT *
        FROM vp_prod_pms_rate.Allotment
        WHERE (allotmentType = 2) AND (excludeProperty(uuid_propertyId) = 1)
    ),
    allotment_detail AS
    (
        SELECT *
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT *
        FROM vp_prod_pms_rate.RoomType
    ),
    allotment_inventory_record AS
    (
        SELECT *
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    adt_r AS
    (
        SELECT
            allotment_detail.date AS date,
            allotment.uuid_id AS id,
            allotment_detail.uuid_roomTypeId AS room_type_id,
            sum(allotment_detail.maxNumOfRoom) AS room,
            sum(allotment_detail.originalMaxNumOfRoom) AS original
        FROM allotment
        INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotmentId
        INNER JOIN room_type ON (allotment_detail.roomTypeId = room_type.id) AND (room_type.isPseudo = 0)
        GROUP BY
            1,
            2,
            3
    ),
    rmr AS
    (
        SELECT
            allotment_inventory_record.date AS date,
            allotment.uuid_id AS id,
            allotment_inventory_record.roomTypeId AS room_type_id,
            sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotmentId
        INNER JOIN room_type ON (allotment_inventory_record.roomTypeId = room_type.uuid_id) AND (room_type.isPseudo = 0)
        GROUP BY
            1,
            2,
            3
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

## Metadata

- **Engine:** View
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
