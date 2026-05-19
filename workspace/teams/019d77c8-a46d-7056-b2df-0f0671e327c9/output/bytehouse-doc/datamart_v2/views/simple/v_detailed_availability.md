# View: v_detailed_availability

## DDL

```sql
CREATE VIEW datamart_v2.v_detailed_availability UUID 'e853c181-d393-4531-afee-19cc294434d6'
(
    `property` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `room_class` Nullable(String),
    `room_type` Nullable(String),
    `total_room` Int32,
    `date` Date,
    `room_ooo` Int16,
    `room_overbooked` UInt8,
    `room_occupied` Int64,
    `room_ooo_fo` Int64,
    `deduct_indiv_fo` Int64,
    `deduct_group_fo` Int64,
    `no_show` Int64,
    `deduct_non_pickup` Int64
)
AS WITH
    business_date AS
    (
        SELECT arrayJoin(arrayMap(x -> ((today() - toIntervalDay(3)) + x), range(toUInt64((today() + 180) - (today() - 3))))) AS business_date
    ),
    date_range AS
    (
        SELECT
            min(business_date) AS date_min,
            max(business_date) AS date_max
        FROM business_date
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    pro_room_class AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_room_class
    ),
    pro_room_type AS
    (
        SELECT
            id,
            hotelId AS hotel_id,
            roomClassId AS room_class_id,
            code,
            numberOfRoom AS number_of_room
        FROM vp_prod_pms_property.pro_room_type
        WHERE code NOT IN ('PM', 'PF')
    ),
    filtered_room_inventory AS
    (
        SELECT
            allotmentId AS allotment_id,
            roomTypeId AS room_type_id,
            date,
            quantity AS quantity
        FROM vp_prod_pms_rate.RoomInventoryRecord
        CROSS JOIN date_range
        WHERE (date >= date_range.date_min) AND (date <= date_range.date_max)
    ),
    filtered_room_blocking AS
    (
        SELECT
            roomTypeId AS room_type_id,
            date,
            outOfOrderNumber AS out_of_order_number
        FROM vp_prod_pms_rate.RoomBlockingDetails
        CROSS JOIN date_range
        WHERE (date >= date_range.date_min) AND (date <= date_range.date_max)
    ),
    history_forecast AS
    (
        SELECT
            h.OooRooms AS ooo_rooms_fo,
            h.DeductIndiv AS deduct_indiv_fo,
            h.DeductGroup AS deduct_group_fo,
            h.NoShowRooms AS no_show,
            h.PropertyId AS property_id,
            h.RoomTypeCode AS room_type_code,
            h.Date AS date
        FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS h
        INNER JOIN business_date ON business_date.business_date = h.Date
    ),
    filtered_allotment_inventory AS
    (
        SELECT
            air.roomTypeId AS room_type_id,
            air.date AS date,
            air.allotmentId AS allotment_id,
            sum(air.quantity) AS quantity
        FROM vp_prod_pms_rate.AllotmentInventoryRecord AS air
        CROSS JOIN date_range
        WHERE (air.date >= date_range.date_min) AND (air.date <= date_range.date_max)
        GROUP BY
            1,
            2,
            3
    ),
    allotment_non_pickup AS
    (
        SELECT
            rir.date AS date,
            rir.room_type_id AS room_type_id,
            sum(coalesce(rir.quantity, 0) - coalesce(air.quantity, 0)) AS deduct_non_pickup
        FROM
        (
            SELECT
                allotment_id,
                room_type_id,
                date,
                sum(quantity) AS quantity
            FROM filtered_room_inventory
            GROUP BY
                1,
                2,
                3
        ) AS rir
        LEFT JOIN filtered_allotment_inventory AS air ON (rir.room_type_id = air.room_type_id) AND (rir.date = air.date) AND (rir.allotment_id = air.allotment_id)
        GROUP BY
            1,
            2
    )
SELECT
    h.code AS property,
    h.id AS property_id,
    h.organization_id AS organization_id,
    rc.code AS room_class,
    rt.code AS room_type,
    coalesce(rt.number_of_room, 0) AS total_room,
    toDate(bd.business_date) AS date,
    coalesce(rbd.out_of_order_number, 0) AS room_ooo,
    0 AS room_overbooked,
    sum(coalesce(rir.quantity, 0)) AS room_occupied,
    max(coalesce(hf.ooo_rooms_fo, 0)) AS room_ooo_fo,
    max(coalesce(hf.deduct_indiv_fo, 0)) AS deduct_indiv_fo,
    max(coalesce(hf.deduct_group_fo, 0)) AS deduct_group_fo,
    max(coalesce(hf.no_show, 0)) AS no_show,
    max(coalesce(anp.deduct_non_pickup, 0)) AS deduct_non_pickup
FROM business_date AS bd
CROSS JOIN pro_room_type AS rt
INNER JOIN pro_hotel AS h ON rt.hotel_id = h.id
INNER JOIN pro_room_class AS rc ON rt.room_class_id = rc.id
LEFT JOIN filtered_room_inventory AS rir ON (rt.id = rir.room_type_id) AND (bd.business_date = rir.date)
LEFT JOIN filtered_room_blocking AS rbd ON (rt.id = binToString_1(rbd.room_type_id)) AND (bd.business_date = rbd.date)
LEFT JOIN history_forecast AS hf ON (binToString(hf.property_id) = h.id) AND (hf.room_type_code = rt.code) AND (hf.date = bd.business_date)
LEFT JOIN allotment_non_pickup AS anp ON (anp.date = bd.business_date) AND (rt.id = anp.room_type_id)
GROUP BY
    h.code,
    h.id,
    h.organization_id,
    rc.code,
    rt.code,
    rt.number_of_room,
    toDate(bd.business_date),
    coalesce(rbd.out_of_order_number, 0)
ORDER BY total_room ASC
```

## Metadata

- **Engine:** View
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:30
